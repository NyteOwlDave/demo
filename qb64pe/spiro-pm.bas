1 Rem Interactive Spirograph Generator
2 Rem Peter McGavin, 14 Dec 2026
3 Rem Tested in GWBASIC, PTBASIC, QBASIC, QuickBASIC 4.5 QBX 7, Turbo BASIC 1.1
4 Rem PowerBASIC 3.5, PCBASIC, QB64, QB64PE, FreeBASIC (fbc -lang qb), etc
5 _Title "Spirograph ~ Peter McGavin"
100 Randomize Timer
104 Dim RINGS(2), WHEELS(18), COLS(4)
106 For I = 1 To 2: Read RINGS(I): Next I
108 For I = 1 To 18: Read WHEELS(I): Next I
110 For I = 1 To 4: Read COLS(I): Next I
112 R = RINGS(Int(Rnd * 2) + 1)
114 W = WHEELS(Int(Rnd * 18) + 1)
116 COL = COLS(Int(Rnd * 4) + 1)
118 H = 1: TOFF = 0: PCT = 100: TSTART = 0
120 ITER = 1
125 Rem Try SCREEN mode 12, if that fails, fall back to mode 9, then mode 2
130 SCR = 12: MAXY = 479: ASP = 1: CY = 240: SC = 2.05: CH = 16: BW = 15
140 On Error GoTo 1360
150 Screen SCR
160 On Error GoTo 0
170 Cls
180 Rem Fill left 2/3 canvas (0-423) with bright white (BW)
190 Line (0, 0)-(423, MAXY), BW, BF
200 Rem Clear right prompt sidebar (cols 54-80 = X pixels 424-639) to black (0)
210 Line (424, 0)-(639, MAXY), 0, BF
220 If ITER > 1 Then GoTo 340
230 Rem Prompt for Ring
240 ROW = 4
250 Line (424, 15 * CH)-(639, MAXY), 0, BF
260 Locate 17, 55: Print "Valid rings:"
270 Locate 18, 55: Print "96, 105"
280 Line (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
290 Locate ROW, 55: Print "Ring ["; R; "]: ";: GoSub 1390
300 If ESC = 1 Then GoTo 280
310 TRY = R: If A$ <> "" Then TRY = Val(A$)
320 If TRY = 96 Or TRY = 105 Then R = TRY: GoTo 340
330 GoTo 280
340 Rem Prompt for Wheel
350 If ITER = 1 Then ROW = 6 Else ROW = 4
360 Line (424, 15 * CH)-(639, MAXY), 0, BF
370 Locate 17, 55: Print "Valid wheels:"
380 Locate 18, 55: Print "24 30 32 36 40 42"
390 Locate 19, 55: Print "45 48 50 52 56 60"
400 Locate 20, 55: Print "63 64 72 75 80 84"
405 Locate 2, 55: Print "ESC: go back"
410 Line (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
420 Locate ROW, 55: Print "Wheel ["; W; "]: ";: GoSub 1390
430 If ESC = 1 And ITER = 1 Then GoTo 240
440 If ESC = 1 And ITER > 1 Then GoTo 1200
450 TRY = W: If A$ <> "" Then TRY = Val(A$)
460 OK = 0: For I = 1 To 18: If TRY = WHEELS(I) Then OK = 1
470 Next I
480 If OK = 1 Then W = TRY: GoTo 500
490 GoTo 410
500 Rem Prompt for Hole (clamped 1..MAXH)
510 Line (424, 15 * CH)-(639, MAXY), 0, BF
520 MAXH = Int(W / 2) - 7: If MAXH < 1 Then MAXH = 1
530 If H < 1 Then H = 1
540 If H > MAXH Then H = MAXH
550 If ITER = 1 Then ROW = 8 Else ROW = 6
560 Line (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
570 Locate ROW, 55: Print "Hole 1-"; Mid$(Str$(MAXH), 2); " ["; H; "]: ";: GoSub 1390
580 If ESC = 1 Then GoTo 340
590 If A$ <> "" Then H = Val(A$)
600 If H < 1 Then H = 1
610 If H > MAXH Then H = MAXH
620 Rem Prompt for Tooth offset
630 If ITER = 1 Then ROW = 10 Else ROW = 8
640 Line (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
650 Locate ROW, 55: Print "Tooth offset ["; TOFF; "]: ";: GoSub 1390
660 If ESC = 1 Then GoTo 500
670 If A$ <> "" Then TOFF = Val(A$)
680 Rem Prompt for Pen Colour
685 If BW <= 1 Then COL = 0: GoTo 860
690 If ITER = 1 Then ROW = 12 Else ROW = 10
700 Line (424, 14 * CH)-(639, MAXY), 0, BF
710 Locate 15, 55: Print "Colours (0-14):"
720 Line (432, 16 * CH - 2)-(631, 24 * CH + 2), BW, BF
730 For C = 0 To 14
    740 LROW = 17 + (C Mod 8)
    750 LCOL = 55 + Int(C / 8) * 13
    760 Locate LROW, LCOL: Print Using "##"; C;
    770 SX = (LCOL + 2) * 8
    780 SY = (LROW - 1) * CH + Int(CH / 2)
    790 Line (SX, SY - 1)-(SX + 34, SY + 1), C, BF
800 Next C
810 Line (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
820 Locate ROW, 55: Print "Colour 0-14 ["; COL; "]: ";: GoSub 1390
830 If ESC = 1 Then Line (424, 14 * CH)-(639, MAXY), 0, BF: GoTo 620
840 If A$ <> "" Then COL = Val(A$)
850 Line (424, 14 * CH)-(639, MAXY), 0, BF
860 Rem Prompt for Draw %
870 If ITER = 1 Then ROW = 14 Else ROW = 12
880 Line (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF
890 Locate ROW, 55: Print "Draw % ["; PCT; "]: ";: GoSub 1390
900 If ESC = 1 Then GoTo 680
910 If A$ <> "" Then PCT = Val(A$)
920 Rem Track history & calculate smart defaults for next pass
930 If ITER >= 2 Then DH = H - PH: DT = TOFF - PT: DC = COL - PC: DP = PCT - PP
940 PH = H: PT = TOFF: PC = COL: PP = PCT
950 Rem Clear prompt sidebar back to black before drawing
960 Line (424, 0)-(639, MAXY), 0, BF
970 Rem Calculate pen distance D from wheel center (fixed physical hole spacing)
980 D = (W - 11) - (H - 1) * 2
990 Rem Find revolutions needed to close loop: W / GCD(R, W)
1000 A = Abs(Int(R)): B = Abs(Int(W))
1010 While B <> 0: T = B: B = A Mod B: A = T: Wend
1020 If A = 0 Then REVS = 1 Else REVS = Abs(Int(W)) / A
1030 MAXT = 6.2831853 * REVS * (PCT / 100)
1040 TEND = TSTART + MAXT
1050 THETA0 = 6.2831853 * (TOFF / R)
1060 CX = 212
1070 For T = TSTART To TEND Step .02
    1080 ANG = T + THETA0
    1090 SPIN = ((R - W) / W) * T - THETA0
    1100 X = (R - W) * Sin(ANG) - D * Sin(SPIN)
    1110 Y = -((R - W) * Cos(ANG) + D * Cos(SPIN))
    1111 PX = CX + X * SC
    1120 PY = CY + Y * SC * ASP
    1130 If T = TSTART Then PSet (PX, PY), COL Else Line -(PX, PY), COL
1140 Next T
1150 ANG = TEND + THETA0
1155 SPIN = ((R - W) / W) * TEND - THETA0
1160 X = (R - W) * Sin(ANG) - D * Sin(SPIN)
1170 Y = -((R - W) * Cos(ANG) + D * Cos(SPIN))
1180 Line -(CX + X * SC, CY + Y * SC * ASP), COL
1190 TSTART = TEND
1200 Line (424, 0)-(639, MAXY), 0, BF
1210 Locate 2, 55: Print "Key: another layer"
1220 Locate 3, 55: Print "ESC: clear & reset"
1230 Locate 4, 55: Print "Q: quit"
1240 K$ = Input$(1)
1250 If K$ = "Q" Or K$ = "q" Then Screen 0: Width 80: End
1260 If K$ = Chr$(27) Then ITER = 1: H = 1: TOFF = 0: PCT = 100: TSTART = 0: GoTo 190
1270 Rem Prepare defaults for the upcoming iteration
1280 ITER = ITER + 1
1290 If ITER = 2 Then H = H + 1: GoTo 210
1300 H = H + DH
1310 TOFF = TOFF + DT
1320 COL = (BW + COL + DC) Mod BW
1330 PCT = PCT + DP
1340 GoTo 210
1350 Rem Error Handler: Fall back to EGA SCREEN 9 or CGA SCREEN 2
1360 If SCR = 12 Then SCR = 9: MAXY = 349: ASP = (4 / 3) * (350 / 640): CY = 175: CH = 14: BW = 15: Resume
1365 If SCR = 9 Then SCR = 2: MAXY = 199: ASP = (4 / 3) * (200 / 640): CY = 100: CH = 1: BW = 1: Resume
1370 On Error GoTo 0
1380 Rem Input a number: supports backspace, and ESC to go back
1390 A$ = "": ESC = 0
1400 GoSub 1460: Rem Input K$
1410 If K$ = Chr$(13) Then Return
1420 If K$ = Chr$(27) Then ESC = 1: Line (424, (ROW - 1) * CH)-(639, ROW * CH - 1), 0, BF: Return
1430 If K$ = Chr$(8) And Len(A$) > 0 Then A$ = Left$(A$, Len(A$) - 1): Locate ROW, Pos(0) - 1: Print " ";: Locate ROW, Pos(0) - 1: GoTo 1400
1440 If (K$ >= "0" And K$ <= "9") Or K$ = "-" Or K$ = "." Then If Len(A$) < 8 Then A$ = A$ + K$: Print K$;
1450 GoTo 1400
1460 Rem Input a key with software cursor
1470 CR = CsrLin: CC = Pos(0)
1480 Print Chr$(220);: Locate CR, CC
1490 K$ = Input$(1)
1500 Print " ";
1510 Locate CR, CC
1520 Return
1530 Rem Classic Spirograph Ring, Wheel & Pen Colour Tables
1540 Data 96,105
1550 Data 24,30,32,36,40,42,45,48,50,52,56,60,63,64,72,75,80,84
1560 Data 0,1,2,4

