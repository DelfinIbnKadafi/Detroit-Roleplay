// Perbaiki kendaraan milik pemain dan simpan hasilnya.
stock bool:RepairKendaraanPlayer(vehicleid) {
  // Pastikan kendaraan valid dan dimiliki pemain.
  if(!IsValidVehicle(vehicleid) || !IsPlayerOwnedVehicle(vehicleid)) return false;

  new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];
  // Pastikan slot pemain masih menunjuk kendaraan yang sama.
  if(GetOwnedVehicleInSlot(owner, slot) != vehicleid) return false;

  // Hentikan proses jika perbaikan kendaraan gagal.
  if(!RepairVehicle(vehicleid)) return false;
  // Pulihkan kesehatan penuh sebelum memperbarui data kendaraan.
  if(!SetVehicleHealth(vehicleid, 1000.0)) {
    // Terapkan ulang status mati jika kendaraan belum berhasil pulih.
    if(IsDeadPlayerVehicle(vehicleid)) TerapkanKendaraanMati(vehicleid);
    return false;
  }

  new Float:health;
  // Pastikan kendaraan memiliki kesehatan yang valid setelah diperbaiki.
  if(!GetVehicleHealth(vehicleid, health) || health <= VEHICLE_CRITICAL_HEALTH) {
    // Pertahankan status mati jika pemulihan belum berhasil.
    if(IsDeadPlayerVehicle(vehicleid)) TerapkanKendaraanMati(vehicleid);
    return false;
  }

  PVeh[owner][slot][vDeath] = 0;
  PVeh[owner][slot][vHealth] = health;
  PVeh[owner][slot][vPanels] = VEHICLE_PANEL_STATUS:0;
  PVeh[owner][slot][vDoors] = VEHICLE_DOOR_STATUS:0;
  PVeh[owner][slot][vLights] = VEHICLE_LIGHT_STATUS:0;
  PVeh[owner][slot][vTyres] = VEHICLE_TYRE_STATUS:0;

  SetVehicleEngineAndLock(vehicleid, false, IsKendaraanTerkunci(vehicleid));

  foreach(new playerid : Player) {
    // Segarkan speedometer pemain yang berada di kendaraan ini.
    if(GetPlayerVehicleID(playerid) == vehicleid) UpdateSpeedoMeter(playerid);
  }

  // Laporkan kegagalan menyimpan hasil perbaikan.
  if(!SaveSatuKendaraan(owner, slot, true)) {
    printf("[VEHICLE] Gagal menyimpan hasil repair: vehicleid=%d, owner=%d, slot=%d", vehicleid, owner, slot);
  }
  return true;
}

