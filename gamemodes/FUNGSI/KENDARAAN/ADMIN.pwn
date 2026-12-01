// Kendaraan admin ditandai VehServer[vehicleid][vsAdmin] (isinya playerid admin pembuatnya).

stock DaftarkanKendaraanAdmin(playerid, vehicleid) {
  BuatDataVehServer(vehicleid);
  VehServer[vehicleid][vsMesin] = true;
  VehServer[vehicleid][vsAdmin] = playerid;
  return 1;
}

stock RemoveAdminVehicle(vehicleid) {
  if(IsVehicleIdInRange(vehicleid)) VehServer[vehicleid][vsAdmin] = VEH_KOSONG;
  return 1;
}

// hancurkan semua kendaraan admin milik satu admin
stock DestroyAdminVehicles(playerid) {
  for(new vehicleid = 1; vehicleid < MAX_VEHICLES_SERVER; vehicleid++) {
    if(VehServer[vehicleid][vsAdmin] != playerid) continue;
    if(IsValidVehicle(vehicleid)) DestroyVehicle(vehicleid);
    ResetDataVehServer(vehicleid);
  }
  return 1;
}
