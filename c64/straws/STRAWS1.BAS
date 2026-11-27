DECLARE SUB Blink (doBlink AS INTEGER)
DECLARE SUB LoadC64Font (doUpper AS INTEGER)
DECLARE SUB LoadC64Pal ()
DECLARE SUB LOCATE2 (row%, col%)
DECLARE FUNCTION PeekC64! (addr AS LONG)
DECLARE SUB PRINTC64 (text$, ret%)
DECLARE SUB PRINTN (text$)
DECLARE SUB SetFont (FontData() AS INTEGER, nChars AS INTEGER, char1 AS INTEGER)
DECLARE FUNCTION SHeight! ()
DECLARE FUNCTION SWidth! ()
DECLARE FUNCTION Tab$ (n!)
DECLARE FUNCTION TI! ()

' Recreates the look of Commodore 64 (C64) text in QuickBasic SCREEN 0 mode.
' The video color palette is modified to that of the C64 by writing directly
' to the VGA registers, since the PALETTE command is not allowed in text mode.
' The VGA character set is also changed to a C64 character set. The PETSCII
' characters are mapped to the ASCII values.  The reverse characters can be
' handled by swapping the foreground and background colors.
' A higher resolution TI function returns the time in jiffies (1/60 s).  It
' uses ON PLAY to increase the rate from 18.2 Hz to over 60 Hz.

CONST FALSE = 0
CONST TRUE = -1

COMMON SHARED FontData() AS INTEGER, Macro$(), Time1 AS LONG
' C64 status flags.
COMMON SHARED C64Shift%, C64LowCase%, C64Insrt%, C64LCase%, C64Rev%
COMMON SHARED C64FG%, C64BG%        ' Foreground and background colors.

DIM FontData(2047) AS INTEGER
DIM Macro$(255)

CLS

'LoadC64Macros
'm$ = ""
'FOR i = 0 TO 255
'  m$ = m$ + Macro$(i) + SPACE$(12 - LEN(Macro$(i)))
'NEXT i
'n = INSTR(m$, "SHIFT-A")
'PRINT MID$(m$, n, 12); (n - 1) / 12

'END

'ON PLAY(1) GOSUB TimerEvent
'PLAY ON
'GOSUB TimerEvent

SCREEN 0: WIDTH 40, 25

LoadC64Pal
LoadC64Font TRUE

COLOR , 0
CLS
' Tests:
Blink FALSE
C64FG% = 15
' Below is an example C64 program with only the following changes:
' 1. PRINT...; was replaced with PRINTN, where ;'s were replaced with +'s.
' 2. POKEs to 53280 and 53281 were commented out because there is no
'    border and the background color was set to 0 using COLOR.
' 3. Occurances of RND(0) were changed to RND.
' 4. A RESTORE statement is executed before the code so that it can find
'    the C64 DATA statements.
' 5. A check for thr escape key (CHR$(27)) was inserted into the main loop
'    to provide a way to exit like the RUN/STOP key on the C64.

RESTORE

10 REM C64 COLOR PIPELINES.
20 REM SET SCREEN COLOR AND SOME USEFUL VARIABLES.
30 REM POKE 53280, 0: POKE 53281, 0:
31 A = 38: B = 23: c = 3: X = 0: Y = 12: d = 3: DD = 1: B$ = CHR$(157)
40 REM MAKE AN ARRAY OF STRINGS THAT SET COLORS.
50 READ k: DIM k$(k): FOR i = 0 TO k - 1: READ n: k$(i) = CHR$(n): NEXT
60 REM MAKE AN ARRAY OF STRINGS THAT DRAWS ELBOWS.
70 DIM G$(3, 3): FOR i = 0 TO 3: FOR j = 0 TO 3: READ n: G$(i, j) = CHR$(n) + B$: NEXT: NEXT
80 REM MAKE STRINGS TO MOVE VERTICALLY AND DRAW LINES RIGHT, LEFT, UP, AND DOWN.
90 A$ = CHR$(17): GOSUB 1010: V$ = A$
100 A$ = CHR$(29) + CHR$(96) + B$: GOSUB 1010: r$ = A$
110 A$ = B$ + CHR$(96) + B$: GOSUB 1010: L$ = A$
120 A$ = CHR$(145) + CHR$(125) + B$: GOSUB 1010: U$ = A$
130 A$ = CHR$(17) + CHR$(125) + B$: GOSUB 1010: d$ = A$: h$ = CHR$(19): B$ = h$ + LEFT$(V$, 23)
140 REM INITIALZE THE SCREEN
150 PRINTN k$(0) + CHR$(147) + LEFT$(V$, 12)
160 REM MAIN LOOP.
170 REM UPDATE TURN DIRECTION AND DRAW ELBOW BASED ON NEW AND LAST DIRECTION.
180 d = (d + DD) AND c

IF INKEY$ = CHR$(27) THEN GOTO ExitMain  ' Replaces C64 RUN/STOP.

190 IF RND > .95 THEN DD = (DD + 2) AND c
200 PRINTN G$(d, D1): D1 = d: REM D1 IS THE LAST DIRECTION.
210 REM UPDATE LINE LENGTH.
220 IF RND > .5 THEN L = ((L + 1) AND 31) + 1: GOTO 250
230 L = INT(RND * 15) + 1
240 REM UPDATE LINE COLOR.
250 IF RND > .1 THEN 290
260 K1 = K1 + 1: IF K1 >= k THEN K1 = 0
270 PRINTN k$(K1)
280 REM DRAW A LINE BASED ON DIRECTION.
290 ON d + 1 GOTO 310, 390, 350, 430: REM U,R,D,L
300 REM DRAW UP, WRAPPING AROUND IF NECESSARY.
310 Y1 = Y - L: IF Y1 >= 0 THEN PRINTN LEFT$(U$, c * L): Y = Y1: GOTO 180
320 PRINTN LEFT$(U$, c * Y): Y = Y1 + B: IF Y < 0 THEN Y = Y + B
330 PRINTN B$ + Tab$(X) + LEFT$(U$, c * (B - Y)): GOTO 180
340 REM DRAW DOWN, WRAPPING AROUND IF NECESSARY.
350 Y1 = Y + L: IF Y1 <= B THEN PRINTN LEFT$(d$, c * L): Y = Y1: GOTO 180
360 PRINTN LEFT$(d$, c * (B - Y)): Y = Y1 - B: IF Y >= B THEN Y = Y - B
370 PRINTN h$ + Tab$(X) + LEFT$(d$, c * Y): GOTO 180
380 REM DRAW LEFT, WRAPPING AROUND IF NECESSARY.
390 X1 = X - L: IF X1 >= 0 THEN PRINTN LEFT$(L$, c * L): X = X1: GOTO 180
400 PRINTN LEFT$(L$, c * X): X = X1 + A
410 PRINTN h$ + LEFT$(V$, Y) + Tab$(A) + LEFT$(L$, c * (A - X)): GOTO 180
420 REM DRAW RIGHT, WRAPPING AROUND IF NECESSARY.
430 X1 = X + L: IF X1 <= A THEN PRINTN LEFT$(r$, c * L): X = X1: GOTO 180
440 PRINTN LEFT$(r$, c * (A - X)): X = X1 - A
450 PRINTN h$ + LEFT$(V$, Y) + LEFT$(r$, c * X): GOTO 180
1000 REM SUBROUTINE TO MAKE STRINGS 40X LONGER.
1010 A$ = A$ + A$ + A$ + A$ + A$: A$ = A$ + A$ + A$ + A$: A$ = A$ + A$: RETURN
1020 REM COLOR CONTROL VALUES (CHR$).
2000 DATA 11,129,28,150,129,158,153,30,159,154,31,156
2010 REM ROUNDED ELBOW CHARACTER NUMBERS (CHR$).
2020 DATA 96,106,96,107,105,125,107,125,96,117,96,105,117,125,106,125
2030 REM 90 DEGREE ELBOW CHARACTER NUMBERS (CHR$).
2040 REM DATA 96,173,96,189,174,125,189,125,96,176,96,174,176,125,173,125
WHILE INKEY$ = "": WEND

ExitMain:
' Reset VGA settings by setting mode.
SCREEN 12: WIDTH 80: SCREEN 0
'SOUND 0, 0: 'Turns off PLAY timer event.
END

C64Pal:
' C64 color palette for SCREEN 0. Set using video card ports. Each
' four values consists of the DAC index and red, green, blue values
' (0 to 63).  Because of hardware compatibility reasons, color 6
' is controlled by 20, and colors 8 to 15 by 59 to 63.
' This palette is a more subdued palette.  It could be changed to
' a palette with brighter, more saturated, colors.
DATA  0, 0, 0, 0, 1, 63,63,63, 2, 32,12,14, 3, 29,51,50
DATA 4 ,35,15,37, 5, 21,43,19, 20,11,11,38, 7, 59,60,28
DATA 56,35,20,10, 57,21,14, 0, 58,49,27,28, 59,18,18,18
DATA 60,30,30,30, 61,42,63,39, 62,28,27,58, 63,44,44,44

' C64 characters 33 to 127, and 161 to 191, 8 hex bytes each.
' The 8 bytes form an 8x8 character, one byte for each row.  The bits in
' each byte determine if a column's pixel is set.
' All other characters on the C64 are blank (e.g., spaces) or control
' characters.
C64Chars:
DATA 181818180000180066666600000000006666FF66FF666600183E603C067C1800
DATA 62660C18306646003C663C3867663F00060C1800000000000C18303030180C00
DATA 30180C0C0C18300000663CFF3C6600000018187E181800000000000000181830
DATA 0000007E0000000000000000001818000003060C183060003C666E7666663C00
DATA 1818381818187E003C66060C30607E003C66061C06663C00060E1E667F060600
DATA 7E607C0606663C003C66607C66663C007E660C18181818003C66663C66663C00
DATA 3C66663E06663C00000018000018000000001800001818300E18306030180E00
DATA 00007E007E00000070180C060C1870003C66060C180018003C666E6E60623C00
DATA 183C667E666666007C66667C66667C003C66606060663C00786C6666666C7800
DATA 7E60607860607E007E606078606060003C66606E66663C006666667E66666600
DATA 3C18181818183C001E0C0C0C0C6C3800666C7870786C66006060606060607E00
DATA 63777F6B6363630066767E7E6E6666003C66666666663C007C66667C60606000
DATA 3C666666663C0E007C66667C786C66003C66603C06663C007E18181818181800
DATA 6666666666663C0066666666663C18006363636B7F77630066663C183C666600
DATA 6666663C181818007E060C1830607E003C30303030303C000C12307C3062FC00
DATA 3C0C0C0C0C0C3C0000183C7E181818180010307F7F301000000000FFFF000000
DATA 081C3E7F7F1C3E001818181818181818000000FFFF0000000000FFFF00000000
DATA 00FFFF000000000000000000FFFF000030303030303030300C0C0C0C0C0C0C0C
DATA 000000E0F038181818181C0F07000000181838F0E0000000C0C0C0C0C0C0FFFF
DATA C0E070381C0E070303070E1C3870E0C0FFFFC0C0C0C0C0C0FFFF030303030303
DATA 003C7E7E7E7E3C000000000000FFFF00367F7F7F3E1C08006060606060606060
DATA 000000070F1C1818C3E77E3C3C7EE7C3003C7E66667E3C001818666618183C00
DATA 0606060606060606081C3E7F3E1C0800181818FFFF181818C0C03030C0C03030
DATA 18181818181818180000033E76363600FF7F3F1F0F070301F0F0F0F0F0F0F0F0
DATA 00000000FFFFFFFFFF0000000000000000000000000000FFC0C0C0C0C0C0C0C0
DATA CCCC3333CCCC3333030303030303030300000000CCCC3333FFFEFCF8F0E0C080
DATA 03030303030303031818181F1F181818000000000F0F0F0F1818181F1F000000
DATA 000000F8F8181818000000000000FFFF0000001F1F181818181818FFFF000000
DATA 000000FFFF181818181818F8F8181818C0C0C0C0C0C0C0C0E0E0E0E0E0E0E0E0
DATA 0707070707070707FFFF000000000000FFFFFF00000000000000000000FFFFFF
DATA 030303030303FFFF00000000F0F0F0F00F0F0F0F00000000181818F8F8000000
DATA F0F0F0F000000000F0F0F0F00F0F0F0F

C64LowerChars:

DATA 181818180000180066666600000000006666FF66FF666600183E603C067C1800
DATA 62660C18306646003C663C3867663F00060C1800000000000C18303030180C00
DATA 30180C0C0C18300000663CFF3C6600000018187E181800000000000000181830
DATA 0000007E0000000000000000001818000003060C183060003C666E7666663C00
DATA 1818381818187E003C66060C30607E003C66061C06663C00060E1E667F060600
DATA 7E607C0606663C003C66607C66663C007E660C18181818003C66663C66663C00
DATA 3C66663E06663C00000018000018000000001800001818300E18306030180E00
DATA 00007E007E00000070180C060C1870003C66060C180018003C666E6E60623C00
DATA 00003C063E663E000060607C66667C0000003C6060603C000006063E66663E00
DATA 00003C667E603C00000E183E1818180000003E66663E067C0060607C66666600
DATA 0018003818183C00000600060606063C0060606C786C66000038181818183C00
DATA 0000667F7F6B630000007C666666660000003C6666663C0000007C66667C6060
DATA 00003E66663E060600007C666060600000003E603C067C0000187E1818180E00
DATA 0000666666663E0000006666663C18000000636B7F3E36000000663C183C6600
DATA 00006666663E0C7800007E0C18307E003C30303030303C000C12307C3062FC00
DATA 3C0C0C0C0C0C3C0000183C7E181818180010307F7F301000000000FFFF000000
DATA 183C667E666666007C66667C66667C003C66606060663C00786C6666666C7800
DATA 7E60607860607E007E606078606060003C66606E66663C006666667E66666600
DATA 3C18181818183C001E0C0C0C0C6C3800666C7870786C66006060606060607E00
DATA 63777F6B6363630066767E7E6E6666003C66666666663C007C66667C60606000
DATA 3C666666663C0E007C66667C786C66003C66603C06663C007E18181818181800
DATA 6666666666663C0066666666663C18006363636B7F77630066663C183C666600
DATA 6666663C181818007E060C1830607E00181818FFFF181818C0C03030C0C03030
DATA 18181818181818183333CCCC3333CCCC3399CC663399CC66F0F0F0F0F0F0F0F0
DATA 00000000FFFFFFFFFF0000000000000000000000000000FFC0C0C0C0C0C0C0C0
DATA CCCC3333CCCC3333030303030303030300000000CCCC3333CC993366CC993366
DATA 03030303030303031818181F1F181818000000000F0F0F0F1818181F1F000000
DATA 000000F8F8181818000000000000FFFF0000001F1F181818181818FFFF000000
DATA 000000FFFF181818181818F8F8181818C0C0C0C0C0C0C0C0E0E0E0E0E0E0E0E0
DATA 0707070707070707FFFF000000000000FFFFFF00000000000000000000FFFFFF
DATA 0103066C7870600000000000F0F0F0F00F0F0F0F00000000181818F8F8000000
DATA F0F0F0F000000000F0F0F0F00F0F0F0F

' Data for macro names.
MacroNames:

DATA ,,,,,WHITE,,,,,,,,RETURN,,,,DOWN,RVSON,HOME,DEL,,,,,,,,RED,RIGHT
DATA GREEN,BLUE,SPACE
DATA POUND,ARROW UP,ARROW LEFT,SHIFT-*,SHIFT-+,CMB--,SHIFT--,PI,CBM-*
DATA ,ORANGE,,,,F1,F3,F5,F7,F2,F4,F6,F8,SHIFT-RETURN,,,BLACK,UP,RVSOFF
DATA CLR,INS,BROWN,LIGHT RED,GREY 1,GREY 2,LIGHT GREEN,LIGHT BLUE
DATA GREY 3,PURPLE,LEFT,YELLOW,CYAN,SHIFT-SPACE,CBM-K,CBM-I
DATA CBM-T,CBM-@,CBM-G,CBM-+,CBM-N,CBM-POUND,SHIFT-POUND,CBM-M
DATA CBM-Q,CBM-D,CBM-Z,CBM-S,CBM-P,CBM-A,CBM-E,CBM-R,CBM-W,CBM-H
DATA CBM-J,CBM-L,CBM-Y,CBM-U,CBM-O,SHIFT-@,CBM-F,CBM-C,CBM-X
DATA CBM-V,CBM-B,SHIFT-*,SHIFT-+,CBM--,SHIFT--,CBM-*,PI

TimerEvent:
PLAY "MB T255 P64"
'PLAY "MB MS T255 L64N0"
Time1 = Time1 + 1
RETURN

' Sets VGA to do blinking or 16 background colors.
SUB Blink (doBlink AS INTEGER)
  DIM n AS INTEGER
  n = INP(&H3DA)    ' Set attribute controller to address mode.
  OUT &H3C0, &H30   ' Specify address &h10 with blink-enable bit.
  IF doBlink THEN
    OUT &H3C0, &HC  ' Enable blinking (Bit 3 set)
  ELSE
    OUT &H3C0, &H4  ' Disable blinking / Enable High Intensity Background (Bit 3 clear)
  END IF
  n = INP(&H3DA)
  OUT &H3C0, &H20   ' Ensure PAS bit is active.
END SUB

' Sets colors like COLOR, but handles 16 background colors.
SUB Color2 (fgc AS INTEGER, bgc AS INTEGER)
  IF bgc > 7 THEN
    COLOR fgc OR 16, bgc AND 15
  ELSE
    COLOR fgc, bgc
  END IF
  C64FG% = fgc
  C64BG% = bgc
END SUB

' Load the C64 Font characters. If doUpper = TRUE, do uppercase & graphics
' characters, opterwise do lowercase & uppercase characters.
SUB LoadC64Font (doUpper AS INTEGER)
  DIM i AS INTEGER, c AS INTEGER, c1 AS INTEGER, c2 AS INTEGER, B AS INTEGER
  DIM A$
  IF doUpper THEN
    RESTORE C64Chars
  ELSE
    RESTORE C64LowerChars
  END IF
  c = 0

  ' Setting FontData() to -1 will preserve IBM fonts for characters not
  ' changed to C64 characters.  E.g., C64 control characters.
  IF FALSE THEN  ' Change FALSE to TRUE to preserve IBM characters.
    FOR i = 0 TO 2047
      FontData(i) = -1
    NEXT i
  END IF

  FOR i = 33 TO 127
    IF (c MOD 4) = 0 THEN
      READ A$
      c1 = 0
    END IF
    FOR B = 0 TO 7
      FontData(i * 8 + B) = VAL("&H" + MID$(A$, (c1 * 8 + B) * 2 + 1, 2))
    NEXT B
    c1 = c1 + 1
    c = c + 1
  NEXT i
  FOR i = 161 TO 191
    IF (c MOD 4) = 0 THEN
      READ A$
      c1 = 0
    END IF
    FOR B = 0 TO 7
      FontData(i * 8 + B) = VAL("&H" + MID$(A$, (c1 * 8 + B) * 2 + 1, 2))
    NEXT B
    c1 = c1 + 1
    c = c + 1
  NEXT i
  ' Copy duplicates.
  FOR i = 192 TO 223
    c1 = i
    c2 = i - 96
    FOR j = 0 TO 7
      FontData(c1 * 8 + j) = FontData(c2 * 8 + j)
    NEXT j
  NEXT i
  FOR i = 224 TO 254
    c1 = i
    c2 = i - 64
    FOR j = 0 TO 7
      FontData(c1 * 8 + j) = FontData(c2 * 8 + j)
    NEXT j
  NEXT i
  c1 = 255
  c2 = 126
  FOR j = 0 TO 7
    FontData(c1 * 8 + j) = FontData(c2 * 8 + j)
  NEXT j
  SetFont FontData(), 255, 0

END SUB

' Loads macro names for C64 control characters.
SUB LoadC64Macros ()
  ' TODO: Use longest macro name and make all names that length.  Then
  ' create a long string by concatenating the names.  INSTR can then be
  ' used to find the index.  Alternatively, create a SELECT CASE with
  ' all of the names.
  DIM i AS INTEGER
  RESTORE MacroNames
  FOR i = 0 TO 32
    READ A$: IF A$ <> "" THEN Macro$(i) = A$
  NEXT i
  FOR i = 33 TO 91: Macro$(i) = CHR$(i): NEXT
  Macro$(34) = "QUOTE"
  READ A$: Macro$(92) = A$
  Macro$(93) = CHR$(93)
  READ A$: Macro$(94) = A$
  READ A$: Macro$(95) = A$
  READ A$: Macro$(96) = A$
  FOR i = 97 TO 122
    Macro$(i) = "SHIFT-" + CHR$(i - 32)
  NEXT i
  FOR i = 123 TO 191
    READ A$: Macro$(i) = A$
  NEXT i
  ' Make macros for duplicates different.
  FOR i = 192 TO 223: Macro$(i) = Macro$(i - 96) + "A": NEXT i
  FOR i = 224 TO 254: Macro$(i) = Macro$(i - 64) + "A": NEXT i
  Macro$(255) = "PIA"

END SUB

' Define custom C64 colors using the VGA DAC ports.
SUB LoadC64Pal ()
  DIM c AS INTEGER, r AS INTEGER, G AS INTEGER, B AS INTEGER
  RESTORE C64Pal
  FOR c = 0 TO 15
    READ n, r, G, B
    OUT &H3C8, n: OUT &H3C9, r: OUT &H3C9, G: OUT &H3C9, B
  NEXT c
END SUB

' LOCATE that wraps the cursor.  This is needed to handle C64 cursor
' movement characters.
SUB LOCATE2 (row%, col%)
  DIM w%, h%, s%, p%
  w% = SWidth
  h% = SHeight
  s% = w% * h%
  p% = ((row% - 1) * w% + col% - 1 + s%) MOD s%
  LOCATE (p% \ w%) + 1, (p% MOD w%) + 1
END SUB

' Unfinshed code that remaps some of the more common C64 PEEKs.
' Peeks default screen memory as if on a C64 (1024 to 2023).
' Peeks color memory as if on a C64 (55296 to 56295).
FUNCTION PeekC64 (addr AS LONG)
  DIM a1 AS LONG
  ' TODO: Handle 53281 and convert to SELECT CASE.
  IF addr > 1023 AND addr < 2048 THEN
    a1 = (addr - 1024) * 2
    DEF SEG = &HB800
  END IF
  IF addr > 55295 AND addr < 56296 THEN
    a1 = (addr - 55296) * 2 + 1
    DEF SEG = &HB800
  END IF
  PeekC64 = PEEK(a1)
  DEF SEG

END FUNCTION

' Unfinshed code that remaps some of the more common C64 POKEs.
' Pokes default screen memory as if on a C64 (1024 to 2023).
' Pokes color memory as if on a C64 (55296 to 56295), nybbles only.
SUB PokeC64 (addr AS LONG, value AS INTEGER)
  DIM a1 AS LONG, v1 AS INTEGER
  ' TODO: Handle 53281 and convert to SELECT CASE.
  ' PokeC64 53281,nc should change all background colors to the poked value nc.
  IF addr > 1023 AND addr < 2048 THEN
    a1 = (addr - 1024) * 2
    DEF SEG = &HB800
    v1 = value
  END IF
  IF addr > 55295 AND addr < 56296 THEN
    a1 = (addr - 55296) * 2 + 1
    DEF SEG = &HB800
    v1 = value AND &HF    ' Make nybble.
  END IF
  POKE a1, v1
  DEF SEG
END SUB

' A version of PRINT that will help convert C64 code.
' It simulates some of the C64 in-line color changing and
' control characters.
SUB PRINTC64 (text$, ret%)
  DIM i%, c$, setPos%
  setPos% = FALSE
  FOR i% = 1 TO LEN(text$)
    c$ = MID$(text$, i%, 1)
    IF setPos% THEN
      LOCATE2 CSRLIN, ASC(c$)
      setPos% = FALSE
    ELSE
      SELECT CASE ASC(c$)
        CASE 1: setPos% = TRUE      ' TAB(n).
        CASE 5: C64FG% = 15            ' Set color to white.
        CASE 8: C64Shift% = FALSE      ' Disable C64 shift.
        CASE 9: C64Shift% = TRUE       ' Enable C64 shift.
        CASE 14: C64LCase% = TRUE      ' Switch to C64 lowercase.
        CASE 17: LOCATE2 CSRLIN + 1, POS(1) ' Move cursor down.
        CASE 18: C64Rev% = TRUE        ' C64 reverse on.
        CASE 19: LOCATE 1, 1        ' Home.
        CASE 20: C64Insrt% = TRUE      ' C64 insert mode mode on.
        CASE 28: C64FG% = 4            ' Change color to dark red.
        CASE 29: LOCATE2 CSRLIN, POS(1) + 1 ' Move cursor right.
        CASE 30: C64FG% = 2            ' Change color to dark green.
        CASE 31: C64FG% = 1            ' Change color to dark blue.
        CASE 129: C64FG% = 6            ' Change color to orange.
        CASE 141: PRINT             ' Print a return.
        CASE 142: C64LCase% = FALSE    ' Switch to C64 uppercase.
        CASE 144: C64FG% = 0           ' Change color to black.
        CASE 145: LOCATE2 CSRLIN - 1, POS(1)' Move cursor up.
        CASE 146: C64Rev% = FALSE      ' C64 reverse off.
        CASE 147: CLS               ' Clear the screen.
        CASE 148: C64Insrt% = FALSE    ' C64 insert mode off.
        CASE 149: C64FG% = 6           ' Set color to brown (dark yellow).
        CASE 150: C64FG% = 12          ' Set color to light red.
        CASE 151: C64FG% = 8           ' Set color to dark gray.
        CASE 152: C64FG% = 7           ' Set color to light gray.
        CASE 153: C64FG% = 10          ' Set color to light green.
        CASE 154: C64FG% = 9           ' Set color to light blue.
        CASE 155: C64FG% = 11          ' Set color to light cyan.
        CASE 156: C64FG% = 5           ' Set color to dark magenta (purple).
        CASE 157: LOCATE2 CSRLIN, POS(1) - 1' Move cursor left.
        CASE 158: C64FG% = 14          ' Set color to yellow.
        CASE 159: C64FG% = 3           ' Set color to dark cyan.
        CASE 160: PRINT " ";        ' Print a space.
        CASE ELSE
          IF C64Rev% THEN
            COLOR C64BG%, C64FG%
          ELSE
            COLOR C64FG%, C64BG%
          END IF
          PRINT c$;
      END SELECT
    END IF
  NEXT i%
  IF ret% THEN
    PRINT
  END IF
END SUB

' Prints text using PRINTC64 with no carriage return.
SUB PRINTN (text$)
  PRINTC64 text$, FALSE
END SUB

' Prints text using PRINTC64 including a carriage return.
SUB PRINTR (text$)
  PRINTC64 text$, TRUE
END SUB

' Sets custom VGA font using bytes.
' FontData()  Array with the bytes that form the characters.
' nChars      Number of sequential characters to put into the video memory.
' char1       First character.
' Notes:      Each byte is duplicated to fill 8x16 memory blocks.  This
'             creates the appearance of 8x8 characters, like on the C64.
SUB SetFont (FontData() AS INTEGER, nChars AS INTEGER, char1 AS INTEGER)
  ' Enter font loading mode.
  ' Synchronous reset.
  OUT &H3C4, 0: OUT &H3C5, &H1
  ' Reconfigure sequencer for plane 2 access.
  OUT &H3C4, 2: OUT &H3C5, &H4  ' Map mask: Write to plane 2 only.
  OUT &H3C4, 4: OUT &H3C5, &H7  ' Memory mode: Sequential access, disable odd/even
  ' Restart sequencer.
  OUT &H3C4, 0: OUT &H3C5, &H3
  ' Configure graphics controller for plane 2 read/write.
  OUT &H3CE, 4: OUT &H3CF, &H2  ' Read map select: read from plane 2.
  OUT &H3CE, 5: OUT &H3CF, &H0  ' Graphics mode: Write mode 0, Read mode 0
  OUT &H3CE, 6: OUT &H3CF, &H0  ' Miscellaneous: Map VGA memory to &HA000-&HBFFF
  ' Copy font data to memory.
  ' TODO:  Consider using BLOAD for speed.
  DEF SEG = &HA000
  iTarget = char1
  FOR j = 0 TO nChars
    offset = iTarget * 32     ' EGA/VGA font slots dedicate 32 bytes per char.
    k = iTarget * 8
    IF FontData(k) >= 0 THEN
      FOR i = 0 TO 7
        POKE offset + 2 * i, FontData(k)
        POKE offset + 2 * i + 1, FontData(k)
        k = k + 1
      NEXT i
    END IF
    iTarget = iTarget + 1
  NEXT j
  
  ' Restore state for 40 column width.
  ' Synchronous reset.
  OUT &H3C4, 0: OUT &H3C5, &H1
  ' Restore clocking & memory map configurations.
  ' For 40 columns set bit 3 (&H08) of index 1 to force "Divide-by-2" dot clock.
  ' If this bit is 0, the video card forces 80-column timings.
  OUT &H3C4, 1: OUT &H3C5, &H9    ' Clocking mode: 8-dot characters + Divide Dot Clock by 2
  OUT &H3C4, 2: OUT &H3C5, &H3    ' Map mask: Restore plane 0 & 1 (text & attributes)
  OUT &H3C4, 4: OUT &H3C5, &H3    ' Memory mode: Restore odd/even addressing.
  ' Restart the sequencer.
  OUT &H3C4, 0: OUT &H3C5, &H3
  ' Restore Graphics Controller registers
  OUT &H3CE, 4: OUT &H3CF, &H0    ' Read Map Select: Restore Plane 0
  OUT &H3CE, 5: OUT &H3CF, &H10   ' Graphics Mode: Restore Odd/Even text bit
  OUT &H3CE, 6: OUT &H3CF, &HE' &HC    ' Miscellaneous: Map text memory to &HB800 for 40-columns
  ' Restore standard BASIC segment.
  DEF SEG

END SUB

' Returns the screen height set using WIDTH.
FUNCTION SHeight ()
  DEF SEG = &H40
  SHeight = PEEK(&H84) + 1
  DEF SEG
END FUNCTION

' Returns the screen width set using WIDTH.
FUNCTION SWidth ()
  DEF SEG = &H40
  SWidth = PEEK(&H4A)
  DEF SEG
END FUNCTION

' Substitute for C64 TAB(n).  It works by inserting an unused CHR$(1) into
' the text followed by the tab value.  PRINTC64 handles the CHR$(1) and
' sets the column to the specified position.
FUNCTION Tab$ (n)
  ' The C64 TAB(n) moves the cursor to column n.
  Tab$ = CHR$(1) + CHR$(n)
END FUNCTION

' Returns a higher resolution time value.  It uses ON PLAY to increase the
' resolution.  The PLAY statement reprograms the clock 4x to about 72 Hz.
' By using the shortest PLAY Pause, and ON PLAY, a common shared variable can
' be updated around 72 times per second.  This is scaled to 60 Hz to match
' C64 jiffies.
FUNCTION TI ()
  TI = Time1 * 2500 \ 3469
END FUNCTION

