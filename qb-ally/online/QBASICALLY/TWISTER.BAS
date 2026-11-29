'
' Twister  : 3D Vector and Matrix Demo
' Platform : QB64 Phoenix
' Updated  : 2026-NOV-28
' Author   : NyteOwlDave
'

_TITLE "Twister"

CONST FALSE = 0
CONST TRUE = 1

DIM SHARED fov AS DOUBLE
DIM SHARED inv AS DOUBLE
DIM SHARED corners AS INTEGER

fov = 35
inv = 1 / TAN(Radians#(fov))
corners = TRUE

DIM SHARED SW&: DIM SHARED CX&
DIM SHARED SH&: DIM SHARED CY&

SW& = 800: CX& = SW& \ 2
SH& = 800: CY& = SH& \ 2

TYPE Vec3
    x AS DOUBLE
    y AS DOUBLE
    z AS DOUBLE
END TYPE

TYPE Mtx3
    d(3, 3) AS DOUBLE
    t(3) AS DOUBLE
END TYPE

TYPE Mtx4
    d(4, 4) AS DOUBLE
END TYPE

TYPE Cube
    v(8) AS Vec3
    center AS Vec3
    up AS Vec3
    spin AS DOUBLE
    scale AS DOUBLE
END TYPE

SCREEN _NEWIMAGE(SW&, SH&, 32)
WINDOW (1 - CX&, 1 - CY&)-(CX&, CY&)

Test05
' MouseTest

SLEEP
END


SUB Test01
    DIM m AS Mtx3
    MtxIdentity m
    MtxShow m
END SUB

SUB Test02 (c AS Cube, m AS Mtx3)
    CubeWireFrame c, m
END SUB

SUB Test02c (c AS Cube, m AS Mtx3)
    CubeCorners c, m
END SUB

SUB Test03 (c AS Cube, m AS Mtx3)
    CubeShowVecs c, m
END SUB

SUB Test04 ()
    DIM c AS Cube
    CubeInit c
    DIM m1 AS Mtx3
    DIM m2 AS Mtx3
    DIM m3 AS Mtx3
    DIM v AS Vec3
    MtxRotateX _PI * 0.12, m1
    MtxScaleUniform c.scale, m2
    MtxMul m1, m2, m3
    VecScale c.scale, c.center, v
    MtxPosV v, m3
    MtxShow m1: SLEEP
    MtxShow m2: SLEEP
    MtxShow m3: SLEEP
    Test03 c, m3
END SUB

SUB Test05
    DIM c AS Cube
    CubeInit c
    ' c.scale = 20
    DIM m1 AS Mtx3
    DIM m2 AS Mtx3
    DIM m3 AS Mtx3
    DIM v AS Vec3
    tx = 0.12
    tz = 0.08
    ts = 1: ds = 0.01
    DO
        _LIMIT 30
        tx = tx + 0.02: IF tx >= 2 THEN tx = tx - 2
        tz = tz + 0.018: IF tz >= 2 THEN tz = tz - 2
        ts = ts + ds:
        IF ts >= 1.1 OR ts < 0.2 THEN
            ds = -ds
        END IF
        PollMouse
        MtxRotateX _PI * tx, m1
        MtxRotateZ _PI * tz, m3
        MtxScaleUniform ts * c.scale, m2
        MtxMul m1, m2, m1
        MtxMul m1, m3, m2
        VecScale 200, c.center, v
        MtxPosV v, m2
        CLS: Test02 c, m2
        LOCATE 2, 2: PRINT "FOV :"; 2 * fov; " deg";
    LOOP UNTIL INKEY$ <> ""
END SUB


' ~~~~~ Scalar Math ~~~~~

FUNCTION Degrees# (r#)
    Degrees# = r# / _PI * 180
END FUNCTION

FUNCTION Radians# (d#)
    Radians# = d# / 180 * _PI
END FUNCTION

FUNCTION Max# (a#, b#)
    IF a# >= b# THEN
        Max# = a#
    ELSE
        Max# = b#
    END IF
END FUNCTION

FUNCTION Min# (a#, b#)
    IF a# <= b# THEN
        Min# = a#
    ELSE
        Min# = b#
    END IF
END FUNCTION

FUNCTION Mid# (a#, b#, c#)
    Mid# = Min#(Max#(a#, b#), c#)
END FUNCTION


' ~~~~~ Vector Math ~~~~~

' Perspective Foreshortening (3D => 2D)
' w/ Field of View Logic
SUB VecFlatten (va AS Vec3, vb AS Vec3)
    w# = inv / Mid#(1E-3, va.z, 1E+3)
    vb.x = va.x * w# * CX&
    vb.y = va.y * w# * CY&
    vb.z = w#
END SUB

SUB VecRand (scale#, v AS Vec3)
    IF scale# = 0 THEN scale# = 1
    v.x = (RND - 0.5) * scale#
    v.y = (RND - 0.5) * scale#
    v.z = (RND - 0.5) * scale#
END SUB

SUB VecNull (v AS Vec3)
    v.x = 0
    v.y = 0
    v.z = 0
END SUB

SUB VecInit (x#, y#, z#, v AS Vec3)
    v.x = x#
    v.y = y#
    v.z = z#
END SUB

SUB VecCopy (va AS Vec3, vb AS Vec3)
    vb.x = va.x
    vb.y = va.y
    vb.z = va.z
END SUB

SUB VecROL (va AS Vec3, vb AS Vec3)
    vb.x = va.y
    vb.y = va.z
    vb.z = va.x
END SUB

SUB VecROR (va AS Vec3, vb AS Vec3)
    vb.x = va.z
    vb.y = va.x
    vb.z = va.y
END SUB

SUB VecFlipXY (va AS Vec3, vb AS Vec3)
    vb.x = va.y
    vb.y = va.x
    vb.z = va.z
END SUB

SUB VecAdd (va AS Vec3, vb AS Vec3, vc AS Vec3)
    vc.x = va.x + vb.x
    vc.y = va.y + vb.y
    vc.z = va.z + vb.z
END SUB

SUB VecSub (va AS Vec3, vb AS Vec3, vc AS Vec3)
    vc.x = va.x - vb.x
    vc.y = va.y - vb.y
    vc.z = va.z - vb.z
END SUB

SUB VecMul (va AS Vec3, vb AS Vec3, vc AS Vec3)
    vc.x = va.x * vb.x
    vc.y = va.y * vb.y
    vc.z = va.z * vb.z
END SUB

SUB VecDiv (va AS Vec3, vb AS Vec3, vc AS Vec3)
    vc.x = va.x / vb.x
    vc.y = va.y / vb.y
    vc.z = va.z / vb.z
END SUB

SUB VecCross (va AS Vec3, vb AS Vec3, vc AS Vec3)
    vc.x = va.y * vb.z - va.z * vb.y
    vc.y = va.z * vb.x - va.x * vb.z
    vc.z = va.x * vb.y - va.y * vb.x
END SUB

SUB VecScale (k#, va AS Vec3, vb AS Vec3)
    vb.x = va.x * k#
    vb.y = va.y * k#
    vb.z = va.z * k#
END SUB

FUNCTION VecDot# (va AS Vec3, vb AS Vec3)
    VecDot# = va.x * vb.x + va.y * vb.y + va.z * vb.z
END FUNCTION

FUNCTION VecDotSelf# (v AS Vec3)
    VecDotSelf# = v.x * v.x + v.y * v.y + v.z * v.z
END FUNCTION

FUNCTION VecLen# (v AS Vec3)
    VecLen# = SQR(VecDotSelf#(v))
END FUNCTION

' Normalize
FUNCTION VecNorm# (va AS Vec3, vb AS Vec3)
    LET d = VecDotSelf#(va)
    IF d > 1E-08 THEN
        d = SQR(d)
        VecScale 1 / d, va, vb
        VecNorm# = d
    ELSE
        VecInit 1, 0, 0, vb
        VecNorm# = 1
    END IF
END FUNCTION

' Weighted Sum
SUB VecComb (va AS Vec3, ka#, vb AS Vec3, kb#, vc AS Vec3)
    vc.x = va.x * ka# + vb.x * kb#
    vc.y = va.y * ka# + vb.y * kb#
    vc.z = va.z * ka# + vb.z * kb#
END SUB

' Project Ray
' Origin is Point vo
' Ray Direction is Unit Vector vn
' Ray Distance is t#
SUB VecProj (vo AS Vec3, vn AS Vec3, t#, vc AS Vec3)
    vc.x = vo.x + vn.x * t#
    vc.y = vo.y + vn.y * t#
    vc.z = vo.z + vn.z * t#
END SUB

' Linear Interpolation
' Start Point is va
' End Point is vb
' Interpolant is t# in [ 0 ... 1 ]
SUB VecLerp (va AS Vec3, vb AS Vec3, t#, vc AS Vec3)
    VecComb va, 1 - t#, vb, t#, vc
END SUB


' ~~~~~ Matrix Math ~~~~~

' Read Matrix Translation Vector (i.e. "position")
SUB VecPos (m AS Mtx3, v AS Vec3)
    v.x = m.t(0)
    v.y = m.t(1)
    v.z = m.t(2)
END SUB

' Read Matrix Row Vector
SUB VecRow (m AS Mtx3, i%, v AS Vec3)
    v.x = m.d(i%, 0)
    v.y = m.d(i%, 1)
    v.z = m.d(i%, 2)
END SUB

' Read Matrix Column Vector
SUB VecCol (m AS Mtx3, i%, v AS Vec3)
    v.x = m.d(0, i%)
    v.y = m.d(1, i%)
    v.z = m.d(2, i%)
END SUB

' Write Matrix Position Vector
SUB MtxPos (x#, y#, z#, m AS Mtx3)
    m.t(0) = x#
    m.t(1) = y#
    m.t(2) = z#
END SUB

' Write Matrix Position Vector
SUB MtxPosV (v AS Vec3, m AS Mtx3)
    m.t(0) = v.x
    m.t(1) = v.y
    m.t(2) = v.z
END SUB

' Write Matrix Row Vector
SUB MtxRow (x#, y#, z#, i%, m AS Mtx3)
    m.d(i%, 0) = x#
    m.d(i%, 1) = y#
    m.d(i%, 2) = z#
END SUB

' Write Matrix Column Vector
SUB MtxCol (x#, y#, z#, i%, m AS Mtx3)
    m.d(0, i%) = x#
    m.d(1, i%) = y#
    m.d(2, i%) = z#
END SUB

' Prepare Null Matrix
SUB MtxNull (m AS Mtx3)
    MtxPos 0, 0, 0, m
    FOR j = 0 TO 2
        FOR i = 0 TO 2
            m.d(j, i) = 0
        NEXT i
    NEXT j
END SUB

' Prepare Identity Matrix
SUB MtxIdentity (m AS Mtx3)
    MtxPos 0, 0, 0, m
    FOR j = 0 TO 2
        FOR i = 0 TO 2
            IF i = j THEN
                m.d(j, i) = 1
            ELSE
                m.d(j, i) = 0
            END IF
        NEXT i
    NEXT j
END SUB

' Prepare Matrix for Rotation about X-Axis
SUB MtxRotateX (theta#, m AS Mtx3)
    MtxPos 0, 0, 0, m
    LET cp = COS(theta#): LET zz = 0: LET uu = 1
    LET sp = SIN(theta#): LET sn = -sp
    m.d(0, 0) = uu: m.d(0, 1) = zz: m.d(0, 2) = zz
    m.d(1, 0) = zz: m.d(1, 1) = cp: m.d(1, 2) = sn
    m.d(2, 0) = zz: m.d(2, 1) = sp: m.d(2, 2) = cp
END SUB

' Prepare Matrix for Rotation about Y-Axis
SUB MtxRotateY (theta#, m AS Mtx3)
    MtxPos 0, 0, 0, m
    LET cp = COS(theta#): LET zz = 0: LET uu = 1
    LET sp = SIN(theta#): LET sn = -sp
    m.d(0, 0) = cp: m.d(0, 1) = zz: m.d(0, 2) = sp
    m.d(1, 0) = zz: m.d(1, 1) = uu: m.d(1, 2) = zz
    m.d(2, 0) = sn: m.d(2, 1) = zz: m.d(2, 2) = cp
END SUB

' Prepare Matrix for Rotation about Z-Axis
SUB MtxRotateZ (theta#, m AS Mtx3)
    MtxPos 0, 0, 0, m
    LET cp = COS(theta#): LET zz = 0: LET uu = 1
    LET sp = SIN(theta#): LET sn = -sp
    m.d(0, 0) = cp: m.d(0, 1) = sn: m.d(0, 2) = zz
    m.d(1, 0) = sp: m.d(1, 1) = cp: m.d(1, 2) = zz
    m.d(2, 0) = zz: m.d(2, 1) = zz: m.d(2, 2) = uu
END SUB

' Prepare Matrix for Rotation about Arbitrary Vector
SUB MtxRotateVec (theta#, v AS Vec3, m AS Mtx3)
    MtxPos 0, 0, 0, m
END SUB

'Prepare Uniform Scaling Matrix
SUB MtxScaleUniform (k#, m AS Mtx3)
    MtxPos 0, 0, 0, m
    FOR j = 0 TO 2
        FOR i = 0 TO 2
            IF i = j THEN
                m.d(j, i) = k#
            ELSE
                m.d(j, i) = 0
            END IF
        NEXT i
    NEXT j
END SUB

' Prepare Arbitrary Scaling Matrix
SUB MtxScale (v AS Vec3, m AS Mtx3)
    MtxPos 0, 0, 0, m
    DIM u(3) AS DOUBLE
    u(0) = v.x
    u(1) = v.y
    u(2) = v.z
    FOR j = 0 TO 2
        FOR i = 0 TO 2
            IF i = j THEN
                m.d(j, i) = u(i)
            ELSE
                m.d(j, i) = 0
            END IF
        NEXT i
    NEXT j
END SUB

' Prepare Translation Matrix
SUB MtxTranslate (v AS Vec3, m AS Mtx3)
    MtxPos v.x, v.y, v.z, m
    FOR j = 0 TO 2
        FOR i = 0 TO 2
            IF i = j THEN
                m.d(j, i) = 1
            ELSE
                m.d(j, i) = 0
            END IF
        NEXT i
    NEXT j
END SUB

' Read Transpose Matrix
SUB MtxTranspose (ma AS Mtx3, mb AS Mtx3)
    FOR j = 0 TO 2
        FOR i = 0 TO 2
            mb.d(j, i) = ma.d(i, j)
        NEXT i
        mb.t(j) = ma.t(j)
    NEXT j
END SUB

' Copy Matrix
SUB MtxCopy (ma AS Mtx3, mb AS Mtx3)
    FOR j = 0 TO 2
        FOR i = 0 TO 2
            mb.d(j, i) = ma.d(j, i)
        NEXT i
        mb.t(j) = ma.t(j)
    NEXT j
END SUB

' Copy Matrix (4x4)
SUB MtxCopy4 (ma AS Mtx4, mb AS Mtx4)
    FOR j = 0 TO 3
        FOR i = 0 TO 3
            mb.d(j, i) = ma.d(j, i)
        NEXT i
    NEXT j
END SUB

' Convert Matrix 4x4 to 3x3+3
SUB MtxCompact (ma AS Mtx4, mb AS Mtx3)
    MtxPos ma.d(0, 3), ma.d(1, 3), ma.d(2, 3), mb
    FOR j = 0 TO 2
        FOR i = 0 TO 2
            mb.d(j, i) = ma.d(j, i)
        NEXT i
    NEXT j
END SUB

' Convert Matrix 3x3+3 to 4x4
SUB MtxExtend (ma AS Mtx3, mb AS Mtx4)
    DIM t AS Vec3
    VecPos ma, t
    FOR j = 0 TO 2
        FOR i = 0 TO 2
            mb.d(j, i) = ma.d(j, i)
        NEXT i
        mb.d(3, j) = 0
        mb.d(j, 3) = t(j)
    NEXT j
    mb.d(3, 3) = 1
END SUB

' Multiply Two Matrices (3x3+3)
SUB MtxMul (ma AS Mtx3, mb AS Mtx3, mc AS Mtx3)
    DIM mo AS Mtx3
    FOR i = 0 TO 2
        x# = mb.d(i, 0)
        y# = mb.d(i, 1)
        z# = mb.d(i, 2)
        FOR j = 0 TO 2
            a# = ma.d(0, j)
            b# = ma.d(1, j)
            c# = ma.d(2, j)
            mo.d(i, j) = a# * x# + b# * y# + c# * z#
        NEXT j
        a# = ma.t(0)
        b# = ma.t(1)
        c# = ma.t(2)
        mo.t(i) = mb.t(i) + a# * x# + b# * y# + c# * z#
    NEXT i
    MtxCopy mo, mc
END SUB

' Multiply Two Matrices (4x4)
SUB MtxMul4 (ma AS Mtx4, mb AS Mtx4, mc AS Mtx4)
    DIM mo AS Mtx4
    FOR i = 0 TO 3
        FOR j = 0 TO 3
            LET t = 0
            FOR k = 0 TO 3
                t = ma.d(i, k) * mb.d(k, j) + t
            NEXT k
            mo.d(i, j) = t
        NEXT j
    NEXT i
    MtxCopy4 mo, mc
END SUB

' Apply Matrix Transformation to Vector
SUB MtxApply (m AS Mtx3, va AS Vec3, vb AS Vec3)
    ' Rotate and Scale
    LET x# = m.d(0, 0) * va.x + m.d(0, 1) * va.y + m.d(0, 2) * va.z
    LET y# = m.d(1, 0) * va.x + m.d(1, 1) * va.y + m.d(1, 2) * va.z
    LET z# = m.d(2, 0) * va.x + m.d(2, 1) * va.y + m.d(2, 2) * va.z
    ' Translate
    vb.x = m.t(0) + x#
    vb.y = m.t(1) + y#
    vb.z = m.t(2) + z#
END SUB

SUB MtxShow (m AS Mtx3)
    PRINT
    LOCATE , 8: PRINT "X";
    LOCATE , 20: PRINT "Y";
    LOCATE , 32: PRINT "Z";
    LOCATE , 44: PRINT "T"
    PRINT " ----------- ----------- ----------- -----------"
    FOR i = 0 TO 2
        x! = CSNG(m.d(i, 0))
        y! = CSNG(m.d(i, 1))
        z! = CSNG(m.d(i, 2))
        t! = CSNG(m.t(i))
        LOCATE , 2: PRINT x!;
        LOCATE , 14: PRINT y!;
        LOCATE , 26: PRINT z!;
        LOCATE , 38: PRINT t!
    NEXT i
    PRINT " ----------- ----------- ----------- -----------"
    PRINT
END SUB

SUB VecShow (v AS Vec3)
    x! = CSNG(v.x)
    y! = CSNG(v.y)
    z! = CSNG(v.z)
    PRINT "X ="; x!, "Y ="; y!, "Z ="; z!
END SUB


' ~~~~~ Graphics Engine ~~~~~

SUB CubeInit (c AS Cube)
    CONST n = -1: CONST p = 1
    ' Front in CW Order
    VecInit n, p, n, c.v(0) ' Top-Left
    VecInit p, p, n, c.v(1) ' Top-Right
    VecInit p, n, n, c.v(2) ' Bottom-Right
    VecInit n, n, n, c.v(3) ' Bottom-Left
    ' Back in CCW Order
    VecInit n, n, p, c.v(4) ' Bottom-Left
    VecInit p, n, p, c.v(5) ' Bottom-Right
    VecInit p, p, p, c.v(6) ' Top-Right
    VecInit n, p, p, c.v(7) ' Top-Left
    VecInit 0, 0, 2, c.center
    VecInit 0, 1, 0, c.up
    c.spin = 0
    c.scale = 60
END SUB

SUB CubeShowVecsRaw (c AS Cube)
    DIM v AS Vec3
    PRINT
    FOR i = 0 TO 7
        VecShow c.v(i)
    NEXT i
END SUB

SUB CubeShowVecs (c AS Cube, m AS Mtx3)
    DIM v AS Vec3
    PRINT
    FOR i = 0 TO 7
        MtxApply m, c.v(i), v
        VecFlatten v, v
        VecShow v
    NEXT i
END SUB

SUB CubeCorners (c AS Cube, m AS Mtx3)
    DIM v AS Vec3
    COLOR _RGB32(250, 215, 15)
    FOR i = 0 TO 3
        MtxApply m, c.v(i), v
        VecFlatten v, v
        Ring v.x, v.y, 1, 5
    NEXT i
    FOR i = 4 TO 7
        MtxApply m, c.v(i), v
        VecFlatten v, v
        Ring v.x, v.y, 1, 3
    NEXT i
END SUB

SUB CubeWireFrame (c AS Cube, m AS Mtx3)
    DIM v(8) AS Vec3
    COLOR _RGB32(250, 215, 15)
    FOR i = 0 TO 7
        MtxApply m, c.v(i), v(i)
        VecFlatten v(i), v(i)
        IF corners <> 0 THEN
            Ring v(i).x, v(i).y, 1, 4
        END IF
    NEXT i
    ' Front Face's Edges
    LineSeg v(0), v(1): LineSeg v(1), v(2)
    LineSeg v(2), v(3): LineSeg v(3), v(0)
    ' Back Face's Edges
    LineSeg v(7), v(6): LineSeg v(6), v(5)
    LineSeg v(5), v(4): LineSeg v(4), v(7)
    ' Edges Connecting Front to Back
    LineSeg v(0), v(7): LineSeg v(1), v(6)
    LineSeg v(2), v(5): LineSeg v(3), v(4)

END SUB

SUB LineSeg (va AS Vec3, vb AS Vec3)
    LINE (va.x, va.y)-(vb.x, vb.y)
END SUB

SUB Ring (x!, y!, ri!, ro!)
    FOR r! = ri! TO ro!
        CIRCLE (x!, y!), r!
    NEXT r!
END SUB


' ~~~~~ Human Interface Devices ~~~~~

SUB PollMouse ()
    DO WHILE _MOUSEINPUT
        mw = _MOUSEWHEEL
        fov = fov + mw
        IF (fov < 10) THEN fov = 10
        IF (fov > 70) THEN fov = 70
        inv = 1 / TAN(Radians#(fov))
    LOOP
END SUB

SUB MouseTest ()
    DO
        DO WHILE _MOUSEINPUT
            PRINT "X : "; _MOUSEX, "Y :"; _MOUSEY
            PRINT "Button :"; _MOUSEBUTTON(1)
            PRINT "Wheel :"; _MOUSEWHEEL
        LOOP
    LOOP UNTIL INKEY$ <> ""
END SUB


