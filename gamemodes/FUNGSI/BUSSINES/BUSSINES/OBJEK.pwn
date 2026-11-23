// menghapus pickup dan label business di area luar
stock DestroyBusinessObject(index) {
    if(IsValidDynamicPickup(Business[index][bpickup])) DestroyDynamicPickup(Business[index][bpickup]);
    if(IsValidDynamic3DTextLabel(Business[index][blabel])) DestroyDynamic3DTextLabel(Business[index][blabel]);
    Business[index][bpickup] = STREAMER_TAG_PICKUP:INVALID_STREAMER_ID;
    Business[index][blabel] = STREAMER_TAG_3D_TEXT_LABEL:INVALID_STREAMER_ID;
    return 1;
}

// membuat pickup dan label business
stock MakeBusinessObject(index) {
    new msg[384];
    DestroyBusinessObject(index);
    GetBusinessText(index, msg, sizeof msg);
    Business[index][bpickup] = CreateDynamicPickup(Business_PICKUP_MODEL, 1, Business[index][bx], Business[index][by], Business[index][bz], 0, 0, -1, 50.0);
    if(IsValidDynamicPickup(Business[index][bpickup])) {
        Business[index][blabel] = CreateDynamic3DTextLabel(msg, -1, Business[index][bx], Business[index][by], Business[index][bz] + 0.5, 5.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, 0, 0);
    }
    if(!IsValidDynamicPickup(Business[index][bpickup]) || !IsValidDynamic3DTextLabel(Business[index][blabel])) {
        DestroyBusinessObject(index);
        return 0;
    }
    return 1;
}

// memperbarui posisi dan informasi object business
stock UpdateBusinessObject(index) {
    if(!IsValidDynamicPickup(Business[index][bpickup]) || !IsValidDynamic3DTextLabel(Business[index][blabel])) return MakeBusinessObject(index);

    new msg[384];
    GetBusinessText(index, msg, sizeof msg);
    Streamer_SetFloatData(STREAMER_TYPE_PICKUP, Business[index][bpickup], E_STREAMER_X, Business[index][bx]);
    Streamer_SetFloatData(STREAMER_TYPE_PICKUP, Business[index][bpickup], E_STREAMER_Y, Business[index][by]);
    Streamer_SetFloatData(STREAMER_TYPE_PICKUP, Business[index][bpickup], E_STREAMER_Z, Business[index][bz]);
    Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, Business[index][blabel], E_STREAMER_X, Business[index][bx]);
    Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, Business[index][blabel], E_STREAMER_Y, Business[index][by]);
    Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, Business[index][blabel], E_STREAMER_Z, Business[index][bz] + 0.5);
    UpdateDynamic3DTextLabelText(Business[index][blabel], -1, msg);
    return 1;
}

// menghapus data dan mengosongkan slot business
stock ResetBusinessSlot(index) {
    static const empty[BusinessData];
    DestroyBusinessObject(index);
    Business[index] = empty;
    BusinessEditor[index] = INVALID_PLAYER_ID;
    while(BusinessSlotLimit > 0 && !Business[BusinessSlotLimit - 1][bactive]) BusinessSlotLimit--;
    return 1;
}

// menandai slot business sebagai aktif setelah semua data dan object siap
stock ActivateBusinessSlot(index) {
    Business[index][bactive] = true;
    BusinessCount++;
    if(index >= BusinessSlotLimit) BusinessSlotLimit = index + 1;
    return 1;
}

