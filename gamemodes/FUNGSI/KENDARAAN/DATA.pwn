// pengaturan kendaraan
#define MAX_VEHICLES_SERVER MAX_VEHICLES
#define MAX_KENDARAAN 5
#define VEHICLE_MAX_HEALTH 1000.0
#define VEHICLE_CRITICAL_HEALTH 300.0
#define VEHICLE_HEALTH_CHECK_INTERVAL 100
#define DEAD_VEHICLE_HEALTH 999999.0
#define ENGINE_SWITCH_TIME 2000
#define MOTOR_MATI_REDAM 0.75
#define VEH_KOSONG (-1) // nilai awal pemilik/slot/admin/job di VehServer (artinya: tidak ada)

// tipe kendaraan, lihat GetTipeKendaraan di FUNGSI/KENDARAAN/TIPE.pwn
#define VEHTIPE_LAIN 0 // kendaraan yang tidak terdaftar sebagai tipe apa pun
#define VEHTIPE_PLAYER 1 // kendaraan milik pemain
#define VEHTIPE_ADMIN 2 // kendaraan yang dibuat admin (/spawnaveh)
#define VEHTIPE_JOB 3 // kendaraan job, daftarnya ada di JOB/DATA.pwn

// satu baris = satu kendaraan milik pemain
enum DataVeh {
  vId,  // kolom vid, ID unik di database
  vModel,
  vColor1,
  vColor2,
  vPlate[17],
  Float:vHealth,
  Float:vX,
  Float:vY,
  Float:vZ,
  Float:vAngel,
  vFuel,
  vKunci, // 0 = terbuka, 1 = terkunci
  vDeath, // 0 = hidup, 1 = mati total
  VEHICLE_PANEL_STATUS:vPanels,
  VEHICLE_DOOR_STATUS:vDoors,
  VEHICLE_LIGHT_STATUS:vLights,
  VEHICLE_TYRE_STATUS:vTyres,
  vWorld,
  vInterior,
  vIdServer // ID kendaraan di server (INVALID_VEHICLE_ID jika belum di-spawn)
};

enum DataVehInfo {
  viJumlah,  // jumlah kendaraan yang dimiliki
  viPilihan,  // slot yang dipilih di dialog /myveh
  bool:viDimuat,  // true jika data kendaraan sudah selesai dimuat dari database
  viTimerMesin   // timer menghidupkan / mematikan mesin
};

// catatan tiap kendaraan di server, diisi saat kendaraan dibuat
enum DataVehServer {
  vsPemilik, // playerid pemilik, VEH_KOSONG jika bukan kendaraan pemain
  vsSlot,  // slot milik pemilik, VEH_KOSONG jika bukan kendaraan pemain
  bool:vsMesin,   // true jika mesin sedang menyala
  vsGenerasi,   // bertambah setiap kendaraan dibuat, untuk membatalkan callback timer lama
  vsAdmin,   // playerid admin yang membuat kendaraan, VEH_KOSONG jika bukan kendaraan admin
  vsJob   // index titik spawn di JobVehSpawn, VEH_KOSONG jika bukan kendaraan job
};

new PVeh[MAX_PLAYERS][MAX_KENDARAAN][DataVeh];
new PVehInfo[MAX_PLAYERS][DataVehInfo];
new VehServer[MAX_VEHICLES_SERVER][DataVehServer] = {{VEH_KOSONG, VEH_KOSONG, false, 0, VEH_KOSONG, VEH_KOSONG}, ...};
new TimerDeadVehicle;
