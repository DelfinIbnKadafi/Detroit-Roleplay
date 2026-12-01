// business yang dipilih di /mybus, null jika sudah bukan milik pemain
stock GetPilihBusiness(playerid) {
  new index = GetBusinessIndex(PlayerPilihBusiness[playerid]);
  if(!IsBusinessOwnedByPlayer(playerid, index)) return -1;
  return index;
}

Dialog:DIALOG_MYBUSS(playerid, response, listitem, const inputtext[]) {
  if(!response) return 1;
  if(!IsPlayerAccountReady(playerid)) return 1;

  new index = GetPlayerBusinessAt(playerid, listitem);
  if(listitem < 0 || listitem >= MAX_Business_PLAYER || index == -1) return SendMessageError(playerid, "Business yang dipilih tidak valid.");

  PlayerPilihBusiness[playerid] = Business[index][bid];
  Dialog_Show(playerid, AKSI_BUSINESS, DIALOG_STYLE_LIST, Business[index][bnames], "Informasi\nTrack\nGanti Nama\nTarik Uang", "Pilih", "Batal");
  return 1;
}

Dialog:DL_DELETEBusiness(playerid, response, listitem, const inputtext[]) {
  new bussid = PlayerDeleteBusiness[playerid];
  PlayerDeleteBusiness[playerid] = 0;
  if(!response || !CanManageBusiness(playerid)) return 1;

  new index = GetBusinessIndex(bussid);
  if(index == -1) return SendMessageError(playerid, "Business tersebut sudah tidak tersedia.");
  if(!DeleteBusiness(index)) return SendMessageError(playerid, "Business gagal dihapus. Periksa database atau pastikan pintu tidak sedang diedit.");
  SendMessageInfo(playerid, "Berhasil menghapus business dari server dan database.");
  return 1;
}

Dialog:DIALOG_GANTI_NAMA_BUSI(playerid, response, listitem, const inputtext[]) {
  new index = GetBusinessIndex(PlayerNamaBusiness[playerid]);
  if(!IsBusinessOwnedByPlayer(playerid, index)) {
    PlayerNamaPaksa[playerid] = false;
    return 1;
  }

  // nama wajib diisi setelah beli, jadi dialog muncul lagi kalau dibatalkan
  if(!response) {
    if(PlayerNamaPaksa[playerid]) ShowChangeNamaBusiness(playerid, index, true);
    return 1;
  }

  if(!ValidBusinessName(inputtext)) {
    SendMessageError(playerid, "Nama business harus 1-128 karakter tanpa kode warna.");
    ShowChangeNamaBusiness(playerid, index, PlayerNamaPaksa[playerid]);
    return 1;
  }

  new data[BusinessData];
  data = Business[index];
  format(data[bnames], MAX_Business_NAME + 1, "%s", inputtext);
  if(!SaveDataBusiness(index, data)) return SendMessageError(playerid, "Nama business gagal disimpan. Nama lama tetap digunakan.");
  PlayerNamaPaksa[playerid] = false;
  return 1;
}

Dialog:AMBIL_UANG_BUS(playerid, response, listitem, const inputtext[]) {
  if(!response) return 1;
  if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid]) return 1;

  new index = GetPilihBusiness(playerid);
  if(index == -1) return SendMessageError(playerid, "Business tersebut sudah tidak kamu miliki.");
  if(!ValidUnsignedInteger(inputtext)) return SendMessageError(playerid, "Input harus berupa angka positif!");

  new jumlah = strval(inputtext);
  if(jumlah <= 0) return SendMessageError(playerid, "Jumlah uang yang ditarik harus lebih dari 0!");
  if(jumlah > Business[index][bpendapatan]) return SendMessageError(playerid, "Jumlah uang yang ingin ditarik melebihi uang yang tersimpan!");
  if(GetPlayerMoney(playerid) > cellmax - jumlah) return SendMessageError(playerid, "Nominal melebihi batas saldo!");
  if(!SimpanPenarikanBusiness(playerid, index, jumlah)) return SendMessageError(playerid, "Penarikan gagal disimpan. Uangmu tidak berubah, silakan coba lagi.");

  GivePlayerMoney(playerid, jumlah);
  Pemain[playerid][pUang] = GetPlayerMoney(playerid);

  new uang[32], msg[96];
  FormatUang(jumlah, uang);
  format(msg, sizeof msg, "Berhasil menarik $%s dari pendapatan business.", uang);
  SendMessageInfo(playerid, msg);
  return 1;
}
