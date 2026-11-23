Fungsi: LoadAtm() {
    if(AtmReady) return 1;
    new baris = cache_num_rows();
    for(new i = 0; i < baris && atmcount < MAX_ATM; i++) {
        new index = atmcount;
        cache_get_value_name_int(i, "id", atm[index][id]);
        cache_get_value_name_float(i, "posx", atm[index][posx]);
        cache_get_value_name_float(i, "posy", atm[index][posy]);
        cache_get_value_name_float(i, "posz", atm[index][posz]);
        cache_get_value_name_float(i, "angle", atm[index][angle]);
        cache_get_value_name_int(i, "cadangan", atm[index][cadangan]);
        if(atm[index][id] <= 0 || GetAtmIndex(atm[index][id]) != -1 || !ValidWorldPosition(atm[index][posx], atm[index][posy], atm[index][posz]) || !(atm[index][angle] >= -36000.0 && atm[index][angle] <= 36000.0) || atm[index][cadangan] < 0) {
            ResetAtmSlot(index);
            continue;
        }
        atm[index][object] = CreateDynamicObject(19324, atm[index][posx], atm[index][posy], atm[index][posz], 0.0, 0.0, atm[index][angle], 0, 0, -1);

        if(!IsValidDynamicObject(atm[index][object]) || !CreateAtmLabel(index)) {
            printf("[ATM] Gagal membuat object atau 3D text label untuk ATM ID %d.", atm[index][id]);
            ResetAtmSlot(index);
            continue;
        }
        atmcount++;
    }
    AtmReady = true;
    printf("[ATM] Berhasil memuat %d ATM dari database.", atmcount);
    return 1;
}

stock bool:ExecuteAtmWrite(const query[], &insertid, &affected) {
    new Cache:result = mysql_query(g_SQL, query);
    new bool:success = mysql_errno(g_SQL) == 0 && cache_is_valid(result);
    if(success) {
        insertid = cache_insert_id();
        affected = cache_affected_rows();
    }
    if(cache_is_valid(result)) cache_delete(result);
    return success;
}

stock bool:SimpanTransaksiAtm(playerid, index, jumlah, bool:deposit) {
    if(!CanUseAtm(playerid) || index != idatmplayeruse[playerid] || jumlah <= 0 || Pemain[playerid][pId] <= 0) return false;
    new uang = GetPlayerMoney(playerid), bank = Pemain[playerid][pBank], cadanganAtm = atm[index][cadangan];
    if(deposit) {
        if(uang < jumlah || bank > cellmax - jumlah || cadanganAtm > cellmax - jumlah) return false;
    }
    else if(bank < jumlah || cadanganAtm < jumlah || uang > cellmax - jumlah) return false;
    if(!SimpanDataPemain(playerid)) return false;

    new query[512], insertid, affected;
    new uangBaru = deposit ? uang - jumlah : uang + jumlah;
    new bankBaru = deposit ? bank + jumlah : bank - jumlah;
    new cadanganBaru = deposit ? cadanganAtm + jumlah : cadanganAtm - jumlah;
    // Saldo pemain dan cadangan ATM berubah bersama, bukan disimpan terpisah
    mysql_format(g_SQL, query, sizeof query, "UPDATE Pemain AS p JOIN atm AS a ON a.id = %d SET p.uang = %d, p.bank = %d, a.cadangan = %d WHERE p.id = %d AND p.uang = %d AND p.bank = %d AND a.cadangan = %d", atm[index][id], uangBaru, bankBaru, cadanganBaru, Pemain[playerid][pId], uang, bank, cadanganAtm);
    return ExecuteAtmWrite(query, insertid, affected) && affected == 2;
}

Fungsi: CreateAtm(Float:x, Float:y, Float:z, Float:a) {
    if(!AtmReady || atmcount >= MAX_ATM || !ValidWorldPosition(x + 2.0, y, z) || !(a >= -36000.0 && a <= 36000.0)) return 0;
    new index = atmcount;
    ResetAtmSlot(index);
    atm[index][posx] = x + 2.0;
    atm[index][posy] = y;
    atm[index][posz] = z;
    atm[index][angle] = a;
    atm[index][cadangan] = 1000000;
    atm[index][object] = CreateDynamicObject(19324, atm[index][posx], y, z, 0.0, 0.0, a, 0, 0, -1);
    if(!IsValidDynamicObject(atm[index][object]) || !CreateAtmLabel(index)) {
        ResetAtmSlot(index);
        return 0;
    }
    new query[512], insertid, affected;
    mysql_format(g_SQL, query, sizeof query, "INSERT INTO atm (posx, posy, posz, angle, cadangan) VALUES (%.6f, %.6f, %.6f, %.6f, %d)", atm[index][posx], y, z, a, atm[index][cadangan]);
    if(!ExecuteAtmWrite(query, insertid, affected) || affected != 1 || insertid <= 0) {
        ResetAtmSlot(index);
        return 0;
    }
    atm[index][id] = insertid;
    atmcount++;
    EditTextAtm(index);

    // lakukan hal yang sama untuk debug atm
    printf("[ATM-DEBUG] ID %d | object=%d | valid=%d | pos=%.2f, %.2f, %.2f", atm[index][id], atm[index][object], IsValidDynamicObject(atm[index][object]), atm[index][posx], atm[index][posy], atm[index][posz]);
    return 1;
}

Fungsi: SaveDataAtm(index) {
    if(index < 0 || index >= atmcount) return 0;
    new query[512], insertid, affected;
    mysql_format(g_SQL, query, sizeof query, "UPDATE atm SET posx = %.6f, posy = %.6f, posz = %.6f, angle = %.6f, cadangan = %d WHERE id = %d", atm[index][posx], atm[index][posy], atm[index][posz], atm[index][angle], atm[index][cadangan], atm[index][id]);
    if(!ExecuteAtmWrite(query, insertid, affected)) return 0;
    if(affected == 0) {
        mysql_format(g_SQL, query, sizeof query, "SELECT id FROM atm WHERE id = %d LIMIT 1", atm[index][id]);
        new Cache:result = mysql_query(g_SQL, query);
        new bool:exists = mysql_errno(g_SQL) == 0 && cache_is_valid(result) && cache_num_rows() == 1;
        if(cache_is_valid(result)) cache_delete(result);
        return exists;
    }
    return 1;
}

