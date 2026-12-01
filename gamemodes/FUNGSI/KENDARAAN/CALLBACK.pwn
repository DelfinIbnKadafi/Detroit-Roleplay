public OnPlayerEnterVehicle(playerid, vehicleid, ispassenger) {
  #pragma unused ispassenger
  // kendaraan job hanya untuk pekerjanya
  if(!BolehPakaiKendaraanJob(playerid, vehicleid)) {
    TolakPakaiKendaraanJob(playerid, vehicleid);
    return 0;
  }

  CekKondisiKendaraan(vehicleid);
  if(IsPlayerOwnedVehicle(vehicleid)) {
    if(IsDeadPlayerVehicle(vehicleid)) {
      TerapkanKendaraanMati(vehicleid);
      SendMessageError(playerid, "Kendaraan ini sudah mati dan tidak bisa dihidupkan kembali!");
      return 1;
    }
    if(IsKendaraanTerkunci(vehicleid)) SendMessageError(playerid, "Kendaraan ini terkunci!");
  }

  // petunjuk mesin hanya untuk kendaraan dengan mesin manual
  if(IsMesinManualKendaraan(vehicleid)) SendMessageInfo(playerid, "Gunakan /en atau tombol N untuk menghidupkan mesin kendaraan.");
  return 1;
}

public OnPlayerStateChange(playerid, PLAYER_STATE:newstate, PLAYER_STATE:oldstate) {
  // keluar dari kendaraan: bersihkan timer mesin dan speedo
  if(oldstate == PLAYER_STATE_DRIVER || oldstate == PLAYER_STATE_PASSENGER) {
    BatalkanTimerMesin(playerid);
    ShowHideSpeedo(playerid, false);
  }

  // masuk ke kendaraan
  if(newstate == PLAYER_STATE_DRIVER || newstate == PLAYER_STATE_PASSENGER) {
    new vehicleid = GetPlayerVehicleID(playerid);

    // return 0 di OnPlayerEnterVehicle tidak menahan pemain di open.mp,
    // jadi pemain yang tidak berhak dikeluarkan lagi di sini
    if(!BolehPakaiKendaraanJob(playerid, vehicleid)) {
      RemovePlayerFromVehicle(playerid);
      return 1;
    }

    CekKondisiKendaraan(vehicleid);
    if(IsDeadPlayerVehicle(vehicleid)) TerapkanKendaraanMati(vehicleid);
    // speedo tampil di semua kendaraan, isinya menyesuaikan tipe (lihat UpdateSpeedoMeter)
    ShowHideSpeedo(playerid, true);
  }
  return 1;
}

// dipanggil OnPlayerUpdate selama pemain mengemudi, true = update pemain dibuang
stock bool:HandleUpdatePengemudi(playerid) {
  new vehicleid = GetPlayerVehicleID(playerid);
  if(CekKondisiKendaraan(vehicleid)) return true;
  TahanMotorMesinMati(vehicleid);
  return false;
}

stock GetVehicleSpeed(vehicleid) {
  new Float:x, Float:y, Float:z;
  GetVehicleVelocity(vehicleid, x, y, z);
  return floatround(floatsqroot((x * x) + (y * y) + (z * z)) * 180, floatround_floor);
}

public OnVehicleDeath(vehicleid, killerid) {
  #pragma unused killerid
  // kendaraan admin yang hancur langsung dihapus
  if(IsValidVehicle(vehicleid) && IsAdminVehicle(vehicleid)) {
    RemoveAdminVehicle(vehicleid);
    DestroyVehicle(vehicleid);
    return 1;
  }
  // ledakan, tenggelam, atau laporan death dari client tetap ditangani di sini
  TandaiKendaraanMati(vehicleid);
  return 1;
}

public OnVehicleSpawn(vehicleid) {
  if(!IsPlayerOwnedVehicle(vehicleid)) return 1;
  new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];

  // kendaraan mati dikembalikan ke posisi dan kerusakannya
  if(IsSlotKendaraanMati(owner, slot)) {
    SetVehiclePos(vehicleid, PVeh[owner][slot][vX], PVeh[owner][slot][vY], PVeh[owner][slot][vZ]);
    SetVehicleZAngle(vehicleid, PVeh[owner][slot][vAngel]);
    SetVehicleVirtualWorld(vehicleid, PVeh[owner][slot][vWorld]);
    LinkVehicleToInterior(vehicleid, PVeh[owner][slot][vInterior]);
    TerapkanKendaraanMati(vehicleid);
    return 1;
  }
  if(IsHealthKritis(PVeh[owner][slot][vHealth])) {
    TandaiKendaraanMati(vehicleid);
    return 1;
  }

  SetVehicleHealth(vehicleid, PVeh[owner][slot][vHealth]);
  if(CekKondisiKendaraan(vehicleid)) return 1;
  SetVehicleEngineAndLock(vehicleid, false, IsKendaraanTerkunci(vehicleid));
  return 1;
}

public OnVehicleDamageStatusUpdate(vehicleid, playerid) {
  #pragma unused playerid
  CekKondisiKendaraan(vehicleid);
  return 1;
}

// timer tetap: pantau kondisi semua kendaraan pemain
Fungsi:JagaKendaraanMati() {
  foreach(new playerid : Player) {
    for(new slot = 0; slot < PVehInfo[playerid][viJumlah]; slot++) {
      CekKondisiKendaraan(PVeh[playerid][slot][vIdServer]);
    }
  }
  return 1;
}
