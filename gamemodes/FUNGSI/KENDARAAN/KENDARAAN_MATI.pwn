// Kendaraan pemain yang rusak total (health kritis) ditandai mati, tidak bisa dinyalakan lagi
// sampai diperbaiki admin (/repairplayerveh). Hanya berlaku untuk kendaraan milik pemain.

// kap yang masih utuh dibuat rusak, bodi lain tetap seperti kerusakan terakhir
stock SiapkanVisualKendaraanMati(playerid, slot) {
  new hood = _:PVeh[playerid][slot][vDoors] & 0xFF;
  if(hood < 2) PVeh[playerid][slot][vDoors] = VEHICLE_DOOR_STATUS:(_:PVeh[playerid][slot][vDoors] | 2);
  return 1;
}

// pasang lagi kerusakan tersimpan pada kendaraan mati
stock TerapkanKerusakanKendaraanMati(vehicleid) {
  if(!IsValidVehicle(vehicleid) || !IsDeadPlayerVehicle(vehicleid)) return 0;
  new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];
  new VEHICLE_PANEL_STATUS:panels, VEHICLE_DOOR_STATUS:doors, VEHICLE_LIGHT_STATUS:lights, VEHICLE_TYRE_STATUS:tyres;
  if(!GetVehicleDamageStatus(vehicleid, panels, doors, lights, tyres)) return 0;
  if(panels != PVeh[owner][slot][vPanels] || doors != PVeh[owner][slot][vDoors] || lights != PVeh[owner][slot][vLights] || tyres != PVeh[owner][slot][vTyres]) {
    UpdateVehicleDamageStatus(vehicleid, PVeh[owner][slot][vPanels], PVeh[owner][slot][vDoors], PVeh[owner][slot][vLights], PVeh[owner][slot][vTyres]);
  }
  return 1;
}

// pasang kondisi mati: health khusus, mesin mati, kerusakan terpasang
stock TerapkanKendaraanMati(vehicleid) {
  if(!IsValidVehicle(vehicleid) || !IsDeadPlayerVehicle(vehicleid)) return 0;
  new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];
  PVeh[owner][slot][vHealth] = 0.0;

  new Float:health;
  GetVehicleHealth(vehicleid, health);
  if(health != DEAD_VEHICLE_HEALTH) SetVehicleHealth(vehicleid, DEAD_VEHICLE_HEALTH);
  SetVehicleEngineAndLock(vehicleid, false, IsKendaraanTerkunci(vehicleid));
  TerapkanKerusakanKendaraanMati(vehicleid);
  return 1;
}

// tandai kendaraan mati dan simpan kondisinya, pemain tetap di kursinya
stock TandaiKendaraanMati(vehicleid) {
  if(!IsValidVehicle(vehicleid) || !IsPlayerOwnedVehicle(vehicleid)) return 0;
  new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];

  // sudah mati, cukup pastikan kondisinya terpasang
  if(IsSlotKendaraanMati(owner, slot)) {
    TerapkanKendaraanMati(vehicleid);
    return 0;
  }

  // tandai lebih dulu supaya callback lain tidak bisa menghidupkan kendaraan ini
  PVeh[owner][slot][vDeath] = 1;
  PVeh[owner][slot][vHealth] = 0.0;
  SalinPosisiKendaraan(owner, slot, vehicleid);
  GetVehicleDamageStatus(vehicleid, PVeh[owner][slot][vPanels], PVeh[owner][slot][vDoors], PVeh[owner][slot][vLights], PVeh[owner][slot][vTyres]);
  SiapkanVisualKendaraanMati(owner, slot);
  TerapkanKendaraanMati(vehicleid);
  SaveSatuKendaraan(owner, slot, false);

  foreach(new playerid : Player) {
    if(GetPlayerVehicleID(playerid) != vehicleid) continue;
    BatalkanTimerMesin(playerid);
    UpdateSpeedoMeter(playerid);
    SendMessageError(playerid, "Mesin kendaraan mengalami kerusakan total. Kendaraan tidak bisa dihidupkan kembali!");
  }
  return 1;
}

// periksa kondisi kendaraan pemain, return 1 jika ada perubahan yang perlu menghentikan proses pemanggil
stock CekKondisiKendaraan(vehicleid) {
  if(!IsValidVehicle(vehicleid) || !IsPlayerOwnedVehicle(vehicleid)) return 0;
  new Float:health;
  if(!GetVehicleHealth(vehicleid, health)) return 0;

  // kendaraan mati tetap dipertahankan
  if(IsDeadPlayerVehicle(vehicleid)) {
    new bool:changed = health != DEAD_VEHICLE_HEALTH;
    TerapkanKendaraanMati(vehicleid);
    return _:changed;
  }

  if(IsHealthKritis(health)) return TandaiKendaraanMati(vehicleid);

  if(health > VEHICLE_MAX_HEALTH) {
    health = VEHICLE_MAX_HEALTH;
    SetVehicleHealth(vehicleid, health);
  }
  PVeh[VehServer[vehicleid][vsPemilik]][VehServer[vehicleid][vsSlot]][vHealth] = health;
  return 0;
}
