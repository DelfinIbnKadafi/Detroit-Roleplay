// keluarkan semua pemain yang ada di dalam business (business dihapus atau interior berubah)
stock KeluarkanPemainDariBusiness(index) {
  if(index < 0 || index >= MAX_Business || Business[index][bid] <= 0) return 0;
  new total;
  for(new playerid = 0; playerid < MAX_PLAYERS; playerid++) {
    if(!IsPlayerConnected(playerid)) continue;
    if(GetPlayerVirtualWorld(playerid) != Business[index][bid] || GetPlayerInterior(playerid) != Business[index][binterior]) continue;
    if(IsPlayerInAnyVehicle(playerid)) RemovePlayerFromVehicle(playerid);
    PindahPemainBusiness(playerid, 0, 0, Business[index][bx], Business[index][by], Business[index][bz]);
    SendMessageInfo(playerid, "Kamu dipindahkan keluar karena business ini diubah atau dihapus.");
    total++;
  }
  return total;
}

// akses admin untuk command kelola business
stock bool:CanManageBusiness(playerid) {
  if(!IsPlayerAccountReady(playerid) || Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return false;
  }
  if(!BusinessReady) {
    SendMessageError(playerid, "Data business belum selesai dimuat. Silakan coba lagi atau periksa database.");
    return false;
  }
  return true;
}

// bersihkan semua business dari memori (dipanggil saat gamemode exit)
// tidak perlu simpan massal, tiap perubahan sudah langsung disimpan ke database
stock UnloadBusiness() {
  for(new playerid = 0; playerid < MAX_PLAYERS; playerid++) ResetBusinessPlayer(playerid);
  for(new i = 0; i < MAX_Business; i++) ResetBusinessSlot(i);
  BusinessCount = 0;
  BusinessSlotLimit = 0;
  BusinessReady = false;
  return 1;
}
