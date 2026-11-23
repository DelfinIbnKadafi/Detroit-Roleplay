///////////////////////////////////////////////////////////

// deteksi pintu business
Fungsi:DeteksiPintuBusiness(playerid) {
    if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid] || IsPlayerInAnyVehicle(playerid)) return 0;

    if(IsPlayerExterior(playerid)) {
        new index = GetNearbyBusinessIndex(playerid, 2.0);
        if(index == -1) return 0;

        // Business yang belum punya owner tidak bisa dimasuki, beri tahu cara membelinya
        if(Business[index][bownerid] == 0) {
            new msg[144], moneysss[32];
            FormatUang(Business[index][bprice], moneysss);
            format(msg, sizeof msg, "{00EBFF}[INFO]{FFFFFF} Business ini dijual seharga {55FF62}$%s{FFFFFF}. Gunakan /buybusiness untuk membelinya.", moneysss);
            SendClientMessage(playerid, 0xFFFFFFFF, msg);
            return 1;
        }
        return MasukKeBusiness(playerid, index);
    }

    new busindex = GetPlayerBusinessIndex(playerid);
    if(busindex == -1) return 0;

    new Float:jojox, Float:jojoy, Float:jojoz;
    if(!GetBusinessInteriorPosition(Business[busindex][binterior], jojox, jojoy, jojoz)) return 0;
    if(!IsPlayerInRangeOfPoint(playerid, 2.0, jojox, jojoy, jojoz)) return 0;

    return KeluarDariBusiness(playerid, busindex);
}

// mencari business yang sedang dimasuki player
stock GetPlayerBusinessIndex(playerid) {
    new interiorid = GetPlayerInterior(playerid), worldid = GetPlayerVirtualWorld(playerid);
    if(interiorid == 0 || worldid == 0) return -1;
    for(new i = 0; i < BusinessSlotLimit; i ++) {
        if(!ValidBusinessIndex(i)) continue;
        if(Business[i][bid] == worldid && Business[i][binterior] == interiorid) return i;
    }
    return -1;
}

// mencari business terdekat dari player (semua business, baik yang sudah dimiliki maupun belum)
stock GetNearbyBusinessIndex(playerid, Float:range = 2.0) {
    new nearest = -1, Float:nearestdistance = range, Float:distance;
    for(new i = 0; i < BusinessSlotLimit; i ++) {
        if(!ValidBusinessIndex(i)) continue;
        distance = GetPlayerDistanceFromPoint(playerid, Business[i][bx], Business[i][by], Business[i][bz]);
        if(distance <= nearestdistance) {
            nearest = i;
            nearestdistance = distance;
        }
    }
    return nearest;
}

// masuk ke business
stock MasukKeBusiness(playerid, busindex) {
    if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid] || IsPlayerInAnyVehicle(playerid) || !IsPlayerExterior(playerid) || !ValidBusinessIndex(busindex)) return 0;

    if(Business[busindex][bownerid] == 0) {
        SendMessageError(playerid, "Business ini belum memiliki owner.");
        return 0;
    }

    new Float:jojox, Float:jojoy, Float:jojoz;
    if(!GetBusinessInteriorPosition(Business[busindex][binterior], jojox, jojoy, jojoz)) {
        SendMessageError(playerid, "Interior business belum tersedia.");
        return 0;
    }

    SetPlayerInterior(playerid, Business[busindex][binterior]);
    SetPlayerVirtualWorld(playerid, Business[busindex][bid]);
    Streamer_UpdateEx(playerid, jojox, jojoy, jojoz, Business[busindex][bid], Business[busindex][binterior]);
    SetPlayerPos(playerid, jojox, jojoy, jojoz);
    playerinBusiness[playerid] = true;

    return 1;
}

// keluar dari business
stock KeluarDariBusiness(playerid, busindex) {
    if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid] || IsPlayerInAnyVehicle(playerid) || !ValidBusinessIndex(busindex)) return 0;
    if(GetPlayerInterior(playerid) != Business[busindex][binterior] || GetPlayerVirtualWorld(playerid) != Business[busindex][bid]) return 0;

    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    Streamer_UpdateEx(playerid, Business[busindex][bx], Business[busindex][by], Business[busindex][bz], 0, 0);
    SetPlayerPos(playerid, Business[busindex][bx], Business[busindex][by], Business[busindex][bz]);
    playerinBusiness[playerid] = false;

    return 1;
}

///////////////////////////////////////////////////////////

// memeriksa apakah player berada di dekat business yang sudah dimiliki
stock DekatBusiness(playerid) {
    for(new i = 0; i < BusinessSlotLimit; i ++) {
        if(!ValidBusinessIndex(i) || Business[i][bownerid] == 0) continue;
        if(IsPlayerInRangeOfPoint(playerid, 2.0, Business[i][bx], Business[i][by], Business[i][bz])) return 1;
    }
    return 0;
}

// deteksi pintu keluar business
stock DekatPintuKeluarBusiness(playerid) {
    new busindex = GetPlayerBusinessIndex(playerid);
    if(busindex == -1) return 0;

    new Float:jojox, Float:jojoy, Float:jojoz;
    if(!GetBusinessInteriorPosition(Business[busindex][binterior], jojox, jojoy, jojoz)) return 0;
    return IsPlayerInRangeOfPoint(playerid, 2.0, jojox, jojoy, jojoz);
}

