// Periksa apakah kendaraan terdaftar sebagai milik pemain.
stock bool:IsPlayerOwnedVehicle(vehicleid) {
  // Tolak ID kendaraan di luar batas server.
  if(vehicleid <= 0 || vehicleid >= MAX_VEHICLES_SERVER) return false;

  new owner = VehServer[vehicleid][vsPemilik];
  new slot  = VehServer[vehicleid][vsSlot];

  // Pastikan pemilik dan slot kendaraan valid.
  if(owner < 0 || owner >= MAX_PLAYERS || slot < 0 || slot >= MAX_KENDARAAN) return false;
  return PVeh[owner][slot][vIdServer] == vehicleid;
}

// Periksa apakah slot kendaraan milik pemain berstatus mati.
stock bool:IsSlotKendaraanMati(playerid, slot) {
  return PVeh[playerid][slot][vDeath] != 0;
}

// Periksa apakah kendaraan milik pemain sudah mati.
stock bool:IsDeadPlayerVehicle(vehicleid) {
  // Kendaraan non-milik pemain tidak memiliki status mati.
  if(!IsPlayerOwnedVehicle(vehicleid)) return false;
  return IsSlotKendaraanMati(VehServer[vehicleid][vsPemilik], VehServer[vehicleid][vsSlot]);
}

// Periksa apakah pemain dan slot kendaraan berada dalam batas yang valid.
stock bool:IsSlotKendaraanValid(playerid, slot) {
  if(playerid < 0 || playerid >= MAX_PLAYERS) return false;
  return slot >= 0 && slot < MAX_KENDARAAN && slot < PVehInfo[playerid][viJumlah];
}

// Periksa apakah kesehatan kendaraan sudah masuk batas kritis.
// Ditulis dengan tanda ! agar nilai yang bukan angka (NaN) juga dianggap kritis.
stock bool:IsHealthKritis(Float:health) {
  return !(health > VEHICLE_CRITICAL_HEALTH);
}

// Ambil sisa bensin kendaraan milik pemain (0 jika bukan kendaraan pemain).
stock GetFuelKendaraan(vehicleid) {
  if(IsPlayerOwnedVehicle(vehicleid)) return PVeh[VehServer[vehicleid][vsPemilik]][VehServer[vehicleid][vsSlot]][vFuel];
  if(IsPizzaVehicle(vehicleid)) return GetPizzaVehicleFuel(vehicleid);
  return 0;
}

// Periksa apakah kendaraan milik pemain sedang terkunci.
stock bool:IsKendaraanTerkunci(vehicleid) {
  if(!IsPlayerOwnedVehicle(vehicleid)) return false;
  return PVeh[VehServer[vehicleid][vsPemilik]][VehServer[vehicleid][vsSlot]][vKunci] != 0;
}

// Periksa apakah model kendaraan didukung.
stock bool:IsSupportedVehicleModel(model) {
  return model >= 400 && model <= 611 && model != 449 && model != 537 && model != 538;
}

// Periksa apakah data kendaraan pada slot cukup lengkap untuk di-spawn.
stock bool:IsDataKendaraanLengkap(playerid, slot) {
  // Kendaraan harus punya ID database dan model yang didukung.
  if(PVeh[playerid][slot][vId] <= 0 || !IsSupportedVehicleModel(PVeh[playerid][slot][vModel])) return false;
  // Posisi harus berada di dalam peta.
  if(!ValidWorldPosition(PVeh[playerid][slot][vX], PVeh[playerid][slot][vY], PVeh[playerid][slot][vZ])) return false;
  // Sudut hadap harus masuk akal.
  return PVeh[playerid][slot][vAngel] >= -36000.0 && PVeh[playerid][slot][vAngel] <= 36000.0;
}

