// buy business
Dialog:BUY_MARKET(playerid, response, listitem, const inputtext[]) {
    if(!response) return 1;

    new price;
    new itemname[64];
    new businessid = GetPlayerBusinessIndex(playerid);
    
    switch(listitem) {
        case 0: {
            price = 300000;
            format(itemname, sizeof itemname, "Ponsel Pintar");
        }
        case 1: {
            price = 20000;
            format(itemname, sizeof itemname, "Kuota Internet 5gb");
        }
        case 2: {
            price = 90000;
            format(itemname, sizeof itemname, "GPS");
        }
    }

    if(businessid == -1 || Business[businessid][binterior] != 17 || !IsPlayerInBuyPoint(playerid, businessid)) return SendMessageError(playerid, "Kamu harus berada di titik beli business Market!");
    if(GetPlayerMoney(playerid) < price) return SendMessageError(playerid, "Uangmu tidak cukup!");
    if(Business[businessid][bsisa] < 1) return SendMessageError(playerid, "Business ini sudah kehabisan stock!");

    if(!CompleteBusinessPurchase(playerid, businessid, price)) return SendMessageError(playerid, "Pembelian gagal diproses. Uangmu tidak berkurang, silakan coba lagi.");

    if(listitem == 0) {
        Pemain[playerid][pPhone] = 1;
        new noint = random(900000) + 100000;
        new nostr[16];
        format(nostr, sizeof nostr, "%d", noint);
        strcopy(Pemain[playerid][pNohp], nostr);
    }
    else if(listitem == 1) {
        Pemain[playerid][pKuota] += 5.0;
    }
    else if(listitem == 2) {
        Pemain[playerid][pGps] = 1;
    }

    new msg[144], moneysss[32];
    FormatUang(price, moneysss);
    format(msg, sizeof msg, "{00EBFF}[INFO]{FFFFFF} Kamu membeli %s seharga {55FF62}$%s{FFFFFF}.", itemname, moneysss);
    SendClientMessage(playerid, 0xFFFFFFFF, msg);

    return 1;
}

Dialog:BUY_FASTFOOD(playerid, response, listitem, const inputtext[]) {
    if(!response) return 1;
    if(!IsPlayerAccountReady(playerid) || PlayerDeath[playerid]) return 1;

    // dialog bisa tetap terbuka setelah player berpindah tempat, jadi pastikan player masih di titik beli business Fast Food
    new businessid = GetPlayerBusinessIndex(playerid);
    if(businessid == -1 || Business[businessid][binterior] != 9 || !IsPlayerInBuyPoint(playerid, businessid)) return SendMessageError(playerid, "Kamu harus berada di titik beli business Fast Food!");
    if(Business[businessid][bsisa] < 1) return SendMessageError(playerid, "Business ini sudah kehabisan stock!");

    new price, hunger, thirst, item[16];

    switch(listitem) {
        case 0: {
            price = 30000;
            hunger = 20;
            format(item, sizeof item, "Burger");
        }
        case 1: {
            price = 40000;
            hunger = 30;
            format(item, sizeof item, "Pizza");
        }
        case 2: {
            price = 15000;
            thirst = 20;
            format(item, sizeof item, "Cola");
        }
        default: return 1;
    }

    if(GetPlayerMoney(playerid) < price) return SendMessageError(playerid, "Uangmu tidak cukup");

    if(!CompleteBusinessPurchase(playerid, businessid, price)) return SendMessageError(playerid, "Pembelian gagal diproses. Uangmu tidak berkurang, silakan coba lagi.");

    if(hunger > 0) {
        Pemain[playerid][pLapar] += hunger;
        if(Pemain[playerid][pLapar] > 100) Pemain[playerid][pLapar] = 100;
    }

    if(thirst > 0) {
        Pemain[playerid][pHaus] += thirst;
        if(Pemain[playerid][pHaus] > 100) Pemain[playerid][pHaus] = 100;
    }

    new msg[144], moneysss[32];
    FormatUang(price, moneysss);
    format(msg, sizeof msg, "{00EBFF}[INFO]{FFFFFF} Kamu membeli %s seharga {55FF62}$%s{FFFFFF}.", item, moneysss);
    SendClientMessage(playerid, 0xFFFFFFFF, msg);

    UpdateTextdrawHbe(playerid, PlayerSession[playerid]);

    return 1;
}

