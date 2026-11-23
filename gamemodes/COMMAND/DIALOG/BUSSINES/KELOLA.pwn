Dialog:DIALOG_MYBUSS(playerid, response, listitem, const inputtext[]) {
    if(!response) return 1;
    if(!IsPlayerAccountReady(playerid)) return 1;
    if(listitem < 0 || listitem >= PlayerBusinessCount[playerid] || listitem >= MAX_Business_PLAYER) return SendMessageError(playerid, "Business yang dipilih tidak valid.");

    SlotPlayerPickBus[playerid] = listitem;

    new businessid = IdBusinessPlayer[playerid][listitem];
    if(!ValidBusinessIndex(businessid) || Business[businessid][bownerid] != Pemain[playerid][pId]) return SendMessageError(playerid, "Business tersebut sudah tidak kamu miliki.");
    Dialog_Show(playerid, AKSI_BUSINESS, DIALOG_STYLE_LIST, Business[businessid][bnames], "Informasi\nTrack\nGanti Nama\nTarik Uang", "Pilih", "Batal");

    return 1;
}

stock ShowMyBusiness(playerid) {

    // reset firts
    MuatBusinessPlayer(playerid);

    SlotPlayerPickBus[playerid] = -1;

    if(PlayerBusinessCount[playerid] == 0) return SendMessageInfo(playerid, "Kamu tidak memiliki business.");

    new msg[256];
    msg[0] = '\0';

    // start from 0 to player business count - 1
    for(new i = 0; i < PlayerBusinessCount[playerid]; i++) {

        if(Business[IdBusinessPlayer[playerid][i]][bactive] == false) continue;

        if(i > 0) strcat(msg, "\n", sizeof msg);
        strcat(msg, Business[IdBusinessPlayer[playerid][i]][bnames], sizeof msg);
    }

    Dialog_Show(playerid, DIALOG_MYBUSS, DIALOG_STYLE_TABLIST, "My Business", msg, "Pilih", "Batal");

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
    if(response == 0 && !GantiSendiriNamaBuss[playerid]) {
        new msg[256];
        format(msg, sizeof msg, "Nama Lama :\n%s\n\nMasukkan Nama Baru", Business[SheylaCantikImutBanget[playerid]][bnames]);
        return Dialog_Show(playerid, DIALOG_GANTI_NAMA_BUSI, DIALOG_STYLE_INPUT, "Business - Ganti Nama", msg, "Kirim", "Batal");
    }

    if(GantiSendiriNamaBuss[playerid]) strcopy(Business[SheylaCantikImutBanget[playerid]][bnames], inputtext, MAX_Business_NAME + 1);

    UpdateBusinessObject(SheylaCantikImutBanget[playerid]);

    SaveDataBusiness(SheylaCantikImutBanget[playerid], Business[SheylaCantikImutBanget[playerid]]);

    return 1;
}


Dialog:AMBIL_UANG_BUS(playerid, response, listitem, const inputtext[]){
    if(!response) return 1;
    if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid]) return 1;

    new slot = SlotPlayerPickBus[playerid];
    if(slot < 0 || slot >= PlayerBusinessCount[playerid] || slot >= MAX_Business_PLAYER) return SendMessageError(playerid, "Business yang dipilih tidak valid.");
    new businessid = IdBusinessPlayer[playerid][slot];
    if(!ValidBusinessIndex(businessid) || Business[businessid][bownerid] != Pemain[playerid][pId]) return SendMessageError(playerid, "Business tersebut sudah tidak kamu miliki.");

    if(!ValidUnsignedInteger(inputtext)) return SendMessageError(playerid, "Input harus berupa angka positif!");

    new jumlah = strval(inputtext);
    if(jumlah <= 0) return SendMessageError(playerid, "Jumlah uang yang ditarik harus lebih dari 0!");
    if(jumlah > Business[businessid][bpendapatan]) return SendMessageError(playerid, "Jumlah uang yang ingin ditarik melebihi uang yang tersimpan!");
    if(GetPlayerMoney(playerid) > cellmax - jumlah) return SendMessageError(playerid, "Nominal melebihi batas saldo!");
    if(!SimpanPenarikanBusiness(playerid, businessid, jumlah)) return SendMessageError(playerid, "Penarikan gagal disimpan. Uangmu tidak berubah, silakan coba lagi.");

    GivePlayerMoney(playerid, jumlah);
    Pemain[playerid][pUang] = GetPlayerMoney(playerid);

    new money[32], msg[96];
    FormatUang(jumlah, money);
    format(msg, sizeof msg, "Berhasil menarik $%s dari pendapatan business.", money);
    SendMessageInfo(playerid, msg);

    return 1;
}

