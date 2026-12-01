// ambil semua business beserta nama pemiliknya
stock StartLoadBusiness() {
  mysql_tquery(g_SQL, "SELECT b.*, COALESCE(p.nama, CASE WHEN b.ownerid = 0 THEN 'None' ELSE 'Unknown' END) AS ownername FROM bussines b LEFT JOIN Pemain p ON p.id = b.ownerid ORDER BY b.id", "LoadBusiness");
  return 1;
}

// baca satu baris hasil query ke slot, false jika datanya tidak valid
stock bool:BacaBusinessRow(row, index) {
  new bussid;
  cache_get_value_name_int(row, "id", bussid);
  if(bussid <= 0 || GetBusinessIndex(bussid) != -1) return false;

  Business[index][bid] = bussid;
  cache_get_value_name_int(row, "ownerid", Business[index][bownerid]);
  cache_get_value_name_float(row, "posx", Business[index][bx]);
  cache_get_value_name_float(row, "posy", Business[index][by]);
  cache_get_value_name_float(row, "posz", Business[index][bz]);
  cache_get_value_name_int(row, "type", Business[index][btype]);
  cache_get_value_name_int(row, "stock", Business[index][bsisa]);
  cache_get_value_name(row, "name", Business[index][bnames], MAX_Business_NAME + 1);
  cache_get_value_name(row, "ownername", Business[index][bownername], MAX_PLAYER_NAME + 1);
  cache_get_value_name_int(row, "price", Business[index][bprice]);
  cache_get_value_name_int(row, "interior", Business[index][binterior]);
  cache_get_value_name_int(row, "pendapatan", Business[index][bpendapatan]);
  return true;
}

// cek isi data setelah dibaca dari database
stock bool:IsDataBusinessValid(const data[BusinessData]) {
  if(!ValidBusinessName(data[bnames])) return false;
  if(!ValidWorldPosition(data[bx], data[by], data[bz])) return false;
  if(data[bownerid] < 0 || data[bsisa] < 0) return false;
  return ValidBusinessType(data[btype]);
}

Fungsi:LoadBusiness() {
  if(BusinessReady) return 1;

  new baris = cache_num_rows();
  for(new i = 0; i < baris; i++) {
    new index = GetFreeBusinessSlot();
    if(index == -1) {
      printf("[Business] Batas %d business tercapai, sisa data tidak dimuat.", MAX_Business);
      break;
    }
    if(!BacaBusinessRow(i, index)) {
      ResetBusinessSlot(index);
      continue;
    }

    new bussid = Business[index][bid];
    if(!IsDataBusinessValid(Business[index])) {
      printf("[Business] Data business ID %d tidak valid, data tidak dimuat.", bussid);
      ResetBusinessSlot(index);
      continue;
    }

    // interior di database tidak dikenal, samakan dengan interior tipenya
    new Float:x, Float:y, Float:z;
    if(!GetBusinessInteriorPosition(Business[index][binterior], x, y, z)) {
      Business[index][binterior] = GetBusinessTypeInterior(Business[index][btype]);
      new fixquery[96];
      mysql_format(g_SQL, fixquery, sizeof fixquery, "UPDATE bussines SET interior = %d WHERE id = %d", Business[index][binterior], bussid);
      mysql_tquery(g_SQL, fixquery);
      printf("[Business] Interior business ID %d diperbaiki menjadi %d.", bussid, Business[index][binterior]);
    }

    if(!MakeBusinessObject(index)) {
      printf("[Business] Gagal membuat pintu atau text label business ID %d.", bussid);
      ResetBusinessSlot(index);
      continue;
    }
    ActivateBusinessSlot(index);
  }
  BusinessReady = true;
  printf("[Business] Berhasil memuat %d business dari database.", BusinessCount);

  MakeBusinessInteriorItem();
  return 1;
}
