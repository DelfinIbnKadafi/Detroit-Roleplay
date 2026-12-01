// menu aksi untuk business yang dipilih di /mybus
Dialog:AKSI_BUSINESS(playerid, response, listitem, const inputtext[]) {
  if(!response) return 1;
  if(!IsPlayerAccountReady(playerid)) return 1;

  new index = GetPilihBusiness(playerid);
  if(index == -1) return SendMessageError(playerid, "Business tersebut sudah tidak kamu miliki.");

  switch(listitem) {
    case 0: TampilkanInfoBusiness(playerid, index);
    case 1: SetPlayerCheckpoint(playerid, Business[index][bx], Business[index][by], Business[index][bz], 2.0);
    case 2: ShowChangeNamaBusiness(playerid, index);
    case 3: {
      new pendapatan[64], msg[160];
      FormatUang(Business[index][bpendapatan], pendapatan);
      format(msg, sizeof msg, "Jumlah pendapatan : %s\n\nMasukkan jumlah uang yang ingin ditarik", pendapatan);
      Dialog_Show(playerid, AMBIL_UANG_BUS, DIALOG_STYLE_INPUT, "Tarik Uang Business", msg, "Kirim", "Batal");
    }
  }
  return 1;
}

stock TampilkanInfoBusiness(playerid, index) {
  new judul[160], msg[512], harga[64], pendapatan[64], tipe[64];
  format(judul, sizeof judul, "%s - Informasi", Business[index][bnames]);
  FormatUang(Business[index][bprice], harga);
  FormatUang(Business[index][bpendapatan], pendapatan);
  GetBusinessTypeName(Business[index][btype], tipe, sizeof tipe);
  format(msg, sizeof msg, "Nama : %s\nType : %s\nStock : %d\nPendapatan : %s\nHarga Business : %s", Business[index][bnames], tipe, Business[index][bsisa], pendapatan, harga);
  return Dialog_Show(playerid, tmp_dialog, DIALOG_STYLE_MSGBOX, judul, msg, "Keluar", "");
}
