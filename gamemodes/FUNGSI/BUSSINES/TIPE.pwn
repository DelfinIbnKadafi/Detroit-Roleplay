// Daftar tipe business. Nomor baris = nilai kolom type di database.
// Tipe baru: tambah satu baris di BusinessType, lalu isi menu belinya di BusinessItem.

// efek item yang dijual di business
#define BIZEFEK_PONSEL 1
#define BIZEFEK_KUOTA 2
#define BIZEFEK_GPS 3
#define BIZEFEK_LAPAR 4
#define BIZEFEK_HAUS 5

enum BusinessTypeData {
  btNama[24],
  btInterior,
  Float:btKeluarX,
  Float:btKeluarY,
  Float:btKeluarZ,
  Float:btBeliX,
  Float:btBeliY,
  Float:btBeliZ
};

new const BusinessType[][BusinessTypeData] = {
  // 0 = market
  {"Market", 17, -25.7220, -187.8216, 1003.5469, -29.06, -184.81, 1003.54},
  // 1 = fast food
  {"Fast Food", 9, 364.75, -11.50, 1001.8516, 369.45, -6.38, 1001.85}
};

enum BusinessItemData {
  biTipe,
  biNama[24],
  biHarga,
  biEfek,
  biJumlah
};

// menu beli. biTipe = nomor baris di BusinessType, biJumlah = besar efeknya
new const BusinessItem[][BusinessItemData] = {
  {0, "Ponsel Pintar", 300000, BIZEFEK_PONSEL, 0},
  {0, "Kuota Internet 5gb", 20000, BIZEFEK_KUOTA, 5},
  {0, "GPS", 90000, BIZEFEK_GPS, 0},
  {1, "Burger", 30000, BIZEFEK_LAPAR, 20},
  {1, "Pizza", 40000, BIZEFEK_LAPAR, 30},
  {1, "Cola", 15000, BIZEFEK_HAUS, 20}
};

stock bool:IsBusinessTypeKnown(type) {
  return type >= 0 && type < sizeof(BusinessType);
}

// tipe yang tidak dikenal memakai interior default
stock GetBusinessTypeInterior(type) {
  if(!IsBusinessTypeKnown(type)) return Business_DEFAULT_INTERIOR;
  return BusinessType[type][btInterior];
}

stock GetBusinessTypeName(type, output[], size) {
  if(IsBusinessTypeKnown(type)) format(output, size, "%s", BusinessType[type][btNama]);
  else format(output, size, "Unknown (Type : %d)", type);
  return 1;
}

// cari baris tipe dari id interior, -1 jika tidak ada
stock GetBusinessRowByInterior(interiorid) {
  for(new i = 0; i < sizeof(BusinessType); i++) {
    if(BusinessType[i][btInterior] == interiorid) return i;
  }
  return -1;
}

// titik pintu keluar di dalam interior
stock GetBusinessInteriorPosition(interiorid, &Float:x, &Float:y, &Float:z) {
  x = 0.0;
  y = 0.0;
  z = 0.0;
  new row = GetBusinessRowByInterior(interiorid);
  if(row == -1) return 0;
  x = BusinessType[row][btKeluarX];
  y = BusinessType[row][btKeluarY];
  z = BusinessType[row][btKeluarZ];
  return 1;
}

// titik beli di dalam interior
stock GetBusinessBuyPosition(interiorid, &Float:x, &Float:y, &Float:z) {
  x = 0.0;
  y = 0.0;
  z = 0.0;
  new row = GetBusinessRowByInterior(interiorid);
  if(row == -1) return 0;
  x = BusinessType[row][btBeliX];
  y = BusinessType[row][btBeliY];
  z = BusinessType[row][btBeliZ];
  return 1;
}

// pickup pintu keluar, titik beli, dan label di tiap interior
stock MakeBusinessInteriorItem() {
  new Float:x, Float:y, Float:z;
  for(new i = 0; i < sizeof(BusinessType); i++) {
    new interiorid = BusinessType[i][btInterior];
    GetBusinessInteriorPosition(interiorid, x, y, z);
    CreateDynamicPickup(19132, 1, x, y, z, -1, interiorid, -1, 50.0);
    GetBusinessBuyPosition(interiorid, x, y, z);
    CreateDynamicPickup(1274, 1, x, y, z, -1, interiorid, -1, 50.0);
    CreateDynamic3DTextLabel("{ffff00}/buy {ffffff}atau gunakan {00ff40}ALT", 0xFFFFFFFF, x, y, z + 0.5, 3.0);
  }
  return 1;
}

// jumlah item yang dijual di tipe tertentu
stock GetBusinessItemCount(row) {
  new total;
  for(new i = 0; i < sizeof(BusinessItem); i++) {
    if(BusinessItem[i][biTipe] == row) total++;
  }
  return total;
}

// index BusinessItem untuk urutan ke-nth (mulai 0) milik tipe tertentu, -1 jika tidak ada
stock GetBusinessItemIndex(row, nth) {
  new urutan;
  for(new i = 0; i < sizeof(BusinessItem); i++) {
    if(BusinessItem[i][biTipe] != row) continue;
    if(urutan == nth) return i;
    urutan++;
  }
  return -1;
}

// isi dialog menu beli: satu baris per item
stock GetBusinessItemList(row, output[], size) {
  new line[64], harga[32];
  output[0] = '\0';
  for(new i = 0; i < sizeof(BusinessItem); i++) {
    if(BusinessItem[i][biTipe] != row) continue;
    FormatUang(BusinessItem[i][biHarga], harga);
    format(line, sizeof line, "%s $%s", BusinessItem[i][biNama], harga);
    if(output[0] != '\0') strcat(output, "\n", size);
    strcat(output, line, size);
  }
  return 1;
}
