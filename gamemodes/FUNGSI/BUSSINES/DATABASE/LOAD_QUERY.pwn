Fungsi: LoadBusiness() {
    if(BusinessReady) return 1;

    new baris = cache_num_rows();
    for(new i = 0; i < baris; i++) {
        new index = GetFreeBusinessSlot(), bussid;
        if(index == -1) {
            printf("[Business] Batas %d business tercapai, sisa data tidak dimuat.", MAX_Business);
            break;
        }
        cache_get_value_name_int(i, "id", bussid);
        if(bussid <= 0 || GetBusinessIndex(bussid) != -1) continue;

        Business[index][bid] = bussid;
        cache_get_value_name_int(i, "ownerid", Business[index][bownerid]);
        cache_get_value_name_float(i, "posx", Business[index][bx]);
        cache_get_value_name_float(i, "posy", Business[index][by]);
        cache_get_value_name_float(i, "posz", Business[index][bz]);
        cache_get_value_name_int(i, "type", Business[index][btype]);
        cache_get_value_name_int(i, "stock", Business[index][bsisa]);
        cache_get_value_name(i, "name", Business[index][bnames], MAX_Business_NAME + 1);
        cache_get_value_name(i, "ownername", Business[index][bownername], MAX_PLAYER_NAME + 1);
        cache_get_value_name_int(i, "price", Business[index][bprice]);
        cache_get_value_name_int(i, "interior", Business[index][binterior]);
        cache_get_value_name_int(i, "pendapatan", Business[index][bpendapatan]);

        if(!ValidBusinessName(Business[index][bnames]) || !ValidBusinessPosition(Business[index][bx], Business[index][by], Business[index][bz]) || Business[index][bownerid] < 0 || Business[index][btype] < 0 || Business[index][btype] > 127 || Business[index][bsisa] < 0) {
            printf("[Business] Data business ID %d tidak valid, data tidak dimuat.", bussid);
            ResetBusinessSlot(index);
            continue;
        }
        new Float:interiorx, Float:interiory, Float:interiorz;
        if(!GetBusinessInteriorPosition(Business[index][binterior], interiorx, interiory, interiorz)) {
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
        printf("Berhasil meload Business id %d", bussid);
    }
    BusinessReady = true;
    printf("[Business] Berhasil memuat %d business dari database.", BusinessCount);

    MakeBusinessInteriorItem();

    return 1;
}

stock bool:ExecuteBusinessWrite(const query[], &affected, &insertid) {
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

