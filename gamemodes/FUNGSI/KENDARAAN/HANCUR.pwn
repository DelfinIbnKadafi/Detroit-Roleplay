// Hancurkan seluruh kendaraan milik pemain.
stock HancurkanKendaraanPlayer(playerid) {
  for(new i = 0; i < PVehInfo[playerid][viJumlah]; i++) {
    new vehicleid = PVeh[playerid][i][vIdServer];
    PVeh[playerid][i][vIdServer] = INVALID_VEHICLE_ID;
    // Lewati slot yang kendaraannya tidak lagi cocok dengan data pemilik.
    if(!IsValidVehicle(vehicleid) || VehServer[vehicleid][vsPemilik] != playerid || VehServer[vehicleid][vsSlot] != i) continue;
    ResetDataVehServer(vehicleid);
    DestroyVehicle(vehicleid);
  }
  return 1;
}

