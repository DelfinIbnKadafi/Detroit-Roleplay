// Ambil kendaraan pemilik pada slot tertentu.
stock GetOwnedVehicleInSlot(playerid, slot) {
  // Pastikan pemain dan slot berada dalam batas.
  if(!IsSlotKendaraanValid(playerid, slot)) return INVALID_VEHICLE_ID;
  new vehicleid = PVeh[playerid][slot][vIdServer];
  // Tolak kendaraan yang tidak sesuai data pemilik dan slot.
  if(!IsValidVehicle(vehicleid) || !IsPlayerOwnedVehicle(vehicleid)) return INVALID_VEHICLE_ID;
  if(VehServer[vehicleid][vsPemilik] != playerid || VehServer[vehicleid][vsSlot] != slot) return INVALID_VEHICLE_ID;
  return vehicleid;
}

// Periksa apakah pemain dan kendaraan berada di dunia yang sama.
stock bool:IsVehicleInPlayerWorld(playerid, vehicleid) {
  return IsPlayerConnected(playerid) && IsValidVehicle(vehicleid) && GetPlayerVirtualWorld(playerid) == GetVehicleVirtualWorld(vehicleid) && GetPlayerInterior(playerid) == GetVehicleInterior(vehicleid);
}

// Periksa apakah pemain berada dalam jarak tertentu dari kendaraan.
stock bool:IsPlayerDekatKendaraan(playerid, vehicleid, Float:jarak = 4.0) {
  new Float:x, Float:y, Float:z;
  if(!GetVehiclePos(vehicleid, x, y, z)) return false;
  return IsPlayerInRangeOfPoint(playerid, jarak, x, y, z);
}

// Salin posisi, sudut, dunia, dan interior kendaraan yang sedang aktif ke data slot.
stock SalinPosisiKendaraan(owner, slot, vehicleid) {
  GetVehiclePos(vehicleid, PVeh[owner][slot][vX], PVeh[owner][slot][vY], PVeh[owner][slot][vZ]);
  GetVehicleZAngle(vehicleid, PVeh[owner][slot][vAngel]);
  PVeh[owner][slot][vWorld] = GetVehicleVirtualWorld(vehicleid);
  PVeh[owner][slot][vInterior] = GetVehicleInterior(vehicleid);
  return 1;
}

