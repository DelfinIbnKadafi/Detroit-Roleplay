// business milik pemain dihitung langsung dari data business, tanpa cache,
// jadi selalu sama dengan kondisi terbaru setelah beli atau ganti owner

stock GetPlayerBusinessCount(playerid) {
  new total;
  for(new i = 0; i < BusinessSlotLimit; i++) {
    if(IsBusinessOwnedByPlayer(playerid, i)) total++;
  }
  return total;
}

// index business milik pemain urutan ke-nth (mulai 0), -1 jika tidak ada
stock GetPlayerBusinessAt(playerid, nth) {
  new urutan;
  for(new i = 0; i < BusinessSlotLimit; i++) {
    if(!IsBusinessOwnedByPlayer(playerid, i)) continue;
    if(urutan == nth) return i;
    urutan++;
  }
  return -1;
}

stock ResetBusinessPlayer(playerid) {
  ResetBusinessEdit(playerid);
  PlayerPilihBusiness[playerid] = 0;
  PlayerDeleteBusiness[playerid] = 0;
  PlayerNamaBusiness[playerid] = 0;
  PlayerNamaPaksa[playerid] = false;
  PlayerBusinessListPage[playerid] = 1;
  PlayerBusinessListPages[playerid] = 1;
  return 1;
}

// dialog nama business, paksa = true setelah beli (tidak boleh dibatalkan)
stock ShowChangeNamaBusiness(playerid, index, bool:paksa = false) {
  PlayerNamaBusiness[playerid] = Business[index][bid];
  PlayerNamaPaksa[playerid] = paksa;
  new msg[256];
  format(msg, sizeof msg, "Nama Lama :\n%s\n\nMasukkan Nama Baru", Business[index][bnames]);
  Dialog_Show(playerid, DIALOG_GANTI_NAMA_BUSI, DIALOG_STYLE_INPUT, "Business - Ganti Nama", msg, "Kirim", "Batal");
  return 1;
}

// daftar business milik pemain (/mybus)
stock ShowMyBusiness(playerid) {
  if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid]) return 0;

  PlayerPilihBusiness[playerid] = 0;
  new list[512], total;
  for(new nth = 0; nth < MAX_Business_PLAYER; nth++) {
    new index = GetPlayerBusinessAt(playerid, nth);
    if(index == -1) break;
    if(total > 0) strcat(list, "\n");
    strcat(list, Business[index][bnames]);
    total++;
  }
  if(total == 0) return SendMessageInfo(playerid, "Kamu tidak memiliki business.");

  Dialog_Show(playerid, DIALOG_MYBUSS, DIALOG_STYLE_TABLIST, "My Business", list, "Pilih", "Batal");
  return 1;
}
