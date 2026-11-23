// Tangani pemain yang mulai memasuki kendaraan.
public OnPlayerEnterVehicle(playerid, vehicleid, ispassenger) {
  #pragma unused ispassenger
  CekKondisiKendaraan(vehicleid);
  // Berikan perlakuan khusus pada kendaraan milik pemain.
  if(IsPlayerOwnedVehicle(vehicleid)) {
    // Cegah pemain memasuki kendaraan yang sudah mati.
    if(IsDeadPlayerVehicle(vehicleid)) {
      TerapkanKendaraanMati(vehicleid);
      SendMessageError(playerid, "Kendaraan ini sudah mati dan tidak bisa dihidupkan kembali!");
      return 1;
    }
    // Beri tahu pemain jika kendaraan terkunci.
    if(IsKendaraanTerkunci(vehicleid)) {
      SendMessageError(playerid, "Kendaraan ini terkunci!");
    }
  }
  // Petunjuk mesin hanya untuk kendaraan yang mesinnya diatur manual.
  if(IsMesinManualKendaraan(vehicleid)) SendMessageInfo(playerid, "Gunakan /en atau tombol N untuk menghidupkan mesin kendaraan.");
  return 1;
}

// Perbarui tampilan kendaraan saat status pemain berubah.
public OnPlayerStateChange(playerid, PLAYER_STATE:newstate, PLAYER_STATE:oldstate) {
  // Bersihkan timer dan speedometer saat pemain keluar dari kendaraan.
  if(oldstate == PLAYER_STATE_DRIVER || oldstate == PLAYER_STATE_PASSENGER) {
    BatalkanTimerMesin(playerid);
    ShowHideSpeedo(playerid, false);
  }
  // Perbarui speedometer saat pemain masuk kendaraan.
  if(newstate == PLAYER_STATE_DRIVER || newstate == PLAYER_STATE_PASSENGER) {
    new vehicleid = GetPlayerVehicleID(playerid);
    CekKondisiKendaraan(vehicleid);
    // Terapkan kondisi mati saat kendaraan dimasuki.
    if(IsDeadPlayerVehicle(vehicleid)) TerapkanKendaraanMati(vehicleid);
    // Speedo tampil untuk semua kendaraan, isinya menyesuaikan tipe (lihat UpdateSpeedoMeter).
    ShowHideSpeedo(playerid, true);
  }
  return 1;
}

// Hitung kecepatan kendaraan.
stock GetVehicleSpeed(vehicleid) {
  new Float:x, Float:y, Float:z;
  GetVehicleVelocity(vehicleid, x, y, z);
  return floatround(floatsqroot((x * x) + (y * y) + (z * z)) * 180, floatround_floor);
}

// Tangani kendaraan yang hancur.
public OnVehicleDeath(vehicleid, killerid) {
  #pragma unused killerid
  // Hapus kendaraan admin yang hancur.
  if(IsValidVehicle(vehicleid) && IsAdminVehicle(vehicleid)) {
    RemoveAdminVehicle(vehicleid);
    DestroyVehicle(vehicleid);
    return 1;
  }
  // Tetap tangani ledakan instan, tenggelam, atau laporan death dari client
  TandaiKendaraanMati(vehicleid);
  return 1;
}

// Pulihkan kondisi kendaraan saat muncul kembali.
public OnVehicleSpawn(vehicleid) {
  // Abaikan kendaraan yang bukan milik pemain.
  if(!IsPlayerOwnedVehicle(vehicleid)) return 1;
  new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];
  // Pulihkan lokasi dan kerusakan kendaraan yang mati.
  if(IsSlotKendaraanMati(owner, slot)) {
    SetVehiclePos(vehicleid, PVeh[owner][slot][vX], PVeh[owner][slot][vY], PVeh[owner][slot][vZ]);
    SetVehicleZAngle(vehicleid, PVeh[owner][slot][vAngel]);
    SetVehicleVirtualWorld(vehicleid, PVeh[owner][slot][vWorld]);
    LinkVehicleToInterior(vehicleid, PVeh[owner][slot][vInterior]);
    TerapkanKendaraanMati(vehicleid);
    return 1;
  }
  // Tandai kendaraan jika kesehatannya sudah kritis.
  if(IsHealthKritis(PVeh[owner][slot][vHealth])) {
    TandaiKendaraanMati(vehicleid);
    return 1;
  }
  SetVehicleHealth(vehicleid, PVeh[owner][slot][vHealth]);
  // Hentikan pemulihan jika pemeriksaan kondisi menemukan masalah.
  if(CekKondisiKendaraan(vehicleid)) return 1;
  SetVehicleEngineAndLock(vehicleid, false, IsKendaraanTerkunci(vehicleid));
  return 1;
}

// Periksa kondisi kendaraan setelah status kerusakan berubah.
public OnVehicleDamageStatusUpdate(vehicleid, playerid) {
  #pragma unused playerid
  CekKondisiKendaraan(vehicleid);
  return 1;
}

// Pantau kondisi semua kendaraan pemain.
Fungsi:JagaKendaraanMati() {
  foreach(new playerid : Player) {
    for(new slot = 0; slot < PVehInfo[playerid][viJumlah]; slot++) {
      CekKondisiKendaraan(PVeh[playerid][slot][vIdServer]);
    }
  }
  return 1;
}

