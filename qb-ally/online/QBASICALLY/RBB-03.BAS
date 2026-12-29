' QB64 Phoenix Edition
' 200 Pseudo-Random 3D Glossy Balls
' Uses software Phong-style shading + Painter's Algorithm (Z-sort)
' Click or press Space to regenerate, Esc to quit


' OPTION _Explicit
RANDOMIZE TIMER

CONST SW = 800
CONST SH = 600
CONST NUM_BALLS = 200

TYPE BallType
    x AS SINGLE
    y AS SINGLE
    z AS SINGLE
    r AS SINGLE
    cr AS SINGLE
    cg AS SINGLE
    cb AS SINGLE
END TYPE

DIM SHARED Balls(1 TO NUM_BALLS) AS BallType

_TITLE "3D Glossy Balls Demo"

SCREEN 13

LOCATE 3, 4: PRINT "[ Hints ]"
LOCATE 7, 8: PRINT "=> Mouse Click Regenerates"
LOCATE 9, 8: PRINT "=> Space Bar Regenerates"
LOCATE 11, 8: PRINT "=> Escape Exits"

PRINT
SLEEP

SCREEN _NEWIMAGE(SW, SH, 32)

' Normalized light vector (coming from top-left-front)
DIM SHARED lx AS SINGLE, ly AS SINGLE, lz AS SINGLE
DIM llen AS SINGLE

lx = -0.45: ly = -0.55: lz = 0.70
llen = SQR(lx * lx + ly * ly + lz * lz)
lx = lx / llen: ly = ly / llen: lz = lz / llen

GenerateAndDraw

DIM k AS LONG
DO
    k = _KEYHIT
    IF k = 27 THEN EXIT DO ' ESC to quit
    IF k = 32 THEN ' SPACE to regenerate
        GenerateAndDraw
    END IF

    WHILE _MOUSEINPUT
        IF _MOUSEBUTTON(1) THEN
            GenerateAndDraw
            ' Wait for button release
            DO WHILE _MOUSEBUTTON(1)
                _LIMIT 60
                IF _MOUSEINPUT THEN
                END IF
            LOOP
        END IF
    WEND

    _LIMIT 30
LOOP

SYSTEM

' -------------------------------------------------------------------------
SUB GenerateAndDraw
    DIM i AS LONG
    DIM j AS LONG
    DIM k AS LONG

    DIM tmp AS BallType

    COLOR _RGB32(12, 12, 18)
    CLS

    ' Generate 200 balls with pseudo-random positions, sizes, and RG/YB colors
    FOR i = 1 TO NUM_BALLS
        Balls(i).x = 20 + RND * (SW - 40)
        Balls(i).y = 20 + RND * (SH - 40)
        Balls(i).z = RND * 100 ' 0 = farthest, 100 = closest
        Balls(i).r = 16 + RND * 14

        ' Pseudo-random pick from Red, Green, Yellow, Blue
        p = INT(RND * 4)
        SELECT CASE p
            CASE 0 ' Red
                Balls(i).cr = 230: Balls(i).cg = 35: Balls(i).cb = 35
            CASE 1 ' Green
                Balls(i).cr = 40: Balls(i).cg = 205: Balls(i).cb = 65
            CASE 2 ' Yellow
                Balls(i).cr = 245: Balls(i).cg = 215: Balls(i).cb = 35
            CASE 3 ' Blue
                Balls(i).cr = 35: Balls(i).cg = 120: Balls(i).cb = 245
        END SELECT

        ' Subtle brightness variation per ball for depth/variety
        DIM v AS SINGLE
        v = 0.85 + RND * 0.25
        Balls(i).cr = Clamp(Balls(i).cr * v, 0, 255)
        Balls(i).cg = Clamp(Balls(i).cg * v, 0, 255)
        Balls(i).cb = Clamp(Balls(i).cb * v, 0, 255)
    NEXT i

    ' Simple insertion sort back-to-front by Z (Painter's Algorithm)
    FOR i = 2 TO NUM_BALLS
        tmp = Balls(i)
        j = i - 1
        DO WHILE j >= 1
            IF Balls(j).z > tmp.z THEN
                Balls(j + 1) = Balls(j)
                j = j - 1
            ELSE
                EXIT DO
            END IF
        LOOP
        Balls(j + 1) = tmp
    NEXT i

    ' Render all balls
    FOR i = 1 TO NUM_BALLS
        DrawBall Balls(i)
    NEXT i

    _DISPLAY
END SUB

' -------------------------------------------------------------------------
SUB DrawBall (b AS BallType)
    DIM x0 AS LONG : DIM y0 AS LONG
    DIM x1 AS LONG : DIM y1 AS LONG
    DIM px AS LONG : DIM py AS LONG

    DIM dy AS SINGLE : DIM dy AS SINGLE
    DIM r2 AS SINGLE : DIM d2 AS SINGLE
    DIM nz AS SINGLE : DIM nx AS SINGLE : DIM ny AS SINGLE

    DIM diff AS SINGLE : DIM spec AS SINGLE : DIM shade AS SINGLE
    DIM rOut AS SINGLE : DIM gOut AS SINGLE : DIM bOut AS SINGLE

    x0 = INT(b.x - b.r)
    y0 = INT(b.y - b.r)
    x1 = INT(b.x + b.r)
    y1 = INT(b.y + b.r)

    IF x0 < 0 THEN x0 = 0
    IF y0 < 0 THEN y0 = 0
    IF x1 >= SW THEN x1 = SW - 1
    IF y1 >= SH THEN y1 = SH - 1

    r2 = b.r * b.r

    FOR py = y0 TO y1
        dy = (py - b.y)
        FOR px = x0 TO x1
            dx = (px - b.x)
            d2 = dx * dx + dy * dy
            IF d2 <= r2 THEN
                ' Surface normal on the unit hemisphere
                nx = dx / b.r
                ny = dy / b.r
                nz = SQR(1.0 - d2 / r2)

                ' Diffuse lighting (ambient + directional dot product)
                diff = nx * lx + ny * ly + nz * lz
                IF diff < 0 THEN diff = 0
                shade = 0.22 + diff * 0.78

                ' Subtle specular highlight (Blinn-Phong approximation)
                DIM hx AS SINGLE : DIM hy AS SINGLE : DIM hz AS SINGLE
                DIM hlen AS SINGLE : DIM ndoth AS SINGLE
                hx = lx: hy = ly: hz = lz + 1.0
                hlen = SQR(hx * hx + hy * hy + hz * hz)
                ndoth = (nx * hx + ny * hy + nz * hz) / hlen
                IF ndoth > 0 THEN
                    spec = (ndoth ^ 24) * 145
                ELSE
                    spec = 0
                END IF

                rOut = b.cr * shade + spec
                gOut = b.cg * shade + spec
                bOut = b.cb * shade + spec

                IF rOut > 255 THEN rOut = 255
                IF gOut > 255 THEN gOut = 255
                IF bOut > 255 THEN bOut = 255

                PSET (px, py), _RGB32(rOut, gOut, bOut)
            END IF
        NEXT px
    NEXT py
END SUB

FUNCTION Clamp(a, b, c)
  Clamp = Min(Max(a, b), c)
END FUNCTION

FUNCTION Max(a, b)
  IF (a <= b) THEN
    Max = b
  ELSE
    Max = a
  END IF
END FUNCTION

FUNCTION Min(a, b)
  IF (a <= b) THEN
    Min = a
  ELSE
    Min = b
  END IF
END FUNCTION

