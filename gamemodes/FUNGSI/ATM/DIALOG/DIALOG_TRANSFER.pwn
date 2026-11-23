new norek_atm_masukkan[MAX_PLAYERS];

Dialog:Transfer_NO_ATM(playerid, response, listitem, const inputtext[]) {
    if(response == 0) {
        return 1;
    }
    if(!CanUseAtm(playerid)) return 1;

    new length = strlen(inputtext);

    if(length < 1) {
        SendMessageError(playerid, "Input harus lebih dari 0 karakter!");
        Dialog_Show(playerid, Transfer_NO_ATM, DIALOG_STYLE_INPUT, "Transfer", "Masukkan nomor rekening tujuan.", "Enter", "Batal");
        return 1;
    }

    for(new i = 0; i < length; i++) {
        if(inputtext[i] < '0' || inputtext[i] > '9') {
            SendMessageError(playerid, "Input harus berupa angka!");
            Dialog_Show(playerid, Transfer_NO_ATM, DIALOG_STYLE_INPUT, "Transfer", "Masukkan nomor rekening tujuan.", "Enter", "Batal");
            return 1;
        }
    }

    if(!ValidUnsignedInteger(inputtext) || strval(inputtext) <= 0) return SendMessageError(playerid, "Nomor rekening tidak valid!");
    norek_atm_masukkan[playerid] = strval(inputtext);

    if(norek_atm_masukkan[playerid] == Pemain[playerid][pNorek]) {
        SendMessageError(playerid, "Tidak bisa transfer ke rekening sendiri!");
        Dialog_Show(playerid, Transfer_NO_ATM, DIALOG_STYLE_INPUT, "Transfer", "Masukkan nomor rekening tujuan.", "Enter", "Batal");
        return 1;
    }

    Dialog_Show(playerid, Transfer_Jum_ATM, DIALOG_STYLE_INPUT, "Transfer", "Masukkan jumlah uang yang ingin ditransfer.", "Enter", "Batal");

    return 1;
}

Dialog:Transfer_Jum_ATM(playerid, response, listitem, const inputtext[]) {
    if(response == 0) {
        return 1;
    }
    if(!CanUseAtm(playerid)) return 1;

    new length = strlen(inputtext);

    if(length < 1) {
        SendMessageError(playerid, "Input harus lebih dari 0 karakter!");
        Dialog_Show(playerid, Transfer_Jum_ATM, DIALOG_STYLE_INPUT, "Transfer", "Masukkan jumlah uang yang ingin ditransfer.", "Enter", "Batal");
        return 1;
    }

    for(new i = 0; i < length; i++) {
        if(inputtext[i] < '0' || inputtext[i] > '9') {
            SendMessageError(playerid, "Input harus berupa angka!");
            Dialog_Show(playerid, Transfer_Jum_ATM, DIALOG_STYLE_INPUT, "Transfer", "Masukkan jumlah uang yang ingin ditransfer.", "Enter", "Batal");
            return 1;
        }
    }

    if(!ValidUnsignedInteger(inputtext)) return SendMessageError(playerid, "Nominal melebihi batas saldo!");
    new jumlah = strval(inputtext);

    if(jumlah > Pemain[playerid][pBank]) return SendMessageError(playerid, "Uang di rekening mu tidak cukup!");
    if(jumlah < 1) return SendMessageError(playerid, "Jumlah tidak boleh kurang dari 0!");

    if(norek_atm_masukkan[playerid] <= 0 || norek_atm_masukkan[playerid] == Pemain[playerid][pNorek]) return SendMessageError(playerid, "Tidak bisa transfer ke rekening sendiri!");
    new target = INVALID_PLAYER_ID;
    foreach(new i : Player) {
        if(!IsPlayerAccountReady(i) || Pemain[i][pNorek] != norek_atm_masukkan[playerid]) continue;
        if(target != INVALID_PLAYER_ID) return SendMessageError(playerid, "Nomor rekening terdaftar lebih dari sekali. Silakan hubungi admin.");
        target = i;
    }
    if(target == INVALID_PLAYER_ID) return SendMessageError(playerid, "Rekening tujuan tidak ditemukan atau pemiliknya sedang offline.");
    if(Pemain[target][pBank] > 2147483647 - jumlah) return SendMessageError(playerid, "Saldo rekening tujuan melebihi batas!");
    if(!SimpanTransferPemain(playerid, target, jumlah, true)) return SendMessageError(playerid, "Transaksi gagal disimpan. Silakan coba lagi.");
    Pemain[target][pBank] += jumlah;
    Pemain[playerid][pBank] -= jumlah;
    new msg[256], jumlahstring[128];
    FormatUang(jumlah, jumlahstring);
    format(msg, sizeof msg, "{00EBFF}[INFO]{FFFFFF} %s telah mentransfer $%s ke rekening mu.", Pemain[playerid][pNama], jumlahstring);
    SendClientMessage(target, -1, msg);
    SendMessageInfo(playerid, "Sukses mentransfer uang!");
    norek_atm_masukkan[playerid] = -1;

    return 1;
}
