// Munculkan kendaraan pemain pada dunia dan interior yang ditentukan.
stock SpawnKendaraanPlayer(playerid, slot, world = -1, interior = -1) {
  // Pastikan pemain dan slot kendaraan valid.
  if(!IsSlotKendaraanValid(playerid, slot)) return INVALID_VEHICLE_ID;
  // Gunakan dunia tersimpan jika tidak ditentukan.
  if(world < 0) world = PVeh[playerid][slot][vWorld];
  // Gunakan interior tersimpan jika tidak ditentukan.
  if(interior < 0) interior = PVeh[playerid][slot][vInterior];
  new vehicleid = GetOwnedVehicleInSlot(playerid, slot);
  // Gunakan kembali kendaraan yang sudah muncul.
  if(vehicleid != INVALID_VEHICLE_ID) {
    CekKondisiKendaraan(vehicleid);
    return vehicleid;
  }
  PVeh[playerid][slot][vIdServer] = INVALID_VEHICLE_ID;
  // Tolak data kendaraan yang tidak lengkap atau tidak valid.
  if(!IsDataKendaraanLengkap(playerid, slot)) return INVALID_VEHICLE_ID;
  // Tandai kendaraan mati jika kesehatannya sudah kritis.
  if(!IsSlotKendaraanMati(playerid, slot) && IsHealthKritis(PVeh[playerid][slot][vHealth])) {
    PVeh[playerid][slot][vDeath] = 1;
    PVeh[playerid][slot][vHealth] = 0.0;
    SaveSatuKendaraan(playerid, slot, false);
  }
  vehicleid = CreateVehicle(PVeh[playerid][slot][vModel], PVeh[playerid][slot][vX], PVeh[playerid][slot][vY], PVeh[playerid][slot][vZ], PVeh[playerid][slot][vAngel], PVeh[playerid][slot][vColor1], PVeh[playerid][slot][vColor2], -1);
  // Hentikan proses jika kendaraan gagal dibuat.
  if(vehicleid == INVALID_VEHICLE_ID) return INVALID_VEHICLE_ID;
  RemoveAdminVehicle(vehicleid);
  PVeh[playerid][slot][vIdServer] = vehicleid;
  VehServer[vehicleid][vsPemilik] = playerid;
  VehServer[vehicleid][vsSlot] = slot;
  VehServer[vehicleid][vsGenerasi]++;
  PVeh[playerid][slot][vWorld] = world;
  PVeh[playerid][slot][vInterior] = interior;
  SetVehicleVirtualWorld(vehicleid, world);
  LinkVehicleToInterior(vehicleid, interior);
  // Terapkan pelat jika kendaraan memilikinya.
  if(strlen(PVeh[playerid][slot][vPlate])) SetVehicleNumberPlate(vehicleid, PVeh[playerid][slot][vPlate]);
  SetVehicleEngineAndLock(vehicleid, false, IsKendaraanTerkunci(vehicleid));
  // Pulihkan tampilan kendaraan jika statusnya mati.
  if(IsDeadPlayerVehicle(vehicleid)) {
    SiapkanVisualKendaraanMati(playerid, slot);
    TerapkanKendaraanMati(vehicleid);
  }
  else SetVehicleHealth(vehicleid, PVeh[playerid][slot][vHealth]);
  return vehicleid;
}

