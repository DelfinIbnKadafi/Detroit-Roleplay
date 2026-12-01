stock ShowHelpDialog(playerid) {
  Dialog_Show(playerid, DL_HELP_MAIN, DIALOG_STYLE_LIST, ""E_DETROIT"Detroit "E_WHITE"Roleplay - Help", "Roleplay Command\nBasic Command\nVehicle Command\nBusiness Command\nPhone Command\nJob Commands", "Pilih", "Batal");
  
  return 1;
}

Dialog:DL_HELP(playerid, response, listitem, const inputtext[]) {
  if(!response) return 1;
  
  ShowHelpDialog(playerid);
  return 1;
}

Dialog:DL_HELP_MAIN(playerid, response, listitem, const inputtext[]) {
  if(!response) return 1;
  
  switch(listitem) {
    case 0: {
      Dialog_Show(playerid, DL_HELP, DIALOG_STYLE_LIST, ""E_DETROIT"Detroit "E_WHITE"Roleplay - Roleplay Command", "/s\n/l\n/do\n/me", "Kembali", " ");
    }
    case 1: {
      Dialog_Show(playerid, DL_HELP, DIALOG_STYLE_LIST, ""E_DETROIT"Detroit "E_WHITE"Roleplay - Basic Command", "/pay\n/help\n/stats\n/enter\n/balkot\n/atm\n/death\n/koordinat\n/gps\n/ask\n/report", "Kembali", " ");
    }
    case 2: {
      Dialog_Show(playerid, DL_HELP, DIALOG_STYLE_LIST, ""E_DETROIT"Detroit "E_WHITE"Roleplay - Vehicle Command", "/myveh\n/en\n/lockveh", "Kembali", " ");
    }
    case 3: {
      Dialog_Show(playerid, DL_HELP, DIALOG_STYLE_LIST, ""E_DETROIT"Detroit "E_WHITE"Roleplay - Business Command", "/buybusiness\n/mybus", "Kembali", " ");
    }
    case 4: {
      Dialog_Show(playerid, DL_HELP, DIALOG_STYLE_LIST, ""E_DETROIT"Detroit "E_WHITE"Roleplay - Phone Command", "/togphone\n/call\n/phone\n/answer\n/reject\n/stopcall", "Kembali", " ");
    }
    case 5: {
      Dialog_Show(playerid, DL_HELP, DIALOG_STYLE_LIST, ""E_DETROIT"Detroit "E_WHITE"Roleplay - Job Command", "/getjob\n/resignjob", "Kembali", " ");
    }
  }
  return 1;
}
