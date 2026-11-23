// Kosongkan data VehServer sebuah kendaraan. Generasi tidak ikut direset
// karena nilainya harus terus bertambah agar callback timer lama bisa dikenali.
stock ResetDataVehServer(vehicleid) {
  if(vehicleid <= 0 || vehicleid >= MAX_VEHICLES_SERVER) return 0;
  VehServer[vehicleid][vsPemilik] = VEH_KOSONG;
  VehServer[vehicleid][vsSlot]    = VEH_KOSONG;
  VehServer[vehicleid][vsMesin]   = false;
  VehServer[vehicleid][vsAdmin]   = VEH_KOSONG;
  return 1;
}

// Kosongkan seluruh data kendaraan milik satu pemain (dipanggil dari ResetDataPemain).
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

