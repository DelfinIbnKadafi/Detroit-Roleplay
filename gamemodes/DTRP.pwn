// main includes
#include <open.mp>
#include <sscanf2>
#include <streamer>
#include <easyDialog>
#include <a_mysql>
#include <strlib>
#include <samp_bcrypt>
#include <zcmd>
#include <foreach>

// local includes
#include "DATA/header"
#include "ASET/header"
#include "FUNGSI/header"
#include "JOB/header"
#include "COMMAND/DIALOG/header"
#include "COMMAND/header"

main(){}

Fungsi: StartToLoadAtm() {
    TimerLoadAtm = 0;
    mysql_tquery(g_SQL, "SELECT * FROM `atm`", "LoadAtm", "");
    return true;
}

public OnGameModeInit() 
{
    g_SQL = mysql_connect_file();
    if(g_SQL == MYSQL_INVALID_HANDLE || mysql_errno(g_SQL) != 0) 
    {
      printf("[MySQL] Telah terjadi kesalahan saat menghubungkan koneksi mysql. (#%d)", mysql_errno(g_SQL));
      SendRconCommand("exit");
      return 0;
    }

    printf("[MySQL] Koneksi mysql berhasil terhubung dengan baik.");
    mysql_set_charset("utf8mb4", g_SQL);
    
    new srvrver[64];
    format(srvrver, sizeof srvrver, "DTRP %s", SERVER_VERSION);
    SetGameModeText(srvrver);
    
    LoadMapping();
    LoadTextdraw();

    ResetJobVeh();

    // pikirkan secara logika
    // bagaimana caranya membuat sebuah sistem, jadi bakal ambil semua data dalam tabel tertentu di sebuah tabel
    // lalu mengambil data kedalam fungsi LoadAtm()
    
    // untuk meminimalisir gagal load object, berikan jeda waktu sekitar 5 detik saat server dijalankan baru load atm
    TimerLoadAtm = SetTimerEx("StartToLoadAtm", 5000, false, "");

    StartLoadBusiness();

    DisableInteriorEnterExits();
    ManualVehicleEngineAndLights();
    TimerDeadVehicle = SetTimerEx("JagaKendaraanMati", VEHICLE_HEALTH_CHECK_INTERVAL, true, "");
    
    ShowNameTags(true);
    
    return 1;
}

public OnGameModeExit()
{
  KillTimer(TimerDeadVehicle);
  KillTimer(TimerLoadAtm);
  UnloadBusiness();
  DestroyAllAtm();
  foreach(new playerid : Player) {
    if(!StatusLogin[playerid]) continue;
    SimpanDataPemain(playerid);
    SaveDataKendaraan(playerid);
  }
  if(g_SQL != MYSQL_INVALID_HANDLE) mysql_close(g_SQL);

  return 1;
}

// connect/disconnect
public OnPlayerConnect(playerid) 
{

    PlayAudioStreamForPlayer(playerid, "http://raw.githubusercontent.com/DelfinIbnKadafi/Detroit-Roleplay/main/assets/music_login-register.mp3");

    // mapping
    RemoveBuildCityHall(playerid);
    RemoveBuildHospital(playerid);
    ///////////////////////////

    PlayerSession[playerid]++;
    if(PlayerSession[playerid] <= 0) PlayerSession[playerid] = 1;
    ResetAtmEdit(playerid);
    ResetBusinessPlayer(playerid);
    idatmplayeruse[playerid] = -1;
    ResetDataPemain(playerid);
    for(new i = 0; i < 3; i++) {
      TextDrawShowForPlayer(playerid, LOGO_SERVER[i]);
    }
    
    StatusLogin[playerid] = false;

    PlayerDeath[playerid] = false;

    norek_atm_masukkan[playerid] = -1;

    CanReport[playerid] = true; CanAsk[playerid] = true;

    // reset data telpon
    PlayerCall[playerid][inCall] = false;
    PlayerCall[playerid][userTujuan] = -1;
    strcopy(PlayerCall[playerid][nomorTujuan], "");
    PlayerCall[playerid][answered] = false;

    SetPlayerColor(playerid, 0xFFFFFFFF);
    LoadPlayerTextdraw(playerid);
    GetPlayerName(playerid, Pemain[playerid][pNama], MAX_PLAYER_NAME + 1);
    SendMessageServer(playerid, "Selamat datang di server Detroit Roleplay.");
    SendMessageServer(playerid, "Akun kamu sedang kami proses");
    
    // cek akun player
    SetTimerEx("StartCekAkun", 4000, false, "i", playerid); // kasdih jeda 4 detik sebagai visualisasi dan untuk load lagu
    return 1;
}

public OnPlayerDisconnect(playerid, reason) 
{
  new bool:wasLoggedIn = StatusLogin[playerid];
  StatusLogin[playerid] = false;
  PlayerSession[playerid]++;
  TdPintuShown[playerid] = false;
  ResetBusinessPlayer(playerid);
  ResetAtmEdit(playerid);
  ResetJob(playerid);
  BatalkanStatusDown(playerid);
  idatmplayeruse[playerid] = -1;
  norek_atm_masukkan[playerid] = -1;

  StopAudioStreamForPlayer(playerid);

  if(PlayerCall[playerid][inCall]) ClosePlayerCall(playerid);

  KillTimer(TimerLapar[playerid]);
  KillTimer(TimerHaus[playerid]);
  KillTimer(TimerHBE[playerid]);
  KillTimer(TimerSpedo[playerid]);
  KillTimer(TimerUnMute[playerid]);
  KillTimer(TimerAutoSave[playerid]);
  BatalkanTimerMesin(playerid);
  DestroyAdminVehicles(playerid);

  if(wasLoggedIn) {
    SimpanDataPemain(playerid);
    SaveDataKendaraan(playerid);
    HancurkanKendaraanPlayer(playerid);
  }
  ResetDataPemain(playerid);
  return 1;
}
//////////////////////////////////////////////////////////////////////////

public OnPlayerRequestSpawn(playerid) 
{
  return 0;
}

public OnQueryError(errorid, const error[], const callback[], const query[], MySQL:handle)
{
  printf("[MySQL] %s (Public-Function: %s) (#%d)", error, callback, errorid);
  return 1;
}

public OnPlayerEnterCheckpoint(playerid) {
  DisablePlayerCheckpoint(playerid);
  SendMessageInfo(playerid, "Kamu telah mencapai tujuan.");
  return 1;
}