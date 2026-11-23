Fungsi:ResetAtmEdit(playerid) {
    new index = GetAtmIndex(playereditatm[playerid][edit_atm_id]);
    new bool:wasEditing = playereditatm[playerid][active];
    playereditatm[playerid][objid] = INVALID_STREAMER_ID;
    playereditatm[playerid][edit_atm_id] = 0;
    playereditatm[playerid][active] = false;
    if(index != -1 && AtmEditor[index] == playerid) {
        AtmEditor[index] = INVALID_PLAYER_ID;
        SetDynamicObjectPos(atm[index][object], atm[index][posx], atm[index][posy], atm[index][posz]);
        SetDynamicObjectRot(atm[index][object], 0.0, 0.0, atm[index][angle]);
    }
    if(wasEditing && IsPlayerConnected(playerid)) CancelEdit(playerid);
    return 1;
}

Fungsi: EditAtm(playerid, ATMid) {
    if(!IsPlayerAccountReady(playerid) || Admin[playerid] < 1 || !IsPlayerExterior(playerid)) return 0;
    if(PlayerEditBusiness[playerid] != -1 || playereditatm[playerid][active]) return 0;
    new index = GetAtmIndex(ATMid);
    if(index == -1 || AtmEditor[index] != INVALID_PLAYER_ID || !IsPlayerInRangeOfPoint(playerid, 20.0, atm[index][posx], atm[index][posy], atm[index][posz])) return 0;
    playereditatm[playerid][objid] = atm[index][object];
    playereditatm[playerid][edit_atm_id] = ATMid;
    playereditatm[playerid][active] = true;
    AtmEditor[index] = playerid;
    if(!EditDynamicObject(playerid, atm[index][object])) {
        ResetAtmEdit(playerid);
        return 0;
    }
    return 1;
}

Fungsi: SaveEditAtm(ATMid, Float:x, Float:y, Float:z, Float:facingAngle) {
    new index = GetAtmIndex(ATMid);
    if(index == -1 || !ValidWorldPosition(x, y, z) || !(facingAngle >= -36000.0 && facingAngle <= 36000.0)) return 0;
    new Float:previous[4];
    previous[0] = atm[index][posx];
    previous[1] = atm[index][posy];
    previous[2] = atm[index][posz];
    previous[3] = atm[index][angle];
    atm[index][posx] = x;
    atm[index][posy] = y;
    atm[index][posz] = z;
    atm[index][angle] = facingAngle;
    if(!SaveDataAtm(index)) {
        atm[index][posx] = previous[0];
        atm[index][posy] = previous[1];
        atm[index][posz] = previous[2];
        atm[index][angle] = previous[3];
        return 0;
    }
    SetDynamicObjectPos(atm[index][object], x, y, z);
    SetDynamicObjectRot(atm[index][object], 0.0, 0.0, facingAngle);
    Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, atm[index][label], E_STREAMER_X, x);
    Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, atm[index][label], E_STREAMER_Y, y);
    Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, atm[index][label], E_STREAMER_Z, z);
    return 1;
}

public OnPlayerEditDynamicObject(playerid, STREAMER_TAG_OBJECT:objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz) {
    if(HandleBusinessEdit(playerid, objectid, response, x, y, z)) return 1;
    if(!playereditatm[playerid][active] || playereditatm[playerid][objid] != objectid) return 1;
    if(!IsPlayerAccountReady(playerid) || Admin[playerid] < 1 || !IsPlayerExterior(playerid)) return ResetAtmEdit(playerid);
    if(response == _:EDIT_RESPONSE_FINAL) {
        if(!SaveEditAtm(playereditatm[playerid][edit_atm_id], x, y, z, rz)) SendMessageError(playerid, "Posisi ATM gagal disimpan. Posisi lama tetap digunakan.");
        else SendMessageInfo(playerid, "Berhasil mengubah dan menyimpan posisi ATM.");
        ResetAtmEdit(playerid);
    }
    else if(response == _:EDIT_RESPONSE_CANCEL) ResetAtmEdit(playerid);
    return 1;
}

Fungsi: EditTextAtm(index) {
    new msg[256], money[128];
    FormatUang(atm[index][cadangan], money);
    format(msg, sizeof msg, "[%d]\n{55ff62}[ATM]{ffffff}\nUse /atm or ALT to use atm\n{1ed030}$%s", atm[index][id], money);
    UpdateDynamic3DTextLabelText(atm[index][label], -1, msg);
    return 1;
}

