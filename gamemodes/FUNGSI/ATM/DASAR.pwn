stock GetAtmIndex(atmid) {
    for(new i = 0; i < atmcount; i++) {
        if(atm[i][id] == atmid) return i;
    }
    return -1;
}

stock ResetAtmSlot(index) {
    if(IsValidDynamicObject(atm[index][object])) DestroyDynamicObject(atm[index][object]);
    if(IsValidDynamic3DTextLabel(atm[index][label])) DestroyDynamic3DTextLabel(atm[index][label]);
    static const empty[atmdata];
    atm[index] = empty;
    AtmEditor[index] = INVALID_PLAYER_ID;
    return 1;
}

Fungsi:CreateAtmLabel(index) {
    new msg[256], money[128];
    FormatUang(atm[index][cadangan], money);
    format(msg, sizeof msg, "[%d]\n{55ff62}[ATM]{ffffff}\nUse /atm or ALT to use atm\n{1ed030}$%s", atm[index][id], money);
    atm[index][label] = CreateDynamic3DTextLabel(msg, -1, atm[index][posx], atm[index][posy], atm[index][posz], 7.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, 0, 0);
    return IsValidDynamic3DTextLabel(atm[index][label]);
}

