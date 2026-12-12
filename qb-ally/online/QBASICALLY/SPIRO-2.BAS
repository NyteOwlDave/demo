_TITLE "Spirograph 2 ~ NyteOwlDave"

DIM SHARED SLICES AS INTEGER
DIM SHARED START AS INTEGER
DIM SHARED GAP AS INTEGER
DIM SHARED ACCEL AS INTEGER
DIM SHARED RHO AS INTEGER
DIM SHARED PHI AS SINGLE
DIM SHARED TAU AS SINGLE

DIM SHARED Buf&

PHI = 2 * _PI
TAU = _PI / 2

Buf& = _NEWIMAGE(800, 800, 32)

100 Flip

COLOR _RGB32(255, 205, 15)

PRINT

' Try These : 
'  777 , 77 ,  7 , 11
'  777 , 11 , 77 ,  7
' 1235 , 11 , 99 , 11
'  222 , 2  , 15 , 57

Indent: INPUT "SLICES > ", SLICES
Indent: INPUT "START  > ", START
Indent: INPUT "GAP    > ", GAP
Indent: INPUT "ACCEL  > ", ACCEL

RHO = 90

PRINT
Indent: INPUT "Animate (y/N) ? "; A$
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
        IF INKEY$ <> "" THEN
            WHILE INKEY$ <> "": WEND
            EXIT DO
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
        R% = NextAfter%(G%, 7)
        G% = NextAfter%(B%, 5)
        B% = NextAfter%(R%, 3)
    NEXT x

END SUB

FUNCTION NextAfter% (C%, I%)
    C% = (C% + I%)
    NextAfter% = C% MOD 255
END FUNCTION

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



