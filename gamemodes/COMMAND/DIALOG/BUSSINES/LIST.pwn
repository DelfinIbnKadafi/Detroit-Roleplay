// daftar business yang sudah ada pemiliknya (/businesslist), dipisah per halaman
stock GetJumlahBusinessBerpemilik() {
  new total;
  for(new i = 0; i < BusinessSlotLimit; i++) {
    if(ValidBusinessIndex(i) && Business[i][bownerid] != 0) total++;
  }
  return total;
}

stock ShowBusinessList(playerid, page) {
  new total = GetJumlahBusinessBerpemilik();
  if(total == 0) {
    PlayerBusinessListPage[playerid] = 1;
    return SendMessageInfo(playerid, "Belum ada business yang memiliki owner.");
  }

  new pages = (total + Business_PER_PAGE - 1) / Business_PER_PAGE;
  if(page < 1) page = 1;
  if(page > pages) page = pages;
  PlayerBusinessListPage[playerid] = page;
  PlayerBusinessListPages[playerid] = pages;

  new list[2048], line[224], title[64], tipe[32], urutan;
  strcat(list, "ID\tNama\tType\tOwner\n");
  for(new i = 0; i < BusinessSlotLimit; i++) {
    if(!ValidBusinessIndex(i) || Business[i][bownerid] == 0) continue;
    if(urutan >= (page - 1) * Business_PER_PAGE && urutan < page * Business_PER_PAGE) {
      GetBusinessTypeName(Business[i][btype], tipe, sizeof tipe);
      format(line, sizeof line, "%d\t%s\t%s\t%s\n", Business[i][bid], Business[i][bnames], tipe, Business[i][bownername]);
      strcat(list, line, sizeof list);
    }
    if(++urutan >= page * Business_PER_PAGE) break;
  }
  format(title, sizeof title, "Business - Halaman %d/%d", page, pages);

  // tombol kiri: Close di halaman pertama, tombol kanan: Close di halaman terakhir
  new tombolKiri[16] = "Close", tombolKanan[16] = "";
  if(page > 1) tombolKiri = "Sebelumnya";
  if(page < pages) tombolKanan = "Selanjutnya";
  else if(pages > 1) tombolKanan = "Close";

  return Dialog_Show(playerid, DL_Business_LIST, DIALOG_STYLE_TABLIST_HEADERS, title, list, tombolKiri, tombolKanan);
}

Dialog:DL_Business_LIST(playerid, response, listitem, const inputtext[]) {
  if(!CanManageBusiness(playerid)) return 1;
  new page = PlayerBusinessListPage[playerid], pages = PlayerBusinessListPages[playerid];

  // tombol kiri
  if(response) {
    if(page <= 1) return HidePlayerDialog(playerid);
    return ShowBusinessList(playerid, page - 1);
  }
  // tombol kanan
  if(page >= pages) return HidePlayerDialog(playerid);
  return ShowBusinessList(playerid, page + 1);
}
