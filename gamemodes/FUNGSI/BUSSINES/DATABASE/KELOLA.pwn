stock CreateBusiness(const name[], type, Float:x, Float:y, Float:z) {
    if(!BusinessReady || !ValidBusinessName(name) || type < 0 || type > 127 || !ValidBusinessPosition(x, y, z)) return -1;
    new index = GetFreeBusinessSlot();
    if(index == -1) return -1;

    format(Business[index][bnames], MAX_Business_NAME + 1, "%s", name);
    format(Business[index][bownername], MAX_PLAYER_NAME + 1, "None");
    Business[index][bownerid] = 0;
    Business[index][btype] = type;
    Business[index][bsisa] = 100;
    Business[index][bx] = x;
    Business[index][by] = y;
    Business[index][bz] = z;
    Business[index][bprice] = Business_DEFAULT_PRICE;

    // semua type business memakai interior sesuai GetBusinessTypeInterior
    Business[index][binterior] = GetBusinessTypeInterior(type);

    // Jangan insert jika pintu atau text label gagal dibuat
    if(!MakeBusinessObject(index)) {
        ResetBusinessSlot(index);
        return -1;
    }
    new query[768], affected, insertid;
    mysql_format(g_SQL, query, sizeof query, "INSERT INTO bussines (name, ownerid, posx, posy, posz, type, stock, price, interior) VALUES ('%e', 0, %.6f, %.6f, %.6f, %d, 100, %d, %d)", name, x, y, z, type, Business_DEFAULT_PRICE, Business[index][binterior]);
    if(!ExecuteBusinessWrite(query, affected, insertid) || affected != 1 || insertid <= 0) {
        ResetBusinessSlot(index);
        return -1;
    }
    Business[index][bid] = insertid;
    ActivateBusinessSlot(index);
    UpdateBusinessObject(index);
    return index;
}

stock bool:SaveDataBusiness(index, const data[BusinessData]) {
    if(!ValidBusinessIndex(index) || data[bid] != Business[index][bid]) return false;
    if(!ValidBusinessName(data[bnames]) || !ValidBusinessPosition(data[bx], data[by], data[bz]) || data[bownerid] < 0 || data[btype] < 0 || data[btype] > 127 || data[bsisa] < 0 || data[bprice] < 0) return false;
    new Float:interiorx, Float:interiory, Float:interiorz;
    if(!GetBusinessInteriorPosition(data[binterior], interiorx, interiory, interiorz)) return false;

    new query[1024], affected, insertid;
    mysql_format(g_SQL, query, sizeof query, "UPDATE bussines SET name = '%e', ownerid = %d, posx = %.6f, posy = %.6f, posz = %.6f, type = %d, stock = %d, price = %d, interior = %d, pendapatan= %d WHERE id = %d", data[bnames], data[bownerid], data[bx], data[by], data[bz], data[btype], data[bsisa], data[bprice], data[binterior], data[bpendapatan], data[bid]);
    if(!ExecuteBusinessWrite(query, affected, insertid)) return false;
    if(affected == 0 && !BusinessExists(data[bid])) return false;

    // Player yang sedang berada di interior lama harus dikeluarkan sebelum interior business berubah
    if(data[binterior] != Business[index][binterior]) KeluarkanPemainDariBusiness(index);

    // Data lama tetap dipakai jika query gagal
    Business[index] = data;
    if(!UpdateBusinessObject(index)) printf("[Business] Data ID %d tersimpan, tetapi pintu atau text label gagal diperbarui.", data[bid]);
    return true;
}

stock bool:SimpanPenarikanBusiness(playerid, bussindex, jumlah) {
    if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid] || !ValidBusinessIndex(bussindex) || Pemain[playerid][pId] <= 0 || jumlah <= 0) return false;
    if(Business[bussindex][bownerid] != Pemain[playerid][pId]) return false;

    new uang = GetPlayerMoney(playerid), pendapatan = Business[bussindex][bpendapatan];
    if(pendapatan < jumlah || uang > cellmax - jumlah) return false;
    if(!SimpanDataPemain(playerid)) return false;

    new query[512];
    mysql_format(g_SQL, query, sizeof query, "UPDATE Pemain AS p JOIN bussines AS b ON b.id = %d SET p.uang = %d, b.pendapatan = %d WHERE p.id = %d AND p.uang = %d AND b.ownerid = p.id AND b.pendapatan = %d", Business[bussindex][bid], uang + jumlah, pendapatan - jumlah, Pemain[playerid][pId], uang, pendapatan);
    new Cache:result = mysql_query(g_SQL, query);
    new bool:saved = mysql_errno(g_SQL) == 0 && cache_is_valid(result) && cache_affected_rows() == 2;
    if(cache_is_valid(result)) cache_delete(result);
    if(!saved) return false;

    Business[bussindex][bpendapatan] = pendapatan - jumlah;
    if(!UpdateBusinessObject(bussindex)) printf("[Business] Pendapatan ID %d tersimpan, tetapi label gagal diperbarui.", Business[bussindex][bid]);
    return true;
}

stock bool:DeleteBusiness(index) {
    if(!ValidBusinessIndex(index) || BusinessEditor[index] != INVALID_PLAYER_ID) return false;
    new query[256], affected, insertid;
    mysql_format(g_SQL, query, sizeof query, "DELETE FROM bussines WHERE id = %d", Business[index][bid]);
    if(!ExecuteBusinessWrite(query, affected, insertid) || affected != 1) return false;

    // Player online di dalam business dipindahkan ke pintu luar agar tidak terjebak tanpa pintu keluar
    KeluarkanPemainDariBusiness(index);

    // Player offline yang terakhir tersimpan di dalam business ini juga dipindahkan ke pintu luar
    mysql_format(g_SQL, query, sizeof query, "UPDATE Pemain SET posx = %.6f, posy = %.6f, posz = %.6f, interior = 0, virtualworld = 0 WHERE virtualworld = %d AND interior = %d", Business[index][bx], Business[index][by], Business[index][bz], Business[index][bid], Business[index][binterior]);
    if(!ExecuteBusinessWrite(query, affected, insertid)) printf("[Business] Gagal memindahkan posisi tersimpan player dari business ID %d.", Business[index][bid]);

    ResetBusinessSlot(index);
    BusinessCount--;
    return true;
}

