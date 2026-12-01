// Kendaraan job. Daftar kendaraan dan titik spawnnya ada di JOB/DATA.pwn.

// kendaraan job di titik spawn tertentu
stock DaftarkanKendaraanJob(spawn, vehicleid) {
  BuatDataVehServer(vehicleid);
  VehServer[vehicleid][vsJob] = spawn;
  return 1;
}

// hapus kendaraan lama di titik spawn lalu kosongkan catatannya
stock HancurkanKendaraanJob(spawn) {
  new vehicleid = JobVehId[spawn];
  JobVehId[spawn] = INVALID_VEHICLE_ID;
  if(!IsValidVehicle(vehicleid)) return 0;
  ResetDataVehServer(vehicleid);
  DestroyVehicle(vehicleid);
  return 1;
}

stock SpawnKendaraanJob(spawn) {
  if(spawn < 0 || spawn >= sizeof(JobVehSpawn)) return INVALID_VEHICLE_ID;
  HancurkanKendaraanJob(spawn);

  new def = JobVehSpawn[spawn][jsDef];
  new vehicleid = CreateVehicle(JobVehDef[def][jvModel], JobVehSpawn[spawn][jsX], JobVehSpawn[spawn][jsY], JobVehSpawn[spawn][jsZ], JobVehSpawn[spawn][jsA], JobVehDef[def][jvColor1], JobVehDef[def][jvColor2], -1);
  if(vehicleid == INVALID_VEHICLE_ID) return INVALID_VEHICLE_ID;

  JobVehId[spawn] = vehicleid;
  DaftarkanKendaraanJob(spawn, vehicleid);
  // mesin mati dulu, pekerja menyalakannya sendiri
  SetVehicleEngineAndLock(vehicleid, false, false);
  return vehicleid;
}

// spawn ulang semua kendaraan job, yang sedang dikemudikan dilewati (dipanggil ResetJobVeh)
stock ResetKendaraanJob() {
  for(new i = 0; i < sizeof(JobVehSpawn); i++) {
    new vehicleid = JobVehId[i];
    if(IsValidVehicle(vehicleid) && GetVehicleDriver(vehicleid) != INVALID_PLAYER_ID) continue;
    SpawnKendaraanJob(i);
  }
  return 1;
}

// job yang dibutuhkan kendaraan ini, JOB_PENGANGGURAN jika bukan kendaraan job
stock GetJobKendaraan(vehicleid) {
  if(!IsJobVehicle(vehicleid)) return JOB_PENGANGGURAN;
  return JobVehDef[JobVehSpawn[VehServer[vehicleid][vsJob]][jsDef]][jvJob];
}

// kendaraan selain kendaraan job selalu boleh, kendaraan job hanya untuk pekerjanya
stock bool:BolehPakaiKendaraanJob(playerid, vehicleid) {
  if(!IsJobVehicle(vehicleid)) return true;
  return Pemain[playerid][pJob] == GetJobKendaraan(vehicleid);
}

stock TolakPakaiKendaraanJob(playerid, vehicleid) {
  new namajob[32], msg[96];
  GetJobName(GetJobKendaraan(vehicleid), namajob, sizeof namajob);
  format(msg, sizeof msg, "Kendaraan ini hanya bisa dipakai oleh %s!", namajob);
  return SendMessageError(playerid, msg);
}
