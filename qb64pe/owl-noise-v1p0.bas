_Title "Owl Noise 1.0"

Screen _NewImage(1024, 1024, 32)

Const ROWS = 1024
Const COLS = 1024

Const BGC = _RGB32(255, 0, 255)
Const ICC = _RGB32(22, 64, 64)
Const ITC = _RGB32(242, 242, 242)

Const Gold& = _RGB32(255, 205, 15)
Const Blue& = _RGB32(12, 12, 255)
Const DkBlue& = _RGB32(0, 0, 84)

For row = 1 To ROWS
    y = row - 1: yn! = ((ROWS - row) / ROWS)
    For col = 1 To COLS
        x = col - 1: xn! = ((COLS - col) / COLS)
        zn! = (0.18 * yn! + 0.82 * xn!) * 0.5
        RandColor xn!, yn!, zn!
        Line (x, y)-(RandX%, RandY%)
    Next col
    Circle (0, 0), 1 + (y Mod 3) + (y * 3) Mod ROWS
Next row

Locate 2, 2: Color Gold&, DkBlue&
Print "Again (Y/n) ";: Input A$
A$ = UCase$(A$)
If A$ <> "N" Then Run

End

Function RandX%
    RandX% = Int(Rnd * COLS)
End Function

Function RandY%
    RandY% = Int(Rnd * ROWS)
End Function

Function RandMode%
    RandMode% = 1 + Int(Rnd * 3)
End Function

Sub RandColor (xn!, yn!, zn!)
    Select Case RandMode%
        Case 1:
            r% = Int(yn! * 220 + Rnd * 25)
            g% = Int(xn! * 220 + Rnd * 25)
            b% = Int(zn! * 220 + Rnd * 25)
        Case 2:
            g% = Int(yn! * 220 + Rnd * 25)
            b% = Int(xn! * 220 + Rnd * 25)
            r% = Int(zn! * 220 + Rnd * 25)
        Case 3:
            b% = Int(yn! * 220 + Rnd * 25)
            r% = Int(xn! * 220 + Rnd * 25)
            g% = Int(zn! * 220 + Rnd * 25)
    End Select
    Color _RGB32(r%, g%, b%)
End Sub
End

Sub DrawDot (x, y, r)
    Circle (x, y), r
End Sub

Sub FillDot (x, y)
    DrawDot x, y, SIZE
    Paint (x, y)
End Sub

Sub DrawRect (x, y, w, h)
    zx = x + w: zy = y + h
    Line (x, y)-(zx, zy), , B
End Sub

Sub FillRect (x, y, w, h)
    zx = x + w: zy = y + h
    Line (x, y)-(zx, zy), , BF
End Sub

Sub DrawSeg (x1, y1, x2, y2)
    Line (x1, y1)-(x2, y2)
End Sub


