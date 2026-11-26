
'
' Source : John Penner
' Group  : BASIC Programming
' Date   : 2026-NOV-14
' Tweaks : NyteOwlDave
'

_Title "Minsky Circle ~ John Penner"

Dim Shared SW%
Dim Shared SH%

SW% = 640
SH% = 480

Screen _NewImage(SW%, SH%, 32)

Dim Shared x As Long
Dim Shared y As Long
Dim i As Integer

x = 200
y = 0
cx = SW% / 2
cy = SH% / 2

imax% = 101

' Draw Initial Point
xp = x + cx
yp = y + cy
PSet (xp, yp), _RGB32(0, 255, 180)

' Connect Remaining Points w/ Line Segs
For i = 0 To imax%
    xp = (x + cx)
    yp = (y + cy)
    Line -(xp, yp), _RGB32(0, 255, 180)
    'PSet (xp, yp), _RGB32(0, 255, 180)
    Minsky x, y
Next i

Sleep
End

' x, y are old values (shared)
' xn, yn are new values
Sub Minsky (xn As Long, yn As Long)
    x = x - _ShR(yn, 4)
    y = y + _ShR(xn, 4)
End Sub

' Lines Slow Down the Algorithm
' They also remove gaps between points


