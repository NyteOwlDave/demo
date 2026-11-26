5 Dim W$(7), M$(12)
10 Cls: Key Off: Screen 9
11 Randomize Timer: C = Int(15 * Rnd) + 1: CC = C
12 Line (300, 100)-(320, 120), 4, BF
13 Line (300, 140)-(320, 160), 4, BF
15 GoSub 1200: Color 14, 0
16 Locate 20, 25: Print "Today is "; W$(H); " , "; M$(MM); " "; DD; ","; YEAR
17 A$ = Chr$(220): X = 4: YY = 2: Color CC, 0
20 T$ = Time$
30 T1$ = Mid$(T$, 1, 1)
40 T2$ = Mid$(T$, 2, 1)
41 T3$ = Mid$(T$, 4, 1)
42 T4$ = Mid$(T$, 5, 1)
43 'T5$=MID$(T$,7,1)
44 T6$ = Mid$(T$, 8, 1)
55 T1 = Val(T1$): I = T1: N = -170: GoTo 70
60 T2 = Val(T2$): I = T2: N = -75: GoTo 70
61 T3 = Val(T3$): I = T3: N = 145: GoTo 70
62 T4 = Val(T4$): I = T4: N = 240
66 T6 = Val(T6$)
70 If I = 0 Then GoSub 250
80 If I = 1 Then GoSub 340
90 If I = 2 Then GoSub 430
100 If I = 3 Then GoSub 520
110 If I = 4 Then GoSub 610
120 If I = 5 Then GoSub 700
130 If I = 6 Then GoSub 790
140 If I = 7 Then GoSub 880
150 If I = 8 Then GoSub 970
160 If I = 9 Then GoSub 1060
230 If N = -170 Then GoTo 60
231 If N = -75 Then GoTo 61
232 If N = 145 Then GoTo 62
234 '----------------
235 S2 = T6
236 While S2 = T6
    237 S$ = Time$
    238 S2$ = Mid$(S$, 8, 1): S22$ = Mid$(S$, 7, 2)
    239 S2 = Val(S2$): S22 = Val(S22$)
240 Wend
243 GoTo 1300
245 '
246 '----------------
250 '0
260 Line (250 + N, 50)-(300 + N, 70), 2, BF ' -
270 Line (230 + N, 50)-(250 + N, 130), 2, BF '|
280 Line (300 + N, 50)-(320 + N, 130), 2, BF '  |
290 Line (251 + N, 120)-(299 + N, 140), 0, BF ' -
300 Line (230 + N, 130)-(250 + N, 210), 2, BF '|
310 Line (300 + N, 130)-(320 + N, 210), 2, BF '  |
320 Line (251 + N, 190)-(299 + N, 210), 2, BF ' -
330 Return
340 '1
350 Line (250 + N, 50)-(300 + N, 70), 0, BF ' -
360 Line (230 + N, 50)-(250 + N, 130), 0, BF '|
370 Line (300 + N, 50)-(320 + N, 130), 2, BF '  |
380 Line (251 + N, 120)-(299 + N, 140), 0, BF ' -
390 Line (230 + N, 130)-(250 + N, 210), 0, BF '|
400 Line (300 + N, 130)-(320 + N, 210), 2, BF '  |
410 Line (251 + N, 190)-(299 + N, 210), 0, BF ' -
420 Return
430 '2
440 Line (250 + N, 50)-(300 + N, 70), 2, BF ' -
450 Line (230 + N, 50)-(250 + N, 130), 0, BF '|
460 Line (300 + N, 50)-(320 + N, 130), 2, BF '  |
470 Line (251 + N, 120)-(299 + N, 140), 2, BF ' -
480 Line (230 + N, 130)-(250 + N, 210), 2, BF '|
490 Line (300 + N, 130)-(320 + N, 210), 0, BF '  |
500 Line (251 + N, 190)-(299 + N, 210), 2, BF ' -
510 Return
520 '3
530 Line (250 + N, 50)-(300 + N, 70), 2, BF ' -
540 Line (230 + N, 50)-(250 + N, 130), 0, BF '|
550 Line (300 + N, 50)-(320 + N, 130), 2, BF '  |
560 Line (251 + N, 120)-(299 + N, 140), 2, BF ' -
570 Line (230 + N, 130)-(250 + N, 210), 0, BF '|
580 Line (300 + N, 130)-(320 + N, 210), 2, BF '  |
590 Line (251 + N, 190)-(299 + N, 210), 2, BF ' -
600 Return
610 '4
620 Line (250 + N, 50)-(300 + N, 70), 0, BF ' -
630 Line (230 + N, 50)-(250 + N, 130), 2, BF '|
640 Line (300 + N, 50)-(320 + N, 130), 2, BF '  |
650 Line (251 + N, 120)-(299 + N, 140), 2, BF ' -
660 Line (230 + N, 130)-(250 + N, 210), 0, BF '|
670 Line (300 + N, 130)-(320 + N, 210), 2, BF '  |
680 Line (251 + N, 190)-(299 + N, 210), 0, BF ' -
690 Return
700 '5
710 Line (250 + N, 50)-(300 + N, 70), 2, BF ' -
720 Line (230 + N, 50)-(250 + N, 130), 2, BF '|
730 Line (300 + N, 50)-(320 + N, 130), 0, BF '  |
740 Line (251 + N, 120)-(299 + N, 140), 2, BF ' -
750 Line (230 + N, 130)-(250 + N, 210), 0, BF '|
760 Line (300 + N, 130)-(320 + N, 210), 2, BF '  |
770 Line (251 + N, 190)-(299 + N, 210), 2, BF ' -
780 Return
790 '6
800 Line (250 + N, 50)-(300 + N, 70), 2, BF ' -
810 Line (230 + N, 50)-(250 + N, 130), 2, BF '|
820 Line (300 + N, 50)-(320 + N, 130), 0, BF '  |
830 Line (251 + N, 120)-(299 + N, 140), 2, BF ' -
840 Line (230 + N, 130)-(250 + N, 210), 2, BF '|
850 Line (300 + N, 130)-(320 + N, 210), 2, BF '  |
860 Line (251 + N, 190)-(299 + N, 210), 2, BF ' -
870 Return
880 '7
890 Line (250 + N, 50)-(300 + N, 70), 2, BF ' -
900 Line (230 + N, 50)-(250 + N, 130), 0, BF '|
910 Line (300 + N, 50)-(320 + N, 130), 2, BF '  |
920 Line (251 + N, 120)-(299 + N, 140), 0, BF ' -
930 Line (230 + N, 130)-(250 + N, 210), 0, BF '|
940 Line (300 + N, 130)-(320 + N, 210), 2, BF '  |
950 Line (251 + N, 190)-(299 + N, 210), 0, BF ' -
960 Return
970 '8
980 Line (250 + N, 50)-(300 + N, 70), 2, BF ' -
990 Line (230 + N, 50)-(250 + N, 130), 2, BF '|
1000 Line (300 + N, 50)-(320 + N, 130), 2, BF '  |
1010 Line (251 + N, 120)-(299 + N, 140), 2, BF ' -
1020 Line (230 + N, 130)-(250 + N, 210), 2, BF '|
1030 Line (300 + N, 130)-(320 + N, 210), 2, BF '  |
1040 Line (251 + N, 190)-(299 + N, 210), 2, BF ' -
1050 Return
1060 '9
1070 Line (250 + N, 50)-(300 + N, 70), 2, BF ' -
1080 Line (230 + N, 50)-(250 + N, 130), 2, BF '|
1090 Line (300 + N, 50)-(320 + N, 130), 2, BF '  |
1100 Line (251 + N, 120)-(299 + N, 140), 2, BF ' -
1110 Line (230 + N, 130)-(250 + N, 210), 0, BF '|
1120 Line (300 + N, 130)-(320 + N, 210), 2, BF '  |
1130 Line (251 + N, 190)-(299 + N, 210), 2, BF ' -
1140 Return
1200 '
1202 D$ = Date$
1204 M = Val(Left$(D$, 2)): MM = M - 1
1206 D = Val(Mid$(D$, 4, 2)): DD = D
1208 Y = Val(Right$(D$, 4)): YEAR = Y
1210 If M > 2 Then GoTo 1216
1212 M = M + 12
1214 Y = Y - 1
1216 K = Y Mod 100
1218 J = Int(Y / 100)
1220 H = (D + Int(13 * (M + 1) / 5) + K + Int(K / 4) + Int(J / 4) + 5 * J) Mod 7
1222 'Dim W$(7), M$(12)
1223 M$(0) = "January": M$(1) = "February": M$(2) = "March": M$(3) = "April": M$(4) = "May"
1224 M$(5) = "June": M$(6) = "July": M$(7) = "August": M$(8) = "September": M$(9) = "October"
1225 M$(10) = "November": M$(11) = "December"
1226 W$(1) = "Sunday": W$(2) = "Monday": W$(3) = "Tuesday"
1227 W$(4) = "Wednesday": W$(5) = "Thursday": W$(6) = "Friday": W$(0) = "Saturday"
1228 Return
1300 '
1302 If R = 1 And D = 1 Then GoTo 1500
1304 X = X + 1
1306 If X < 74 Then Locate YY, X: Print A$: GoTo 20
1308 If X >= 74 Then X = 73
1310 YY = YY + 1
1312 If YY < 18 Then Locate YY, X: Print A$: GoTo 20
1314 If YY >= 18 Then YY = 17: R = 1: D = 1
1500 '
1502 X = X - 1
1504 If X >= 5 Then Locate YY, X: Print A$: GoTo 20
1506 If X <= 4 Then X = 5
1507 YY = YY - 1
1508 If YY >= 3 Then Locate YY, X: Print A$: GoTo 20
1510 YY = 2: X = 4: R = 0: D = 0
1511 C = Int(15 * Rnd) + 1: If C = CC Then 1511: Else CC = C: Color CC, 0
1512 GoTo 1300

