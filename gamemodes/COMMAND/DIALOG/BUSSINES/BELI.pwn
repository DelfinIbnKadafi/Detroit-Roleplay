// menu beli item, isi menunya ada di FUNGSI/BUSSINES/TIPE.pwn
Dialog:BUY_BUSINESS(playerid, response, listitem, const inputtext[]) {
  if(!response) return 1;
  ProsesBeliItem(playerid, listitem);
  return 1;
}
