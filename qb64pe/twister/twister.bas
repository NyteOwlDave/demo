'
' Twister  : 3D Vector and Matrix Demo
' Platform : QB64 Phoenix
' Updated  : 2026-NOV-28
' Author   : NyteOwlDave
'

_Title "Twister"

Const FALSE = 0
Const TRUE = 1

Dim Shared fov As Double
Dim Shared inv As Double
Dim Shared corners As Integer

fov = 35
inv = 1 / Tan(Radians#(fov))
corners = TRUE

Dim Shared SW&: Dim Shared CX&
Dim Shared SH&: Dim Shared CY&

SW& = 800: CX& = SW& \ 2
SH& = 800: CY& = SH& \ 2

Type Vec3
    x As Double
    y As Double
    z As Double
End Type

Type Mtx3
    d(3, 3) As Double
    t(3) As Double
End Type

Type Mtx4
    d(4, 4) As Double
End Type

Type Cube
    v(8) As Vec3
    center As Vec3
    up As Vec3
    spin As Double
    scale As Double
End Type

Screen _NewImage(SW&, SH&, 32)
Window (1 - CX&, 1 - CY&)-(CX&, CY&)

Test05
' MouseTest

Sleep
End


Sub Test01
    Dim m As Mtx3
    MtxIdentity m
    MtxShow m
End Sub

Sub Test02 (c As Cube, m As Mtx3)
    CubeWireFrame c, m
End Sub

Sub Test02c (c As Cube, m As Mtx3)
    CubeCorners c, m
End Sub

Sub Test03 (c As Cube, m As Mtx3)
    CubeShowVecs c, m
End Sub

Sub Test04 ()
    Dim c As Cube
    CubeInit c
    Dim m1 As Mtx3
    Dim m2 As Mtx3
    Dim m3 As Mtx3
    Dim v As Vec3
    MtxRotateX _Pi * 0.12, m1
    MtxScaleUniform c.scale, m2
    MtxMul m1, m2, m3
    VecScale c.scale, c.center, v
    MtxPosV v, m3
    MtxShow m1: Sleep
    MtxShow m2: Sleep
    MtxShow m3: Sleep
    Test03 c, m3
End Sub

Sub Test05
    Dim c As Cube
    CubeInit c
    ' c.scale = 20
    Dim m1 As Mtx3
    Dim m2 As Mtx3
    Dim m3 As Mtx3
    Dim v As Vec3
    tx = 0.12
    tz = 0.08
    ts = 1: ds = 0.01
    Do
        _Limit 30
        tx = tx + 0.02: If tx >= 2 Then tx = tx - 2
        tz = tz + 0.018: If tz >= 2 Then tz = tz - 2
        ts = ts + ds:
        If ts >= 1.1 Or ts < 0.2 Then
            ds = -ds
        End If
        PollMouse
        MtxRotateX _Pi * tx, m1
        MtxRotateZ _Pi * tz, m3
        MtxScaleUniform ts * c.scale, m2
        MtxMul m1, m2, m1
        MtxMul m1, m3, m2
        VecScale 200, c.center, v
        MtxPosV v, m2
        Cls: Test02 c, m2
        Locate 2, 2: Print "FOV :"; 2 * fov; " deg";
    Loop Until InKey$ <> ""
End Sub


' ~~~~~ Scalar Math ~~~~~

Function Degrees# (r#)
    Degrees# = r# / _Pi * 180
End Function

Function Radians# (d#)
    Radians# = d# / 180 * _Pi
End Function

Function Max# (a#, b#)
    If a# >= b# Then
        Max# = a#
    Else
        Max# = b#
    End If
End Function

Function Min# (a#, b#)
    If a# <= b# Then
        Min# = a#
    Else
        Min# = b#
    End If
End Function

Function Mid# (a#, b#, c#)
    Mid# = Min#(Max#(a#, b#), c#)
End Function


' ~~~~~ Vector Math ~~~~~

' Perspective Foreshortening (3D => 2D)
' w/ Field of View Logic
Sub VecFlatten (va As Vec3, vb As Vec3)
    w# = inv / Mid#(1E-3, va.z, 1E+3)
    vb.x = va.x * w# * CX&
    vb.y = va.y * w# * CY&
    vb.z = w#
End Sub

Sub VecRand (scale#, v As Vec3)
    If scale# = 0 Then scale# = 1
    v.x = (Rnd - 0.5) * scale#
    v.y = (Rnd - 0.5) * scale#
    v.z = (Rnd - 0.5) * scale#
End Sub

Sub VecNull (v As Vec3)
    v.x = 0
    v.y = 0
    v.z = 0
End Sub

Sub VecInit (x#, y#, z#, v As Vec3)
    v.x = x#
    v.y = y#
    v.z = z#
End Sub

Sub VecCopy (va As Vec3, vb As Vec3)
    vb.x = va.x
    vb.y = va.y
    vb.z = va.z
End Sub

Sub VecROL (va As Vec3, vb As Vec3)
    vb.x = va.y
    vb.y = va.z
    vb.z = va.x
End Sub

Sub VecROR (va As Vec3, vb As Vec3)
    vb.x = va.z
    vb.y = va.x
    vb.z = va.y
End Sub

Sub VecFlipXY (va As Vec3, vb As Vec3)
    vb.x = va.y
    vb.y = va.x
    vb.z = va.z
End Sub

Sub VecAdd (va As Vec3, vb As Vec3, vc As Vec3)
    vc.x = va.x + vb.x
    vc.y = va.y + vb.y
    vc.z = va.z + vb.z
End Sub

Sub VecSub (va As Vec3, vb As Vec3, vc As Vec3)
    vc.x = va.x - vb.x
    vc.y = va.y - vb.y
    vc.z = va.z - vb.z
End Sub

Sub VecMul (va As Vec3, vb As Vec3, vc As Vec3)
    vc.x = va.x * vb.x
    vc.y = va.y * vb.y
    vc.z = va.z * vb.z
End Sub

Sub VecDiv (va As Vec3, vb As Vec3, vc As Vec3)
    vc.x = va.x / vb.x
    vc.y = va.y / vb.y
    vc.z = va.z / vb.z
End Sub

Sub VecCross (va As Vec3, vb As Vec3, vc As Vec3)
    vc.x = va.y * vb.z - va.z * vb.y
    vc.y = va.z * vb.x - va.x * vb.z
    vc.z = va.x * vb.y - va.y * vb.x
End Sub

Sub VecScale (k#, va As Vec3, vb As Vec3)
    vb.x = va.x * k#
    vb.y = va.y * k#
    vb.z = va.z * k#
End Sub

Function VecDot# (va As Vec3, vb As Vec3)
    VecDot# = va.x * vb.x + va.y * vb.y + va.z * vb.z
End Function

Function VecDotSelf# (v As Vec3)
    VecDotSelf# = v.x * v.x + v.y * v.y + v.z * v.z
End Function

Function VecLen# (v As Vec3)
    VecLen# = Sqr(VecDotSelf#(v))
End Function

' Normalize
Function VecNorm# (va As Vec3, vb As Vec3)
    Let d = VecDotSelf#(va)
    If d > 1E-08 Then
        d = Sqr(d)
        VecScale 1 / d, va, vb
        VecNorm# = d
    Else
        VecInit 1, 0, 0, vb
        VecNorm# = 1
    End If
End Function

' Weighted Sum
Sub VecComb (va As Vec3, ka#, vb As Vec3, kb#, vc As Vec3)
    vc.x = va.x * ka# + vb.x * kb#
    vc.y = va.y * ka# + vb.y * kb#
    vc.z = va.z * ka# + vb.z * kb#
End Sub

' Project Ray
' Origin is Point vo
' Ray Direction is Unit Vector vn
' Ray Distance is t#
Sub VecProj (vo As Vec3, vn As Vec3, t#, vc As Vec3)
    vc.x = vo.x + vn.x * t#
    vc.y = vo.y + vn.y * t#
    vc.z = vo.z + vn.z * t#
End Sub

' Linear Interpolation
' Start Point is va
' End Point is vb
' Interpolant is t# in [ 0 ... 1 ]
Sub VecLerp (va As Vec3, vb As Vec3, t#, vc As Vec3)
    VecComb va, 1 - t#, vb, t#, vc
End Sub


' ~~~~~ Matrix Math ~~~~~

' Read Matrix Translation Vector (i.e. "position")
Sub VecPos (m As Mtx3, v As Vec3)
    v.x = m.t(0)
    v.y = m.t(1)
    v.z = m.t(2)
End Sub

' Read Matrix Row Vector
Sub VecRow (m As Mtx3, i%, v As Vec3)
    v.x = m.d(i%, 0)
    v.y = m.d(i%, 1)
    v.z = m.d(i%, 2)
End Sub

' Read Matrix Column Vector
Sub VecCol (m As Mtx3, i%, v As Vec3)
    v.x = m.d(0, i%)
    v.y = m.d(1, i%)
    v.z = m.d(2, i%)
End Sub

' Write Matrix Position Vector
Sub MtxPos (x#, y#, z#, m As Mtx3)
    m.t(0) = x#
    m.t(1) = y#
    m.t(2) = z#
End Sub

' Write Matrix Position Vector
Sub MtxPosV (v As Vec3, m As Mtx3)
    m.t(0) = v.x
    m.t(1) = v.y
    m.t(2) = v.z
End Sub

' Write Matrix Row Vector
Sub MtxRow (x#, y#, z#, i%, m As Mtx3)
    m.d(i%, 0) = x#
    m.d(i%, 1) = y#
    m.d(i%, 2) = z#
End Sub

' Write Matrix Column Vector
Sub MtxCol (x#, y#, z#, i%, m As Mtx3)
    m.d(0, i%) = x#
    m.d(1, i%) = y#
    m.d(2, i%) = z#
End Sub

' Prepare Null Matrix
Sub MtxNull (m As Mtx3)
    MtxPos 0, 0, 0, m
    For j = 0 To 2
        For i = 0 To 2
            m.d(j, i) = 0
        Next i
    Next j
End Sub

' Prepare Identity Matrix
Sub MtxIdentity (m As Mtx3)
    MtxPos 0, 0, 0, m
    For j = 0 To 2
        For i = 0 To 2
            If i = j Then
                m.d(j, i) = 1
            Else
                m.d(j, i) = 0
            End If
        Next i
    Next j
End Sub

' Prepare Matrix for Rotation about X-Axis
Sub MtxRotateX (theta#, m As Mtx3)
    MtxPos 0, 0, 0, m
    Let cp = Cos(theta#): Let zz = 0: Let uu = 1
    Let sp = Sin(theta#): Let sn = -sp
    m.d(0, 0) = uu: m.d(0, 1) = zz: m.d(0, 2) = zz
    m.d(1, 0) = zz: m.d(1, 1) = cp: m.d(1, 2) = sn
    m.d(2, 0) = zz: m.d(2, 1) = sp: m.d(2, 2) = cp
End Sub

' Prepare Matrix for Rotation about Y-Axis
Sub MtxRotateY (theta#, m As Mtx3)
    MtxPos 0, 0, 0, m
    Let cp = Cos(theta#): Let zz = 0: Let uu = 1
    Let sp = Sin(theta#): Let sn = -sp
    m.d(0, 0) = cp: m.d(0, 1) = zz: m.d(0, 2) = sp
    m.d(1, 0) = zz: m.d(1, 1) = uu: m.d(1, 2) = zz
    m.d(2, 0) = sn: m.d(2, 1) = zz: m.d(2, 2) = cp
End Sub

' Prepare Matrix for Rotation about Z-Axis
Sub MtxRotateZ (theta#, m As Mtx3)
    MtxPos 0, 0, 0, m
    Let cp = Cos(theta#): Let zz = 0: Let uu = 1
    Let sp = Sin(theta#): Let sn = -sp
    m.d(0, 0) = cp: m.d(0, 1) = sn: m.d(0, 2) = zz
    m.d(1, 0) = sp: m.d(1, 1) = cp: m.d(1, 2) = zz
    m.d(2, 0) = zz: m.d(2, 1) = zz: m.d(2, 2) = uu
End Sub

' Prepare Matrix for Rotation about Arbitrary Vector
Sub MtxRotateVec (theta#, v As Vec3, m As Mtx3)
    MtxPos 0, 0, 0, m
    ' Rodriguez Matrix Notes
    ' https://nyteowldave.github.io/notes/math/xform/rodriguez-mtx.html
    vx = v.x: vy = v.y: vz = v.z
    mag = VecLen#(v)
    If mag < 1E-20 Then
        vx = 0: vy = 0: vz = 1
    Else
        k = 1 / mag
        vx = vx * k
        vy = vy * k
        vz = vz * k
    End If
    c = Cos(theta#): s = Sin(theta#): t = c - 1
    mtx.d(0, 0) = t * vx * vx + c
    mtx.d(0, 1) = t * vx * vy - s * vz
    mtx.d(0, 2) = t * vx * vz + s * vy
    mtx.d(1, 0) = t * vx * vy + s * uz
    mtx.d(1, 1) = t * vy * vy + c
    mtx.d(1, 2) = t * vy * vz - s * ux
    mtx.d(2, 0) = t * vx * vz - s * uy
    mtx.d(2, 1) = t * vy * vz + s * ux
    mtx.d(2, 2) = t * vz * vz + c
End Sub

'Prepare Uniform Scaling Matrix
Sub MtxScaleUniform (k#, m As Mtx3)
    MtxPos 0, 0, 0, m
    For j = 0 To 2
        For i = 0 To 2
            If i = j Then
                m.d(j, i) = k#
            Else
                m.d(j, i) = 0
            End If
        Next i
    Next j
End Sub

' Prepare Arbitrary Scaling Matrix
Sub MtxScale (v As Vec3, m As Mtx3)
    MtxPos 0, 0, 0, m
    Dim u(3) As Double
    u(0) = v.x
    u(1) = v.y
    u(2) = v.z
    For j = 0 To 2
        For i = 0 To 2
            If i = j Then
                m.d(j, i) = u(i)
            Else
                m.d(j, i) = 0
            End If
        Next i
    Next j
End Sub

' Prepare Translation Matrix
Sub MtxTranslate (v As Vec3, m As Mtx3)
    MtxPos v.x, v.y, v.z, m
    For j = 0 To 2
        For i = 0 To 2
            If i = j Then
                m.d(j, i) = 1
            Else
                m.d(j, i) = 0
            End If
        Next i
    Next j
End Sub

' Read Transpose Matrix
Sub MtxTranspose (ma As Mtx3, mb As Mtx3)
    For j = 0 To 2
        For i = 0 To 2
            mb.d(j, i) = ma.d(i, j)
        Next i
        mb.t(j) = ma.t(j)
    Next j
End Sub

' Copy Matrix
Sub MtxCopy (ma As Mtx3, mb As Mtx3)
    For j = 0 To 2
        For i = 0 To 2
            mb.d(j, i) = ma.d(j, i)
        Next i
        mb.t(j) = ma.t(j)
    Next j
End Sub

' Copy Matrix (4x4)
Sub MtxCopy4 (ma As Mtx4, mb As Mtx4)
    For j = 0 To 3
        For i = 0 To 3
            mb.d(j, i) = ma.d(j, i)
        Next i
    Next j
End Sub

' Convert Matrix 4x4 to 3x3+3
Sub MtxCompact (ma As Mtx4, mb As Mtx3)
    MtxPos ma.d(0, 3), ma.d(1, 3), ma.d(2, 3), mb
    For j = 0 To 2
        For i = 0 To 2
            mb.d(j, i) = ma.d(j, i)
        Next i
    Next j
End Sub

' Convert Matrix 3x3+3 to 4x4
Sub MtxExtend (ma As Mtx3, mb As Mtx4)
    Dim t As Vec3
    VecPos ma, t
    For j = 0 To 2
        For i = 0 To 2
            mb.d(j, i) = ma.d(j, i)
        Next i
        mb.d(3, j) = 0
        mb.d(j, 3) = t(j)
    Next j
    mb.d(3, 3) = 1
End Sub

' Multiply Two Matrices (3x3+3)
Sub MtxMul (ma As Mtx3, mb As Mtx3, mc As Mtx3)
    Dim mo As Mtx3
    For i = 0 To 2
        x# = mb.d(i, 0)
        y# = mb.d(i, 1)
        z# = mb.d(i, 2)
        For j = 0 To 2
            a# = ma.d(0, j)
            b# = ma.d(1, j)
            c# = ma.d(2, j)
            mo.d(i, j) = a# * x# + b# * y# + c# * z#
        Next j
        a# = ma.t(0)
        b# = ma.t(1)
        c# = ma.t(2)
        mo.t(i) = mb.t(i) + a# * x# + b# * y# + c# * z#
    Next i
    MtxCopy mo, mc
End Sub

' Multiply Two Matrices (4x4)
Sub MtxMul4 (ma As Mtx4, mb As Mtx4, mc As Mtx4)
    Dim mo As Mtx4
    For i = 0 To 3
        For j = 0 To 3
            Let t = 0
            For k = 0 To 3
                t = ma.d(i, k) * mb.d(k, j) + t
            Next k
            mo.d(i, j) = t
        Next j
    Next i
    MtxCopy4 mo, mc
End Sub

' Apply Matrix Transformation to Vector
Sub MtxApply (m As Mtx3, va As Vec3, vb As Vec3)
    ' Rotate and Scale
    Let x# = m.d(0, 0) * va.x + m.d(0, 1) * va.y + m.d(0, 2) * va.z
    Let y# = m.d(1, 0) * va.x + m.d(1, 1) * va.y + m.d(1, 2) * va.z
    Let z# = m.d(2, 0) * va.x + m.d(2, 1) * va.y + m.d(2, 2) * va.z
    ' Translate
    vb.x = m.t(0) + x#
    vb.y = m.t(1) + y#
    vb.z = m.t(2) + z#
End Sub

Sub MtxShow (m As Mtx3)
    Print
    Locate , 8: Print "X";
    Locate , 20: Print "Y";
    Locate , 32: Print "Z";
    Locate , 44: Print "T"
    Print " ----------- ----------- ----------- -----------"
    For i = 0 To 2
        x! = CSng(m.d(i, 0))
        y! = CSng(m.d(i, 1))
        z! = CSng(m.d(i, 2))
        t! = CSng(m.t(i))
        Locate , 2: Print x!;
        Locate , 14: Print y!;
        Locate , 26: Print z!;
        Locate , 38: Print t!
    Next i
    Print " ----------- ----------- ----------- -----------"
    Print
End Sub

Sub VecShow (v As Vec3)
    x! = CSng(v.x)
    y! = CSng(v.y)
    z! = CSng(v.z)
    Print "X ="; x!, "Y ="; y!, "Z ="; z!
End Sub


' ~~~~~ Graphics Engine ~~~~~

Sub CubeInit (c As Cube)
    Const n = -1: Const p = 1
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
End Sub

Sub CubeShowVecsRaw (c As Cube)
    Dim v As Vec3
    Print
    For i = 0 To 7
        VecShow c.v(i)
    Next i
End Sub

Sub CubeShowVecs (c As Cube, m As Mtx3)
    Dim v As Vec3
    Print
    For i = 0 To 7
        MtxApply m, c.v(i), v
        VecFlatten v, v
        VecShow v
    Next i
End Sub

Sub CubeCorners (c As Cube, m As Mtx3)
    Dim v As Vec3
    Color _RGB32(250, 215, 15)
    For i = 0 To 3
        MtxApply m, c.v(i), v
        VecFlatten v, v
        Ring v.x, v.y, 1, 5
    Next i
    For i = 4 To 7
        MtxApply m, c.v(i), v
        VecFlatten v, v
        Ring v.x, v.y, 1, 3
    Next i
End Sub

Sub CubeWireFrame (c As Cube, m As Mtx3)
    Dim v(8) As Vec3
    For i = 0 To 7
        MtxApply m, c.v(i), v(i)
        VecFlatten v(i), v(i)
        If corners <> 0 Then
            Ring v(i).x, v(i).y, 1, 4
        End If
    Next i
    ' Front Face's Edges
    Color _RGB32(255, 120, 120)
    LineSeg v(0), v(1): LineSeg v(1), v(2)
    LineSeg v(2), v(3): LineSeg v(3), v(0)
    ' Back Face's Edges
    Color _RGB32(120, 255, 120)
    LineSeg v(7), v(6): LineSeg v(6), v(5)
    LineSeg v(5), v(4): LineSeg v(4), v(7)
    ' Edges Connecting Front to Back
    Color _RGB32(120, 120, 255)
    LineSeg v(0), v(7): LineSeg v(1), v(6)
    LineSeg v(2), v(5): LineSeg v(3), v(4)

End Sub

Sub LineSeg (va As Vec3, vb As Vec3)
    Line (va.x, va.y)-(vb.x, vb.y)
End Sub

Sub Ring (x!, y!, ri!, ro!)
    For r! = ri! To ro!
        Circle (x!, y!), r!
    Next r!
End Sub


' ~~~~~ Human Interface Devices ~~~~~

Sub PollMouse ()
    Do While _MouseInput
        mw = _MouseWheel
        fov = fov + mw
        If (fov < 10) Then fov = 10
        If (fov > 70) Then fov = 70
        inv = 1 / Tan(Radians#(fov))
    Loop
End Sub

Sub MouseTest ()
    Do
        Do While _MouseInput
            Print "X : "; _MouseX, "Y :"; _MouseY
            Print "Button :"; _MouseButton(1)
            Print "Wheel :"; _MouseWheel
        Loop
    Loop Until InKey$ <> ""
End Sub


