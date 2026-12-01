// tambah kendaraan baru ke pemain (/giveveh)
stock BerikanKendaraan(playerid, model, color) {
  if(!IsPlayerAccountReady(playerid) || !PVehInfo[playerid][viDimuat]) return 0;
  if(PVehInfo[playerid][viJumlah] >= MAX_KENDARAAN) return 0;
  if(!IsSupportedVehicleModel(model) || color < 0 || color > 255) return 0;
  SaveDataKendaraan(playerid);

  new Float:x, Float:y, Float:z;
  GetPlayerPos(playerid, x, y, z);
  if(!ValidWorldPosition(x + 2.0, y, z)) return 0;

  new query[512];
  mysql_format(g_SQL, query, sizeof(query), "INSERT INTO Kendaraan (pid, model, color1, color2, fuel, x, y, z) VALUES ('%d', '%d', '%d', '%d', '%d', '%.4f', '%.4f', '%.4f')", Pemain[playerid][pId], model, color, color, 100, x + 2, y, z);
  new Cache:result = mysql_query(g_SQL, query);
  new bool:saved = mysql_errno(g_SQL) == 0 && cache_is_valid(result) && cache_affected_rows() == 1;
  new databaseid;
  if(saved) databaseid = cache_insert_id();
  if(cache_is_valid(result)) cache_delete(result);
  if(!saved || databaseid <= 0) return 0;

  new slot = PVehInfo[playerid][viJumlah]++;
  static const empty[DataVeh];
  PVeh[playerid][slot] = empty;
  PVeh[playerid][slot][vId] = databaseid;
  PVeh[playerid][slot][vModel] = model;
  PVeh[playerid][slot][vColor1] = color;
  PVeh[playerid][slot][vColor2] = color;
  PVeh[playerid][slot][vFuel] = 100;
  PVeh[playerid][slot][vHealth] = VEHICLE_MAX_HEALTH;
  PVeh[playerid][slot][vX] = x + 2.0;
  PVeh[playerid][slot][vY] = y;
  PVeh[playerid][slot][vZ] = z;
  PVeh[playerid][slot][vIdServer] = INVALID_VEHICLE_ID;
  return 1;
}
