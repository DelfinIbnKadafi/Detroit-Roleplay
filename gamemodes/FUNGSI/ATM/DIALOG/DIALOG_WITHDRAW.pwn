Dialog:WithdrawATM(playerid, response, listitem, const inputtext[]) {
    if(response == 0) {
        return 1;
    }
    if(!CanUseAtm(playerid)) return 1;

    new length = strlen(inputtext);

    if(length < 1) {
        SendMessageError(playerid, "Input harus lebih dari 0 karakter!");
        Dialog_Show(playerid, WithdrawATM, DIALOG_STYLE_INPUT, "Withdraw", "Masukkan uang yang ingin ditarik.", "Enter", "Batal");
        return 1;
    }

    for(new i = 0; i < length; i++) {
        if(inputtext[i] < '0' || inputtext[i] > '9') {
            SendMessageError(playerid, "Input harus berupa angka!");
            Dialog_Show(playerid, WithdrawATM, DIALOG_STYLE_INPUT, "Withdraw", "Masukkan uang yang ingin ditarik.", "Enter", "Batal");
            return 1;
        }
    }

    if(!ValidUnsignedInteger(inputtext)) return SendMessageError(playerid, "Nominal melebihi batas saldo!");
    new jumlah = strval(inputtext);

    if(jumlah <= 0) {
        SendMessageError(playerid, "Nominal withdraw harus lebih dari 0!");
        return 1;
    }

    if(jumlah > Pemain[playerid][pBank]) {
        SendMessageError(playerid, "Saldo bankmu tidak cukup!");
        return 1;
    }

    if(jumlah > atm[idatmplayeruse[playerid]][cadangan]) {
        SendMessageError(playerid, "Uang tunai di ATM tidak cukup!");
        return 1;
    }
    if(GetPlayerMoney(playerid) > 2147483647 - jumlah) return SendMessageError(playerid, "Nominal melebihi batas saldo!");
    new index = idatmplayeruse[playerid];
    if(!SimpanTransaksiAtm(playerid, index, jumlah, false)) return SendMessageError(playerid, "Transaksi gagal disimpan. Silakan coba lagi.");
    atm[index][cadangan] -= jumlah;

    Pemain[playerid][pBank] -= jumlah;
    GivePlayerMoney(playerid, jumlah);
    Pemain[playerid][pUang] = GetPlayerMoney(playerid);

    EditTextAtm(idatmplayeruse[playerid]);

    SendMessageInfo(playerid, "Sukses menarik uang dari bank!");

    return 1;
}

