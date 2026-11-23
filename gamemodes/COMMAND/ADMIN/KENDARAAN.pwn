CMD:spawnaveh(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  new vehhhid, color;
  if(sscanf(params, "ii", vehhhid, color)) {
    SendClientMessage(playerid, -1, "Gunakan: /spawnaveh <vehid> <color>");
    return 1;
  }
  new Float:x, Float:y, Float:z, Float:a;
  GetPlayerPos(playerid, x, y, z);
  GetPlayerFacingAngle(playerid, a);

  if(!ValidWorldPosition(x + 3.0, y, z)) return SendMessageError(playerid, "Koordinat tidak valid!");
  if(!IsSupportedVehicleModel(vehhhid) || color < 0 || color > 255) {
    SendMessageError(playerid, "Model kendaraan atau warna tidak valid!");
    return 1;
  }

  new vehicleid = CreateVehicle(vehhhid, x + 3.00, y, z, a, color, color, -1, false);
  if(vehicleid == INVALID_VEHICLE_ID) {
    SendMessageError(playerid, "Kendaraan gagal di-spawn. Batas kendaraan server mungkin tercapai.");
    return 1;
  }
  DaftarkanKendaraanAdmin(playerid, vehicleid);
  SetVehicleVirtualWorld(vehicleid, GetPlayerVirtualWorld(playerid));
  LinkVehicleToInterior(vehicleid, GetPlayerInterior(playerid));
  SetVehicleParamsEx(vehicleid, true, false, false, false, false, false, false);
  SendMessageInfo(playerid, "Berhasil spawn veh");
  return 1;
}

CMD:destroyaveh(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  DestroyAdminVehicles(playerid);
  SendMessageInfo(playerid, "Semua kendaraan admin milikmu telah dihancurkan.");
  return 1;
}

CMD:giveveh(playerid, params[]) {
  if(Admin[playerid] < 2) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  new target, model, color;
  if(sscanf(params, "iii", target, model, color)) {
    SendClientMessage(playerid, -1, "Gunakan: /giveveh <playerid> <modelid> <colorid>");
    return 1;
  }

  if(!IsPlayerConnected(target)) {
    SendMessageError(playerid, "Player yang dituju sedang tidak online!");
    return 1;
  }
  if(!IsSupportedVehicleModel(model) || color < 0 || color > 255) {
    SendMessageError(playerid, "Model kendaraan atau warna tidak valid!");
    return 1;
  }
  if(BerikanKendaraan(target, model, color) == 0) {
    SendMessageError(playerid, "Kendaraan gagal diberikan. Periksa login player, data kendaraan, batas kendaraan, atau database.");
    return 1;
  }
  else {
    SendMessageInfo(playerid, "Berhasil memberi kendaraan ke player");
    SendMessageInfo(target, "Admin telah memberikan kendaraan kepadamu.");
  }
  
  return 1;
}



CMD:repairplayerveh(playerid, params[]) {

  if(Admin[playerid] < 1) return SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");

  new targetveh;
  if(sscanf(params, "i", targetveh)) return SendClientMessage(playerid, -1, "Gunakan: /repairveh <idveh>");

  // cek who have this vehicle
  foreach(new i : Player) {
    for(new j = 0; j < PVehInfo[i][viJumlah]; j++) {
      if(PVeh[i][j][vId] == targetveh) {
        // check if the vehicle is spawned or n
        if(!IsValidVehicle(PVeh[i][j][vIdServer])) return SendMessageError(playerid, "Kendaraan tersebut tidak di spawn!");

        // then check if the vehicle is really dead
        if(PVeh[i][j][vDeath] == 0) return SendMessageError(playerid, "Kendaraan tersebut tidaklah mati total!");

        if(RepairKendaraanPlayer(PVeh[i][j][vIdServer]) == false) return SendMessageError(playerid, "Gagal memperbaiki kendaraan player");

        SendMessageInfo(playerid, "Berhasil memperbaiki kendaraan");

        return 1;
      }
    }
  }

  SendMessageError(playerid, "Tidak dapat menemukan kendaraan atau id kendaraan tidak valid, gunakan id yang ada di /myveh");

  return 1;
}

CMD:respawnjobveh(playerid, params[]) {
  if(Admin[playerid] < 1) return SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
  ResetJobVeh();
  return 1;
}

// another veh
CMD:jetpack(playerid, params[]) {
  if(Admin[playerid] < 1) {
    SendMessageError(playerid, "Kamu tidak memiliki akses untuk menggunakan command ini!");
    return 1;
  }
  
  SetPlayerSpecialAction(playerid, SPECIAL_ACTION_USEJETPACK);
  return 1;
}

