' QB64 Phoenix Edition
' 200 Pseudo-Random 3D Glossy Balls
' Uses software Phong-style shading + Painter's Algorithm (Z-sort)
' Click or press Space to regenerate, Esc to quit


Option _Explicit
Randomize Timer

Const SW = 800
Const SH = 600
Const NUM_BALLS = 200

Type BallType
    x As Single
    y As Single
    z As Single
    r As Single
    cr As Single
    cg As Single
    cb As Single
End Type

Dim Shared Balls(1 To NUM_BALLS) As BallType

_Title "3D Glossy Balls Demo"

Screen 13

Locate 3, 4: Print "[ Hints ]"
Locate 7, 8: Print "=> Mouse Click Regenerates"
Locate 9, 8: Print "=> Space Bar Regenerates"
Locate 11, 8: Print "=> Escape Exits"

Print
Sleep

Screen _NewImage(SW, SH, 32)

' Normalized light vector (coming from top-left-front)
Dim Shared lx As Single, ly As Single, lz As Single
Dim As Single llen

lx = -0.45: ly = -0.55: lz = 0.70
llen = Sqr(lx * lx + ly * ly + lz * lz)
lx = lx / llen: ly = ly / llen: lz = lz / llen

GenerateAndDraw

Dim k As Long
Do
    k = _KeyHit
    If k = 27 Then Exit Do ' ESC to quit
    If k = 32 Then ' SPACE to regenerate
        GenerateAndDraw
    End If

    While _MouseInput
        If _MouseButton(1) Then
            GenerateAndDraw
            ' Wait for button release
            Do While _MouseButton(1)
                _Limit 60
                If _MouseInput Then
                End If
            Loop
        End If
    Wend

    _Limit 30
Loop

System

' -------------------------------------------------------------------------
Sub GenerateAndDraw
    Dim As Long i, j, p
    Dim As BallType tmp

    Color _RGB32(12, 12, 18)
    Cls

    ' Generate 200 balls with pseudo-random positions, sizes, and RG/YB colors
    For i = 1 To NUM_BALLS
        Balls(i).x = 20 + Rnd * (SW - 40)
        Balls(i).y = 20 + Rnd * (SH - 40)
        Balls(i).z = Rnd * 100 ' 0 = farthest, 100 = closest
        Balls(i).r = 16 + Rnd * 14

        ' Pseudo-random pick from Red, Green, Yellow, Blue
        p = Int(Rnd * 4)
        Select Case p
            Case 0 ' Red
                Balls(i).cr = 230: Balls(i).cg = 35: Balls(i).cb = 35
            Case 1 ' Green
                Balls(i).cr = 40: Balls(i).cg = 205: Balls(i).cb = 65
            Case 2 ' Yellow
                Balls(i).cr = 245: Balls(i).cg = 215: Balls(i).cb = 35
            Case 3 ' Blue
                Balls(i).cr = 35: Balls(i).cg = 120: Balls(i).cb = 245
        End Select

        ' Subtle brightness variation per ball for depth/variety
        Dim As Single v
        v = 0.85 + Rnd * 0.25
        Balls(i).cr = _Clamp(Balls(i).cr * v, 0, 255)
        Balls(i).cg = _Clamp(Balls(i).cg * v, 0, 255)
        Balls(i).cb = _Clamp(Balls(i).cb * v, 0, 255)
    Next i

    ' Simple insertion sort back-to-front by Z (Painter's Algorithm)
    For i = 2 To NUM_BALLS
        tmp = Balls(i)
        j = i - 1
        Do While j >= 1
            If Balls(j).z > tmp.z Then
                Balls(j + 1) = Balls(j)
                j = j - 1
            Else
                Exit Do
            End If
        Loop
        Balls(j + 1) = tmp
    Next i

    ' Render all balls
    For i = 1 To NUM_BALLS
        DrawBall Balls(i)
    Next i

    _Display
End Sub

' -------------------------------------------------------------------------
Sub DrawBall (b As BallType)
    Dim As Long x0, y0, x1, y1, px, py
    Dim As Single dx, dy, r2, d2, nz, nx, ny
    Dim As Single diff, spec, rOut, gOut, bOut, shade

    x0 = Int(b.x - b.r)
    y0 = Int(b.y - b.r)
    x1 = Int(b.x + b.r)
    y1 = Int(b.y + b.r)

    If x0 < 0 Then x0 = 0
    If y0 < 0 Then y0 = 0
    If x1 >= SW Then x1 = SW - 1
    If y1 >= SH Then y1 = SH - 1

    r2 = b.r * b.r

    For py = y0 To y1
        dy = (py - b.y)
        For px = x0 To x1
            dx = (px - b.x)
            d2 = dx * dx + dy * dy
            If d2 <= r2 Then
                ' Surface normal on the unit hemisphere
                nx = dx / b.r
                ny = dy / b.r
                nz = Sqr(1.0 - d2 / r2)

                ' Diffuse lighting (ambient + directional dot product)
                diff = nx * lx + ny * ly + nz * lz
                If diff < 0 Then diff = 0
                shade = 0.22 + diff * 0.78

                ' Subtle specular highlight (Blinn-Phong approximation)
                Dim As Single hx, hy, hz, hlen, ndoth
                hx = lx: hy = ly: hz = lz + 1.0
                hlen = Sqr(hx * hx + hy * hy + hz * hz)
                ndoth = (nx * hx + ny * hy + nz * hz) / hlen
                If ndoth > 0 Then
                    spec = (ndoth ^ 24) * 145
                Else
                    spec = 0
                End If

                rOut = b.cr * shade + spec
                gOut = b.cg * shade + spec
                bOut = b.cb * shade + spec

                If rOut > 255 Then rOut = 255
                If gOut > 255 Then gOut = 255
                If bOut > 255 Then bOut = 255

                PSet (px, py), _RGB32(rOut, gOut, bOut)
            End If
        Next px
    Next py
End Sub

