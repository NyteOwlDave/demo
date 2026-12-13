_Title "Area Problem #42"

Const Gold~& = _RGB32(255, 205, 15)
Const Red~& = _RGB32(255, 20, 20)
Const Blue~& = _RGB32(20, 20, 255)
Const Black~& = _RGB32(0, 0, 0)

Dim Shared O As Double
Dim Shared A As Double
Dim Shared H As Double

Dim Shared deg#
Dim Shared rad#

Dim Shared area#

Dim Shared ans#

Screen _NewImage(640, 640, 32)
Window (-8, 4)-(8, -12)

O = 6
H = 12
A = Sqr(H * H - O * O)

rad# = _Acos(A / H)
deg# = Degrees#(rad#)

area# = O * A
ans# = area# * 0.5

Render
Stats
Author

End

Sub Render ()

    Color Gold~&, Black~&
    Cls

    WH = 0.5 * A
    HH = 0.5 * O

    rho = O
    gap = 0.1

    xr = WH: xl = -WH
    yt = HH: yb = -HH

    Line (xl, yt)-(xr, yb), , BF

    Circle (xl, yt), rho, Black~&
    Paint (xl + gap, yt - gap), Red~&, Black~&

    Circle (xr, yb), rho, Black~&
    Paint (xr - gap, yb + gap), Blue~&, Black~&

    rho# = H * 0.52
    theta# = Radians#(-55)
    x = xl + rho# * Cos(theta#)
    y = yt + rho# * Sin(theta#)
    Paint (x, y), Red~&, Black~&
    'Circle (x, y), 1

    theta# = Radians#(-55 + 180)
    x = xr + rho# * Cos(theta#)
    y = yb + rho# * Sin(theta#)
    Paint (x, y), Blue~&, Black~&
    'Circle (x, y), 1

    Line (xl, yt)-(xr, yb), Gold&, B

End Sub

Function Degrees# (rad#)
    Degrees# = rad# * 180 / _Pi
End Function

Function Radians# (deg#)
    Radians# = deg# * _Pi / 180
End Function

Function Scale# (deg#)
    rad# = Radians#(deg#)
    Scale# = Cos(rad#)
End Function

Function Radius# (deg#, z#)
    Radius# = z# * Scale#(deg#)
End Function

Sub Stats ()
    COL% = 16
    ROW% = 25
    Color Gold~&, Black~&
    Locate ROW%, COL%
    Print "ADJ ="; A, "Radians ="; rad#;
    Locate ROW% + 1, COL%
    Print "OPP ="; O, , "Degrees ="; deg#
    Locate ROW% + 2, COL%
    Print "HYP ="; H;
    Locate ROW% + 4, COL%
    Print "Total Area = "; area#;
    Locate ROW% + 5, COL%
    Print "Answer     = "; ans#;
    Print
End Sub

Sub Author ()
    COL% = 26
    ROW% = 33
    Color Gold~&, Black~&
    Locate ROW%, COL%
    Print "[ Programmer : NyteOwlDave ]";
End Sub

