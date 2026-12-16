1 REM Interactive Spirograph Generator
2 REM Peter McGavin, 14 Dec 2026
3 REM Tested in GWBASIC, PTBASIC, QBASIC, QuickBASIC 4.5 QBX 7, Turbo BASIC 1.1
4 REM PowerBASIC 3.5, PCBASIC, QB64, QB64PE, FreeBASIC (fbc -lang qb), etc
5 _TITLE "Spirograph ~ Peter McGavin"
100 RANDOMIZE TIMER
104 DIM RINGS(2), WHEELS(18), COLS(4)
106 FOR I = 1 TO 2: READ RINGS(I): NEXT I
108 FOR I = 1 TO 18: READ WHEELS(I): NEXT I
110 FOR I = 1 TO 4: READ COLS(I): NEXT I
112 R = RINGS(INT(RND * 2) + 1)
114 W = WHEELS(INT(RND * 18) + 1)
116 COL = COLS(INT(RND * 4) + 1)
118 H = 1: TOFF = 0: PCT = 100: TSTART = 0
120 ITER = 1
125 REM Try SCREEN mode 12, if that fails, fall back to mode 9, then mode 2
130 SCR = 12: MAXY = 479: ASP = 1: CY = 240: SC = 2.05: CH = 16: BW = 15
140 ON ERROR GOTO 1360
150 SCREEN SCR
160 ON ERROR GOTO 0
170 CLS
180 REM Fill left 2/3 canvas (0-423) with bright white (BW)
190 LINE (0, 0)-(423, MAXY), BW, BF
200 REM Clear right prompt sidebar (cols 54-80 = X pixels 424-639) to black (0)
210 LINE (424, 0)-(639, MAXY), 0, BF
220 IF ITER > 1 THEN GOTO 340
230 REM Prompt for Ring
240 ROW = 4
250 LINE (424, 15 * CH)-(639, MAXY), 0, BF
260 LOCATE 17, 55: PRINT "Valid rings:"
270 LOCATE 18, 55: PRINT "96, 105"
280 LINE (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
290 LOCATE ROW, 55: PRINT "Ring ["; R; "]: ";: GOSUB 1390
300 IF ESC = 1 THEN GOTO 280
310 TRY = R: IF A$ <> "" THEN TRY = VAL(A$)
320 IF TRY = 96 OR TRY = 105 THEN R = TRY: GOTO 340
330 GOTO 280
340 REM Prompt for Wheel
350 IF ITER = 1 THEN ROW = 6 ELSE ROW = 4
360 LINE (424, 15 * CH)-(639, MAXY), 0, BF
370 LOCATE 17, 55: PRINT "Valid wheels:"
380 LOCATE 18, 55: PRINT "24 30 32 36 40 42"
390 LOCATE 19, 55: PRINT "45 48 50 52 56 60"
400 LOCATE 20, 55: PRINT "63 64 72 75 80 84"
405 LOCATE 2, 55: PRINT "ESC: go back"
410 LINE (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
420 LOCATE ROW, 55: PRINT "Wheel ["; W; "]: ";: GOSUB 1390
430 IF ESC = 1 AND ITER = 1 THEN GOTO 240
440 IF ESC = 1 AND ITER > 1 THEN GOTO 1200
450 TRY = W: IF A$ <> "" THEN TRY = VAL(A$)
460 OK = 0: FOR I = 1 TO 18: IF TRY = WHEELS(I) THEN OK = 1
470 NEXT I
480 IF OK = 1 THEN W = TRY: GOTO 500
490 GOTO 410
500 REM Prompt for Hole (clamped 1..MAXH)
510 LINE (424, 15 * CH)-(639, MAXY), 0, BF
520 MAXH = INT(W / 2) - 7: IF MAXH < 1 THEN MAXH = 1
530 IF H < 1 THEN H = 1
540 IF H > MAXH THEN H = MAXH
550 IF ITER = 1 THEN ROW = 8 ELSE ROW = 6
560 LINE (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
570 LOCATE ROW, 55: PRINT "Hole 1-"; MID$(STR$(MAXH), 2); " ["; H; "]: ";: GOSUB 1390
580 IF ESC = 1 THEN GOTO 340
590 IF A$ <> "" THEN H = VAL(A$)
600 IF H < 1 THEN H = 1
610 IF H > MAXH THEN H = MAXH
620 REM Prompt for Tooth offset
630 IF ITER = 1 THEN ROW = 10 ELSE ROW = 8
640 LINE (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
650 LOCATE ROW, 55: PRINT "Tooth offset ["; TOFF; "]: ";: GOSUB 1390
660 IF ESC = 1 THEN GOTO 500
670 IF A$ <> "" THEN TOFF = VAL(A$)
680 REM Prompt for Pen Colour
685 IF BW <= 1 THEN COL = 0: GOTO 860
690 IF ITER = 1 THEN ROW = 12 ELSE ROW = 10
700 LINE (424, 14 * CH)-(639, MAXY), 0, BF
710 LOCATE 15, 55: PRINT "Colours (0-14):"
720 LINE (432, 16 * CH - 2)-(631, 24 * CH + 2), BW, BF
730 FOR C = 0 TO 14
    740 LROW = 17 + (C MOD 8)
    750 LCOL = 55 + INT(C / 8) * 13
    760 LOCATE LROW, LCOL: PRINT USING "##"; C;
    770 SX = (LCOL + 2) * 8
    780 SY = (LROW - 1) * CH + INT(CH / 2)
    790 LINE (SX, SY - 1)-(SX + 34, SY + 1), C, BF
800 NEXT C
810 LINE (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
820 LOCATE ROW, 55: PRINT "Colour 0-14 ["; COL; "]: ";: GOSUB 1390
830 IF ESC = 1 THEN LINE (424, 14 * CH)-(639, MAXY), 0, BF: GOTO 620
840 IF A$ <> "" THEN COL = VAL(A$)
850 LINE (424, 14 * CH)-(639, MAXY), 0, BF
860 REM Prompt for Draw %
870 IF ITER = 1 THEN ROW = 14 ELSE ROW = 12
880 LINE (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
890 LOCATE ROW, 55: PRINT "Draw % ["; PCT; "]: ";: GOSUB 1390
900 IF ESC = 1 THEN GOTO 680
910 IF A$ <> "" THEN PCT = VAL(A$)
920 REM Track history & calculate smart defaults for next pass
930 IF ITER >= 2 THEN DH = H - PH: DT = TOFF - PT: DC = COL - PC: DP = PCT - PP
940 PH = H: PT = TOFF: PC = COL: PP = PCT
950 REM Clear prompt sidebar back to black before drawing
960 LINE (424, 0)-(639, MAXY), 0, BF
970 REM Calculate pen distance D from wheel center (fixed physical hole spacing)
980 D = (W - 11) - (H - 1) * 2
990 REM Find revolutions needed to close loop: W / GCD(R, W)
1000 A = ABS(INT(R)): B = ABS(INT(W))
1010 WHILE B <> 0: T = B: B = A MOD B: A = T: WEND
1020 IF A = 0 THEN REVS = 1 ELSE REVS = ABS(INT(W)) / A
1030 MAXT = 6.2831853 * REVS * (PCT / 100)
1040 TEND = TSTART + MAXT
1050 THETA0 = 6.2831853 * (TOFF / R)
1060 CX = 212
1070 FOR T = TSTART TO TEND STEP .02
    1080 ANG = T + THETA0
    1090 SPIN = ((R - W) / W) * T - THETA0
    1100 X = (R - W) * SIN(ANG) - D * SIN(SPIN)
    1110 Y = -((R - W) * COS(ANG) + D * COS(SPIN))
    1111 PX = CX + X * SC
    1120 PY = CY + Y * SC * ASP
    1130 IF T = TSTART THEN PSET (PX, PY), COL ELSE LINE -(PX, PY), COL
1140 NEXT T
1150 ANG = TEND + THETA0
1155 SPIN = ((R - W) / W) * TEND - THETA0
1160 X = (R - W) * SIN(ANG) - D * SIN(SPIN)
1170 Y = -((R - W) * COS(ANG) + D * COS(SPIN))
1180 LINE -(CX + X * SC, CY + Y * SC * ASP), COL
1190 TSTART = TEND
1200 LINE (424, 0)-(639, MAXY), 0, BF
1210 LOCATE 2, 55: PRINT "Key: another layer"
1220 LOCATE 3, 55: PRINT "ESC: clear & reset"
1230 LOCATE 4, 55: PRINT "Q: quit"
1240 K$ = INPUT$(1)
1250 IF K$ = "Q" OR K$ = "q" THEN SCREEN 0: WIDTH 80: END
1260 IF K$ = CHR$(27) THEN ITER = 1: H = 1: TOFF = 0: PCT = 100: TSTART = 0: GOTO 190
1270 REM Prepare defaults for the upcoming iteration
1280 ITER = ITER + 1
1290 IF ITER = 2 THEN H = H + 1: GOTO 210
1300 H = H + DH
1310 TOFF = TOFF + DT
1320 COL = (BW + COL + DC) MOD BW
1330 PCT = PCT + DP
1340 GOTO 210
1350 REM Error Handler: Fall back to EGA SCREEN 9 or CGA SCREEN 2
1360 IF SCR = 12 THEN SCR = 9: MAXY = 349: ASP = (4 / 3) * (350 / 640): CY = 175: CH = 14: BW = 15: RESUME
1365 IF SCR = 9 THEN SCR = 2: MAXY = 199: ASP = (4 / 3) * (200 / 640): CY = 100: CH = 1: BW = 1: RESUME
1370 ON ERROR GOTO 0
1380 REM Input a number: supports backspace, and ESC to go back
1390 A$ = "": ESC = 0
1400 GOSUB 1460: REM Input K$
1410 IF K$ = CHR$(13) THEN RETURN
1420 IF K$ = CHR$(27) THEN ESC = 1: LINE (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF: RETURN
1430 IF K$ = CHR$(8) AND LEN(A$) > 0 THEN A$ = LEFT$(A$, LEN(A$) - 1): LOCATE ROW, POS(0) - 1: PRINT " ";: LOCATE ROW, POS(0) - 1: GOTO 1400
1440 IF (K$ >= "0" AND K$ <= "9") OR K$ = "-" OR K$ = "." THEN IF LEN(A$) < 8 THEN A$ = A$ + K$: PRINT K$;
1450 GOTO 1400
1460 REM Input a key with software cursor
1470 CR = CSRLIN: CC = POS(0)
1480 PRINT CHR$(220);: LOCATE CR, CC
1490 K$ = INPUT$(1)
1500 PRINT " ";
1510 LOCATE CR, CC
1520 RETURN
1530 REM Classic Spirograph Ring, Wheel & Pen Colour Tables
1540 DATA 96,105
1550 DATA 24,30,32,36,40,42,45,48,50,52,56,60,63,64,72,75,80,84
1560 DATA 0,1,2,4


