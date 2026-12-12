' ICONPANEL.BAS

Const SIZE = 64
Const GAPS = 4
Const ROWS = 14
Const COLS = 16

Const SW = SIZE * COLS
Const SH = SIZE * ROWS

Screen _NewImage(SW, SH, 32)

Const BGC = _RGB32(0, 0, 0)

Const ICC = _RGB32(255, 0, 255)
Const IBC = _RGB32(22, 64, 64)
Const IFC = _RGB32(242, 242, 242)


MainMenu:
Do
    Cls2
    Locate 2, 10: Print "Your Option:"
    Locate 4, 10: Print "1) Font Panel"
    Locate 5, 10: Print "2) Complete Font Glyphs"
    Locate 6, 10: Print "3) Mini Font Glyphs"
    Locate 7, 10: Print "Q) Quit"
    Locate 9, 10:
    Select Case UserOption$
        Case "1": GoTo Part1
        Case "2": GoTo Part2
        Case "3": GoTo Part3
        Case "Q": Goodbye
    End Select
Loop

Part1: Cls2
For row = 1 To ROWS
    y = (row - 1) * SIZE + GAPS / 2
    For col = 1 To COLS
        x = (col - 1) * SIZE + GAPS / 2
        DrawCell x, y
    Next col
Next row
GoTo PartZZZ

Part2: Cls2
Print: TopArrows
For y = 2 To 15
    Print
    z = y * 16
    For x = 0 To 15
        Print " "; Chr$(z + x);
    Next x
    Print
Next y
Print: BtmArrows
GoTo PartZZZ

Part3: Cls2
Print: TopArrows: Print
Do
    Read L$
    Locate , 2: If L$ = "[FF]" Then Exit Do
    Print L$: Print
Loop
BtmArrows
GoTo PartZZZ

PartZZZ: Sleep: GoTo MainMenu

Function Trim$ (s$)
    Trim$ = LTrim$(RTrim$(s$))
End Function

Function UserOption$ ()
    Input s$
    UserOption$ = RTrim$(LTrim$(UCase$(s$)))
End Function

Sub Cls2 ()
    Color IFC, BGC
    Cls
End Sub

Sub Goodbye ()
    Screen 1
    Color 0, 3
    Cls
    Print
    Print "  > Adios!"
    Print "  > Bon Voyage!"
    Print "  > See Ya, Chum!"
    Print "  > _"
    Print
    End
End Sub

Sub DrawDot (x, y, r)
    Color IBC
    Circle (x, y), r
    Paint (x, y), IBC, IBC
End Sub

Sub DrawRect (x, y, w, h)
    Line (x, y)-(x + w, y + h), ICC, BF
End Sub

Sub DrawCell (x, y)
    sz = (SIZE - GAPS)
    c = sz / 2
    r = c - GAPS / 2
    DrawRect x, y, sz, sz
    DrawDot c + x, c + y, r
End Sub

Sub TopArrows ()
    Locate , 2: Print "0 1 2 3 4 5 6 7 8 9 A B C D E F"
    Locate , 2: Print "| | | | | | | | | | | | | | | |"
    Locate , 2: Print "v v v v v v v v v v v v v v v v"
End Sub

Sub BtmArrows ()
    Locate , 2: Print "^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^ ^"
    Locate , 2: Print "| | | | | | | | | | | | | | | |"
    Locate , 2: Print "0 1 2 3 4 5 6 7 8 9 A B C D E F"
End Sub

Sub PointTest ()
    r = Point(5, 7)
End Sub

Data "@ A B C D E F G H I J K L M N O"
Data "P Q R S T U V W X Y Z + = - _ '"
Data "1 2 3 4 5 6 7 8 9 0 \ / , . ; :"
Data "! @ # $ % ^ & * ( ) [ ] < > { }"
Data "[FF]"

