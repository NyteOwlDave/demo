_TITLE "Spirograph 3.1 ~ NyteOwlDave"

' Added    : Random SPIN
' Modified : Color Channel Deltas

DIM SHARED SLICES AS INTEGER
DIM SHARED START AS INTEGER
DIM SHARED GAP AS INTEGER
DIM SHARED ACCEL AS INTEGER
DIM SHARED SPIN AS INTEGER
DIM SHARED RHO AS INTEGER
DIM SHARED PHI AS SINGLE
DIM SHARED TAU AS SINGLE

DIM SHARED Buf&
DIM SHARED RandMode%

RANDOMIZE TIMER

PHI = 2 * _PI
TAU = _PI / 2

Buf& = _NEWIMAGE(800, 800, 32)

100 Flip

COLOR _RGB32(255, 205, 15)

PRINT
Indent: PRINT "Enter Nothing to Use Defaults"
Indent: PRINT "Enter -1 for SLICES to Use Random Mode"
PRINT

' Try These :
'  777 , 77 ,  7 , 11
'  777 , 11 , 77 ,  7
' 1235 , 11 , 99 , 11
'  222 , 2  , 15 , 57

Indent: INPUT "SLICES > ", SLICES

IF SLICES = -1 THEN
    RandMode% = 1
    RandParams
ELSE
    RandMode% = 0
    Indent: INPUT "START  > ", START
    Indent: INPUT "GAP    > ", GAP
    Indent: INPUT "ACCEL  > ", ACCEL
END IF

RHO = 90
SPIN = 1

PRINT
Indent: INPUT "Animate? (y/N) ", A$
A$ = UCASE$(A$)

IF (A$ = "Y") THEN
    Animate
ELSE
    DrawFigure
END IF

Snooze

COLOR _RGB32(255, 205, 15)
Indent: INPUT "Again? (Y/n) ", A$
A$ = UCASE$(A$)
IF A$ <> "N" THEN GOTO 100

END

SUB Animate ()
    FRAMES = 0
    DR = -1
    DG = 1
    DO
        _DELAY 0.025
        DrawFigure
        IF RHO < 10 THEN DR = 1
        IF RHO > 90 THEN DR = -1
        RHO = RHO + DR
        IF GAP < 2 THEN DG = 1
        IF GAP > (SLICES - 2) THEN DG = -1
        GAP = GAP + DG
        START = (START + SPIN) MOD SLICES
        IF INKEY$ <> "" THEN
            WHILE INKEY$ <> "": WEND
            EXIT DO
        END IF
        IF RandMode% <> 0 THEN
            FRAMES = FRAMES + 1
            IF FRAMES > 250 THEN
                FRAMES = 0
                RandParams
                SPIN = RAND%(-5, 5)
            END IF
        END IF
    LOOP
END SUB

SUB DrawFigure ()

    Flip

    R% = 255
    G% = 205
    B% = 15

    IF SLICES < 1 THEN SLICES = 99
    IF START < 1 THEN START = 0
    IF GAP < 1 THEN GAP = 23

    START = START MOD SLICES
    GAP = GAP MOD SLICES
    ACCEL = ACCEL MOD SLICES

    DT = PHI / SLICES

    S1 = START

    CIRCLE (0, 0), RHO

    FOR x = 1 TO SLICES
        S2 = S1 + GAP
        t1 = S1 * DT + TAU + x * DT
        x1 = RHO * COS(t1)
        y1 = RHO * SIN(t1)
        t2 = S2 * DT + TAU + x * DT
        x2 = RHO * COS(t2)
        y2 = RHO * SIN(t2)
        COLOR _RGB32(R%, G%, B%)
        LINE (x1, y1)-(x2, y2)
        S1 = S1 + 1
        GAP = (GAP + ACCEL) MOD SLICES
        R% = NextAfter%(G%, 3)
        G% = NextAfter%(B%, 5)
        B% = NextAfter%(R%, 7)
    NEXT x

    Readout

END SUB

FUNCTION NextAfter% (C%, I%)
    C% = (C% + I%)
    NextAfter% = C% MOD 255
END FUNCTION

FUNCTION RAND% (lo%, hi%)
    LET diff% = hi% - lo%
    LET n = RND * diff%
    RAND% = lo% + INT(n) - 1
END FUNCTION

SUB RandParams ()
    SLICES = RAND(1, 999)
    START = RAND(1, SLICES - 1)
    GAP = RAND(1, SLICES - 1)
    ACCEL = RAND(1, GAP)
END SUB

SUB Indent ()
    LOCATE , 5
END SUB

SUB Flip ()
    SCREEN Buf&: CLS
    WINDOW (-100, 100)-(100, -100)
END SUB

SUB Snooze ()
    SLEEP
    WHILE INKEY$ <> "": WEND
END SUB

SUB Readout ()
    COLOR _RGB32(255, 205, 15)
    LOCATE 48, 2
    PRINT "["; SLICES; " : ";
    PRINT START; " : ";
    PRINT GAP; " : ";
    PRINT ACCEL; "]"
END SUB

