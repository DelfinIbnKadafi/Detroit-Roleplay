// slot business aktif dan punya id database
stock bool:ValidBusinessIndex(index) {
  return index >= 0 && index < MAX_Business && Business[index][bactive] && Business[index][bid] > 0;
}

// business aktif dan dimiliki pemain ini
stock bool:IsBusinessOwnedByPlayer(playerid, index) {
  if(Pemain[playerid][pId] <= 0) return false;
  return ValidBusinessIndex(index) && Business[index][bownerid] == Pemain[playerid][pId];
}

// cari index dari id business
stock GetBusinessIndex(bussid) {
  if(bussid <= 0) return -1;
  for(new i = 0; i < BusinessSlotLimit; i++) {
    if(ValidBusinessIndex(i) && Business[i][bid] == bussid) return i;
  }
  return -1;
}

stock GetFreeBusinessSlot() {
  for(new i = 0; i < MAX_Business; i++) {
    if(!Business[i][bactive]) return i;
  }
  return -1;
}

stock bool:ValidBusinessType(type) {
  return type >= 0 && type <= Business_MAX_TYPE;
}

// nama minimal satu huruf, tanpa karakter kontrol dan kode warna
stock bool:ValidBusinessName(const name[]) {
  new length = strlen(name), bool:hasLetter;
  if(length < 1 || length > MAX_Business_NAME) return false;
  for(new i = 0; i < length; i++) {
    if(name[i] < ' ' || name[i] == '{' || name[i] == '}' || name[i] == 127) return false;
    if(name[i] > ' ') hasLetter = true;
  }
  return hasLetter;
}

// teks di atas pickup business
stock GetBusinessText(index, output[], size) {
  new types[32];
  GetBusinessTypeName(Business[index][btype], types, sizeof types);
  if(Business[index][bownerid] != 0) {
    format(output, size, "[%d]\n%s\nOwner : %s\nType : %s\nStock : %d", Business[index][bid], Business[index][bnames], Business[index][bownername], types, Business[index][bsisa]);
    return 1;
  }
  new harga[128];
  FormatUang(Business[index][bprice], harga);
  format(output, size, "[%d]\n%s $%s\n/buybusiness\nOwner : %s\nType : %s\nStock : %d", Business[index][bid], Business[index][bnames], harga, Business[index][bownername], types, Business[index][bsisa]);
  return 1;
}
