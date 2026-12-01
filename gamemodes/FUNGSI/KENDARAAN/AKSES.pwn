// kendaraan yang sedang aktif di slot pemain, INVALID_VEHICLE_ID jika belum di-spawn
stock GetOwnedVehicleInSlot(playerid, slot) {
  if(!IsSlotKendaraanValid(playerid, slot)) return INVALID_VEHICLE_ID;
  new vehicleid = PVeh[playerid][slot][vIdServer];
  if(!IsValidVehicle(vehicleid) || !IsPlayerOwnedVehicle(vehicleid)) return INVALID_VEHICLE_ID;
  if(VehServer[vehicleid][vsPemilik] != playerid || VehServer[vehicleid][vsSlot] != slot) return INVALID_VEHICLE_ID;
  return vehicleid;
}

stock bool:IsVehicleInPlayerWorld(playerid, vehicleid) {
  return IsPlayerConnected(playerid) && IsValidVehicle(vehicleid) && GetPlayerVirtualWorld(playerid) == GetVehicleVirtualWorld(vehicleid) && GetPlayerInterior(playerid) == GetVehicleInterior(vehicleid);
}

stock bool:IsPlayerDekatKendaraan(playerid, vehicleid, Float:jarak = 4.0) {
  new Float:x, Float:y, Float:z;
  if(!GetVehiclePos(vehicleid, x, y, z)) return false;
  return IsPlayerInRangeOfPoint(playerid, jarak, x, y, z);
}

// salin posisi, sudut, world, dan interior kendaraan aktif ke data slot
stock SalinPosisiKendaraan(owner, slot, vehicleid) {
  GetVehiclePos(vehicleid, PVeh[owner][slot][vX], PVeh[owner][slot][vY], PVeh[owner][slot][vZ]);
  GetVehicleZAngle(vehicleid, PVeh[owner][slot][vAngel]);
  PVeh[owner][slot][vWorld] = GetVehicleVirtualWorld(vehicleid);
  PVeh[owner][slot][vInterior] = GetVehicleInterior(vehicleid);
  return 1;
}
