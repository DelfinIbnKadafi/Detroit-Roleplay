Fungsi:CanUseAtm(playerid) {
    if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid]) return false;
    new index = idatmplayeruse[playerid];
    if(!AtmReady || index < 0 || index >= atmcount || !IsValidDynamicObject(atm[index][object]) || !IsPlayerExterior(playerid) || AtmEditor[index] != INVALID_PLAYER_ID || !IsPlayerInRangeOfPoint(playerid, 3.0, atm[index][posx], atm[index][posy], atm[index][posz])) {
        SendMessageError(playerid, "ATM tidak tersedia atau kamu terlalu jauh dari ATM.");
        return false;
    }
    return true;
}

stock GetNearbyAtm(playerid) {
    if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid] || !AtmReady || !IsPlayerExterior(playerid)) return -1;
    for(new i = 0; i < atmcount; i++) {
        if(IsValidDynamicObject(atm[i][object]) && AtmEditor[i] == INVALID_PLAYER_ID && IsPlayerInRangeOfPoint(playerid, 3.0, atm[i][posx], atm[i][posy], atm[i][posz])) return i;
    }
    return -1;
}

Fungsi: PlayerUseAtm(playerid) {
    idatmplayeruse[playerid] = GetNearbyAtm(playerid);
    if(idatmplayeruse[playerid] == -1) return SendMessageError(playerid, "Kamu tidak berada di dekat ATM.");
    new judul[64], money[32];
    FormatUang(Pemain[playerid][pBank], money);
    format(judul, sizeof judul, "%s - $%s", Pemain[playerid][pNama], money);
    Dialog_Show(playerid, ATMDialog, DIALOG_STYLE_LIST, judul, "Deposit\nWithdraw\nTransfer", "Pilih", "Batal");
    return 1;
}

stock DestroyAllAtm() {
    for(new playerid = 0; playerid < MAX_PLAYERS; playerid++) ResetAtmEdit(playerid);
    for(new i = 0; i < atmcount; i++) ResetAtmSlot(i);
    atmcount = 0;
    AtmReady = false;
    return 1;
}

