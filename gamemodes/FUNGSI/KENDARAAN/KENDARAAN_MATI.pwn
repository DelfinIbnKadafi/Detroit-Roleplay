// Siapkan kondisi visual kendaraan mati.
stock SiapkanVisualKendaraanMati(playerid, slot) {
  // Bodi tetap mengikuti kerusakan terakhir, kap yang masih utuh dibuat rusak
  new hood = _:PVeh[playerid][slot][vDoors] & 0xFF;
  // Rusakkan kap jika masih utuh.
  if(hood < 2) PVeh[playerid][slot][vDoors] = VEHICLE_DOOR_STATUS:(_:PVeh[playerid][slot][vDoors] | 2);
  return 1;
}

// Terapkan kembali kerusakan tersimpan pada kendaraan mati.
stock TerapkanKerusakanKendaraanMati(vehicleid) {
  // Pastikan kendaraan valid dan berstatus mati.
  if(!IsValidVehicle(vehicleid) || !IsDeadPlayerVehicle(vehicleid)) return 0;
  new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];
  new VEHICLE_PANEL_STATUS:panels, VEHICLE_DOOR_STATUS:doors, VEHICLE_LIGHT_STATUS:lights, VEHICLE_TYRE_STATUS:tyres;
  // Ambil status kerusakan kendaraan saat ini.
  if(!GetVehicleDamageStatus(vehicleid, panels, doors, lights, tyres)) return 0;
  // Terapkan kerusakan tersimpan jika kondisinya berbeda.
  if(panels != PVeh[owner][slot][vPanels] || doors != PVeh[owner][slot][vDoors] || lights != PVeh[owner][slot][vLights] || tyres != PVeh[owner][slot][vTyres]) {
    UpdateVehicleDamageStatus(vehicleid, PVeh[owner][slot][vPanels], PVeh[owner][slot][vDoors], PVeh[owner][slot][vLights], PVeh[owner][slot][vTyres]);
  }
  return 1;
}

// Terapkan kondisi kendaraan mati.
stock TerapkanKendaraanMati(vehicleid) {
  // Pastikan kendaraan valid dan berstatus mati.
  if(!IsValidVehicle(vehicleid) || !IsDeadPlayerVehicle(vehicleid)) return 0;
  new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];
  PVeh[owner][slot][vHealth] = 0.0;
  new Float:health;
  GetVehicleHealth(vehicleid, health);
  // Atur kesehatan ke nilai khusus kendaraan mati.
  if(health != DEAD_VEHICLE_HEALTH) SetVehicleHealth(vehicleid, DEAD_VEHICLE_HEALTH);
  SetVehicleEngineAndLock(vehicleid, false, IsKendaraanTerkunci(vehicleid));
  TerapkanKerusakanKendaraanMati(vehicleid);
  return 1;
}

// Tandai kendaraan sebagai mati dan simpan kondisinya.
// Kendaraan yang sama tetap dipakai, pemain tetap berada di kursinya.
stock TandaiKendaraanMati(vehicleid) {
  // Pastikan kendaraan valid dan milik pemain.
  if(!IsValidVehicle(vehicleid) || !IsPlayerOwnedVehicle(vehicleid)) return 0;
  new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];
  // Hindari memproses ulang kendaraan yang sudah mati.
  if(IsSlotKendaraanMati(owner, slot)) {
    TerapkanKendaraanMati(vehicleid);
    return 0;
  }

  // Tandai lebih dulu agar callback lain tidak bisa menghidupkan kendaraan ini
  PVeh[owner][slot][vDeath] = 1;
  PVeh[owner][slot][vHealth] = 0.0;
  SalinPosisiKendaraan(owner, slot, vehicleid);
  GetVehicleDamageStatus(vehicleid, PVeh[owner][slot][vPanels], PVeh[owner][slot][vDoors], PVeh[owner][slot][vLights], PVeh[owner][slot][vTyres]);
  SiapkanVisualKendaraanMati(owner, slot);
  TerapkanKendaraanMati(vehicleid);
  SaveSatuKendaraan(owner, slot, false);

  foreach(new playerid : Player) {
    // Abaikan pemain yang tidak berada di kendaraan ini.
    if(GetPlayerVehicleID(playerid) != vehicleid) continue;
    BatalkanTimerMesin(playerid);
    UpdateSpeedoMeter(playerid);
    SendMessageError(playerid, "Mesin kendaraan mengalami kerusakan total. Kendaraan tidak bisa dihidupkan kembali!");
  }
  return 1;
}

// Periksa dan perbarui kondisi kendaraan.
stock CekKondisiKendaraan(vehicleid) {
  // Abaikan kendaraan tidak valid atau bukan milik pemain.
  if(!IsValidVehicle(vehicleid) || !IsPlayerOwnedVehicle(vehicleid)) return 0;
  new Float:health;
  // Hentikan pemeriksaan jika kesehatan gagal dibaca.
  if(!GetVehicleHealth(vehicleid, health)) return 0;
  // Pertahankan status kendaraan yang sudah mati.
  if(IsDeadPlayerVehicle(vehicleid)) {
    new bool:changed = health != DEAD_VEHICLE_HEALTH;
    TerapkanKendaraanMati(vehicleid);
    return _:changed;
  }
  // Tandai kendaraan jika kesehatannya kritis.
  if(IsHealthKritis(health)) return TandaiKendaraanMati(vehicleid);
  // Batasi kesehatan kendaraan ke nilai maksimum.
  if(health > 1000.0) {
    health = 1000.0;
    SetVehicleHealth(vehicleid, health);
  }
  PVeh[VehServer[vehicleid][vsPemilik]][VehServer[vehicleid][vsSlot]][vHealth] = health;
  return 0;
}

