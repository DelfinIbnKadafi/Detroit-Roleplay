// pengaturan business
#define MAX_Business 1000
#define MAX_Business_PLAYER 3
#define MAX_Business_NAME 128
#define Business_PER_PAGE 10
#define Business_PICKUP_MODEL 19132
#define Business_DEFAULT_PRICE 45000000
#define Business_DEFAULT_STOCK 100
#define Business_DEFAULT_INTERIOR 17
#define Business_MAX_TYPE 127
#define Business_DOOR_RANGE 2.0
#define Business_BUY_RANGE 1.0
#define Business_EDIT_RANGE 20.0

enum BusinessData {
  bool:bactive,
  bid,
  bnames[MAX_Business_NAME + 1],
  STREAMER_TAG_PICKUP:bpickup,
  STREAMER_TAG_3D_TEXT_LABEL:blabel,
  bownerid,
  bownername[MAX_PLAYER_NAME + 1],
  Float:bx,
  Float:by,
  Float:bz,
  btype,
  bsisa,
  bprice,
  binterior,
  bpendapatan
};

new Business[MAX_Business][BusinessData];
new BusinessCount;
// index tertinggi yang terpakai + 1, supaya loop tidak selalu memeriksa semua slot
new BusinessSlotLimit;
new bool:BusinessReady;

// edit posisi pintu oleh admin
new BusinessEditor[MAX_Business] = {INVALID_PLAYER_ID, ...};
new PlayerEditBusiness[MAX_PLAYERS] = {-1, ...};
new STREAMER_TAG_OBJECT:PlayerBusinessObject[MAX_PLAYERS];

// pilihan dialog pemain, isinya id business (bukan index)
new PlayerPilihBusiness[MAX_PLAYERS];
new PlayerDeleteBusiness[MAX_PLAYERS];
new PlayerNamaBusiness[MAX_PLAYERS];
new bool:PlayerNamaPaksa[MAX_PLAYERS];

// halaman /businesslist
new PlayerBusinessListPage[MAX_PLAYERS];
new PlayerBusinessListPages[MAX_PLAYERS];
