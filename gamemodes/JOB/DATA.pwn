// Data pekerjaan. Urutan id harus sama dengan daftar nama di GetJobName.
#define JOB_PENGANGGURAN 0
#define JOB_PIZZA 1
#define JOB_KURIR 2
#define JOB_PENAMBANG 3
#define JOB_PEMOTONG_KAYU 4
#define JOB_MEKANIK 5

stock GetJobName(idjob, dest[], size = sizeof(dest)) {
  new const jobname[][] = {
    "Pengangguran",
    "Pengantar Pizza",
    "Kurir Paket",
    "Penambang",
    "Pemotong Kayu",
    "Mekanik"
  };

  if(idjob < 0 || idjob >= sizeof(jobname)) {
    format(dest, size, "Tidak Ada");
    return 0;
  }

  format(dest, size, "%s", jobname[idjob]);
  return 1;
}

// Kendaraan job.
// Cara menambah kendaraan job baru:
// 1. tambah baris di JobVehDef (job, model, warna 1, warna 2, bensin) dan beri nama JOBVEH_xxx
// 2. tambah satu baris di JobVehSpawn untuk tiap titik spawn (index JobVehDef, x, y, z, sudut)
// Selebihnya otomatis: spawn, respawn lewat /respawnjobveh, mesin manual, bensin, dan hanya pekerja job itu yang bisa naik.

enum JobVehData {
  jvJob,
  jvModel,
  jvColor1,
  jvColor2,
  jvFuel
};

enum JobVehSpawnData {
  jsDef,
  Float:jsX,
  Float:jsY,
  Float:jsZ,
  Float:jsA
};

#define JOBVEH_PIZZA 0

new const JobVehDef[][JobVehData] = {
  // JOBVEH_PIZZA
  {JOB_PIZZA, 448, 3, 5, 100}
};

new const JobVehSpawn[][JobVehSpawnData] = {
  {JOBVEH_PIZZA, 2097.5, -1793.9, 13.4, 88.7},
  {JOBVEH_PIZZA, 2097.5, -1795.4, 13.4, 88.7},
  {JOBVEH_PIZZA, 2097.5, -1796.9, 13.4, 88.7},
  {JOBVEH_PIZZA, 2097.5, -1798.4, 13.4, 88.7},
  {JOBVEH_PIZZA, 2097.5, -1799.9, 13.4, 88.7}
};

// id kendaraan yang sedang aktif di tiap titik spawn
new JobVehId[sizeof(JobVehSpawn)] = {INVALID_VEHICLE_ID, ...};
