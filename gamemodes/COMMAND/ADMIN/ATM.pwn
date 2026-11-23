CMD:createatm(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  if(!AtmReady) return SendMessageError(playerid, "Data ATM belum selesai dimuat.");
  if(!IsBusinessExterior(playerid)) return SendMessageError(playerid, "ATM hanya bisa dibuat di luar bangunan pada virtual world 0.");

  new Float:x, Float:y, Float:z, Float:a;
  GetPlayerPos(playerid, x, y, z);
  GetPlayerFacingAngle(playerid, a);
  if(!CreateAtm(x, y, z, a)) {
    SendMessageError(playerid, "ATM gagal dibuat. Periksa batas object atau text label.");
    return 1;
  }
  SendMessageInfo(playerid, "Berhasil membuat atm.");

  return 1;
}

CMD:editatm(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }

  new atm_id;
  if(sscanf(params, "i", atm_id)) {
    SendClientMessage(playerid, -1, "Gunakan: /editatm <atmid>");
    return 1;
  }

  if(!EditAtm(playerid, atm_id)) {
    SendMessageError(playerid, "ATM tidak ditemukan atau gagal dimulai untuk diedit.");
  }
  return 1;
}

