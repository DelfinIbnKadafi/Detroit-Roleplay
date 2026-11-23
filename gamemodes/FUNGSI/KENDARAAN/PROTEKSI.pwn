// Cegah pemanggilan kesehatan atau perbaikan menghidupkan kendaraan mati.
// Lindungi kendaraan dari perubahan kesehatan yang tidak valid.
stock bool:SetVehicleHealthProtected(vehicleid, Float:health) {
  // Abaikan ID kendaraan yang tidak valid.
  if(!IsValidVehicle(vehicleid)) return false;
  // Cegah perubahan jika pemeriksaan kondisi kendaraan menemukan kerusakan.
  if(IsPlayerOwnedVehicle(vehicleid) && CekKondisiKendaraan(vehicleid)) return false;
  // Pertahankan kondisi kendaraan yang sudah mati.
  if(IsDeadPlayerVehicle(vehicleid)) {
    TerapkanKendaraanMati(vehicleid);
    return false;
  }
  // Validasi dan simpan kesehatan kendaraan milik pemain.
  if(IsPlayerOwnedVehicle(vehicleid)) {
    // Tolak nilai kesehatan di luar rentang yang diizinkan.
    if(!(health >= 0.0 && health <= 1000.0)) return false;
    // Tandai kendaraan jika kesehatan mencapai batas kritis.
    if(health <= VEHICLE_CRITICAL_HEALTH) {
      TandaiKendaraanMati(vehicleid);
      return true;
    }
    PVeh[VehServer[vehicleid][vsPemilik]][VehServer[vehicleid][vsSlot]][vHealth] = health;
  }
  return SetVehicleHealth(vehicleid, health);
}

// Lindungi proses perbaikan agar kendaraan mati tidak hidup kembali.
stock bool:RepairVehicleProtected(vehicleid) {
  // Abaikan ID kendaraan yang tidak valid.
  if(!IsValidVehicle(vehicleid)) return false;
  // Cegah perbaikan jika kondisi kendaraan perlu ditangani.
  if(IsPlayerOwnedVehicle(vehicleid) && CekKondisiKendaraan(vehicleid)) return false;
  // Pertahankan kondisi kendaraan yang sudah mati.
  if(IsDeadPlayerVehicle(vehicleid)) {
    TerapkanKendaraanMati(vehicleid);
    return false;
  }
  new bool:repaired = RepairVehicle(vehicleid);
  // Perbarui data kerusakan jika kendaraan pemain berhasil diperbaiki.
  if(repaired && IsPlayerOwnedVehicle(vehicleid)) {
    new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];
    PVeh[owner][slot][vHealth] = 1000.0;
    PVeh[owner][slot][vPanels] = VEHICLE_PANEL_STATUS:0;
    PVeh[owner][slot][vDoors] = VEHICLE_DOOR_STATUS:0;
    PVeh[owner][slot][vLights] = VEHICLE_LIGHT_STATUS:0;
    PVeh[owner][slot][vTyres] = VEHICLE_TYRE_STATUS:0;
  }
  return repaired;
}

#define SetVehicleHealth SetVehicleHealthProtected
#define RepairVehicle RepairVehicleProtected
