// Aturan per tipe kendaraan. Urutan baris sama dengan VEHTIPE_xxx.
// vkBensin = speedo menampilkan bensin dan mesin butuh bensin
// vkMesinManual = mesin dinyalakan/dimatikan pemain lewat /en atau tombol N
enum VehTipeKebijakan {
  bool:vkBensin,
  bool:vkMesinManual
};

new const KebijakanTipe[][VehTipeKebijakan] = {
  {false, false}, // VEHTIPE_LAIN
  {true, true},   // VEHTIPE_PLAYER
  {false, false}, // VEHTIPE_ADMIN
  {true, true}    // VEHTIPE_JOB
};

// tipe kendaraan (VEHTIPE_xxx), urutan if menentukan prioritas
stock GetTipeKendaraan(vehicleid) {
  if(!IsValidVehicle(vehicleid)) return VEHTIPE_LAIN;
  if(IsPlayerOwnedVehicle(vehicleid)) return VEHTIPE_PLAYER;
  if(IsAdminVehicle(vehicleid)) return VEHTIPE_ADMIN;
  if(IsJobVehicle(vehicleid)) return VEHTIPE_JOB;
  return VEHTIPE_LAIN;
}

stock bool:IsVehicleFuelEnabled(vehicleid) {
  return KebijakanTipe[GetTipeKendaraan(vehicleid)][vkBensin];
}

stock bool:IsMesinManualKendaraan(vehicleid) {
  return KebijakanTipe[GetTipeKendaraan(vehicleid)][vkMesinManual];
}

// sisa bensin, 0 untuk kendaraan yang tidak memakai bensin
stock GetFuelKendaraan(vehicleid) {
  switch(GetTipeKendaraan(vehicleid)) {
    case VEHTIPE_PLAYER: return PVeh[VehServer[vehicleid][vsPemilik]][VehServer[vehicleid][vsSlot]][vFuel];
    case VEHTIPE_JOB: return JobVehDef[JobVehSpawn[VehServer[vehicleid][vsJob]][jsDef]][jvFuel];
  }
  return 0;
}

// persen kesehatan (0-100) untuk speedo, kendaraan pemain yang mati selalu 0
stock GetHealthPersenKendaraan(vehicleid) {
  if(IsDeadPlayerVehicle(vehicleid)) return 0;
  new Float:health;
  if(!GetVehicleHealth(vehicleid, health)) return 0;
  if(!(health > VEHICLE_CRITICAL_HEALTH)) return 0;
  if(health > VEHICLE_MAX_HEALTH) health = VEHICLE_MAX_HEALTH;
  return floatround((health - VEHICLE_CRITICAL_HEALTH) / (VEHICLE_MAX_HEALTH - VEHICLE_CRITICAL_HEALTH) * 100.0, floatround_floor);
}
