' Original Author ~ Selmet Kavala
' Ported Version ~ NyteOwlDave
' Target Platform QB64 Phoenix

_Title "Globe Animation ~ Selmet Kavala"

DefInt A-Z
DECLARE SUB DrawPoints (Colour)
DECLARE SUB SetupBall ()
DECLARE SUB Rotate ()

Const Scale = 120 ' x and y are multiplied by scale and divided by distance
Const Radius = 80 ' mystery constant
Const DelayTime = 1 ' Delay(DelayTime) to slow it down..
Const Slices = 12 ' number of slices
Const PPS = 20 ' points per slice
Const Pi = 3.14

Type PointType
    x As Integer
    y As Integer
    z As Integer
End Type

Dim Shared SW&: Dim Shared SH&
Dim Shared CX&: Dim Shared CY&

Dim Shared points(1 To Slices, 1 To PPS) As PointType
Dim Shared Ball(1 To Slices, 1 To PPS) As PointType
Dim Shared XAngle, YAngle, ZAngle
Dim Shared SinTable(0 To 255) As Integer
Dim Shared CosTable(0 To 255) As Integer
Dim Shared Distance, Dir

For i = 0 To 255
    SinTable(i) = Int(Sin(2 * Pi / 255 * i) * 128)
    CosTable(i) = Int(Cos(2 * Pi / 255 * i) * 128)
Next i

'Screen 7
SW& = 800: SH& = 800
CX& = SW& \ 2
CY& = SH& \ 2

Screen _NewImage(SW&, SH&, 32)

Distance = 100: Dir = -1.3

SetupBall

XAngle = 0
YAngle = 0
ZAngle = 0

Color 0, _RGB32(3, 33, 33)

Do
    _Limit 30
    Rotate: Cls
    DrawPoints _RGB32(250, 215, 15)
    XAngle = XAngle + 3
    YAngle = YAngle + 2
    ZAngle = ZAngle + 1
    Distance = Distance + Dir
    If XAngle > 250 Then XAngle = 0
    If YAngle > 250 Then YAngle = 0
    If ZAngle > 250 Then ZAngle = 0
    If Distance >= 300 Then Dir = -1.75
    If Distance <= 30 Then Dir = 1.05
Loop Until InKey$ <> ""

End

'{mystery procedure}
Sub DrawPoints (Colour)
    ' Colour = 15
    For i = 1 To Slices
        For i2 = 1 To PPS
            If (points(i, i2).Z >= 0) _
            And (points(i, i2).x < SW&) And (points(i, i2).x >= 0) _
            And (points(i, i2).y >= 0) And (points(i, i2).y < SH&) Then
                PSet (points(i, i2).x, points(i, i2).y), Colour
            End If
        Next i2
    Next i
End Sub

Sub Rotate
    'UPDATES all (X,Y,Z) coordinates according to XAngle,YAngle,ZAngle

    For i = 1 To Slices
        For i2 = 1 To PPS
            '{rotate on X-axis}
            TempY = (Ball(i, i2).y * CosTable(XAngle) - Ball(i, i2).z * SinTable(XAngle)) / 128
            TempZ = (Ball(i, i2).y * SinTable(XAngle) + Ball(i, i2).z * CosTable(XAngle)) / 128
            ' {rotate on y-anis}
            TempX = (Ball(i, i2).x * CosTable(YAngle) - TempZ * SinTable(YAngle)) / 128
            TempZ = (Ball(i, i2).x * SinTable(YAngle) + TempZ * CosTable(YAngle)) / 128
            '{rotate on z-axis}
            OldTempX = TempX
            TempX = (TempX * CosTable(ZAngle) - TempY * SinTable(ZAngle)) / 128
            TempY = (OldTempX * SinTable(ZAngle) + TempY * CosTable(ZAngle)) / 128
            points(i, i2).x = (TempX * Scale) / Distance + CX&
            points(i, i2).y = (TempY * Scale) / Distance + CY&
            points(i, i2).z = TempZ
        Next i2
    Next i
End Sub

'{sets up the ball's data..}
Sub SetupBall ' {set up the points}
    For SliceLoop = 1 To Slices
        Phi! = Pi / Slices * SliceLoop ' 0 <= Phi <= Pi
        For PPSLoop = 1 To PPS
            Theta! = 2 * Pi / PPS * PPSLoop ' 0 <= Theta <= 2*Pi
            '{convert Radius,Thetha,Phi to (x,y,z) coordinates}
            Ball(SliceLoop, PPSLoop).y = Int(Radius * Sin(Phi!) * Cos(Theta!))
            Ball(SliceLoop, PPSLoop).x = Int(Radius * Sin(Phi!) * Sin(Theta!))
            Ball(SliceLoop, PPSLoop).z = Int(Radius * Cos(Phi!))
        Next PPSLoop
    Next SliceLoop
End Sub

