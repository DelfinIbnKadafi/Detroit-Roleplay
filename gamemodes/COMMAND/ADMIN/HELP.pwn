CMD:ahelp(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  
  Dialog_Show(playerid, DL_AHELP, DIALOG_STYLE_LIST, "Admin Command Help", "/aduty\n/listask\n/listreport/tp\n/sethp\n/setarmour\n/setskin\n/gotoplayer\n/getplayer\n/givemoney\n/getmoney\n/getplayermoney\n/spawnaveh\n/destroyaveh\n/jetpack\n/giveveh\n/createatm\n/editatm\n/revive\n/createbusiness\n/editbusiness\n/deletebusiness\n/gotobusiness\n/BUSSINESlist\n/cancelbusinessedit\n/closebusinesslist\n/repairplayerveh\n/respawnjobveh", "keluar", " ");
  
  return 1;
}

