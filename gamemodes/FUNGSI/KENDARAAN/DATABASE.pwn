// Mulai memuat data kendaraan pemain.
stock MuatDataKendaraan(playerid) {
  PVehInfo[playerid][viDimuat] = false;
  new query[128];
  mysql_format(g_SQL, query, sizeof(query), "SELECT * FROM `Kendaraan` WHERE `pid` = %d ORDER BY `vid`", Pemain[playerid][pId]);

  mysql_tquery(g_SQL, query, "OnVehiclesLoaded", "iis", playerid, PlayerSession[playerid], Pemain[playerid][pNama]);
  return 1;
}

// Proses hasil pemuatan data kendaraan.
Fungsi:OnVehiclesLoaded(playerid, sessionid, const expectedName[]) {
  // Abaikan hasil yang bukan sesi aktif atau data yang sudah dimuat.
  if(!IsCurrentPlayerSession(playerid, sessionid, expectedName) || !IsPlayerAccountReady(playerid) || PVehInfo[playerid][viDimuat]) return 1;
  new rows = cache_num_rows();
  new bool:normalized[MAX_KENDARAAN];
  for(new i = 0; i < rows && i < MAX_KENDARAAN; i++) {
    new databaseid;
    cache_get_value_name_int(i, "vid", databaseid);

    // Hasil pemuatan yang tertunda tidak boleh menimpa data kendaraan yang lebih baru
    // (kondisi mati atau posisi) milik kendaraan yang sedang aktif.
    new vehicleid = PVeh[playerid][i][vIdServer];
    new bool:kendaraanAktif = IsValidVehicle(vehicleid) && IsPlayerOwnedVehicle(vehicleid);
    if(PVeh[playerid][i][vId] == databaseid && (IsSlotKendaraanMati(playerid, i) || kendaraanAktif)) continue;

    PVeh[playerid][i][vId] = databaseid;
    cache_get_value_name_int(i, "model", PVeh[playerid][i][vModel]);
    cache_get_value_name_int(i, "color1", PVeh[playerid][i][vColor1]);
    cache_get_value_name_int(i, "color2", PVeh[playerid][i][vColor2]);

    cache_get_value_name(i, "plate", PVeh[playerid][i][vPlate], 17);

    cache_get_value_name_float(i, "health", PVeh[playerid][i][vHealth]);
    cache_get_value_name_float(i, "x", PVeh[playerid][i][vX]);
    cache_get_value_name_float(i, "y", PVeh[playerid][i][vY]);
    cache_get_value_name_float(i, "z", PVeh[playerid][i][vZ]);
    cache_get_value_name_float(i, "angel", PVeh[playerid][i][vAngel]);

    cache_get_value_name_int(i, "fuel", PVeh[playerid][i][vFuel]);
    cache_get_value_name_int(i, "kunci", PVeh[playerid][i][vKunci]);

    cache_get_value_name_int(i, "death", PVeh[playerid][i][vDeath]);
    // Tandai kendaraan mati jika status atau kesehatannya menunjukkan kerusakan kritis.
    if(IsSlotKendaraanMati(playerid, i) || IsHealthKritis(PVeh[playerid][i][vHealth])) {
      normalized[i] = !IsSlotKendaraanMati(playerid, i);
      PVeh[playerid][i][vDeath] = 1;
      PVeh[playerid][i][vHealth] = 0.0;
      SiapkanVisualKendaraanMati(playerid, i);
    }
    // Batasi kesehatan kendaraan ke nilai maksimum.
    else if(PVeh[playerid][i][vHealth] > 1000.0) PVeh[playerid][i][vHealth] = 1000.0;
  }
  PVehInfo[playerid][viJumlah] = rows < MAX_KENDARAAN ? rows : MAX_KENDARAAN;
  PVehInfo[playerid][viDimuat] = true;
  for(new i = 0; i < PVehInfo[playerid][viJumlah]; i++) {
    // Simpan perubahan status kendaraan yang dinormalisasi.
    if(normalized[i]) SaveSatuKendaraan(playerid, i, false);
  }
  return 1;
}

// Simpan data satu kendaraan ke basis data.
stock SaveSatuKendaraan(playerid, slot, bool:ambilposisi = true) {
  // Tolak pemain atau slot yang tidak valid.
  if(!IsSlotKendaraanValid(playerid, slot)) return 0;
  // Pastikan kendaraan dan akun sudah memiliki ID basis data.
  if(PVeh[playerid][slot][vId] <= 0 || Pemain[playerid][pId] <= 0) return 0;
  new vehicleid = GetOwnedVehicleInSlot(playerid, slot);
  // Periksa kondisi kendaraan yang masih hidup sebelum disimpan (jika kritis, langsung ditandai mati dan disimpan).
  if(ambilposisi && !IsSlotKendaraanMati(playerid, slot) && CekKondisiKendaraan(vehicleid)) return 1;
  // Kendaraan mati selalu disimpan dengan kesehatan nol.
  if(IsSlotKendaraanMati(playerid, slot)) PVeh[playerid][slot][vHealth] = 0.0;
  // Ambil kondisi terkini dari kendaraan yang masih terhubung ke slot ini.
  if(ambilposisi && vehicleid != INVALID_VEHICLE_ID) {
    // Perbarui kesehatan hanya jika kendaraan belum mati.
    if(!IsSlotKendaraanMati(playerid, slot)) GetVehicleHealth(vehicleid, PVeh[playerid][slot][vHealth]);
    SalinPosisiKendaraan(playerid, slot, vehicleid);
  }
  new query[384];
  mysql_format(g_SQL, query, sizeof(query), "UPDATE Kendaraan SET health='%.1f', x='%.4f', y='%.4f', z='%.4f', angel='%.4f', fuel=%d, kunci=%d, death=%d WHERE vid='%d' AND pid=%d", PVeh[playerid][slot][vHealth], PVeh[playerid][slot][vX], PVeh[playerid][slot][vY], PVeh[playerid][slot][vZ], PVeh[playerid][slot][vAngel], PVeh[playerid][slot][vFuel], PVeh[playerid][slot][vKunci], PVeh[playerid][slot][vDeath], PVeh[playerid][slot][vId], Pemain[playerid][pId]);
  mysql_tquery(g_SQL, query);
  return 1;
}

// Simpan seluruh kendaraan pemain.
stock SaveDataKendaraan(playerid) {
  for(new i = 0; i < PVehInfo[playerid][viJumlah]; i++) SaveSatuKendaraan(playerid, i);
  return 1;
}

