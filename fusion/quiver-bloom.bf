' _TITLE "Swimming Quiverbloom"
' Based on K. Moerman's QB64 Demo
' Source Tracking Provided in BASIC Programming Post:
' https://www.facebook.com/groups/2057165187928233/permalink/4365513357093393

' Port to BasicFusion by NyteOwlDave, 2026-JUL-15
' https://bit.ly/m/nyteowldave

' NOTE : Messy and Slow (have fun with cleanup - wink, wink!)

' Screen Space Metrics
SW = 1000 : CX = SW / 2
SH = 900 : CY = SH /2

GRAPHICS SW, SH

' Virtual Space Top-Left
VXS = -190
VYS = -200

' Virtual Space Bottom-right
VXE = 190
VYE = 200

' Virtual Space Dimensions
VW = VXE - VXS
VH = VYE - VYS

' Scaling Multipliers
' Virtual * K => Screen
KX = SW / VW
KY = SH / VH

const _PI = 3.1415926

' test02()
' END

main() : end

SCREEN 0
LOCATE 2, 2
COLOR "#FFFF44"
PRINT "Done!"
END

SUB main()
MAX = 1
LPC = 0
DO WHILE LPC < MAX
    LPC = LPC + 1
    FOR t = 0 TO 2 * _PI STEP _PI / 400
        CLS
        FOR x = 0 TO 12000 STEP .5
            y = x / 235
            k = (4 + SIN(x / 11 + 8 * t)) * COS(x / 14)
            e = y / 9 - 19
            d = _HYPOT(k, e) + SIN(y / 9 + 3 * t)
            q = 2 * SIN(2 * k) + SIN(y / 17) * k * (9 + 2 * SIN(y - 3 * d))
            c = d * d / 50
            xp = q - 50 * COS(c) - 85
            yp = d * 39 - q * SIN(c) - 620
            xr = xp * COS(t) - yp * SIN(t)
            yr = xp * SIN(t) + yp * COS(t)
            ' col = int(100 * SIN(3 * k))
            ' _PSET( xr, yr, _RGB32(255, col + 155, 255 - col) )
            _PSET( xr, yr, "gold" )
        NEXT x
        FASTGRAPHICS : SYNC
    NEXT t
LOOP
END SUB

SUB TEST01()
    FOR n= 0 to 10000
        x = RND() * SW
        y = RND() * SH
        PSET( x, y, "gold" )
    NEXT n
    END
END SUB

SUB TEST02()
    FOR n= 0 to 10000
        x = RND() * VW + VXS
        y = RND() * VH + VYS
        _PSET( x, y, "gold" )
    NEXT n
    END
END SUB

SUB TEST03()
    SCREEN 0
    COLOR "white"
    PRINT VXS, VYS
    PRINT VXE, VYE
    PRINT VW, VH
    PRINT KX, KY
    PRINT
    PRINT SW, SH
    PRINT CX, CY
    END
END SUB

SUB TEST04()
    SCREEN 0
    PRINT VW; " "; VH; " "; VXS; " "; VXE
    FOR n= 0 to 10
        x = RND() * VW + VXS
        y = RND() * VH + VYS
        _PSET4( x, y, "gold" )
    NEXT n
    END
END SUB

SUB _PSET4( x, y, shade )
    x = int(x * KX + CX)
    y = int(y * KY + CY)
    PRINT x; " "; y; " "; shade; " "; KW; " "; KH; " "; CX; " "; CY
END SUB

SUB _PSET( x, y, shade )
    ' x = x - VXS
    ' y = y - VYS
    x = int(x * KX + CX)
    y = int(y * KY + CY)
    PSET ( x, y, shade )
END SUB

FUNCTION _HYPOT( x, y )
    _HYPOT = SQR(x*x + y*y)
END FUNCTION

FUNCTION _RGB32( r, g, b )
    r = int(r * 65536)
    g = int(g * 256)
    b = int(b)
    _RGB32 = "rgb(" + r + "," + g + "," + b +")"
END FUNCTION

