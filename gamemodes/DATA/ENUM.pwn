
enum LoginStep {
  LOGIN_LOADING,
  LOGIN_CODE,
  LOGIN_CREATE_PASSWORD,
  LOGIN_HASHING,
  LOGIN_REGISTER,
  LOGIN_SAVING,
  LOGIN_PASSWORD,
  LOGIN_VERIFYING,
  LOGIN_LOAD_DATA,
  LOGIN_FINISHED
}

new LoginStep:PlayerLoginStep[MAX_PLAYERS];

// Data player
enum DATA_PEMAIN 
{
  pNama[MAX_PLAYER_NAME + 1],
  pId,
  pVerified,
  pKode,
  pPassword[BCRYPT_HASH_LENGTH],
  pGender,
  pSkin,
  pLevel,
  Float:pDarah,
  Float:pArmor,
  pUang,
  pBank,
  pNorek,
  pPhone,
  pPhoneStatus,
  pNohp[17],
  Float:pKuota,
  pKtp,
  pDateBirth[65],
  pJob,
  pHaus,
  pLapar,
  pGps
};

enum POSISI_PLAYER 
{
  Float:pX,
  Float:pY,
  Float:pZ,
  Float:pAngle,
  pInt,
  pVW
};

new Pemain[MAX_PLAYERS][DATA_PEMAIN];
new PosisiPemain[MAX_PLAYERS][POSISI_PLAYER];




// telepon
enum CallData {
  bool:inCall,
  nomorTujuan[17],
  userTujuan,
  bool:answered
}

new PlayerCall[MAX_PLAYERS][CallData];