CMD:sethp(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  new target, amount;
  if(sscanf(params, "ii", target, amount)) {
    SendClientMessage(playerid, -1, "Gunakan: /sethp <playerid> <amount>");
    return 1;
  }
  if(!IsPlayerConnected(target)) {
    SendMessageError(playerid, "Player yang dituju sedang tidak online!");
    return 1;
  }
  new Float:fhp = float(amount);
  SetPlayerHealth(target, fhp);
  
  SendMessageInfo(target, "Nyawa kamu sudah diubah oleh admin.");
  SendMessageInfo(playerid, "Berhasil mengubah nyawa player.");
  return 1;
}

CMD:setarmour(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  new target, amount;
  if(sscanf(params, "ii", target, amount)) {
    SendClientMessage(playerid, -1, "Gunakan: /setarmour <playerid> <amount>");
    return 1;
  }
  if(!IsPlayerConnected(target)) {
    SendMessageError(playerid, "Player yang dituju sedang tidak online!");
    return 1;
  }
  new Float:farmour = float(amount);
  SetPlayerArmour(target, farmour);
  
  SendMessageInfo(target, "Armour kamu sudah diubah oleh admin.");
  SendMessageInfo(playerid, "Berhasil mengubah armour player.");
  return 1;
}

CMD:setskin(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }

  new targetid, skinid;
  if(sscanf(params, "ii", targetid, skinid)) return SendClientMessage(playerid, -1, "Gunakan: /setskin <targetid> <skinid>");

  if(!IsPlayerConnected(targetid) || !StatusLogin[targetid]) return SendMessageError(playerid, "Id sedang tidak online!");

  if(skinid < 0 || skinid > 299) return SendMessageError(playerid, "Skinid tidak valid!");

  SetPlayerSkin(targetid, skinid);
  SimpanDataPemain(targetid);

  return 1;
}

