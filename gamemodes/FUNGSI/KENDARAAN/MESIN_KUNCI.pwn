// Atur kondisi mesin dan kunci kendaraan.
stock SetVehicleEngineAndLock(vehicleid, bool:engine, bool:locked) {
  // Abaikan ID kendaraan yang tidak valid.
  if(!IsValidVehicle(vehicleid)) return 0;
  // Jangan hidupkan mesin kendaraan yang kondisinya kritis.
  if(engine && CekKondisiKendaraan(vehicleid)) return 0;
  // Kendaraan mati tidak boleh menyalakan mesin.
  if(IsDeadPlayerVehicle(vehicleid)) engine = false;
  new currentEngine, lights, alarm, doors, bonnet, boot, objective;
  GetVehicleParamsEx(vehicleid, currentEngine, lights, alarm, doors, bonnet, boot, objective);
  // Perbarui parameter hanya jika status mesin atau kunci berubah.
  if(currentEngine != _:engine || doors != _:locked) SetVehicleParamsEx(vehicleid, engine, lights, alarm, locked, bonnet, boot, objective);
  VehServer[vehicleid][vsMesin] = engine;
  return 1;
}

// Kunci atau buka kunci kendaraan pada slot milik pemain, lalu beri tahu pemain.
// Pemanggil bertanggung jawab memastikan kendaraan sudah di-spawn dan berada dalam jangkauan.
stock ToggleKunciKendaraan(playerid, slot) {
  new vehicleid = PVeh[playerid][slot][vIdServer];

  // Kendaraan terbuka: kunci
  if(PVeh[playerid][slot][vKunci] == 0) {
    PVeh[playerid][slot][vKunci] = 1;
    SetVehicleEngineAndLock(vehicleid, VehServer[vehicleid][vsMesin], true);
    SendMessageInfo(playerid, "Kendaraan berhasil dikunci.");
  }
  // Kendaraan terkunci: buka
  else {
    PVeh[playerid][slot][vKunci] = 0;
    SetVehicleEngineAndLock(vehicleid, VehServer[vehicleid][vsMesin], false);
    SendMessageInfo(playerid, "Kunci kendaraan berhasil dibuka.");
  }
  return 1;
}

// Batalkan timer perubahan mesin dan sembunyikan indikatornya.
stock BatalkanTimerMesin(playerid) {
  KillTimer(PVehInfo[playerid][viTimerMesin]);
  PVehInfo[playerid][viTimerMesin] = 0;
  TextDrawHideForPlayer(playerid, MENGHIDUPKAN_MESIN_KENDARAAN[0]);
  TextDrawHideForPlayer(playerid, MEMATIKAN_MESIN_KENDARAAN[0]);
  return 1;
}

// Nyalakan atau matikan mesin kendaraan yang sedang dikemudikan.
stock ToggleMesinKendaraan(playerid) {
  // Abaikan pemain yang belum siap atau sedang mati.
  if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid]) return 1;
  // Minta pemain masuk ke kendaraan terlebih dahulu.
  if(!IsPlayerInAnyVehicle(playerid)) return SendMessageError(playerid, "Kamu tidak berada di kendaraan manapun.");
  new vehicleid = GetPlayerVehicleID(playerid);
  // Mesin manual ditentukan per tipe kendaraan (lihat IsMesinManualKendaraan).
  if(!IsMesinManualKendaraan(vehicleid)) return SendMessageError(playerid, "Mesin kendaraan ini tidak bisa dihidupkan atau dimatikan manual.");
  // Hanya pengemudi yang dapat mengubah status mesin.
  if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER) return 1;
  // Aturan khusus kendaraan milik pemain.
  new tipe = GetTipeKendaraan(vehicleid);
  if(tipe == VEHTIPE_PLAYER) {
    // Hentikan jika kondisi kendaraan perlu ditangani.
    if(CekKondisiKendaraan(vehicleid)) return 1;
    // Kendaraan mati tidak dapat dinyalakan kembali.
    if(IsDeadPlayerVehicle(vehicleid)) {
      BatalkanTimerMesin(playerid);
      TerapkanKendaraanMati(vehicleid);
      return SendMessageError(playerid, "Kendaraan ini sudah mati dan tidak bisa dihidupkan kembali!");
    }
  }
  // Cegah timer perubahan mesin berjalan berulang.
  if(PVehInfo[playerid][viTimerMesin] != 0) return 1;
  // Mesin tidak dapat dinyalakan tanpa bahan bakar (hanya untuk kendaraan yang memakai bahan bakar).
  if(!VehServer[vehicleid][vsMesin] && IsVehicleFuelEnabled(vehicleid) && GetFuelKendaraan(vehicleid) <= 0) return SendMessageError(playerid, "Bahan bakar kendaraan ini sudah habis!");
  new bool:hidup = !VehServer[vehicleid][vsMesin];
  PVehInfo[playerid][viTimerMesin] = SetTimerEx("HidupMatiMesinVeh", 2000, false, "iiiii", playerid, vehicleid, hidup, PlayerSession[playerid], VehServer[vehicleid][vsGenerasi]);
  // Tampilkan indikator saat mesin akan dinyalakan.
  if(hidup) {
    SendMessageInfo(playerid, "Menghidupkan mesin kendaraan....");
    TextDrawShowForPlayer(playerid, MENGHIDUPKAN_MESIN_KENDARAAN[0]);
  }
  // Tampilkan indikator saat mesin akan dimatikan.
  else {
    SendMessageInfo(playerid, "Mematikan mesin kendaraan....");
    TextDrawShowForPlayer(playerid, MEMATIKAN_MESIN_KENDARAAN[0]);
  }
  return 1;
}

// Selesaikan permintaan perubahan status mesin.
Fungsi:HidupMatiMesinVeh(playerid, vehicleid, bool:hidupormati, sessionid, generation) {
  // Abaikan callback dari pemain yang sesi atau statusnya sudah berubah.
  if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid] || PlayerSession[playerid] != sessionid) return 1;
  // Abaikan callback jika kendaraan sudah diganti.
  if(vehicleid <= 0 || vehicleid >= MAX_VEHICLES_SERVER || VehServer[vehicleid][vsGenerasi] != generation) return 1;
  BatalkanTimerMesin(playerid);
  // Pastikan kendaraan masih valid dan tipenya memang memakai mesin manual.
  if(!IsValidVehicle(vehicleid) || !IsMesinManualKendaraan(vehicleid)) return 1;
  // Aturan khusus kendaraan milik pemain.
  new tipe = GetTipeKendaraan(vehicleid);
  if(tipe == VEHTIPE_PLAYER) {
    // Hentikan proses jika kondisi kendaraan berubah.
    if(CekKondisiKendaraan(vehicleid)) return 1;
    // Jangan aktifkan mesin kendaraan mati.
    if(IsDeadPlayerVehicle(vehicleid)) {
      TerapkanKendaraanMati(vehicleid);
      return 1;
    }
  }
  // Pastikan pemain masih mengemudikan kendaraan yang sama.
  if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER || GetPlayerVehicleID(playerid) != vehicleid) return 1;
  // Batalkan penyalaan jika bahan bakar habis (hanya untuk kendaraan yang memakai bahan bakar).
  if(hidupormati && IsVehicleFuelEnabled(vehicleid) && GetFuelKendaraan(vehicleid) <= 0) return 1;
  SetVehicleEngineAndLock(vehicleid, hidupormati, IsKendaraanTerkunci(vehicleid));
  return 1;
}

