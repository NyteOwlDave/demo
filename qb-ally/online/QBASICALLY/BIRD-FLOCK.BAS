' "Bird Flocks" animated using palette rotation.  The bird shape is from
' Richard Keizer's "Voogel" post to Facebook (thanks).
' Bobby Brightling

CONST bird = 1 ' Set to 1 for long-tail bird or -1 for long-neck bird.
CONST BSIZE = 2 ' Bird scaling factor.
CONST s1 = 10 ' Velocity (v) scaling.
CONST s2 = 1 ' dv scaling.
CONST s3 = .5 ' ddv scaling.
CONST XM = 640 ' Screen x-maximum (used for wrap-around).
CONST YM = 480 ' Screen y-maximum (used to wrap-around).

DIM pal&(31) ' Palette values.
DIM bx(13), by(13) ' Bird shape coordinates.
' Read in bird.
FOR n = 1 TO 13: READ x0, y0: bx(n) = x0 * BSIZE: by(n) = y0 * BSIZE: NEXT n
RANDOMIZE TIMER
SCREEN 12
' Set up palette array.  White for the birds and a grayish-blue for sky.
birdColor& = 256& * 256& * 63 + 256& * 63 + 63
sky& = 256& * 256& * 32 + 256& * 24 + 12
FOR i = 0 TO 31
    pal&(i) = sky&
NEXT i
pal&(1) = birdColor&
pal&(17) = birdColor&
palOffset% = 0
' Initialize position, velocity, and higher order changes.
x = 0: y = 0
dx = (RND + 1) * s1 / 2: dy = (RND + 1) * s1 / 2
dx2 = (RND * 2 - 1) * s2: dy2 = (RND * 2 - 1) * s2
dx3 = (RND * 2 - 1) * s3: dy3 = (RND * 2 - 1) * s3
' Main loop.
DO
    ' Update changes.
    dx3 = (RND * 2) - 1
    dy3 = SGN((RND * 2) - 1) * SQR(1 - dx3 * dx3)
    dx3 = s3 * dx3: dy3 = s3 * dy3
    dx2 = dx2 + dx3: IF ABS(dx2) > s2 THEN dx2 = s2 * SGN(dx2)
    dy2 = dy2 + dy3: IF ABS(dy2) > s2 THEN dy2 = s2 * SGN(dy2)
    dx = dx + dx2: IF ABS(dx) > s1 THEN dx = s1 * SGN(dx)
    dy = dy + dy2: IF ABS(dy) > s1 THEN dy = s1 * SGN(dy)
    ' Draw the object pointing in direction vector.
    c% = c% MOD 15 + 1 ' Next color.
    radius = SQR(dx * dx + dy * dy)
    IF radius > 0 THEN
        cosine = bird * (dx / radius): sine = bird * (dy / radius)
    ELSE
        cosine = 0: sine = 0
    END IF
    s = .75 + RND * 1 ' Vary size to produce wing flapping and 3D effects.
    FOR i = 1 TO 13
        xt = x + s * (bx(i) * cosine - by(i) * sine)
        yt = y + s * (bx(i) * sine + by(i) * cosine)
        IF i = 1 THEN
            PSET (xt, yt), c%
        ELSE
            LINE -(xt, yt), c%
        END IF
    NEXT i
    x = x + dx
    IF x > XM - 1 THEN x = x - XM
    IF x < 0 THEN x = x + XM
    y = y + dy
    IF y > YM - 1 THEN y = y - YM
    IF y < 0 THEN y = y + YM
    ' Shift the palette.
    palOffset% = (palOffset% + 1) MOD 15
    n% = 16 - palOffset%: PTemp& = pal&(n%): pal&(n%) = pal&(0)
    PALETTE USING pal&(n%)
    pal&(n%) = PTemp&
    ' Wait a bit, then loop.
    t = TIMER + 0.04242 : WHILE t >= TIMER: WEND
LOOP UNTIL INKEY$ <> ""
' Richard Keizer's Voogel (bird) data from his Facebook post.
DATA -5,0,-3.5,0.7,0.5,0.3,1,4,2,4,3,1,5,0
DATA 3,-1,2,-4,1,-4,0.5,-0.3,-3.5,-0.7,-5,0



