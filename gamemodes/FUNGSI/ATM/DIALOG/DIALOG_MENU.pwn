Dialog:ATMDialog(playerid, response, listitem, const inputtext[]) {
    if(response == 0) {
        return 1;
    }
    if(!CanUseAtm(playerid)) return 1;

    // deposit
    if(listitem == 0) {
        Dialog_Show(playerid, DepositATM, DIALOG_STYLE_INPUT, "Deposit", "Masukkan uang untuk di depositkan.", "Enter", "Batal");
        return 1;
    }

    // withdraw
    if(listitem == 1) {
        Dialog_Show(playerid, WithdrawATM, DIALOG_STYLE_INPUT, "Withdraw", "Masukkan uang yang ingin ditarik.", "Enter", "Batal");
        return 1;
    }

    // transfer
    if(listitem == 2) {
        Dialog_Show(playerid, Transfer_NO_ATM, DIALOG_STYLE_INPUT, "Transfer", "Masukkan nomor rekening tujuan.", "Enter", "Batal");
        return 1;
    }

    return 1;
}

