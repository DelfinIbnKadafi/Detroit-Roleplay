// fuel kendaraan
new TimerKurangiFuelVeh[MAX_VEHICLES_SERVER];

Fungsi: KurangiFuelVeh(vehicleid) {
  if(vehicleid < 0 || vehicleid >= MAX_VEHICLES_SERVER) return 0;
  if(!IsValidVehicle(vehicleid) || !VehServer[vehicleid][vsMesin]) {
    KillTimer(TimerKurangiFuelVeh[vehicleid]);
    TimerKurangiFuelVeh[vehicleid] = 0;
    return 1;
  }

  // veh player
  foreach(new i : Player) {
    for(new j = 0; j < MAX_KENDARAAN; j++) {
      if(PVeh[i][j][vIdServer] == vehicleid) {
        if(PVeh[i][j][vFuel] > 0) {
          PVeh[i][j][vFuel] -= 1;
        }

        if(PVeh[i][j][vFuel] <= 0) {
          KillTimer(TimerKurangiFuelVeh[vehicleid]);
          TimerKurangiFuelVeh[vehicleid] = 0;
          SetVehicleEngineAndLock(vehicleid, false, IsKendaraanTerkunci(vehicleid));
        }
        return 1;
      }
    }
  }

  // veh job
  for(new i = 0; i < sizeof(JobVehSpawn); i++) {
    if(vehicleid == JobVehId[i]) {
      if(JobVehDef[JobVehSpawn[VehServer[vehicleid][vsJob]][jsDef]][jvFuel] > 0) {
        JobVehDef[JobVehSpawn[VehServer[vehicleid][vsJob]][jsDef]][jvFuel] -= 1;
      }

      if(JobVehDef[JobVehSpawn[VehServer[vehicleid][vsJob]][jsDef]][jvFuel] <= 0) {
        KillTimer(TimerKurangiFuelVeh[vehicleid]);
        TimerKurangiFuelVeh[vehicleid] = 0;
        SetVehicleEngineAndLock(vehicleid, false, IsKendaraanTerkunci(vehicleid));
      }
      return 1;
    }
  }

  // kalau bukan veh player atau veh apapun diatas, kill timer untuk membebaskan overload
  KillTimer(TimerKurangiFuelVeh[vehicleid]);
  TimerKurangiFuelVeh[vehicleid] = 0;
  return 1;
}