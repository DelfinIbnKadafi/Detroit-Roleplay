stock MuatDataKendaraan(playerid) {
  PVehInfo[playerid][viDimuat] = false;
  new query[128];
  mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM `Kendaraan` WHERE `pid` = %d ORDER BY `vid`", Pemain[playerid][pId]);
  mysql_tquery(g_SQL, query, "OnVehiclesLoaded", "iis", playerid, PlayerSession[playerid], Pemain[playerid][pNama]);
  return 1;
}

// baca satu baris hasil query ke slot pemain
stock BacaKendaraanRow(playerid, row, slot, databaseid) {
  PVeh[playerid][slot][vId] = databaseid;
  cache_get_value_name_int(row, "model", PVeh[playerid][slot][vModel]);
  cache_get_value_name_int(row, "color1", PVeh[playerid][slot][vColor1]);
  cache_get_value_name_int(row, "color2", PVeh[playerid][slot][vColor2]);
  cache_get_value_name(row, "plate", PVeh[playerid][slot][vPlate], 17);
  cache_get_value_name_float(row, "health", PVeh[playerid][slot][vHealth]);
  cache_get_value_name_float(row, "x", PVeh[playerid][slot][vX]);
  cache_get_value_name_float(row, "y", PVeh[playerid][slot][vY]);
  cache_get_value_name_float(row, "z", PVeh[playerid][slot][vZ]);
  cache_get_value_name_float(row, "angel", PVeh[playerid][slot][vAngel]);
  cache_get_value_name_int(row, "fuel", PVeh[playerid][slot][vFuel]);
  cache_get_value_name_int(row, "kunci", PVeh[playerid][slot][vKunci]);
  cache_get_value_name_int(row, "death", PVeh[playerid][slot][vDeath]);
  return 1;
}

Fungsi:OnVehiclesLoaded(playerid, sessionid, const expectedName[]) {
  // abaikan hasil dari sesi lama atau data yang sudah dimuat
  if(!IsCurrentPlayerSession(playerid, sessionid, expectedName) || !IsPlayerAccountReady(playerid) || PVehInfo[playerid][viDimuat]) return 1;

  new rows = cache_num_rows();
  new bool:normalized[MAX_KENDARAAN];
  for(new i = 0; i < rows && i < MAX_KENDARAAN; i++) {
    new databaseid;
    cache_get_value_name_int(i, "vid", databaseid);

    // hasil yang terlambat tidak boleh menimpa data yang lebih baru
    // (kondisi mati atau posisi) milik kendaraan yang sedang aktif
    new vehicleid = PVeh[playerid][i][vIdServer];
    new bool:kendaraanAktif = IsValidVehicle(vehicleid) && IsPlayerOwnedVehicle(vehicleid);
    if(PVeh[playerid][i][vId] == databaseid && (IsSlotKendaraanMati(playerid, i) || kendaraanAktif)) continue;

    BacaKendaraanRow(playerid, i, i, databaseid);

    // kerusakan kritis ditandai mati dan disimpan ulang setelah semua slot terbaca
    if(IsSlotKendaraanMati(playerid, i) || IsHealthKritis(PVeh[playerid][i][vHealth])) {
      normalized[i] = !IsSlotKendaraanMati(playerid, i);
      PVeh[playerid][i][vDeath] = 1;
      PVeh[playerid][i][vHealth] = 0.0;
      SiapkanVisualKendaraanMati(playerid, i);
    }
    else if(PVeh[playerid][i][vHealth] > VEHICLE_MAX_HEALTH) PVeh[playerid][i][vHealth] = VEHICLE_MAX_HEALTH;
  }
  PVehInfo[playerid][viJumlah] = rows < MAX_KENDARAAN ? rows : MAX_KENDARAAN;
  PVehInfo[playerid][viDimuat] = true;
  for(new i = 0; i < PVehInfo[playerid][viJumlah]; i++) {
    if(normalized[i]) SaveSatuKendaraan(playerid, i, false);
  }
  return 1;
}

// simpan satu kendaraan. ambilposisi = false memakai data slot apa adanya
stock SaveSatuKendaraan(playerid, slot, bool:ambilposisi = true) {
  if(!IsSlotKendaraanValid(playerid, slot)) return 0;
  if(PVeh[playerid][slot][vId] <= 0 || Pemain[playerid][pId] <= 0) return 0;

  new vehicleid = GetOwnedVehicleInSlot(playerid, slot);
  // kendaraan hidup dicek dulu, kalau ternyata kritis langsung ditandai mati dan disimpan
  if(ambilposisi && !IsSlotKendaraanMati(playerid, slot) && CekKondisiKendaraan(vehicleid)) return 1;

  // kendaraan mati selalu disimpan dengan health nol
  if(IsSlotKendaraanMati(playerid, slot)) PVeh[playerid][slot][vHealth] = 0.0;
  if(ambilposisi && vehicleid != INVALID_VEHICLE_ID) {
    if(!IsSlotKendaraanMati(playerid, slot)) GetVehicleHealth(vehicleid, PVeh[playerid][slot][vHealth]);
    SalinPosisiKendaraan(playerid, slot, vehicleid);
  }

  new query[384];
  mysql_format(g_SQL, query, sizeof(query), "UPDATE Kendaraan SET health='%.1f', x='%.4f', y='%.4f', z='%.4f', angel='%.4f', fuel=%d, kunci=%d, death=%d WHERE vid='%d' AND pid=%d", PVeh[playerid][slot][vHealth], PVeh[playerid][slot][vX], PVeh[playerid][slot][vY], PVeh[playerid][slot][vZ], PVeh[playerid][slot][vAngel], PVeh[playerid][slot][vFuel], PVeh[playerid][slot][vKunci], PVeh[playerid][slot][vDeath], PVeh[playerid][slot][vId], Pemain[playerid][pId]);
  mysql_tquery(g_SQL, query);
  return 1;
}

stock SaveDataKendaraan(playerid) {
  for(new i = 0; i < PVehInfo[playerid][viJumlah]; i++) SaveSatuKendaraan(playerid, i);
  return 1;
}
