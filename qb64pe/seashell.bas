
_Title "Sea Shell ~ NyteOwlDave"

Dim Shared SW, SH, CX, CY, RHO, PHI

SW = 400: CX = SW / 2
SH = 600: CY = SH / 2

RHO = Min(CX, CY) * 0.75
PHI = _Pi * 2

Screen _NewImage(SW, SH, 32)
Color _RGB(255, 205, 15), _RGB(8, 8, 22)
Cls

' DesiredResult
FailedResult

Sleep: End

Sub Dot (x, y)
    Circle (x, y), 5
    Paint (x + 1, y + 2),
End Sub

Sub Ring (x, y)
    Circle (x, y), 3
End Sub

Function Min (a, b)
    If (a <= b) Then
        Min = a
    Else
        Min = b
    End If
End Function

Sub DesiredResult
    Let spin = _Pi / 2
    Color _RGB(255, 128, 128)
    Dot CX, CY
    For i = 0 To 9
        t = spin + (0.1 * i) * PHI
        x = CX + RHO * Cos(t)
        y = CY - RHO * Sin(t)
        If i = 1 Then
            Color _RGB(250, 205, 15)
        End If
        Line (CX, CY)-(x, y)
        Ring x, y
        xo = x: yo = y
    Next i
    Circle (CX, CY), RHO
End Sub

Sub FailedResult
    Dim xf, yf, xo, yo
    Color _RGB(250, 205, 15)
    Dot CX, CY
    For i = 0 To 9
        t = (0.1 * i) * PHI
        x = CX + RHO * Cos(t)
        y = CX + RHO * Sin(t)
        Line (CX, CY)-(x, y)
        If i = 0 Then
            xf = x: yf = y
        Else
            Line (xo, yo)-(x, y)
        End If
        Ring x, y
        xo = x: yo = y
    Next i

    Line (xo, yo)-(xf, yf)
End Sub


