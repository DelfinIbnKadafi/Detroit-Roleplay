// cek level admin, kirim pesan error jika kurang
stock bool:CekAdminKendaraan(playerid, level) {
  if(Admin[playerid] >= level) return true;
  SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
  return false;
}

CMD:spawnaveh(playerid, params[]) {
  if(!CekAdminKendaraan(playerid, 1)) return 1;

  new model, color;
  if(sscanf(params, "ii", model, color)) return SendClientMessage(playerid, -1, "Gunakan: /spawnaveh <vehid> <color>");

  new Float:x, Float:y, Float:z, Float:a;
  GetPlayerPos(playerid, x, y, z);
  GetPlayerFacingAngle(playerid, a);

  if(!ValidWorldPosition(x + 3.0, y, z)) return SendMessageError(playerid, "Koordinat tidak valid!");
  if(!IsSupportedVehicleModel(model) || color < 0 || color > 255) return SendMessageError(playerid, "Model kendaraan atau warna tidak valid!");

  new vehicleid = CreateVehicle(model, x + 3.00, y, z, a, color, color, -1, false);
  if(vehicleid == INVALID_VEHICLE_ID) return SendMessageError(playerid, "Kendaraan gagal di-spawn. Batas kendaraan server mungkin tercapai.");

  DaftarkanKendaraanAdmin(playerid, vehicleid);
  SetVehicleVirtualWorld(vehicleid, GetPlayerVirtualWorld(playerid));
  LinkVehicleToInterior(vehicleid, GetPlayerInterior(playerid));
  SetVehicleParamsEx(vehicleid, true, false, false, false, false, false, false);
  SendMessageInfo(playerid, "Berhasil spawn veh");
  return 1;
}

CMD:destroyaveh(playerid, params[]) {
  if(!CekAdminKendaraan(playerid, 1)) return 1;
  DestroyAdminVehicles(playerid);
  SendMessageInfo(playerid, "Semua kendaraan admin milikmu telah dihancurkan.");
  return 1;
}

CMD:giveveh(playerid, params[]) {
  if(!CekAdminKendaraan(playerid, 2)) return 1;

  new target, model, color;
  if(sscanf(params, "iii", target, model, color)) return SendClientMessage(playerid, -1, "Gunakan: /giveveh <playerid> <modelid> <colorid>");
  if(!IsPlayerConnected(target)) return SendMessageError(playerid, "Player yang dituju sedang tidak online!");
  if(!IsSupportedVehicleModel(model) || color < 0 || color > 255) return SendMessageError(playerid, "Model kendaraan atau warna tidak valid!");
  if(!BerikanKendaraan(target, model, color)) return SendMessageError(playerid, "Kendaraan gagal diberikan. Periksa login player, data kendaraan, batas kendaraan, atau database.");

  SendMessageInfo(playerid, "Berhasil memberi kendaraan ke player");
  SendMessageInfo(target, "Admin telah memberikan kendaraan kepadamu.");
  return 1;
}

CMD:repairplayerveh(playerid, params[]) {
  if(!CekAdminKendaraan(playerid, 1)) return 1;

  new targetveh;
  if(sscanf(params, "i", targetveh)) return SendClientMessage(playerid, -1, "Gunakan: /repairplayerveh <idveh>");

  // cari pemilik kendaraan dengan id database ini
  foreach(new i : Player) {
    for(new j = 0; j < PVehInfo[i][viJumlah]; j++) {
      if(PVeh[i][j][vId] != targetveh) continue;

      if(!IsValidVehicle(PVeh[i][j][vIdServer])) return SendMessageError(playerid, "Kendaraan tersebut tidak di spawn!");
      if(PVeh[i][j][vDeath] == 0) return SendMessageError(playerid, "Kendaraan tersebut tidaklah mati total!");
      if(!RepairKendaraanPlayer(PVeh[i][j][vIdServer])) return SendMessageError(playerid, "Gagal memperbaiki kendaraan player");

      return SendMessageInfo(playerid, "Berhasil memperbaiki kendaraan");
    }
  }
  return SendMessageError(playerid, "Tidak dapat menemukan kendaraan atau id kendaraan tidak valid, gunakan id yang ada di /myveh");
}

CMD:respawnjobveh(playerid, params[]) {
  if(!CekAdminKendaraan(playerid, 1)) return 1;
  ResetJobVeh();
  return 1;
}

// bukan kendaraan, hanya ikut di file ini
CMD:jetpack(playerid, params[]) {
  if(!CekAdminKendaraan(playerid, 1)) return 1;
  SetPlayerSpecialAction(playerid, SPECIAL_ACTION_USEJETPACK);
  return 1;
}
