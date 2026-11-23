// memindahkan player keluar dari interior business secara paksa (business dihapus atau interior berubah)
stock KeluarkanPemainDariBusiness(index) {
    if(index < 0 || index >= MAX_Business || Business[index][bid] <= 0) return 0;
    new total;
    for(new playerid = 0; playerid < MAX_PLAYERS; playerid++) {
        if(!IsPlayerConnected(playerid)) continue;
        if(GetPlayerVirtualWorld(playerid) != Business[index][bid] || GetPlayerInterior(playerid) != Business[index][binterior]) continue;
        if(IsPlayerInAnyVehicle(playerid)) RemovePlayerFromVehicle(playerid);
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        Streamer_UpdateEx(playerid, Business[index][bx], Business[index][by], Business[index][bz], 0, 0);
        SetPlayerPos(playerid, Business[index][bx], Business[index][by], Business[index][bz]);
        playerinBusiness[playerid] = false;
        SendMessageInfo(playerid, "Kamu dipindahkan keluar karena business ini diubah atau dihapus.");
        total++;
    }
    return total;
}

// memeriksa apakah player dapat mengelola business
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

// memeriksa apakah player berada di luar interior
stock bool:IsBusinessExterior(playerid) {
    return IsPlayerExterior(playerid);
}

// menghapus seluruh data dan object business
stock DestroyAllBusiness() {
    for(new playerid = 0; playerid < MAX_PLAYERS; playerid++) {
        ResetBusinessEdit(playerid);
        PlayerDeleteBusiness[playerid] = 0;
    }
    for(new i = 0; i < MAX_Business; i++) ResetBusinessSlot(i);
    BusinessCount = 0;
    BusinessSlotLimit = 0;
    BusinessReady = false;
    return 1;
}

// menampilkan dialog untuk mengganti nama business
stock ShowChangeNamaBusiness(playerid, busindex) {
    SheylaCantikImutBanget[playerid] = busindex;
    new msg[256];
    format(msg, sizeof msg, "Nama Lama :\n%s\n\nMasukkan Nama Baru", Business[busindex][bnames]);
    Dialog_Show(playerid, DIALOG_GANTI_NAMA_BUSI, DIALOG_STYLE_INPUT, "Business - Ganti Nama", msg, "Kirim", "Batal");
    return 1;
}

// muat data business player
stock MuatBusinessPlayer(playerid) {
    printf("Start to load business player %s", Pemain[playerid][pNama]);

    for(new i = 0; i < 3; i++) IdBusinessPlayer[playerid][i] = -1;
    PlayerBusinessCount[playerid] = 0;

    for(new i = 0; i < BusinessSlotLimit && PlayerBusinessCount[playerid] < 3; i++) {
        if(Business[i][bownerid] != Pemain[playerid][pId]) continue;

        IdBusinessPlayer[playerid][PlayerBusinessCount[playerid]] = i;
        PlayerBusinessCount[playerid]++;
    }

    printf("Berhasil meload %d business dari player %s", PlayerBusinessCount[playerid], Pemain[playerid][pNama]);

    return 1;
}