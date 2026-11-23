stock LoadPlayerTextdraw(playerid) {
  // speedo value
  VEHSPEED[playerid][0] = CreatePlayerTextDraw(playerid, 542.000, 395.000, "100");
  PlayerTextDrawLetterSize(playerid, VEHSPEED[playerid][0], 0.300, 1.500);
  PlayerTextDrawAlignment(playerid, VEHSPEED[playerid][0], TEXT_DRAW_ALIGN_LEFT);
  PlayerTextDrawColour(playerid, VEHSPEED[playerid][0], -1);
  PlayerTextDrawSetShadow(playerid, VEHSPEED[playerid][0], 1);
  PlayerTextDrawSetOutline(playerid, VEHSPEED[playerid][0], 1);
  PlayerTextDrawBackgroundColour(playerid, VEHSPEED[playerid][0], 150);
  PlayerTextDrawFont(playerid, VEHSPEED[playerid][0], TEXT_DRAW_FONT_1);
  PlayerTextDrawSetProportional(playerid, VEHSPEED[playerid][0], true);

  VEHSPEED[playerid][1] = CreatePlayerTextDraw(playerid, 542.000, 425.000, "100");
  PlayerTextDrawLetterSize(playerid, VEHSPEED[playerid][1], 0.300, 1.500);
  PlayerTextDrawAlignment(playerid, VEHSPEED[playerid][1], TEXT_DRAW_ALIGN_LEFT);
  PlayerTextDrawColour(playerid, VEHSPEED[playerid][1], -1);
  PlayerTextDrawSetShadow(playerid, VEHSPEED[playerid][1], 1);
  PlayerTextDrawSetOutline(playerid, VEHSPEED[playerid][1], 1);
  PlayerTextDrawBackgroundColour(playerid, VEHSPEED[playerid][1], 150);
  PlayerTextDrawFont(playerid, VEHSPEED[playerid][1], TEXT_DRAW_FONT_1);
  PlayerTextDrawSetProportional(playerid, VEHSPEED[playerid][1], true);

  VEHSPEED[playerid][2] = CreatePlayerTextDraw(playerid, 495.000, 402.000, "999");
  PlayerTextDrawLetterSize(playerid, VEHSPEED[playerid][2], 0.300, 1.500);
  PlayerTextDrawAlignment(playerid, VEHSPEED[playerid][2], TEXT_DRAW_ALIGN_LEFT);
  PlayerTextDrawColour(playerid, VEHSPEED[playerid][2], -1);
  PlayerTextDrawSetShadow(playerid, VEHSPEED[playerid][2], 1);
  PlayerTextDrawSetOutline(playerid, VEHSPEED[playerid][2], 1);
  PlayerTextDrawBackgroundColour(playerid, VEHSPEED[playerid][2], 150);
  PlayerTextDrawFont(playerid, VEHSPEED[playerid][2], TEXT_DRAW_FONT_1);
  PlayerTextDrawSetProportional(playerid, VEHSPEED[playerid][2], true);
  
  // hbe
  // lapar = 0
  STATS[playerid][0] = CreatePlayerTextDraw(playerid, 601.000, 398.000, "100");
  PlayerTextDrawLetterSize(playerid, STATS[playerid][0], 0.300, 1.500);
  PlayerTextDrawAlignment(playerid, STATS[playerid][0], TEXT_DRAW_ALIGN_LEFT);
  PlayerTextDrawColour(playerid, STATS[playerid][0], -1);
  PlayerTextDrawSetShadow(playerid, STATS[playerid][0], 1);
  PlayerTextDrawSetOutline(playerid, STATS[playerid][0], 1);
  PlayerTextDrawBackgroundColour(playerid, STATS[playerid][0], 150);
  PlayerTextDrawFont(playerid, STATS[playerid][0], TEXT_DRAW_FONT_1);
  PlayerTextDrawSetProportional(playerid, STATS[playerid][0], true);
  // haus = 1
  STATS[playerid][1] = CreatePlayerTextDraw(playerid, 601.000, 426.000, "100");
  PlayerTextDrawLetterSize(playerid, STATS[playerid][1], 0.300, 1.500);
  PlayerTextDrawAlignment(playerid, STATS[playerid][1], TEXT_DRAW_ALIGN_LEFT);
  PlayerTextDrawColour(playerid, STATS[playerid][1], -1);
  PlayerTextDrawSetShadow(playerid, STATS[playerid][1], 1);
  PlayerTextDrawSetOutline(playerid, STATS[playerid][1], 1);
  PlayerTextDrawBackgroundColour(playerid, STATS[playerid][1], 150);
  PlayerTextDrawFont(playerid, STATS[playerid][1], TEXT_DRAW_FONT_1);
  PlayerTextDrawSetProportional(playerid, STATS[playerid][1], true);
  ////////////////////////////////////////////////////////////////////////
  
  return 1;
}

