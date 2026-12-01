CMD:myveh(playerid, params[]) {
  if(PVehInfo[playerid][viJumlah] == 0) return SendMessageInfo(playerid, "Kamu tidak memiliki kendaraan!");

  new list[256], line[64], nama[32];
  for(new i = 0; i < PVehInfo[playerid][viJumlah]; i++) {
    GetVehicleModelName(PVeh[playerid][i][vModel], nama, sizeof nama);
    format(line, sizeof line, "%d\t%s\n", PVeh[playerid][i][vId], nama);
    strcat(list, line, sizeof list);
  }
  Dialog_Show(playerid, DL_VEHLIST, DIALOG_STYLE_TABLIST, "ID\tModel", list, "Pilih", "Batal");
  return 1;
}

CMD:en(playerid, params[]) {
  return ToggleMesinKendaraan(playerid);
}

CMD:lockveh(playerid, params[]) {
  // di dalam kendaraan: kunci kendaraan yang sedang dinaiki
  if(IsPlayerInAnyVehicle(playerid)) {
    new vehicleid = GetPlayerVehicleID(playerid);
    if(!IsPlayerOwnedVehicle(vehicleid)) return SendMessageError(playerid, "Ini bukan kendaraan milikmu!");
    if(!IsVehicleInPlayerWorld(playerid, vehicleid)) return SendMessageError(playerid, "Kamu terlalu jauh dari kendaraan ini.");
    if(!IsPlayerDekatKendaraan(playerid, vehicleid)) return 1;
    if(VehServer[vehicleid][vsPemilik] != playerid) return SendMessageError(playerid, "Ini bukan kendaraan milikmu!");
    return ToggleKunciKendaraan(playerid, VehServer[vehicleid][vsSlot]);
  }

  // di luar kendaraan: pakai kendaraan milik pemain yang pertama ditemukan di sekitar
  for(new slot = 0; slot < PVehInfo[playerid][viJumlah]; slot++) {
    new vehicleid = GetOwnedVehicleInSlot(playerid, slot);
    if(!IsVehicleInPlayerWorld(playerid, vehicleid) || !IsPlayerDekatKendaraan(playerid, vehicleid)) continue;
    return ToggleKunciKendaraan(playerid, slot);
  }
  return 1;
}
