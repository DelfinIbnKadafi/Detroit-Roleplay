// data report
enum Reportdata {
  from,
  txt[1024]
}

new Report[30][Reportdata];

// data ask
enum Askdata {
  from,
  txt[1024]
}

new Ask[30][Askdata];

new bool:CanReport[MAX_PLAYERS] = false;
new bool:CanAsk[MAX_PLAYERS] = false;

// create ask/report
stock CreateReport(playerid, const text[]) {
  if(!CanReport[playerid]) return SendMessageError(playerid, "Kamu harus menunggu 3 menit untuk membuat laporan baru!");

  for(new i = 0; i < 30; i++) {
    if(IsPlayerConnected(Report[i][from])) continue;
    Report[i][from] = playerid;
    strcopy(Report[i][txt], text);
    return 1;
  }

  return SendMessageError(playerid, "Slot laporan sedang penuh, mohon tunggu hingga admin menjawab untuk membebaskan laporan lama!");
}

stock CreateAsk(playerid, const text[]) {
  if(!CanAsk[playerid]) return SendMessageError(playerid, "Kamu harus menunggu 3 menit untuk membuat pertanyaan baru!");

  for(new i = 0; i < 30; i++) {
    if(IsPlayerConnected(Ask[i][from])) continue;
    Ask[i][from] = playerid;
    strcopy(Ask[i][txt], text);
    return 1;
  }

  return SendMessageError(playerid, "Slot pertanyaan sedang penuh, mohon tunggu hingga admin menjawab untuk membebaskan pertanyaan lama!");
}