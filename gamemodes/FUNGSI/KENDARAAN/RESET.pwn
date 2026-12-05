// Kosongkan catatan VehServer sebuah kendaraan. Generasi tidak ikut direset
// karena nilainya harus terus naik supaya timer lama bisa dikenali.
stock ResetDataVehServer(vehicleid) {
  if(!IsVehicleIdInRange(vehicleid)) return 0;
  StopFuelTimerVeh(vehicleid);
  VehServer[vehicleid][vsPemilik] = VEH_KOSONG;
  VehServer[vehicleid][vsSlot] = VEH_KOSONG;
  VehServer[vehicleid][vsMesin] = false;
  VehServer[vehicleid][vsAdmin] = VEH_KOSONG;
  VehServer[vehicleid][vsJob] = VEH_KOSONG;
  return 1;
}

// dipanggil setiap ada kendaraan baru, ID kendaraan bisa dipakai ulang jadi sisa data lama dibersihkan
stock BuatDataVehServer(vehicleid) {
  if(!ResetDataVehServer(vehicleid)) return 0;
  VehServer[vehicleid][vsGenerasi]++;
  return 1;
}

// kosongkan data kendaraan milik satu pemain (dipanggil dari ResetDataPemain)
stock ResetDataKendaraanPemain(playerid) {
  static const dataInfo[DataVehInfo];
  static const dataSlot[DataVeh];

  PVehInfo[playerid] = dataInfo;
  for(new i = 0; i < MAX_KENDARAAN; i++) {
    PVeh[playerid][i] = dataSlot;
    PVeh[playerid][i][vIdServer] = INVALID_VEHICLE_ID;
  }
  return 1;
}
