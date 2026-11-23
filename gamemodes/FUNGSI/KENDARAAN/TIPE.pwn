// Tentukan tipe kendaraan (VEHTIPE_xxx). Urutan if menentukan prioritas.
stock GetTipeKendaraan(vehicleid) {
  if(!IsValidVehicle(vehicleid)) return VEHTIPE_LAIN;
  if(IsPlayerOwnedVehicle(vehicleid)) return VEHTIPE_PLAYER;
  if(IsAdminVehicle(vehicleid)) return VEHTIPE_ADMIN;
  if(IsPizzaVehicle(vehicleid)) return VEHTIPE_JOB_PIZZA;
  return VEHTIPE_LAIN;
}

// Kebijakan: apakah kendaraan memakai sistem bahan bakar (jika tidak, speedo menampilkan "-").
stock bool:IsVehicleFuelEnabled(vehicleid) {
  new tipe = GetTipeKendaraan(vehicleid);
  if(tipe == VEHTIPE_PLAYER) return true;
  if(tipe == VEHTIPE_JOB_PIZZA) return true;
  return false;
}

// Kebijakan: apakah mesin kendaraan dinyalakan/dimatikan manual oleh pengemudi (/en atau tombol N).
stock bool:IsMesinManualKendaraan(vehicleid) {
  new tipe = GetTipeKendaraan(vehicleid);
  if(tipe == VEHTIPE_PLAYER) return true;
  if(tipe == VEHTIPE_JOB_PIZZA) return true;
  return false;
}

// Persentase kesehatan kendaraan (0-100) untuk speedo. Kendaraan pemain yang sudah mati selalu 0.
stock GetHealthPersenKendaraan(vehicleid) {
  if(IsDeadPlayerVehicle(vehicleid)) return 0;
  new Float:health;
  if(!GetVehicleHealth(vehicleid, health)) return 0;
  // Ditulis dengan tanda ! agar nilai yang bukan angka (NaN) juga dianggap 0.
  if(!(health > VEHICLE_CRITICAL_HEALTH)) return 0;
  if(health > 1000.0) health = 1000.0;
  return floatround((health - VEHICLE_CRITICAL_HEALTH) / (1000.0 - VEHICLE_CRITICAL_HEALTH) * 100.0, floatround_floor);
}

// Hancurkan seluruh kendaraan admin milik pemain.
stock DestroyAdminVehicles(playerid) {
  for(new vehicleid = 1; vehicleid < MAX_VEHICLES_SERVER; vehicleid++) {
    // Lewati kendaraan yang bukan milik admin ini.
    if(VehServer[vehicleid][vsAdmin] != playerid) continue;
    // Hancurkan kendaraan jika masih valid.
    if(IsValidVehicle(vehicleid)) DestroyVehicle(vehicleid);
    ResetDataVehServer(vehicleid);
  }
  return 1;
}

