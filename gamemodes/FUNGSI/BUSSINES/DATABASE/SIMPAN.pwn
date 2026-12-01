// jalankan query tulis (insert/update/delete), false jika database error
stock bool:JalankanQueryBusiness(const query[], &affected = 0, &insertid = 0) {
  new Cache:result = mysql_query(g_SQL, query);
  new error = mysql_errno(g_SQL);
  if(error != 0 || !cache_is_valid(result)) {
    printf("[Business] Gagal menyimpan data ke database. (#%d)", error);
    if(cache_is_valid(result)) cache_delete(result);
    return false;
  }
  affected = cache_affected_rows();
  insertid = cache_insert_id();
  cache_delete(result);
  return true;
}

stock bool:BusinessExists(bussid) {
  new query[128];
  mysql_format(g_SQL, query, sizeof query, "SELECT id FROM bussines WHERE id = %d LIMIT 1", bussid);
  new Cache:result = mysql_query(g_SQL, query);
  new bool:exists = mysql_errno(g_SQL) == 0 && cache_is_valid(result) && cache_num_rows() == 1;
  if(cache_is_valid(result)) cache_delete(result);
  return exists;
}

// nama pemilik dari id akun, owner 0 berarti "None"
stock bool:GetBusinessOwnerName(ownerid, output[], size) {
  if(ownerid == 0) {
    format(output, size, "None");
    return true;
  }
  if(ownerid < 0) return false;

  new query[128];
  mysql_format(g_SQL, query, sizeof query, "SELECT nama FROM Pemain WHERE id = %d LIMIT 1", ownerid);
  new Cache:result = mysql_query(g_SQL, query);
  new bool:found = mysql_errno(g_SQL) == 0 && cache_is_valid(result) && cache_num_rows() == 1;
  if(found) cache_get_value_name(0, "nama", output, size);
  if(cache_is_valid(result)) cache_delete(result);
  return found;
}

// buat business baru, return index slot atau -1 jika gagal
stock CreateBusiness(const name[], type, Float:x, Float:y, Float:z) {
  if(!BusinessReady || !ValidBusinessName(name) || !ValidBusinessType(type) || !ValidWorldPosition(x, y, z)) return -1;
  new index = GetFreeBusinessSlot();
  if(index == -1) return -1;

  format(Business[index][bnames], MAX_Business_NAME + 1, "%s", name);
  format(Business[index][bownername], MAX_PLAYER_NAME + 1, "None");
  Business[index][bownerid] = 0;
  Business[index][btype] = type;
  Business[index][bsisa] = Business_DEFAULT_STOCK;
  Business[index][bx] = x;
  Business[index][by] = y;
  Business[index][bz] = z;
  Business[index][bprice] = Business_DEFAULT_PRICE;
  Business[index][binterior] = GetBusinessTypeInterior(type);

  // jangan insert ke database kalau pintu atau label gagal dibuat
  if(!MakeBusinessObject(index)) {
    ResetBusinessSlot(index);
    return -1;
  }

  new query[768], affected, insertid;
  mysql_format(g_SQL, query, sizeof query, "INSERT INTO bussines (name, ownerid, posx, posy, posz, type, stock, price, interior) VALUES ('%e', 0, %.6f, %.6f, %.6f, %d, %d, %d, %d)", name, x, y, z, type, Business_DEFAULT_STOCK, Business_DEFAULT_PRICE, Business[index][binterior]);
  if(!JalankanQueryBusiness(query, affected, insertid) || affected != 1 || insertid <= 0) {
    ResetBusinessSlot(index);
    return -1;
  }

  Business[index][bid] = insertid;
  ActivateBusinessSlot(index);
  UpdateBusinessObject(index);
  return index;
}

// simpan perubahan satu business. data lama tetap dipakai kalau query gagal
stock bool:SaveDataBusiness(index, const data[BusinessData]) {
  if(!ValidBusinessIndex(index) || data[bid] != Business[index][bid]) return false;
  if(!IsDataBusinessValid(data) || data[bprice] < 0) return false;
  new Float:x, Float:y, Float:z;
  if(!GetBusinessInteriorPosition(data[binterior], x, y, z)) return false;

  new query[1024], affected;
  mysql_format(g_SQL, query, sizeof query, "UPDATE bussines SET name = '%e', ownerid = %d, posx = %.6f, posy = %.6f, posz = %.6f, type = %d, stock = %d, price = %d, interior = %d, pendapatan = %d WHERE id = %d", data[bnames], data[bownerid], data[bx], data[by], data[bz], data[btype], data[bsisa], data[bprice], data[binterior], data[bpendapatan], data[bid]);
  if(!JalankanQueryBusiness(query, affected)) return false;
  if(affected == 0 && !BusinessExists(data[bid])) return false;

  // pemain di interior lama harus keluar sebelum interior business berubah
  if(data[binterior] != Business[index][binterior]) KeluarkanPemainDariBusiness(index);

  Business[index] = data;
  if(!UpdateBusinessObject(index)) printf("[Business] Data ID %d tersimpan, tetapi pintu atau text label gagal diperbarui.", data[bid]);
  return true;
}

stock bool:DeleteBusiness(index) {
  if(!ValidBusinessIndex(index) || BusinessEditor[index] != INVALID_PLAYER_ID) return false;

  new query[256], affected;
  mysql_format(g_SQL, query, sizeof query, "DELETE FROM bussines WHERE id = %d", Business[index][bid]);
  if(!JalankanQueryBusiness(query, affected) || affected != 1) return false;

  // pemain online di dalam business dipindah ke pintu luar supaya tidak terjebak
  KeluarkanPemainDariBusiness(index);

  // pemain offline yang terakhir tersimpan di dalam business ini juga dipindah ke pintu luar
  mysql_format(g_SQL, query, sizeof query, "UPDATE Pemain SET posx = %.6f, posy = %.6f, posz = %.6f, interior = 0, virtualworld = 0 WHERE virtualworld = %d AND interior = %d", Business[index][bx], Business[index][by], Business[index][bz], Business[index][bid], Business[index][binterior]);
  if(!JalankanQueryBusiness(query)) printf("[Business] Gagal memindahkan posisi tersimpan player dari business ID %d.", Business[index][bid]);

  ResetBusinessSlot(index);
  BusinessCount--;
  return true;
}
