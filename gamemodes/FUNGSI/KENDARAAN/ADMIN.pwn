// Kendaraan admin ditandai lewat VehServer[vehicleid][vsAdmin] (berisi playerid admin pembuatnya).

// Daftarkan kendaraan yang baru dibuat sebagai kendaraan admin milik pemain.
stock DaftarkanKendaraanAdmin(playerid, vehicleid) {
  // ID kendaraan bisa dipakai ulang, jadi bersihkan dulu sisa data pemilik sebelumnya.
  ResetDataVehServer(vehicleid);
  VehServer[vehicleid][vsGenerasi]++;
  VehServer[vehicleid][vsMesin] = true;
  VehServer[vehicleid][vsAdmin] = playerid;
  return 1;
}

// Periksa apakah kendaraan tercatat sebagai kendaraan admin.
stock bool:IsAdminVehicle(vehicleid) {
  if(vehicleid <= 0 || vehicleid >= MAX_VEHICLES_SERVER) return false;
  return VehServer[vehicleid][vsAdmin] != VEH_KOSONG;
}

// Hapus kendaraan dari daftar kendaraan admin.
stock RemoveAdminVehicle(vehicleid) {
  if(vehicleid > 0 && vehicleid < MAX_VEHICLES_SERVER) VehServer[vehicleid][vsAdmin] = VEH_KOSONG;
  return 1;
}

