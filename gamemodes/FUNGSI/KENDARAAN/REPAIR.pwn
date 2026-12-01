// perbaiki kendaraan milik pemain lalu simpan hasilnya (dipakai /repairplayerveh)
stock bool:RepairKendaraanPlayer(vehicleid) {
  if(!IsValidVehicle(vehicleid) || !IsPlayerOwnedVehicle(vehicleid)) return false;

  new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];
  if(GetOwnedVehicleInSlot(owner, slot) != vehicleid) return false;
  if(!RepairVehicle(vehicleid)) return false;

  // health penuh dulu, kalau gagal kendaraan tetap berstatus mati
  if(!SetVehicleHealth(vehicleid, VEHICLE_MAX_HEALTH)) {
    if(IsDeadPlayerVehicle(vehicleid)) TerapkanKendaraanMati(vehicleid);
    return false;
  }
  new Float:health;
  if(!GetVehicleHealth(vehicleid, health) || health <= VEHICLE_CRITICAL_HEALTH) {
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
    if(GetPlayerVehicleID(playerid) == vehicleid) UpdateSpeedoMeter(playerid);
  }
  if(!SaveSatuKendaraan(owner, slot, true)) printf("[VEHICLE] Gagal menyimpan hasil repair: vehicleid=%d, owner=%d, slot=%d", vehicleid, owner, slot);
  return true;
}
