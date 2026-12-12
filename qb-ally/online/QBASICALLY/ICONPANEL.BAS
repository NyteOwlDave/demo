' ICONPANEL.BAS

CONST SIZE = 64
CONST GAPS = 4
CONST ROWS = 14
CONST COLS = 16

CONST SW = SIZE * COLS
CONST SH = SIZE * ROWS

SCREEN _NEWIMAGE(SW, SH, 32)

CONST BGC = _RGB32(0, 0, 0)

CONST ICC = _RGB32(255, 0, 255)
CONST IBC = _RGB32(22, 64, 64)
CONST IFC = _RGB32(242, 242, 242)

Goodbye

MainMenu:
DO
    Cls2
    LOCATE 2, 10: PRINT "Your Option:"
    LOCATE 4, 10: PRINT "1) Font Panel"
    LOCATE 5, 10: PRINT "2) Complete Font Glyphs"
    LOCATE 6, 10: PRINT "3) Mini Font Glyphs"
    LOCATE 7, 10: PRINT "Q) Quit"
    LOCATE 9, 10:
    SELECT CASE UserOption$
        CASE "1": GOTO Part1
        CASE "2": GOTO Part2
        CASE "3": GOTO Part3
        CASE "Q": Goodbye
    END SELECT
LOOP

Part1: Cls2
FOR row = 1 TO ROWS
    y = (row - 1) * SIZE + GAPS / 2
    FOR col = 1 TO COLS
        x = (col - 1) * SIZE + GAPS / 2
        DrawCell x, y
    NEXT col
NEXT row
GOTO PartZZZ

Part2: Cls2
PRINT: TopArrows
FOR y = 2 TO 15
    PRINT
    z = y * 16
    FOR x = 0 TO 15
        PRINT " "; CHR$(z + x);
    NEXT x
    PRINT
NEXT y
PRINT: BtmArrows
GOTO PartZZZ

Part3: Cls2
PRINT: TopArrows: PRINT
DO
    READ L$
    LOCATE , 2: IF L$ = "[FF]" THEN EXIT DO
    PRINT L$: PRINT
LOOP
BtmArrows
GOTO PartZZZ

PartZZZ: SLEEP: GOTO MainMenu

FUNCTION Trim$ (s$)
    Trim$ = LTRIM$(RTRIM$(s$))
END FUNCTION

FUNCTION UserOption$ ()
    INPUT s$
    UserOption$ = RTRIM$(LTRIM$(UCASE$(s$)))
END FUNCTION

SUB Cls2 ()
    COLOR IFC, BGC
    CLS
END SUB

SUB Goodbye ()
  SCREEN 1
  COLOR 2, 0
  CLS
  PRINT
  PRINT "  > Adios!"
  PRINT "  > Bon Voyage!"
  PRINT "  > See Ya, Chum!"
  PRINT "  > _"
  PRINT
  END
END SUB

SUB DrawDot (x, y, r)
    COLOR IBC
    CIRCLE (x, y), r
    PAINT (x, y), IBC, IBC
END SUB

SUB DrawRect (x, y, w, h)
    LINE (x, y)-(x + w, y + h), ICC, BF
END SUB

SUB DrawCell (x, y)
    sz = (SIZE - GAPS)
    c = sz / 2
    r = c - GAPS / 2
    DrawRect x, y, sz, sz
    DrawDot c + x, c + y, r
END SUB

SUB TopArrows ()
    LOCATE , 2: PRINT "0 1 2 3 4 5 6 7 8 9 A B C D E F"
    LOCATE , 2: PRINT "| | | | | | | | | | | | | | | |"
    LOCATE , 2: PRINT "v v v v v v v v v v v v v v v v"
END SUB

SUB BtmArrows ()
    LOCATE , 2: PRINT "^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^"
    LOCATE , 2: PRINT "| | | | | | | | | | | | | | | |"
    LOCATE , 2: PRINT "0 1 2 3 4 5 6 7 8 9 A B C D E F"
END SUB

DATA "@ A B C D E F G H I J K L M N O"
DATA "P Q R S T U V W X Y Z + = - _ '"
DATA "1 2 3 4 5 6 7 8 9 0 \ / , . ; :"
DATA "! @ # $ % ^ & * ( ) [ ] < > { }"
DATA "[FF]"

