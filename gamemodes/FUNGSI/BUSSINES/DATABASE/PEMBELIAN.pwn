// mengubah owner business di memori lalu memperbarui text label
// hanya dipanggil setelah kepemilikan berhasil tersimpan di database
stock PindahkanKepemilikanBusiness(bussindex, playerid) {
    if(!ValidBusinessIndex(bussindex) || !IsPlayerAccountReady(playerid)) return 0;

    Business[bussindex][bownerid] = Pemain[playerid][pId];
    format(Business[bussindex][bownername], MAX_PLAYER_NAME + 1, "%s", Pemain[playerid][pNama]);
    if(!UpdateBusinessObject(bussindex)) printf("[Business] Business ID %d berpindah owner, tetapi pintu atau text label gagal diperbarui.", Business[bussindex][bid]);

    return 1;
}

// menyimpan pembelian dalam satu query: uang player berkurang dan owner business berubah bersamaan
// query hanya berhasil jika business masih tanpa owner dan harganya belum berubah
stock bool:SimpanPembelianBusiness(playerid, bussindex) {
    if(!IsPlayerAccountReady(playerid) || !ValidBusinessIndex(bussindex) || Pemain[playerid][pId] <= 0) return false;
    new harga = Business[bussindex][bprice], uang = GetPlayerMoney(playerid);
    if(harga <= 0 || uang < harga) return false;

    // Samakan uang di database dengan uang di game sebelum transaksi
    if(!SimpanDataPemain(playerid)) return false;

    new query[512];
    mysql_format(g_SQL, query, sizeof query, "UPDATE Pemain AS pm JOIN bussines AS bs ON bs.id = %d SET pm.uang = %d, bs.ownerid = pm.id WHERE pm.id = %d AND pm.uang = %d AND bs.ownerid = 0 AND bs.price = %d", Business[bussindex][bid], uang - harga, Pemain[playerid][pId], uang, harga);
    new Cache:result = mysql_query(g_SQL, query);
    new bool:saved = mysql_errno(g_SQL) == 0 && cache_is_valid(result) && cache_affected_rows() == 2;
    if(cache_is_valid(result)) cache_delete(result);
    return saved;
}

stock BuyBusiness(playerid) {
    if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid]) return 0;
    if(!BusinessReady) return SendMessageError(playerid, "Data business belum selesai dimuat. Silakan coba lagi.");
    if(IsPlayerInAnyVehicle(playerid)) return SendMessageError(playerid, "Turun dari kendaraan terlebih dahulu.");
    if(!IsPlayerExterior(playerid)) return SendMessageError(playerid, "Business hanya bisa dibeli dari luar bangunan.");

    new index = GetNearbyBusinessIndex(playerid, 2.0);
    if(index == -1) return SendMessageError(playerid, "Kamu tidak berada di dekat pintu business manapun!");
    if(Business[index][bownerid] != 0) return SendMessageError(playerid, "Business ini sudah dimiliki oleh orang lain!");
    if(BusinessEditor[index] != INVALID_PLAYER_ID) return SendMessageError(playerid, "Business ini sedang diedit oleh admin.");
    if(Business[index][bprice] <= 0) return SendMessageError(playerid, "Business ini sedang tidak dijual.");
    if(GetPlayerMoney(playerid) < Business[index][bprice]) return SendMessageError(playerid, "Uangmu tidak cukup!");

    new harga = Business[index][bprice];
    if(!SimpanPembelianBusiness(playerid, index)) return SendMessageError(playerid, "Pembelian gagal diproses. Uangmu tidak berkurang, silakan coba lagi.");

    GivePlayerMoney(playerid, -harga);
    Pemain[playerid][pUang] = GetPlayerMoney(playerid);
    PindahkanKepemilikanBusiness(index, playerid);

    new msg[144], moneysss[32];
    FormatUang(harga, moneysss);
    format(msg, sizeof msg, "{00EBFF}[INFO]{FFFFFF} Kamu berhasil membeli business ID %d seharga {55FF62}$%s{FFFFFF}.", Business[index][bid], moneysss);
    SendClientMessage(playerid, 0xFFFFFFFF, msg);
    GantiSendiriNamaBuss[playerid] = false;
    ShowChangeNamaBusiness(playerid, index);
    SheylaCantikImutBanget[playerid] = index;

    return 1;
}