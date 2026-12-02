// data report

enum Reportdata {
  from,
  txt[1024]
}

new Report[30][Reportdata];
new bool:StillReport[30];

// data ask
enum Askdata {
  from,
  txt[1024]
}

new Ask[30][Askdata];
new bool:StillAsk[30];

new bool:CanReport[MAX_PLAYERS] = {true, ...};
new bool:CanAsk[MAX_PLAYERS] = {true, ...};

//////////////////////////////////////////////////////////////
// dialog data

new ListItemAsk[MAX_PLAYERS][30];
new ListItemReport[MAX_PLAYERS][30];

new ListItemAskCount[MAX_PLAYERS];
new ListItemReportCount[MAX_PLAYERS];

new SelectedAsk[MAX_PLAYERS];
new SelectedReport[MAX_PLAYERS];

//////////////////////////////////////////////////////////////
// reset can ask/report

Fungsi: ResetCanAsk(playerid) {
  CanAsk[playerid] = true;
  return 1;
}

Fungsi: ResetCanReport(playerid) {
  CanReport[playerid] = true;
  return 1;
}

//////////////////////////////////////////////////////////////
// create ask/report

stock CreateReport(playerid, const text[]) {
  if(!CanReport[playerid]) return SendMessageError(playerid, "Kamu harus menunggu 3 menit untuk membuat laporan baru!");
  for(new i = 0; i < 30; i++) {
    if(StillReport[i]) continue;
    Report[i][from] = playerid;
    strcopy(Report[i][txt], text);
    CanReport[playerid] = false;
    StillReport[i] = true;
    SetTimerEx("ResetCanReport", 180000, false, "d", playerid);
    return 1;
  }
  return SendMessageError(playerid, "Slot laporan sedang penuh, mohon tunggu hingga admin menjawab untuk membebaskan laporan lama!");
}

stock CreateAsk(playerid, const text[]) {
  if(!CanAsk[playerid]) return SendMessageError(playerid, "Kamu harus menunggu 3 menit untuk membuat pertanyaan baru!");
  for(new i = 0; i < 30; i++) {
    if(StillAsk[i]) continue;
    Ask[i][from] = playerid;
    strcopy(Ask[i][txt], text);
    CanAsk[playerid] = false;
    StillAsk[i] = true;
    SetTimerEx("ResetCanAsk", 180000, false, "d", playerid);
    return 1;
  }
  return SendMessageError(playerid, "Slot pertanyaan sedang penuh, mohon tunggu hingga admin menjawab untuk membebaskan pertanyaan lama!");
}

//////////////////////////////////////////////////////////////////////
// check ask and answer

stock ListAsk(playerid) {
  static msg[4096];
  static row[1200];

  strcopy(msg, "Name\tPertanyaan");
  ListItemAskCount[playerid] = 0;

  for(new i = 0; i < 30; i++) {
    if(!StillAsk[i]) continue;

    new pname[MAX_PLAYER_NAME];

    if(IsPlayerConnected(Ask[i][from])) GetPlayerName(Ask[i][from], pname, sizeof pname);
    else strcopy(pname, "Unknown");

    format(row, sizeof row, "\n%s\t%s", pname, Ask[i][txt]);
    strcat(msg, row, sizeof msg);

    ListItemAsk[playerid][ListItemAskCount[playerid]] = i;
    ListItemAskCount[playerid]++;
  }

  if(!ListItemAskCount[playerid]) return SendMessageError(playerid, "Tidak ada pertanyaan yang tersedia!");

  return Dialog_Show(playerid, DL_LIST_ASK, DIALOG_STYLE_TABLIST_HEADERS, "Ask List", msg, "Jawab", "Keluar");
}

CMD:listask(playerid, params[]) {
  if(Admin[playerid] < 1) return SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
  return ListAsk(playerid);
}

Dialog:DL_LIST_ASK(playerid, response, listitem, const inputtext[]) {
  if(!response) return 1;
  if(listitem < 0 || listitem >= ListItemAskCount[playerid]) return 1;

  new i = ListItemAsk[playerid][listitem];

  if(i < 0 || i >= 30 || !StillAsk[i]) return SendMessageError(playerid, "Pertanyaan ini sudah tidak tersedia!");

  new pname[MAX_PLAYER_NAME];

  if(IsPlayerConnected(Ask[i][from])) GetPlayerName(Ask[i][from], pname, sizeof pname);
  else strcopy(pname, "Unknown");

  SelectedAsk[playerid] = i;

  return Dialog_Show(playerid, DL_ANSWER_ASK, DIALOG_STYLE_INPUT, pname, Ask[i][txt], "Kirim", "Batal");
}

Dialog:DL_ANSWER_ASK(playerid, response, listitem, const inputtext[]) {
  if(!response) return 1;

  new i = SelectedAsk[playerid];

  if(i < 0 || i >= 30 || !StillAsk[i]) return SendMessageError(playerid, "Pertanyaan ini sudah tidak tersedia!");

  if(!strlen(inputtext)) return SendMessageError(playerid, "Jawaban tidak boleh kosong!");

  new targetid = Ask[i][from];
  new adminname[MAX_PLAYER_NAME];
  new msg[1024];

  GetPlayerName(playerid, adminname, sizeof adminname);

  if(targetid >= 0 && targetid < MAX_PLAYERS && IsPlayerConnected(targetid)) {
    format(msg, sizeof msg, "[ASK] Admin %s menjawab pertanyaan kamu: %s", adminname, inputtext);
    SendClientMessage(targetid, -1, msg);
  }

  SendMessageError(playerid, "Kamu berhasil menjawab pertanyaan!");

  StillAsk[i] = false;
  Ask[i][from] = INVALID_PLAYER_ID;
  Ask[i][txt][0] = EOS;

  SelectedAsk[playerid] = -1;
  return 1;
}

//////////////////////////////////////////////////////////////////////
// check report and answer

stock ListReport(playerid) {
  static msg[4096];
  static row[1200];

  strcopy(msg, "Name\tLaporan");
  ListItemReportCount[playerid] = 0;

  for(new i = 0; i < 30; i++) {
    if(!StillReport[i]) continue;
    new pname[MAX_PLAYER_NAME];

    if(IsPlayerConnected(Report[i][from])) GetPlayerName(Report[i][from], pname, sizeof pname);
    else strcopy(pname, "Unknown");

    format(row, sizeof row, "\n%s\t%s", pname, Report[i][txt]);
    strcat(msg, row, sizeof msg);

    ListItemReport[playerid][ListItemReportCount[playerid]] = i;
    ListItemReportCount[playerid]++;
  }

  if(!ListItemReportCount[playerid]) return SendMessageError(playerid, "Tidak ada laporan yang tersedia!");

  return Dialog_Show(playerid, DL_LIST_REPORT, DIALOG_STYLE_TABLIST_HEADERS, "Report List", msg, "Jawab", "Keluar");
}

CMD:listreport(playerid, params[]) {
  if(Admin[playerid] < 1) return SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
  return ListReport(playerid);
}

Dialog:DL_LIST_REPORT(playerid, response, listitem, const inputtext[]) {
  if(!response) return 1;

  if(listitem < 0 || listitem >= ListItemReportCount[playerid]) return 1;

  new i = ListItemReport[playerid][listitem];

  if(i < 0 || i >= 30 || !StillReport[i]) return SendMessageError(playerid, "Laporan ini sudah tidak tersedia!");

  new pname[MAX_PLAYER_NAME];

  if(IsPlayerConnected(Report[i][from])) GetPlayerName(Report[i][from], pname, sizeof pname);
  else strcopy(pname, "Unknown");

  SelectedReport[playerid] = i;

  return Dialog_Show(playerid, DL_ANSWER_REPORT, DIALOG_STYLE_INPUT, pname, Report[i][txt], "Kirim", "Batal");
}

Dialog:DL_ANSWER_REPORT(playerid, response, listitem, const inputtext[]) {
  if(!response) return 1;

  new i = SelectedReport[playerid];

  if(i < 0 || i >= 30 || !StillReport[i]) return SendMessageError(playerid, "Laporan ini sudah tidak tersedia!");

  if(!strlen(inputtext)) return SendMessageError(playerid, "Jawaban tidak boleh kosong!");

  new targetid = Report[i][from];
  new adminname[MAX_PLAYER_NAME];
  new msg[1024];

  GetPlayerName(playerid, adminname, sizeof adminname);

  if(targetid >= 0 && targetid < MAX_PLAYERS && IsPlayerConnected(targetid)) {
    format(msg, sizeof msg, "[REPORT] Admin %s menjawab laporan kamu: %s", adminname, inputtext);
    SendClientMessage(targetid, -1, msg);
  }

  SendMessageServer(playerid, "Kamu berhasil menjawab laporan!");

  StillReport[i] = false;
  Report[i][from] = INVALID_PLAYER_ID;
  Report[i][txt][0] = EOS;

  SelectedReport[playerid] = -1;
  return 1;
}
