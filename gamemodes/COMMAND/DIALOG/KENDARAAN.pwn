Dialog:DL_VEHLIST(playerid, response, listitem, inputtext[]) {
  if(!response || !IsPlayerAccountReady(playerid)) return 1;
  if(!IsSlotKendaraanValid(playerid, listitem)) return 1;

  new judul[64], nama[32];
  GetVehicleModelName(PVeh[playerid][listitem][vModel], nama, sizeof nama);
  format(judul, sizeof judul, "Kendaraan: %s", nama);

  PVehInfo[playerid][viPilihan] = listitem;
  Dialog_Show(playerid, DL_AKSIVEH, DIALOG_STYLE_LIST, judul, "Spawn Kendaraan\nLihat Info\nKunci\nTrack", "Pilih", "Batal");
  return 1;
}

Dialog:DL_AKSIVEH(playerid, response, listitem, inputtext[]) {
  if(!response || !IsPlayerAccountReady(playerid)) return 1;

  new slot = PVehInfo[playerid][viPilihan];
  if(!IsSlotKendaraanValid(playerid, slot)) return 1;

  switch(listitem) {
    case 0: AksiSpawnKendaraan(playerid, slot);
    case 1: AksiInfoKendaraan(playerid, slot);
    case 2: AksiKunciKendaraan(playerid, slot);
    case 3: AksiTrackKendaraan(playerid, slot);
  }
  return 1;
}

stock AksiSpawnKendaraan(playerid, slot) {
  if(GetOwnedVehicleInSlot(playerid, slot) != INVALID_VEHICLE_ID) return SendMessageError(playerid, "Kendaraan tersebut telah di spawn");
  if(SpawnKendaraanPlayer(playerid, slot) == INVALID_VEHICLE_ID) return SendMessageError(playerid, "Kendaraan gagal di-spawn. Batas kendaraan server mungkin tercapai.");
  return SendMessageInfo(playerid, "Kendaraan telah di-spawn.");
}

stock AksiInfoKendaraan(playerid, slot) {
  new nama[32], str[128];
  if(IsSlotKendaraanMati(playerid, slot)) PVeh[playerid][slot][vHealth] = 0.0;
  GetVehicleModelName(PVeh[playerid][slot][vModel], nama, sizeof nama);
  format(str, sizeof str, "Model Kendaraan: %s\n\nId Kendaraan: %d\n\nKondisi: %.1f", nama, PVeh[playerid][slot][vId], PVeh[playerid][slot][vHealth]);
  return Dialog_Show(playerid, DL_INFOVEH, DIALOG_STYLE_MSGBOX, "Info Kendaraan", str, "Kembali", " ");
}

stock AksiKunciKendaraan(playerid, slot) {
  new vehicleid = GetOwnedVehicleInSlot(playerid, slot);
  if(!IsValidVehicle(vehicleid)) return SendMessageError(playerid, "Kendaraan belum di-spawn.");

  // perbarui posisi tersimpan, lalu pastikan pemain ada di dekat kendaraan
  SalinPosisiKendaraan(playerid, slot, vehicleid);
  if(!IsVehicleInPlayerWorld(playerid, vehicleid) || !IsPlayerDekatKendaraan(playerid, vehicleid)) return SendMessageError(playerid, "Kamu terlalu jauh dari kendaraan ini.");
  return ToggleKunciKendaraan(playerid, slot);
}

stock AksiTrackKendaraan(playerid, slot) {
  // kendaraan yang sedang di-spawn memakai posisi terbarunya
  new vehicleid = GetOwnedVehicleInSlot(playerid, slot);
  if(IsValidVehicle(vehicleid)) SalinPosisiKendaraan(playerid, slot, vehicleid);

  if(PVeh[playerid][slot][vWorld] != GetPlayerVirtualWorld(playerid) || PVeh[playerid][slot][vInterior] != GetPlayerInterior(playerid)) {
    return SendMessageError(playerid, "Kendaraan berada di world atau interior yang berbeda.");
  }
  SetPlayerCheckpoint(playerid, PVeh[playerid][slot][vX], PVeh[playerid][slot][vY], PVeh[playerid][slot][vZ], 2.0);
  return SendMessageInfo(playerid, "Checkpoint menuju kendaraan telah dibuat!");
}
