// atur mesin dan kunci sebuah kendaraan, status mesin dicatat di VehServer
stock SetVehicleEngineAndLock(vehicleid, bool:engine, bool:locked) {
  if(!IsValidVehicle(vehicleid)) return 0;
  // kondisi kritis ditangani dulu, mesin tidak jadi dinyalakan
  if(engine && CekKondisiKendaraan(vehicleid)) return 0;
  if(IsDeadPlayerVehicle(vehicleid)) engine = false;

  new currentEngine, lights, alarm, doors, bonnet, boot, objective;
  GetVehicleParamsEx(vehicleid, currentEngine, lights, alarm, doors, bonnet, boot, objective);
  if(currentEngine != _:engine || doors != _:locked) SetVehicleParamsEx(vehicleid, engine, lights, alarm, locked, bonnet, boot, objective);
  VehServer[vehicleid][vsMesin] = engine;

  if(!engine) StopFuelTimerVeh(vehicleid);
  return 1;
}

// kunci atau buka kunci kendaraan di slot pemain
// pemanggil harus memastikan kendaraan sudah di-spawn dan ada di dekat pemain
stock ToggleKunciKendaraan(playerid, slot) {
  new vehicleid = PVeh[playerid][slot][vIdServer];
  new bool:kunci = PVeh[playerid][slot][vKunci] == 0;

  PVeh[playerid][slot][vKunci] = kunci ? 1 : 0;
  SetVehicleEngineAndLock(vehicleid, VehServer[vehicleid][vsMesin], kunci);
  if(kunci) SendMessageInfo(playerid, "Kendaraan berhasil dikunci.");
  else SendMessageInfo(playerid, "Kunci kendaraan berhasil dibuka.");
  return 1;
}

// batalkan timer ganti mesin dan sembunyikan indikatornya
stock BatalkanTimerMesin(playerid) {
  KillTimer(PVehInfo[playerid][viTimerMesin]);
  PVehInfo[playerid][viTimerMesin] = 0;
  TextDrawHideForPlayer(playerid, MENGHIDUPKAN_MESIN_KENDARAAN[0]);
  TextDrawHideForPlayer(playerid, MEMATIKAN_MESIN_KENDARAAN[0]);
  return 1;
}

// nyalakan atau matikan mesin kendaraan yang sedang dikemudikan (/en dan tombol N)
stock ToggleMesinKendaraan(playerid) {
  if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid]) return 1;
  if(!IsPlayerInAnyVehicle(playerid)) return SendMessageError(playerid, "Kamu tidak berada di kendaraan manapun.");

  new vehicleid = GetPlayerVehicleID(playerid);
  if(!IsMesinManualKendaraan(vehicleid)) return SendMessageError(playerid, "Mesin kendaraan ini tidak bisa dihidupkan atau dimatikan manual.");
  if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER) return 1;

  // kendaraan pemain bisa sudah rusak total
  if(IsPlayerOwnedVehicle(vehicleid)) {
    if(CekKondisiKendaraan(vehicleid)) return 1;
    if(IsDeadPlayerVehicle(vehicleid)) {
      BatalkanTimerMesin(playerid);
      TerapkanKendaraanMati(vehicleid);
      return SendMessageError(playerid, "Kendaraan ini sudah mati dan tidak bisa dihidupkan kembali!");
    }
  }

  // timer ganti mesin sudah berjalan
  if(PVehInfo[playerid][viTimerMesin] != 0) return 1;

  new bool:hidup = !VehServer[vehicleid][vsMesin];
  if(hidup && IsVehicleFuelEnabled(vehicleid) && GetFuelKendaraan(vehicleid) <= 0) return SendMessageError(playerid, "Bahan bakar kendaraan ini sudah habis!");

  PVehInfo[playerid][viTimerMesin] = SetTimerEx("HidupMatiMesinVeh", ENGINE_SWITCH_TIME, false, "iiiii", playerid, vehicleid, hidup, PlayerSession[playerid], VehServer[vehicleid][vsGenerasi]);
  if(hidup) {
    SendMessageInfo(playerid, "Menghidupkan mesin kendaraan....");
    TextDrawShowForPlayer(playerid, MENGHIDUPKAN_MESIN_KENDARAAN[0]);
  }
  else {
    SendMessageInfo(playerid, "Mematikan mesin kendaraan....");
    TextDrawShowForPlayer(playerid, MEMATIKAN_MESIN_KENDARAAN[0]);
  }
  return 1;
}

// timer selesai: ubah mesin kalau semua syarat masih terpenuhi
Fungsi:HidupMatiMesinVeh(playerid, vehicleid, bool:hidupormati, sessionid, generation) {
  // abaikan jika sesi pemain atau kendaraannya sudah berganti
  if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid] || PlayerSession[playerid] != sessionid) return 1;
  if(!IsVehicleIdInRange(vehicleid) || VehServer[vehicleid][vsGenerasi] != generation) return 1;

  BatalkanTimerMesin(playerid);
  if(!IsValidVehicle(vehicleid) || !IsMesinManualKendaraan(vehicleid)) return 1;

  if(IsPlayerOwnedVehicle(vehicleid)) {
    if(CekKondisiKendaraan(vehicleid)) return 1;
    if(IsDeadPlayerVehicle(vehicleid)) {
      TerapkanKendaraanMati(vehicleid);
      return 1;
    }
  }

  // pemain harus masih mengemudikan kendaraan yang sama
  if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER || GetPlayerVehicleID(playerid) != vehicleid) return 1;
  if(hidupormati && IsVehicleFuelEnabled(vehicleid) && GetFuelKendaraan(vehicleid) <= 0) return 1;

  SetVehicleEngineAndLock(vehicleid, hidupormati, IsKendaraanTerkunci(vehicleid));
  if(hidupormati) {
    StopFuelTimerVeh(vehicleid);
    TimerKurangiFuelVeh[vehicleid] = SetTimerEx("KurangiFuelVeh", 180000, true, "i", vehicleid);
  }
  return 1;
}

// Motor mengabaikan parameter mesin dari SetVehicleParamsEx, jadi kecepatannya diredam
// selama mesin mati. Dipanggil terus selama pemain mengemudi (lihat HandleUpdatePengemudi).
stock TahanMotorMesinMati(vehicleid) {
  if(!IsMotorModel(GetVehicleModel(vehicleid))) return 0;
  if(!IsMesinManualKendaraan(vehicleid) || VehServer[vehicleid][vsMesin]) return 0;

  new Float:vx, Float:vy, Float:vz;
  GetVehicleVelocity(vehicleid, vx, vy, vz);
  SetVehicleVelocity(vehicleid, vx * MOTOR_MATI_REDAM, vy * MOTOR_MATI_REDAM, vz);
  return 1;
}
