CMD:revive(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  new targetid;
  if(sscanf(params, "i", targetid)) {
    SendClientMessage(playerid, -1, "Gunakan: /revive <targetid>");
    return 1;
  }

  if(!IsPlayerConnected(targetid)) {
    return SendMessageError(playerid, "Player tersebut tidak online!");
  }
  if(!IsPlayerAccountReady(targetid)) return SendMessageError(playerid, "Player yang dituju belum login!");

  if(!PlayerDeath[targetid]) {
    return SendMessageError(playerid, "Target tersebut sedang tidak injure.");
  }

  new Float:x, Float:y, Float:z;

  GetPlayerPos(targetid, x, y, z);

  if(!RevivePlayer(targetid, x, y, z)) return SendMessageError(playerid, "Player gagal direvive!");

  SendMessageInfo(targetid, "Admin telah merevive kamu!");

  return 1;
}

