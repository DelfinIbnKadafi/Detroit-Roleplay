///////////////////////////////////////////////////////////

// mencari indeks business berdasarkan ID business
stock GetBusinessIndex(bussid) {
    if(bussid <= 0) return -1;
    for(new i = 0; i < BusinessSlotLimit; i++) {
        if(ValidBusinessIndex(i) && Business[i][bid] == bussid) return i;
    }
    return -1;
}

// mencari slot kosong untuk business baru
stock GetFreeBusinessSlot() {
    for(new i = 0; i < MAX_Business; i++) {
        if(!Business[i][bactive]) return i;
    }
    return -1;
}

// menentukan interior berdasarkan tipe business
stock GetBusinessTypeInterior(type) {

    switch(type) {
        case 0: return 17; // market
        case 1: return 9; // fast food
    }
    
    // jika busisness type tidak valid, berikan default
    return Business_DEFAULT_INTERIOR;
}

// memeriksa apakah nama business valid
stock bool:ValidBusinessName(const name[]) {
    new length = strlen(name), bool:hasLetter;
    if(length < 1 || length > MAX_Business_NAME) return false;
    for(new i = 0; i < length; i++) {
        if(name[i] < ' ' || name[i] == '{' || name[i] == '}' || name[i] == 127) return false;
        if(name[i] > ' ') hasLetter = true;
    }
    return hasLetter;
}

// memeriksa apakah nilai business berupa angka bulat nonnegatif yang valid
stock bool:ValidBusinessNumber(const value[]) {
    return ValidUnsignedInteger(value);
}

// memeriksa apakah koordinat business berada di posisi dunia yang valid
stock bool:ValidBusinessPosition(Float:x, Float:y, Float:z) {
    return ValidWorldPosition(x, y, z);
}

// mengambil nama tipe business ke dalam output
stock GetBusinessTypeName(type, output[], size) {
    if(type == 0) format(output, size, "Market");
    else if(type == 1) format(output, size, "Fast Food");
    else format(output, size, "Unknown (Type : %d)", type);
    return 1;
}

// menyusun teks informasi business untuk ditampilkan
stock GetBusinessText(index, output[], size) {
    new types[32];
    GetBusinessTypeName(Business[index][btype], types, sizeof types);
    if(Business[index][bownerid] != 0) {
        format(output, size, "[%d]\n%s\nOwner : %s\nType : %s\nStock : %d", Business[index][bid], Business[index][bnames], Business[index][bownername], types, Business[index][bsisa]);
        return 1;
    }
    new moneysss[128];
    FormatUang(Business[index][bprice], moneysss);
    format(output, size, "[%d]\n%s $%s\n/buybusiness\nOwner : %s\nType : %s\nStock : %d", Business[index][bid], Business[index][bnames], moneysss, Business[index][bownername], types, Business[index][bsisa]);

    return 1;
}

