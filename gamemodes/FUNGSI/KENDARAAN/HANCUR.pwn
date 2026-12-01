// hancurkan semua kendaraan milik pemain (saat disconnect)
stock HancurkanKendaraanPlayer(playerid) {
  for(new i = 0; i < PVehInfo[playerid][viJumlah]; i++) {
    new vehicleid = PVeh[playerid][i][vIdServer];
    PVeh[playerid][i][vIdServer] = INVALID_VEHICLE_ID;
    // lewati slot yang kendaraannya sudah tidak cocok dengan data pemilik
    if(!IsValidVehicle(vehicleid) || VehServer[vehicleid][vsPemilik] != playerid || VehServer[vehicleid][vsSlot] != i) continue;
    ResetDataVehServer(vehicleid);
    DestroyVehicle(vehicleid);
  }
  return 1;
}
