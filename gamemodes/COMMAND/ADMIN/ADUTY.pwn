CMD:aduty(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  if(AdminDuty[playerid] == true) {
    AdminDuty[playerid] = false;
    SendMessageInfo(playerid, "Kamu sudah off duty sebagai admin");
    SetPlayerColor(playerid, -1);
  }
  else {
    AdminDuty[playerid] = true;
    SendMessageInfo(playerid, "Kamu sudah on duty sebagai admin");
    SetPlayerColor(playerid, 0xFF0000FF);
  }
  return 1;
}

