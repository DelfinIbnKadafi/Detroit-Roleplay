Dialog:AKSI_BUSINESS(playerid, response, listitem, const inputtext[]) {
    if(!response) return 1;
    if(!IsPlayerAccountReady(playerid)) return 1;

    new slot = SlotPlayerPickBus[playerid];
    if(slot < 0 || slot >= PlayerBusinessCount[playerid] || slot >= MAX_Business_PLAYER) return SendMessageError(playerid, "Business yang dipilih tidak valid.");
    new businessid = IdBusinessPlayer[playerid][slot];
    if(!ValidBusinessIndex(businessid) || Business[businessid][bownerid] != Pemain[playerid][pId]) return SendMessageError(playerid, "Business tersebut sudah tidak kamu miliki.");

    new judul[128];
    new msg[512];
    new mny[64];
    new typ[64];
    new pndpt[64];

    // informasi
    format(judul, sizeof judul, "%S - Informasi", Business[businessid][bnames]);
    FormatUang(Business[businessid][bprice], mny);
    FormatUang(Business[businessid][bpendapatan], pndpt);
    GetBusinessTypeName(Business[businessid][btype], typ, sizeof typ);
    format(msg, sizeof msg, "Nama : %s\nType : %s\nStock : %d\nPendapatan : %s\nHarga Business : %s", Business[businessid][bnames], typ, Business[businessid][bsisa], pndpt, mny);
    if(listitem == 0) Dialog_Show(playerid, tmp_dialog, DIALOG_STYLE_MSGBOX, judul, msg, "Keluar", "");
    
    // track
    else if(listitem == 1) SetPlayerCheckpoint(playerid, Business[businessid][bx], Business[businessid][by], Business[businessid][bz], 2.0);

    // change name
    else if(listitem == 2) { ShowChangeNamaBusiness(playerid, businessid); GantiSendiriNamaBuss[playerid] = true; }

    // ambil pendapatan
    else if(listitem == 3) {
        format(msg, sizeof msg, "Jumlah pendapatan : %s\n\nMasukkan jumlah uang yang ingin ditarik", pndpt);
        Dialog_Show(playerid, AMBIL_UANG_BUS, DIALOG_STYLE_INPUT, "Tarik Uang Business", msg, "Kirim", "Batal");
    }

    return 1;
}

