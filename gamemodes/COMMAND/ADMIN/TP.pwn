CMD:tp(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  new Float:x, Float:y, Float:z;
  if(sscanf(params, "fff", x, y, z)) {
    SendClientMessage(playerid, -1, "Gunakan: /tp x y z");
    return 1;
  }
  if(!ValidWorldPosition(x, y, z)) return SendMessageError(playerid, "Koordinat tidak valid!");

  PindahkanPemain(playerid, x, y, z);

  return 1;
}

CMD:gotoplayer(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  new target;
  if(sscanf(params, "i", target)) {
    SendClientMessage(playerid, -1, "Gunakan: /gotoplayer <playerid>");
    return 1;
  }
  if(!IsPlayerConnected(target)) {
    SendMessageError(playerid, "Player yang dituju sedang tidak online!");
    return 1;
  }
  new Float:x, Float:y, Float:z;
  GetPlayerPos(target, x, y, z);
  if(!ValidWorldPosition(x + 2.0, y, z)) return SendMessageError(playerid, "Koordinat tidak valid!");
  SetPlayerInterior(playerid, GetPlayerInterior(target));
  SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(target));
  PindahkanPemain(playerid, x + 2.00, y, z);
  return 1;
}

CMD:getplayer(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  new target;
  if(sscanf(params, "i", target)) {
    SendClientMessage(playerid, -1, "Gunakan: /getplayer <playerid>");
    return 1;
  }
  if(!IsPlayerConnected(target)) {
    SendMessageError(playerid, "Player yang dituju sedang tidak online!");
    return 1;
  }
  new Float:x, Float:y, Float:z;
  GetPlayerPos(playerid, x, y, z);
  if(!ValidWorldPosition(x + 2.0, y, z)) return SendMessageError(playerid, "Koordinat tidak valid!");
  SetPlayerInterior(target, GetPlayerInterior(playerid));
  SetPlayerVirtualWorld(target, GetPlayerVirtualWorld(playerid));
  PindahkanPemain(target, x + 2.00, y, z);
  return 1;
}

