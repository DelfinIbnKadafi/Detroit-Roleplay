stock ShowDialogGps(playerid) {
    Dialog_Show(playerid, DIALOG_GPS, DIALOG_STYLE_LIST, "Gps", "Fasilitas Umum", "Pilih", "Keluar");
    return 1;
}

CMD:gps(playerid, params[]) {
    if(Pemain[playerid][pGps] == 0) return SendMessageError(playerid, "Kamu tidak memiliki gps");
    ShowDialogGps(playerid);
    return 1;
}

Dialog:DIALOG_GPS(playerid, response, listitem, const inputtext[]) {
	if(!response) return 1;

	switch(listitem) {
		case 0: {
			Dialog_Show(playerid, DIALOG_GPS_UMUM, DIALOG_STYLE_LIST, "Gps - Fasilitas Umum", "City Hall\nStasiun Unity", "Pilih", "Kembali");
		}
	}
  	return 1;
}

Dialog:DIALOG_GPS_UMUM(playerid, response, listitem, const inputtext[]) {
	if(!response) return 1;

	switch(listitem) {
		case 0: {
			SetPlayerCheckpoint(playerid, 1481.04, -1771.79, 18.78, 2.0);
		}
		case 1: {
			SetPlayerCheckpoint(playerid, DEFAULT_POS_X, DEFAULT_POS_Y, DEFAULT_POS_Z, 2);
		}
	}
	return 1;
}