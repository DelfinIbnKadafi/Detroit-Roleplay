CMD:givemoney(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  new target, amount;
  if(sscanf(params, "ii", target, amount)) {
    SendClientMessage(playerid, -1, "Gunakan: /givemoney <playerid> <amount>");
    return 1;
  }
  if(!IsPlayerConnected(target)) {
    SendMessageError(playerid, "Player yang dituju sedang tidak online!");
    return 1;
  }
  if(!IsPlayerAccountReady(target)) return SendMessageError(playerid, "Player yang dituju belum login!");
  if(amount < 1 || amount > 100000000 || GetPlayerMoney(target) > 2147483647 - amount) {
    SendMessageError(playerid, "Jumlah uang tidak valid atau melebihi batas saldo!");
    return 1;
  }
  
  GivePlayerMoney(target, amount);
  SimpanDataPemain(target);
  SendMessageInfo(target, "Kamu sudah diberi uang oleh admin!");
  SendMessageInfo(playerid, "Berhasil memberi uang ke player.");
  return 1;
}

CMD:getmoney(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  new target, amount;
  if(sscanf(params, "ii", target, amount)) {
    SendClientMessage(playerid, -1, "Gunakan: /getmoney <playerid> <amount>");
    return 1;
  }
  if(!IsPlayerConnected(target)) {
    SendMessageError(playerid, "Player yang dituju sedang tidak online!");
    return 1;
  }
  if(amount <= 0 || amount > GetPlayerMoney(target)) {
    SendMessageError(playerid, "Jumlah uang harus positif dan tidak boleh melebihi saldo pemain!");
    return 1;
  }
  if(!IsPlayerAccountReady(target)) return SendMessageError(playerid, "Player yang dituju belum login!");
  GivePlayerMoney(target, -amount);
  SimpanDataPemain(target);
  SendMessageInfo(target, "Uang kamu sudah diambil oleh admin!");
  SendMessageInfo(playerid, "Berhasil mengambil uang player.");
  return 1;
}

CMD:getplayermoney(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  new target;
  if(sscanf(params, "i", target)) {
    SendClientMessage(playerid, -1, "Gunakan: /getplayermoney <playerid>");
    return 1;
  }
  if(!IsPlayerConnected(target)) {
    SendMessageError(playerid, "Player yang dituju sedang tidak online!");
    return 1;
  }
  new money = GetPlayerMoney(target);
  new str[256];
  format(str, sizeof(str), "Jumlah uang player tersebut adalah %d Rupiah", money);
  
  SendClientMessage(playerid, -1, str);
  return 1;
}

