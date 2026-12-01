// File ini harus jadi file kendaraan paling terakhir di-include.
// Dua #define di bawah membuat semua kode yang ditulis SETELAH file ini otomatis memakai
// versi aman, jadi kendaraan pemain yang sudah mati tidak bisa hidup lagi lewat
// SetVehicleHealth atau RepairVehicle dari script lain.

stock bool:SetVehicleHealthProtected(vehicleid, Float:health) {
  if(!IsValidVehicle(vehicleid)) return false;
  if(IsPlayerOwnedVehicle(vehicleid) && CekKondisiKendaraan(vehicleid)) return false;
  if(IsDeadPlayerVehicle(vehicleid)) {
    TerapkanKendaraanMati(vehicleid);
    return false;
  }

  if(IsPlayerOwnedVehicle(vehicleid)) {
    if(!(health >= 0.0 && health <= VEHICLE_MAX_HEALTH)) return false;
    // health kritis berarti kendaraan mati
    if(health <= VEHICLE_CRITICAL_HEALTH) {
      TandaiKendaraanMati(vehicleid);
      return true;
    }
    PVeh[VehServer[vehicleid][vsPemilik]][VehServer[vehicleid][vsSlot]][vHealth] = health;
  }
  return SetVehicleHealth(vehicleid, health);
}

stock bool:RepairVehicleProtected(vehicleid) {
  if(!IsValidVehicle(vehicleid)) return false;
  if(IsPlayerOwnedVehicle(vehicleid) && CekKondisiKendaraan(vehicleid)) return false;
  if(IsDeadPlayerVehicle(vehicleid)) {
    TerapkanKendaraanMati(vehicleid);
    return false;
  }

  new bool:repaired = RepairVehicle(vehicleid);
  if(repaired && IsPlayerOwnedVehicle(vehicleid)) {
    new owner = VehServer[vehicleid][vsPemilik], slot = VehServer[vehicleid][vsSlot];
    PVeh[owner][slot][vHealth] = VEHICLE_MAX_HEALTH;
    PVeh[owner][slot][vPanels] = VEHICLE_PANEL_STATUS:0;
    PVeh[owner][slot][vDoors] = VEHICLE_DOOR_STATUS:0;
    PVeh[owner][slot][vLights] = VEHICLE_LIGHT_STATUS:0;
    PVeh[owner][slot][vTyres] = VEHICLE_TYRE_STATUS:0;
  }
  return repaired;
}

#define SetVehicleHealth SetVehicleHealthProtected
#define RepairVehicle RepairVehicleProtected
