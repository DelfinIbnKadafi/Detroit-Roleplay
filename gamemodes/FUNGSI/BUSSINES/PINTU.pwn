// pindahkan pemain ke titik tertentu beserta interior dan virtual world-nya
stock PindahPemainBusiness(playerid, interiorid, worldid, Float:x, Float:y, Float:z) {
  SetPlayerInterior(playerid, interiorid);
  SetPlayerVirtualWorld(playerid, worldid);
  Streamer_UpdateEx(playerid, x, y, z, worldid, interiorid);
  SetPlayerPos(playerid, x, y, z);
  return 1;
}

// business yang sedang dimasuki pemain (virtual world = id business)
stock GetPlayerBusinessIndex(playerid) {
  new interiorid = GetPlayerInterior(playerid), worldid = GetPlayerVirtualWorld(playerid);
  if(interiorid == 0 || worldid == 0) return -1;
  for(new i = 0; i < BusinessSlotLimit; i++) {
    if(!ValidBusinessIndex(i)) continue;
    if(Business[i][bid] == worldid && Business[i][binterior] == interiorid) return i;
  }
  return -1;
}

// business terdekat dari pemain, termasuk yang belum ada pemiliknya
stock GetNearbyBusinessIndex(playerid, Float:range = Business_DOOR_RANGE) {
  new nearest = -1, Float:nearestdistance = range, Float:distance;
  for(new i = 0; i < BusinessSlotLimit; i++) {
    if(!ValidBusinessIndex(i)) continue;
    distance = GetPlayerDistanceFromPoint(playerid, Business[i][bx], Business[i][by], Business[i][bz]);
    if(distance <= nearestdistance) {
      nearest = i;
      nearestdistance = distance;
    }
  }
  return nearest;
}

stock MasukKeBusiness(playerid, busindex) {
  if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid] || IsPlayerInAnyVehicle(playerid) || !IsPlayerExterior(playerid) || !ValidBusinessIndex(busindex)) return 0;

  if(Business[busindex][bownerid] == 0) {
    SendMessageError(playerid, "Business ini belum memiliki owner.");
    return 0;
  }

  new Float:x, Float:y, Float:z;
  if(!GetBusinessInteriorPosition(Business[busindex][binterior], x, y, z)) {
    SendMessageError(playerid, "Interior business belum tersedia.");
    return 0;
  }
  PindahPemainBusiness(playerid, Business[busindex][binterior], Business[busindex][bid], x, y, z);
  return 1;
}

stock KeluarDariBusiness(playerid, busindex) {
  if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid] || IsPlayerInAnyVehicle(playerid) || !ValidBusinessIndex(busindex)) return 0;
  if(GetPlayerInterior(playerid) != Business[busindex][binterior] || GetPlayerVirtualWorld(playerid) != Business[busindex][bid]) return 0;

  PindahPemainBusiness(playerid, 0, 0, Business[busindex][bx], Business[busindex][by], Business[busindex][bz]);
  return 1;
}

// dipanggil tombol F dan /enter
stock DeteksiPintuBusiness(playerid) {
  if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid] || IsPlayerInAnyVehicle(playerid)) return 0;

  // di luar: cari pintu masuk
  if(IsPlayerExterior(playerid)) {
    new index = GetNearbyBusinessIndex(playerid);
    if(index == -1) return 0;

    // business yang belum ada pemiliknya tidak bisa dimasuki, beri tahu cara membelinya
    if(Business[index][bownerid] == 0) {
      new msg[144], harga[32];
      FormatUang(Business[index][bprice], harga);
      format(msg, sizeof msg, "{00EBFF}[INFO]{FFFFFF} Business ini dijual seharga {55FF62}$%s{FFFFFF}. Gunakan /buybusiness untuk membelinya.", harga);
      SendClientMessage(playerid, 0xFFFFFFFF, msg);
      return 1;
    }
    return MasukKeBusiness(playerid, index);
  }

  // di dalam: harus dekat pintu keluar
  if(!DekatPintuKeluarBusiness(playerid)) return 0;
  return KeluarDariBusiness(playerid, GetPlayerBusinessIndex(playerid));
}

// dekat pintu business yang sudah ada pemiliknya (untuk tampilan tombol F)
stock DekatBusiness(playerid) {
  for(new i = 0; i < BusinessSlotLimit; i++) {
    if(!ValidBusinessIndex(i) || Business[i][bownerid] == 0) continue;
    if(IsPlayerInRangeOfPoint(playerid, Business_DOOR_RANGE, Business[i][bx], Business[i][by], Business[i][bz])) return 1;
  }
  return 0;
}

// dekat pintu keluar di dalam interior business
stock DekatPintuKeluarBusiness(playerid) {
  new busindex = GetPlayerBusinessIndex(playerid);
  if(busindex == -1) return 0;

  new Float:x, Float:y, Float:z;
  if(!GetBusinessInteriorPosition(Business[busindex][binterior], x, y, z)) return 0;
  return IsPlayerInRangeOfPoint(playerid, Business_DOOR_RANGE, x, y, z);
}
