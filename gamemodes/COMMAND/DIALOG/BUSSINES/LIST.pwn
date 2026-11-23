Dialog:DL_Business_LIST(playerid, response, listitem, const inputtext[]) {
    if(!CanManageBusiness(playerid)) return 1;
    if(response) { // left button or butnf
        if(PlayerBusinessListPage[playerid] == 1) return HidePlayerDialog(playerid);
        if(PlayerBusinessListPage[playerid] > 1) return ShowBusinessList(playerid, PlayerBusinessListPage[playerid] - 1);
    }
    // right button or butns
    if(PlayerBusinessListPage[playerid] == PlayerBusinessListPages[playerid]) return HidePlayerDialog(playerid);
    return ShowBusinessList(playerid, PlayerBusinessListPage[playerid] + 1);
}

stock ShowBusinessList(playerid, page) {
    new ownedCount;
    for(new i = 0; i < BusinessSlotLimit; i++) {
        if(ValidBusinessIndex(i) && Business[i][bownerid] != 0) ownedCount++;
    }
    if(ownedCount == 0) {
        PlayerBusinessListPage[playerid] = 1;
        return SendMessageInfo(playerid, "Belum ada business yang memiliki owner.");
    }

    new pages = (ownedCount + Business_PER_PAGE - 1) / Business_PER_PAGE;
    PlayerBusinessListPages[playerid] = pages;
    
    if(page < 1) page = 1;
    if(page > pages) page = pages;
    PlayerBusinessListPage[playerid] = page;

    new list[2048], line[224], title[64], types[32], count;
    strcat(list, "ID\tNama\tType\tOwner\n");
    for(new i = 0; i < BusinessSlotLimit; i++) {
        if(!ValidBusinessIndex(i) || Business[i][bownerid] == 0) continue;
        if(count >= (page - 1) * Business_PER_PAGE && count < page * Business_PER_PAGE) {
            GetBusinessTypeName(Business[i][btype], types, sizeof types);
            format(line, sizeof line, "%d\t%s\t%s\t%s\n", Business[i][bid], Business[i][bnames], types, Business[i][bownername]);
            strcat(list, line, sizeof list);
        }
        if(++count >= page * Business_PER_PAGE) break;
    }
    format(title, sizeof title, "Business - Halaman %d/%d", page, pages);

    new butnf[64], butns[64];

    if(page == 1) { format(butnf, sizeof butnf, "Close"); } else { format(butnf, sizeof butnf, "Sebelumnya"); }
    if(page == pages && pages > 1) { format(butns, sizeof butns, "Close"); } else if(page < pages) { format(butns, sizeof butns, "Selanjutnya"); }

    Dialog_Show(playerid, DL_Business_LIST, DIALOG_STYLE_TABLIST_HEADERS, title, list, butnf, butns);
    return 1;
}


