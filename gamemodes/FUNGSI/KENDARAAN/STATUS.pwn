// cek dasar kendaraan, dipakai hampir semua file kendaraan lain

stock bool:IsVehicleIdInRange(vehicleid) {
  return vehicleid > 0 && vehicleid < MAX_VEHICLES_SERVER;
}

// kendaraan milik pemain, dicocokkan dua arah dengan data slot pemain
stock bool:IsPlayerOwnedVehicle(vehicleid) {
  if(!IsVehicleIdInRange(vehicleid)) return false;
  new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];
  if(owner < 0 || owner >= MAX_PLAYERS || slot < 0 || slot >= MAX_KENDARAAN) return false;
  return PVeh[owner][slot][vIdServer] == vehicleid;
}

stock bool:IsAdminVehicle(vehicleid) {
  if(!IsVehicleIdInRange(vehicleid)) return false;
  return VehServer[vehicleid][vsAdmin] != VEH_KOSONG;
}

// kendaraan job, dicocokkan dengan id yang tersimpan di titik spawnnya
stock bool:IsJobVehicle(vehicleid) {
  if(!IsVehicleIdInRange(vehicleid)) return false;
  new spawn = VehServer[vehicleid][vsJob];
  if(spawn < 0 || spawn >= sizeof(JobVehSpawn)) return false;
  return JobVehId[spawn] == vehicleid;
}

stock bool:IsSlotKendaraanMati(playerid, slot) {
  return PVeh[playerid][slot][vDeath] != 0;
}

// hanya kendaraan milik pemain yang punya status mati
stock bool:IsDeadPlayerVehicle(vehicleid) {
  if(!IsPlayerOwnedVehicle(vehicleid)) return false;
  return IsSlotKendaraanMati(VehServer[vehicleid][vsPemilik], VehServer[vehicleid][vsSlot]);
}

stock bool:IsSlotKendaraanValid(playerid, slot) {
  if(playerid < 0 || playerid >= MAX_PLAYERS) return false;
  return slot >= 0 && slot < MAX_KENDARAAN && slot < PVehInfo[playerid][viJumlah];
}

// ditulis dengan tanda ! supaya nilai bukan angka (NaN) ikut dianggap kritis
stock bool:IsHealthKritis(Float:health) {
  return !(health > VEHICLE_CRITICAL_HEALTH);
}

stock bool:IsKendaraanTerkunci(vehicleid) {
  if(!IsPlayerOwnedVehicle(vehicleid)) return false;
  return PVeh[VehServer[vehicleid][vsPemilik]][VehServer[vehicleid][vsSlot]][vKunci] != 0;
}

stock bool:IsSupportedVehicleModel(model) {
  return model >= 400 && model <= 611 && model != 449 && model != 537 && model != 538;
}

// data slot cukup lengkap untuk di-spawn
stock bool:IsDataKendaraanLengkap(playerid, slot) {
  if(PVeh[playerid][slot][vId] <= 0 || !IsSupportedVehicleModel(PVeh[playerid][slot][vModel])) return false;
  if(!ValidWorldPosition(PVeh[playerid][slot][vX], PVeh[playerid][slot][vY], PVeh[playerid][slot][vZ])) return false;
  return PVeh[playerid][slot][vAngel] >= -36000.0 && PVeh[playerid][slot][vAngel] <= 36000.0;
}

// motor roda dua dan quad, mesin yang dimatikan lewat SetVehicleParamsEx tidak menghentikan jalannya
stock bool:IsMotorModel(model) {
  switch(model) {
    case 448, 461, 462, 463, 468, 471, 521, 522, 523, 581, 586: return true;
  }
  return false;
}
