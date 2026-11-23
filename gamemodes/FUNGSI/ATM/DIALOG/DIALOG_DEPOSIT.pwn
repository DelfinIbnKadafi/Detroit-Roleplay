Dialog:DepositATM(playerid, response, listitem, const inputtext[]) {
    if(response == 0) {
        return 1;
    }
    if(!CanUseAtm(playerid)) return 1;

    new length = strlen(inputtext);

    if(length < 1) {
        SendMessageError(playerid, "Input harus lebih dari 0 karakter!");
        Dialog_Show(playerid, DepositATM, DIALOG_STYLE_INPUT, "Deposit", "Masukkan uang untuk di depositkan.", "Enter", "Batal");
        return 1;
    }

    if(inputtext[0] == '-') {
        SendMessageError(playerid, "Nominal tidak boleh minus");
        Dialog_Show(playerid, DepositATM, DIALOG_STYLE_INPUT, "Deposit", "Masukkan uang untuk di depositkan.", "Enter", "Batal");
        return 1;
    }

    for(new i = 0; i < length; i++) {
        if(inputtext[i] < '0' || inputtext[i] > '9') {
            SendMessageError(playerid, "Input harus berupa angka!");
            Dialog_Show(playerid, DepositATM, DIALOG_STYLE_INPUT, "Deposit", "Masukkan uang untuk di depositkan.", "Enter", "Batal");
            return 1;
        }
    }

    if(!ValidUnsignedInteger(inputtext)) return SendMessageError(playerid, "Nominal melebihi batas saldo!");
    new jumlah = strval(inputtext);

    if(jumlah <= 0) return SendMessageError(playerid, "Nominal deposit harus lebih dari 0!");

    if(jumlah > GetPlayerMoney(playerid)) return SendMessageError(playerid, "Uangmu tidak cukup!");
    new index = idatmplayeruse[playerid];
    if(Pemain[playerid][pBank] > 2147483647 - jumlah || atm[index][cadangan] > 2147483647 - jumlah) return SendMessageError(playerid, "Nominal melebihi batas saldo!");
    if(!SimpanTransaksiAtm(playerid, index, jumlah, true)) return SendMessageError(playerid, "Transaksi gagal disimpan. Silakan coba lagi.");
    atm[index][cadangan] += jumlah;

    GivePlayerMoney(playerid, -jumlah);
    Pemain[playerid][pUang] = GetPlayerMoney(playerid);
    Pemain[playerid][pBank] += jumlah;

    EditTextAtm(idatmplayeruse[playerid]);

    SendMessageInfo(playerid, "Sukses mendepositkan uang!");

    return 1;
}


