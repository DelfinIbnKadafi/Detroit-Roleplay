// beli item di dalam business (tombol ALT atau /buy)

// pemain berada dalam jarak beli dari titik beli business yang sedang dimasukinya
stock bool:IsPlayerInBuyPoint(playerid, busindex) {
  if(!ValidBusinessIndex(busindex) || GetPlayerBusinessIndex(playerid) != busindex) return false;

  new Float:x, Float:y, Float:z;
  if(!GetBusinessBuyPosition(Business[busindex][binterior], x, y, z)) return false;
  return IsPlayerInRangeOfPoint(playerid, Business_BUY_RANGE, x, y, z);
}

// simpan stok dan pendapatan dulu, uang pemain dikurangi setelah itu berhasil
stock bool:CompleteBusinessPurchase(playerid, index, price) {
  new data[BusinessData];
  data = Business[index];
  data[bsisa]--;
  data[bpendapatan] += price;
  if(!SaveDataBusiness(index, data)) return false;

  GivePlayerMoney(playerid, -price);
  Pemain[playerid][pUang] = GetPlayerMoney(playerid);
  return true;
}

// terapkan efek item ke pemain sesuai kolom biEfek di tabel BusinessItem
stock TerapkanEfekItem(playerid, item) {
  new jumlah = BusinessItem[item][biJumlah];
  switch(BusinessItem[item][biEfek]) {
    case BIZEFEK_PONSEL: {
      new nomor[16];
      format(nomor, sizeof nomor, "%d", random(900000) + 100000);
      Pemain[playerid][pPhone] = 1;
      strcopy(Pemain[playerid][pNohp], nomor);
    }
    case BIZEFEK_KUOTA: Pemain[playerid][pKuota] += float(jumlah);
    case BIZEFEK_GPS: Pemain[playerid][pGps] = 1;
    case BIZEFEK_LAPAR: {
      Pemain[playerid][pLapar] += jumlah;
      if(Pemain[playerid][pLapar] > 100) Pemain[playerid][pLapar] = 100;
      UpdateTextdrawHbe(playerid, PlayerSession[playerid]);
    }
    case BIZEFEK_HAUS: {
      Pemain[playerid][pHaus] += jumlah;
      if(Pemain[playerid][pHaus] > 100) Pemain[playerid][pHaus] = 100;
      UpdateTextdrawHbe(playerid, PlayerSession[playerid]);
    }
  }
  return 1;
}

stock ShowBuyDialog(playerid) {
  if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid]) return 0;

  new index = GetPlayerBusinessIndex(playerid);
  if(index == -1) return SendMessageError(playerid, "Kamu tidak berada di dalam business manapun");
  if(!IsPlayerInBuyPoint(playerid, index)) return SendMessageError(playerid, "Kamu tidak berada di titik beli manapun");

  // interior tanpa menu beli
  new row = GetBusinessRowByInterior(Business[index][binterior]);
  if(row == -1 || GetBusinessItemCount(row) == 0) return SendMessageError(playerid, "Business ini belum memiliki menu pembelian");

  new list[512], title[48];
  GetBusinessItemList(row, list, sizeof list);
  format(title, sizeof title, "%s - Buy", BusinessType[row][btNama]);
  return Dialog_Show(playerid, BUY_BUSINESS, DIALOG_STYLE_LIST, title, list, "Beli", "Batal");
}

// proses pilihan pemain di dialog menu beli
stock ProsesBeliItem(playerid, listitem) {
  if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid]) return 0;

  // dialog bisa tetap terbuka setelah pemain pindah tempat, jadi cek ulang lokasinya
  new index = GetPlayerBusinessIndex(playerid);
  new row = (index == -1) ? -1 : GetBusinessRowByInterior(Business[index][binterior]);
  if(row == -1 || !IsPlayerInBuyPoint(playerid, index)) {
    new msg[96], tipe[24];
    if(row == -1) format(tipe, sizeof tipe, "ini");
    else format(tipe, sizeof tipe, "%s", BusinessType[row][btNama]);
    format(msg, sizeof msg, "Kamu harus berada di titik beli business %s!", tipe);
    return SendMessageError(playerid, msg);
  }

  new item = GetBusinessItemIndex(row, listitem);
  if(item == -1) return 0;

  new harga = BusinessItem[item][biHarga];
  if(Business[index][bsisa] < 1) return SendMessageError(playerid, "Business ini sudah kehabisan stock!");
  if(GetPlayerMoney(playerid) < harga) return SendMessageError(playerid, "Uangmu tidak cukup!");
  if(!CompleteBusinessPurchase(playerid, index, harga)) return SendMessageError(playerid, "Pembelian gagal diproses. Uangmu tidak berkurang, silakan coba lagi.");

  TerapkanEfekItem(playerid, item);

  new msg[144], uang[32];
  FormatUang(harga, uang);
  format(msg, sizeof msg, "{00EBFF}[INFO]{FFFFFF} Kamu membeli %s seharga {55FF62}$%s{FFFFFF}.", BusinessItem[item][biNama], uang);
  SendClientMessage(playerid, 0xFFFFFFFF, msg);
  return 1;
}
