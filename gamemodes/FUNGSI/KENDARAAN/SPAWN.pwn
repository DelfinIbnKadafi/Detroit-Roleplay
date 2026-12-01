// catat kendaraan yang baru dibuat sebagai milik pemain di slot tertentu
stock DaftarkanKendaraanPlayer(playerid, slot, vehicleid) {
  BuatDataVehServer(vehicleid);
  VehServer[vehicleid][vsPemilik] = playerid;
  VehServer[vehicleid][vsSlot] = slot;
  PVeh[playerid][slot][vIdServer] = vehicleid;
  return 1;
}

// munculkan kendaraan pemain di world dan interior tertentu (-1 = pakai yang tersimpan)
stock SpawnKendaraanPlayer(playerid, slot, world = -1, interior = -1) {
  if(!IsSlotKendaraanValid(playerid, slot)) return INVALID_VEHICLE_ID;
  if(world < 0) world = PVeh[playerid][slot][vWorld];
  if(interior < 0) interior = PVeh[playerid][slot][vInterior];

  // sudah muncul, pakai yang lama
  new vehicleid = GetOwnedVehicleInSlot(playerid, slot);
  if(vehicleid != INVALID_VEHICLE_ID) {
    CekKondisiKendaraan(vehicleid);
    return vehicleid;
  }

  PVeh[playerid][slot][vIdServer] = INVALID_VEHICLE_ID;
  if(!IsDataKendaraanLengkap(playerid, slot)) return INVALID_VEHICLE_ID;

  // health tersimpan sudah kritis, tandai mati sebelum dibuat
  if(!IsSlotKendaraanMati(playerid, slot) && IsHealthKritis(PVeh[playerid][slot][vHealth])) {
    PVeh[playerid][slot][vDeath] = 1;
    PVeh[playerid][slot][vHealth] = 0.0;
    SaveSatuKendaraan(playerid, slot, false);
  }

  vehicleid = CreateVehicle(PVeh[playerid][slot][vModel], PVeh[playerid][slot][vX], PVeh[playerid][slot][vY], PVeh[playerid][slot][vZ], PVeh[playerid][slot][vAngel], PVeh[playerid][slot][vColor1], PVeh[playerid][slot][vColor2], -1);
  if(vehicleid == INVALID_VEHICLE_ID) return INVALID_VEHICLE_ID;

  DaftarkanKendaraanPlayer(playerid, slot, vehicleid);
  PVeh[playerid][slot][vWorld] = world;
  PVeh[playerid][slot][vInterior] = interior;
  SetVehicleVirtualWorld(vehicleid, world);
  LinkVehicleToInterior(vehicleid, interior);
  if(strlen(PVeh[playerid][slot][vPlate])) SetVehicleNumberPlate(vehicleid, PVeh[playerid][slot][vPlate]);
  SetVehicleEngineAndLock(vehicleid, false, IsKendaraanTerkunci(vehicleid));

  if(IsDeadPlayerVehicle(vehicleid)) {
    SiapkanVisualKendaraanMati(playerid, slot);
    TerapkanKendaraanMati(vehicleid);
  }
  else SetVehicleHealth(vehicleid, PVeh[playerid][slot][vHealth]);
  return vehicleid;
}
