' ================================================================
' Regular hyperbolic tiling & Escher tesselation
'
' Tiling:
'   Default: {3,7}
'     3 sides per polygon
'     7 polygons meeting at each vertex
'
'   The tiling itself lives entirely in the hyperboloid model.
'   It is projected into either the Poincare or Klein disk only
'   when it is drawn.
'
' Escher tesselation:
'   Side length is chosen to produce the same scale as David
'   Malnprize's original Sinclair SuperBASIC sample.
'
' The meat of this code was produced by ChatGPT. Configuration of
' parameters and some UI mechanics were overlaid by hand.
' ================================================================

Type HPoint
    x As Double
    y As Double
    t As Double
End Type

Type UVPoint
    u As Double
    v As Double
End Type

Const PI = 3.14159265358979#
Const TILINGPOLYSIDES = 3
Const TILINGVERTEXQ = 7

Const KLEIN = 0
Const POINCARE = 1

Const TILING = 0
Const SUBDIVISION = 1
Const DEMONS = 2

' Enough for the default {3,7} example and MAXDIST = 4.7.
Const MAXTILES = 1600
Const MAXSTACK = 256

' Number of straight screen segments used to approximate a
' projected Poincare geodesic.
Const EDGESEGS = 12

' Demons and Angels Parameters
Const DEMONPOLYSIDES = 6
Const DEMONVERTEXQ = 4

Const MAXPOLYSIDES = (TILINGPOLYSIDES + DEMONPOLYSIDES + (TILINGPOLYSIDES + DEMONPOLYSIDES) ^ 2 ^ .5) / 2

' Maximum number of points in the demon outline. In case it gets switched out.
Const MAXDEMONPOINTS = 200

DECLARE FUNCTION ACosh# (x#)
DECLARE FUNCTION HCosh# (x#)
DECLARE FUNCTION HSinh# (x#)
DECLARE FUNCTION MinkDot# (a AS HPoint, b AS HPoint)
DECLARE FUNCTION AlreadySeen% (p AS HPoint, count%)

DECLARE SUB CopyPoint (a AS HPoint, b AS HPoint)
DECLARE SUB NormalizePoint (p AS HPoint)
DECLARE SUB GenerateTiling (polysides%, vertexq%, model%, figure%, tileCount%, truncated%)
DECLARE SUB EdgeNormal (a AS HPoint, b AS HPoint, n AS HPoint)
DECLARE SUB ReflectPoint (p AS HPoint, n AS HPoint, r AS HPoint)

DECLARE SUB ProjectPoint (p AS HPoint, model%, sx!, sy!)
DECLARE SUB DrawEdge (a AS HPoint, b AS HPoint, model%, col%)
DECLARE SUB DrawPolygon (polysides%, v() AS HPoint, model%, col%)
DECLARE SUB RingPoint (tier%, index%, edgeLength#, p AS HPoint)
DECLARE SUB DrawEscherTesselation (maxTier%, model%, edgeLength#, tileCount%, truncated%)

DECLARE SUB LoadDemon ()
DECLARE SUB BuildSectorFrame (c AS HPoint, a AS HPoint, b AS HPoint, f AS HPoint, s AS HPoint)
DECLARE SUB ExpAtFrame (u#, v#, c AS HPoint, f AS HPoint, s AS HPoint, p AS HPoint)
DECLARE SUB NormalizeSpaceVector (v AS HPoint)
DECLARE SUB DrawEscherHexagon (v() AS HPoint, c AS HPoint, parity%, model%, col%)
DECLARE SUB DrawDemonSector (c AS HPoint, a AS HPoint, b AS HPoint, model%, col%)

Dim Shared scrCX As Integer
Dim Shared scrCY As Integer
Dim Shared scrR As Integer

' Explicit traversal stack.  We need retain only polygons which
' have not yet been processed.
Dim Shared stackV(0 To MAXSTACK - 1, 0 To MAXPOLYSIDES - 1) As HPoint
Dim Shared stackC(0 To MAXSTACK - 1) As HPoint
Dim Shared stackSkip(0 To MAXSTACK - 1) As Integer
Dim Shared stackParity(0 To MAXSTACK - 1) As Integer

' To recognize polygons reached by two different paths, storing
' only their centre in Poincare coordinates is sufficient.
Dim Shared seenX(0 To MAXTILES - 1) As Double
Dim Shared seenY(0 To MAXTILES - 1) As Double

' Demons and Angels!
Dim Shared Demon(MAXDEMONPOINTS) As UVPoint
Dim Shared DemonCount As Integer

' ------------------------------------------------
' Main program
' ------------------------------------------------

LoadDemon

Screen 12

scrCX = 320
scrCY = 240
scrR = 220

model% = KLEIN
figure% = TILING

maxTier% = 7

' Derivation:
'
'               .-                      -.
'               |      pi       r        |
'   L = 2 asinh |  sin -- -------------  |
'               |      12 sqrt(1 - r^2)  |
'               `-                      -'
'
' where r is the initial _projected_ radius.

edgeLength# = .3201520056#

Do
    Cls

    If model% = POINCARE Then
        Locate 1, 1
        Print "Poincare disk -- ";
    Else
        Locate 1, 1
        Print "Klein disk -- ";
    End If

    Select Case figure%
        Case TILING:
            Print "Tiling: {"; LTrim$(Str$(TILINGPOLYSIDES)); ","; LTrim$(Str$(TILINGVERTEXQ)); "}"
            GenerateTiling TILINGPOLYSIDES, TILINGVERTEXQ, model%, figure%, tileCount%, truncated%
        Case SUBDIVISION:
            Print "Escher tesselation: "; LTrim$(Str$(maxTier%)); " tiers with edge length "; LTrim$(Str$(edgeLength#)); "}"
            DrawEscherTesselation maxTier%, model%, edgeLength#, tileCount%, truncated%
        Case DEMONS:
            Print "Demons and Angels"

            ' Lay a white background for the angels,
            ' to carve the black demons out of
            Circle (scrCX, scrCY), scrR, 8
            Paint (scrCX, scrCY), 15, 8

            GenerateTiling DEMONPOLYSIDES, DEMONVERTEXQ, model%, figure%, tileCount%, truncated%
    End Select

    ' Boundary at hyperbolic infinity.
    Circle (scrCX, scrCY), scrR, 8

    Locate 29, 1
    Print LTrim$(Str$(tileCount%)); " polygons";
    Locate 30, 1
    Print " [ T=Tiling, S=Tesselation, D=Demons | P=Poincare, K=Klein ]  Q=quit";

    If truncated% Then Locate 28, 1: Print "[TRUNCATED]";

    Do
        k$ = UCase$(InKey$)
    Loop While k$ = ""

    Select Case k$
        Case "T": figure% = TILING
        Case "S": figure% = SUBDIVISION
        Case "D": figure% = DEMONS

        Case "P": model% = POINCARE
        Case "K": model% = KLEIN

        Case "Q", Chr$(27): Exit Do
    End Select
Loop

Screen 0
End

DemonData:
Data 92
Data .867909932,0,.882128971,.043955949,.918992066,.070826638,1.02653730,.087006719
Data 1.09393406,.107128876,1.09393406,.107128876,1.09393406,.107128495,1.07265040,.126092059
Data 1.03059491,.136494138,.940475521,.128723795,.863264163,.097637657,.774522004,.090559706
Data .777606462,.161032866,.802801818,.208218255,.846983206,.248491164,.890492253,.294041845
Data .976537195,.487818109,.992652031,.573107917,.902312644,.468357222,.802465087,.395433240
Data .692318044,.362756431,.571079858,.348961308,.517664962,.298250384,.450670705,.258633549
Data .381620590,.248728268,.322039359,.257365054,.338018717,.175474294,.347469642,.098191218
Data .333860086,.082436066,.307474946,.076365057,.285027317,.080695364,.283235907,.096143782
Data .174579461,.066665854,.155698938,.073775832,.152175607,.090770121,.166364340,.140366680
Data .167484533,.187366198,.167265658,.187366198,.167046782,.187366198,.166827907,.187366198
Data .166609032,.187366198,.166390156,.187366198,.166171281,.187366198,.096018933,.120717778
Data .080561845,.066059249,.053099165,.025149804,0,0,.053099165,-.02514980
Data .080561845,-.06605925,.096018933,-.12071778,.166171281,-.18736620,.166390156,-.18736620
Data .166609032,-.18736620,.166827907,-.18736620,.167046782,-.18736620,.167265658,-.18736620
Data .167484533,-.18736620,.166364340,-.14036668,.152175607,-.09077012,.155698938,-.07377583
Data .174579461,-.06666585,.283235907,-.09614378,.285027317,-.08069536,.307474946,-.07636506
Data .333860086,-.08243607,.347469642,-.09819122,.338018717,-.17547429,.322039359,-.25736505
Data .381620590,-.24872827,.450670705,-.25863355,.517664962,-.29825038,.571079858,-.34896131
Data .692318044,-.36275643,.802465087,-.39543324,.902312644,-.46835722,.992652031,-.57310792
Data .976537195,-.48781811,.890492253,-.29404185,.846983206,-.24849116,.802801818,-.20821825
Data .777606462,-.16103287,.774522004,-.09055971,.863264163,-.09763766,.940475521,-.12872380
Data 1.03059491,-.13649414,1.07265040,-.12609206,1.09393406,-.10712849,1.09393406,-.10712888
Data 1.09393406,-.10712888,1.02653730,-.08700672,.918992066,-.07082664,.882128971,-.04395595


Function ACosh# (x#)

    If x# < 1# Then x# = 1#

    ACosh# = Log(x# + Sqr(x# * x# - 1#))

End Function

Function AlreadySeen% (p As HPoint, count%)

    ' Use Poincare coordinates for numerical duplicate detection.
    ' This has nothing to do with construction of the geometry.

    px# = p.x / (p.t + 1#)
    py# = p.y / (p.t + 1#)

    epsilon# = .00000001#

    For i% = 0 To count% - 1

        dx# = px# - seenX(i%)
        dy# = py# - seenY(i%)

        If dx# * dx# + dy# * dy# < epsilon# * epsilon# Then
            AlreadySeen% = -1
            Exit Function
        End If

    Next i%

    AlreadySeen% = 0

End Function

Sub BuildSectorFrame (c As HPoint, a As HPoint, b As HPoint, f As HPoint, s As HPoint)

    Dim r As HPoint
    Dim hint As HPoint

    ' -----------------------------------------------------------
    ' Forward direction:
    '
    ' A+B points toward the midpoint of edge AB. Project it into
    ' the tangent plane at C.
    '
    ' For <C,C> = -1:
    '
    '     tangent(V) = V + <C,V>C
    ' -----------------------------------------------------------

    r.x = a.x + b.x
    r.y = a.y + b.y
    r.t = a.t + b.t

    d# = MinkDot#(c, r)

    f.x = r.x + d# * c.x
    f.y = r.y + d# * c.y
    f.t = r.t + d# * c.t

    NormalizeSpaceVector f


    ' -----------------------------------------------------------
    ' Sideways direction.
    '
    ' Construct a vector Minkowski-orthogonal to both C and F.
    '
    ' This is the same Lorentz-cross-product construction used for
    ' the normal of a hyperbolic geodesic.
    ' -----------------------------------------------------------

    s.x = c.t * f.y - c.y * f.t
    s.y = c.x * f.t - c.t * f.x
    s.t = c.x * f.y - c.y * f.x

    NormalizeSpaceVector s


    ' -----------------------------------------------------------
    ' Choose the orientation of S from the actual edge ordering.
    '
    ' A-B points from B toward A. Project that into C's tangent
    ' plane and make S point to the same side.
    '
    ' This is important because reflection reverses polygon
    ' orientation, and we WANT the demon to be reflected with it.
    ' -----------------------------------------------------------

    hint.x = a.x - b.x
    hint.y = a.y - b.y
    hint.t = a.t - b.t

    d# = MinkDot#(c, hint)

    hint.x = hint.x + d# * c.x
    hint.y = hint.y + d# * c.y
    hint.t = hint.t + d# * c.t

    If MinkDot#(s, hint) < 0# Then
        s.x = -s.x
        s.y = -s.y
        s.t = -s.t
    End If

End Sub

Sub CopyPoint (a As HPoint, b As HPoint)

    b.x = a.x
    b.y = a.y
    b.t = a.t

End Sub

Sub DrawDemonSector (c As HPoint, a As HPoint, b As HPoint, model%, col%)

    Dim forward As HPoint
    Dim sideways As HPoint
    Dim p1 As HPoint
    Dim p2 As HPoint
    Dim centroid As UVPoint

    BuildSectorFrame c, a, b, forward, sideways

    ExpAtFrame Demon(0).u, Demon(0).v, c, forward, sideways, p2

    For i% = 1 To DemonCount

        If i% = DemonCount Then j% = 0 Else j% = i%

        p1 = p2
        ExpAtFrame Demon(j%).u, Demon(j%).v, c, forward, sideways, p2

        ' This is the existing projection-aware geodesic renderer:
        ' straight in Klein, curved in Poincare.
        DrawEdge p1, p2, model%, col%

        ' Sum up the points to average them to find the centroid
        centroid.u = centroid.u + Demon(j%).u
        centroid.v = centroid.v + Demon(j%).v

    Next i%

    ' Finish up centroid calculation
    centroid.u = centroid.u / DemonCount
    centroid.v = centroid.v / DemonCount

    ' Fill the demon
    ExpAtFrame centroid.u, centroid.v, c, forward, sideways, p1

    ProjectPoint p1, model%, x!, y!

    Paint (x!, y!), col%, col%

End Sub

' ================================================================
' Rendering geodesics
' ================================================================
Sub DrawEdge (a As HPoint, b As HPoint, model%, col%)

    If model% = KLEIN Then

        ' In the Klein model a hyperbolic geodesic projects EXACTLY
        ' to a straight Euclidean chord.

        ProjectPoint a, model%, x1!, y1!
        ProjectPoint b, model%, x2!, y2!

        Line (x1!, y1!)-(x2!, y2!), col%

    Else

        ' In the Poincare model the edge becomes a circular arc.
        '
        ' Rather than deriving that screen-space circle, stay completely
        ' in hyperbolic space.  Interpolate along the actual hyperbolic
        ' geodesic and project each resulting HPoint.

        c# = -MinkDot#(a, b)

        ' Protect ACosh against roundoff.
        If c# < 1# Then c# = 1#

        distance# = ACosh#(c#)

        If distance# < .000000000001# Then Exit Sub

        denominator# = HSinh#(distance#)

        ProjectPoint a, model%, oldX!, oldY!

        For i% = 1 To EDGESEGS

            u# = i% / EDGESEGS

            wa# = HSinh#((1# - u#) * distance#) / denominator#
            wb# = HSinh#(u# * distance#) / denominator#

            Dim p As HPoint

            p.x = wa# * a.x + wb# * b.x
            p.y = wa# * a.y + wb# * b.y
            p.t = wa# * a.t + wb# * b.t

            NormalizePoint p

            ProjectPoint p, model%, newX!, newY!

            Line (oldX!, oldY!)-(newX!, newY!), col%

            oldX! = newX!
            oldY! = newY!

        Next i%

    End If

End Sub

Sub DrawEscherHexagon (v() As HPoint, c As HPoint, parity%, model%, col%)

    ' The six triangular sectors around a {6,4} hexagon alternate:
    '
    '     demon, angel, demon, angel, demon, angel
    '
    ' Only demons are explicitly drawn.  If their outline is fitted
    ' correctly, the angels are exactly the negative space.
    '
    ' parity toggles on every move to an adjacent hexagon.

    For edge% = 0 To 5

        If (edge% + parity%) Mod 2 = 0 Then

            nextEdge% = edge% + 1
            If nextEdge% = 6 Then nextEdge% = 0

            DrawDemonSector c, v(edge%), v(nextEdge%), model%, col%

        End If

    Next edge%

End Sub

Sub DrawEscherTesselation (maxTier%, model%, edgeLength#, tileCount%, truncated%)

    Dim a As HPoint
    Dim b As HPoint
    Dim apex As HPoint
    Dim centre As HPoint

    centre.x = 0#
    centre.y = 0#
    centre.t = 1#

    ' ------------------------------------------------------------
    ' Tier zero in the original program is peculiar:
    '
    '   r1 = 0
    '
    ' so all six "base" vertices collapse to the centre.
    ' The six triangle apices become every other vertex of
    ' the 12-point first ring.
    '
    ' Reproduce that connectivity explicitly.
    ' ------------------------------------------------------------

    For i% = 0 To 5

        If i% And 1 Then col% = 4 Else col% = 15

        RingPoint 1, 2 * i% + 1, edgeLength#, apex

        DrawEdge centre, apex, model%, col%

    Next i%


    ' ------------------------------------------------------------
    ' Subsequent tiers have precisely the connectivity of the
    ' original program.
    '
    ' Ring t:
    '
    '       N = 6 * 2^t
    '
    ' Each adjacent pair has an outward apex at vertex
    '
    '       2*i + 1
    '
    ' of the next ring, which has 2*N vertices.
    ' ------------------------------------------------------------

    tileCount% = 0
    truncated% = 0

    For tier% = 1 To maxTier%

        n% = 6 * (2 ^ tier%)

        For i% = 0 To n% - 1
            If i% And 1 Then col% = 4 Else col% = 15

            j% = (i% + 1) Mod n%

            RingPoint tier%, i%, edgeLength#, a
            RingPoint tier%, j%, edgeLength#, b

            ' The circumferential base.
            DrawEdge a, b, model%, col%

            ' Exactly the same midpoint/doubling relationship
            ' as the original Euclidean shortcut.
            '
            ' The angular midpoint between vertices i and i+1
            ' becomes odd vertex 2*i+1 of the doubled ring.

            RingPoint tier% + 1, 2 * i% + 1, edgeLength#, apex

            DrawEdge a, apex, model%, col%
            DrawEdge b, apex, model%, col%

            tileCount% = tileCount% + 1

            If tileCount% >= MAXTILES Then truncated% = -1: Exit Sub

        Next i%

    Next tier%

End Sub

' ================================================================
' Rendering geodesics
' ================================================================
Sub DrawPolygon (polysides%, v() As HPoint, model%, col%)

    For i% = 0 To polysides% - 1

        j% = (i% + 1) Mod polysides%

        DrawEdge v(i%), v(j%), model%, col%

    Next i%

End Sub

Sub EdgeNormal (a As HPoint, b As HPoint, n As HPoint)

    ' A hyperbolic geodesic in the hyperboloid model is the
    ' intersection of the hyperboloid with a plane through the
    ' origin.
    '
    ' Find the Minkowski-normal vector to the plane containing
    ' points a and b.

    n.x = a.t * b.y - a.y * b.t
    n.y = a.x * b.t - a.t * b.x
    n.t = a.x * b.y - a.y * b.x

    mag2# = MinkDot#(n, n)
    mag# = Sqr(mag2#)

    n.x = n.x / mag#
    n.y = n.y / mag#
    n.t = n.t / mag#

End Sub

Sub ExpAtFrame (u#, v#, c As HPoint, f As HPoint, s As HPoint, p As HPoint)

    ' Exponential map from the ordinary 2-D tangent plane at C onto
    ' the hyperboloid:
    '
    ' P = cosh(r) C + sinh(r) (u F + v S) / r
    '
    ' where r = sqrt(u^2 + v^2).
    '
    ' Thus the prototype path itself stays "pristine": its ordinary
    ' Euclidean coordinates are interpreted as tangent vectors, and
    ' this routine turns them into genuine hyperbolic points.

    r# = Sqr(u# * u# + v# * v#)

    If r# < .000000000001# Then
        CopyPoint c, p
        Exit Sub
    End If

    ch# = HCosh#(r#)
    shOverR# = HSinh#(r#) / r#

    p.x = ch# * c.x + shOverR# * (u# * f.x + v# * s.x)
    p.y = ch# * c.y + shOverR# * (u# * f.y + v# * s.y)
    p.t = ch# * c.t + shOverR# * (u# * f.t + v# * s.t)

    ' The equation above preserves the hyperboloid exactly in
    ' mathematics; this only removes floating-point drift.
    NormalizePoint p

End Sub

' ================================================================
' Construct the hyperbolic tessellation.
' ================================================================
Sub GenerateTiling (polysides%, vertexq%, model%, figure%, tileCount%, truncated%)

    Dim first(0 To polysides% - 1) As HPoint
    Dim cur(0 To polysides% - 1) As HPoint

    Dim centre As HPoint
    Dim childCentre As HPoint
    Dim normal As HPoint

    Dim top As Integer
    Dim seenCount As Integer
    Dim cameFrom As Integer

    ' Maximum HYPERBOLIC distance of polygon centres from origin.
    maxDist# = 4.7#

    truncated% = 0
    tileCount% = 0

    ' A regular {p,q} polygon can be split from its centre into
    ' right hyperbolic triangles having angles:
    '
    '     pi/p, pi/q, pi/2
    '
    ' Its circumradius R therefore obeys
    '
    '     cosh(R) = cot(pi/p) cot(pi/q)

    ap# = PI / polysides%
    aq# = PI / vertexq%

    cotp# = Cos(ap#) / Sin(ap#)
    cotq# = Cos(aq#) / Sin(aq#)

    coshR# = cotp# * cotq#

    If coshR# <= 1# Then
        Locate 3, 1
        Print "This {p,q} is not hyperbolic."
        Exit Sub
    End If

    sinhR# = Sqr(coshR# * coshR# - 1#)

    ' ------------------------------------------------------------
    ' Construct the FIRST polygon in hyperbolic space.
    '
    ' A point at hyperbolic radius R and angle theta is:
    '
    '   X = sinh(R) cos(theta)
    '   Y = sinh(R) sin(theta)
    '   T = cosh(R)
    '
    ' No disk coordinates are involved here.
    ' ------------------------------------------------------------

    For i% = 0 To polysides% - 1

        theta# = 2# * PI * i% / polysides%

        first(i%).x = sinhR# * Cos(theta#)
        first(i%).y = sinhR# * Sin(theta#)
        first(i%).t = coshR#

    Next i%

    centre.x = 0#
    centre.y = 0#
    centre.t = 1#

    ' Initial polygon goes onto our traversal stack.

    top = 0

    For i% = 0 To polysides% - 1
        CopyPoint first(i%), stackV(top, i%)
    Next i%

    CopyPoint centre, stackC(top)

    stackSkip(top) = -1
    stackParity(top) = 1
    top = top + 1

    ' Initial centre is (0,0) in either disk.
    seenCount = 1
    seenX(0) = 0#
    seenY(0) = 0#

    ' ------------------------------------------------------------
    ' Traverse the tiling.
    '
    ' Reflect each polygon across each of its edges.  Reflection
    ' produces the genuine adjacent regular hyperbolic polygon.
    ' ------------------------------------------------------------

    Do While top > 0

        top = top - 1

        For i% = 0 To polysides% - 1
            CopyPoint stackV(top, i%), cur(i%)
        Next i%

        CopyPoint stackC(top), centre

        cameFrom = stackSkip(top)
        tileParity% = stackParity(top)

        tileCount% = tileCount% + 1

        Select Case figure%
            Case TILING: DrawPolygon polysides%, cur(), model%, 15
            Case DEMONS: DrawEscherHexagon cur(), centre, tileParity%, model%, 0
        End Select

        For edge% = 0 To polysides% - 1

            ' Don't immediately reflect back into our parent.
            If edge% <> cameFrom Then

                nextEdge% = (edge% + 1) Mod polysides%

                EdgeNormal cur(edge%), cur(nextEdge%), normal

                ' Reflect the polygon CENTRE first.  That lets us
                ' cheaply decide whether this neighbour is new and
                ' within our requested hyperbolic radius.

                ReflectPoint centre, normal, childCentre

                dist# = ACosh#(childCentre.t)

                If dist# <= maxDist# Then

                    If Not AlreadySeen%(childCentre, seenCount) Then

                        If seenCount >= MAXTILES Or top >= MAXSTACK Then
                            truncated% = -1

                        Else
                            ' Record the centre in Poincare
                            ' coordinates solely for duplicate
                            ' detection.

                            seenX(seenCount) = childCentre.x / (childCentre.t + 1#)
                            seenY(seenCount) = childCentre.y / (childCentre.t + 1#)
                            seenCount = seenCount + 1

                            ' Now perform the same genuine hyperbolic
                            ' reflection on every vertex.

                            For j% = 0 To polysides% - 1
                                ReflectPoint cur(j%), normal, stackV(top, j%)
                            Next j%

                            CopyPoint childCentre, stackC(top)

                            ' Reflection leaves this shared edge
                            ' fixed, so the same edge index leads
                            ' straight back again.
                            stackSkip(top) = edge%
                            stackParity(top) = 1 - tileParity%

                            top = top + 1
                        End If
                    End If
                End If
            End If

        Next edge%

    Loop

End Sub

Function HCosh# (x#)

    HCosh# = (Exp(x#) + Exp(-x#)) / 2#

End Function

Function HSinh# (x#)

    HSinh# = (Exp(x#) - Exp(-x#)) / 2#

End Function

Sub LoadDemon

    Restore DemonData

    Read DemonCount

    If DemonCount < 3 Or DemonCount > MAXDEMONPOINTS Then
        Print "Bad demon point count:"; DemonCount
        End
    End If

    For i% = 0 To DemonCount - 1
        Read Demon(i%).u, Demon(i%).v
    Next i%

End Sub

' ================================================================
' Minkowski / hyperboloid geometry
' ================================================================
Function MinkDot# (a As HPoint, b As HPoint)

    MinkDot# = a.x * b.x + a.y * b.y - a.t * b.t

End Function

Sub NormalizePoint (p As HPoint)

    ' A point on the upper hyperboloid satisfies:
    '
    '     t^2 - x^2 - y^2 = 1
    '
    ' Reflection already preserves this mathematically.  Rebuilding
    ' t merely removes accumulated floating-point drift.

    p.t = Sqr(1# + p.x * p.x + p.y * p.y)

End Sub

Sub NormalizeSpaceVector (v As HPoint)

    ' A tangent vector in the hyperboloid model is spacelike:
    '
    '     <v,v> > 0
    '
    ' Normalize it to Minkowski length +1.

    m2# = MinkDot#(v, v)

    If m2# <= 0# Then
        Print "Bad tangent vector"
        Print "X ="; v.x
        Print "Y ="; v.y
        Print "T ="; v.t
        Print "<V,V> ="; m2#
        End
    End If

    m# = Sqr(m2#)

    v.x = v.x / m#
    v.y = v.y / m#
    v.t = v.t / m#

End Sub

' ================================================================
' Projection
' ================================================================
Sub ProjectPoint (p As HPoint, model%, sx!, sy!)

    If model% = POINCARE Then

        ' Stereographic projection onto the Poincare disk:
        '
        '       x = X / (T + 1)
        '       y = Y / (T + 1)

        dx# = p.x / (p.t + 1#)
        dy# = p.y / (p.t + 1#)

    Else

        ' Central projection onto the Klein disk:
        '
        '       x = X / T
        '       y = Y / T

        dx# = p.x / p.t
        dy# = p.y / p.t

    End If

    sx! = scrCX + scrR * dx#

    ' Screen Y coordinates run downward.
    sy! = scrCY - scrR * dy#

End Sub

Sub ReflectPoint (p As HPoint, n As HPoint, r As HPoint)

    ' Reflection across a geodesic:
    '
    '     r = p - 2 <p,n> n
    '
    ' where <,> is the Minkowski inner product and n has
    ' Minkowski norm +1.

    d# = MinkDot#(p, n)

    r.x = p.x - 2# * d# * n.x
    r.y = p.y - 2# * d# * n.y
    r.t = p.t - 2# * d# * n.t

    NormalizePoint r

End Sub

Sub RingPoint (tier%, index%, edgeLength#, p As HPoint)

    ' The original construction has
    '
    '     N = 6 * 2^tier
    '
    ' points on each ring.

    n% = 6 * (2 ^ tier%)

    theta# = 2# * PI * index% / n%

    ' Choose the hyperbolic radius so that adjacent points
    ' on this ring are exactly edgeLength apart.
    '
    '   sinh(rho) =
    '
    '       sinh(edgeLength / 2)
    '       --------------------
    '           sin(pi / N)

    sinhR# = HSinh#(edgeLength# / 2#) / Sin(PI / n%)

    coshR# = Sqr(1# + sinhR# * sinhR#)

    ' Actual point in the hyperboloid model.

    p.x = sinhR# * Cos(theta#)
    p.y = sinhR# * Sin(theta#)
    p.t = coshR#

End Sub

