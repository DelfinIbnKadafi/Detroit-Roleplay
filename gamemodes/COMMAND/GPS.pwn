stock ShowDialogGps(playerid) {
    Dialog_Show(playerid, DIALOG_GPS, DIALOG_STYLE_LIST, "Gps", "Fasilitas Umum", "Pilih", "Keluar");
    return 1;
}

CMD:gps(playerid, params[]) {
    if(Pemain[playerid][pGps] == 0) return SendMessageError(playerid, "Kamu tidak memiliki gps");
    ShowDialogGps(playerid);
    return 1;
}