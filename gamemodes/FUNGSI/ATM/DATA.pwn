enum atmdata {
    STREAMER_TAG_OBJECT:object,
    STREAMER_TAG_3D_TEXT_LABEL:label,
    id,
    Float:posx,
    Float:posy,
    Float:posz,
    Float:angle,
    cadangan
}

#define MAX_ATM 1000
new atm[MAX_ATM][atmdata];
new atmcount;
new bool:AtmReady;
new AtmEditor[MAX_ATM] = {INVALID_PLAYER_ID, ...};

enum atmedited {
    STREAMER_TAG_OBJECT:objid,
    edit_atm_id,
    bool:active
}
new playereditatm[MAX_PLAYERS][atmedited];
new idatmplayeruse[MAX_PLAYERS] = {-1, ...}; // id is atm[the_id]

