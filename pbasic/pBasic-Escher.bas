// ═══════════════════════════════════════════════════════
// EscherPoincare.bas — pBasic port of "Escher Demons and Angels"
// Original QB64 program by Jonathan David Gilbert
// Regular hyperbolic tiling & Escher tesselation
// Ported to pBasic by John R Penner (2026)
// ═══════════════════════════════════════════════════════

// ── Model / figure constants ─────────────────────────────
var KLEIN       : Int = 0
var POINCARE    : Int = 1
var TILING      : Int = 0
var SUBDIVISION : Int = 1
var DEMONS      : Int = 2

var TILINGPOLYSIDES : Int = 3
var TILINGVERTEXQ   : Int = 7
var DEMONPOLYSIDES  : Int = 6
var DEMONVERTEXQ    : Int = 4

// bump this AND the matching literal array sizes inside
// GenerateTiling/DrawEscherHexagon if a {p,q} tiling with more
// than 8 sides per polygon is ever needed
var MAXPOLYSIDES : Int = 8
var MAXTILES     : Int = 1600
var MAXSTACK     : Int = 256
var EDGESEGS     : Int = 12

// ── Screen mapping — same convention as PoincareDisk.bas ──
var centerX  : Float = 630.0
var centerY  : Float = 500.0
var halfSize : Float = 400.0

// ── Demon outline data ────────────────────────────────────
var MAXDEMONPOINTS : Int = 93
var DemonCount      : Int = 92
var DemonU[93] : Float
var DemonV[93] : Float

// ── Point-utility result globals ──────────────────────────
var normPointResult[3]  : Float
var normSpaceResult[3]  : Float
var reflectResult[3]    : Float
var edgeNormalResult[3] : Float
var projectResult[2]    : Float
var ringPointResult[3]  : Float
var expAtFrameResult[3] : Float
var sectorFResult[3]    : Float
var sectorSResult[3]    : Float

// ── Tiling state (written by GenerateTiling / DrawEscherTesselation) ──
var tileCount : Int = 0
var truncated : Int = 0

// ── Generate Tiling ──
var curX[8] : Float
var curY[8] : Float
var curT[8] : Float

var seenX[1600] : Float
var seenY[1600] : Float


// ── Run state ──────────────────────────────────────────────
var model      : Int   = 0     // KLEIN
var figure     : Int   = 0     // TILING
var maxTier    : Int   = 7
var edgeLength : Float = 0.3201520056
var running    : Int   = 1
var k$ : String = ""

// ── Init ───────────────────────────────────────────────────
cls
CLR
PEN 2.0
loadDemon()

// ── Main loop ────────────────────────────────────────────────
while (running == 1) {
    cls
    CLR

    if model == POINCARE then print "Poincare disk -- "
    if model == KLEIN then print "Klein disk -- "

    if figure == TILING {
        print "Tiling: {" + STR$(TILINGPOLYSIDES) + "," + STR$(TILINGVERTEXQ) + "}"
        GenerateTiling(TILINGPOLYSIDES, TILINGVERTEXQ, model, figure)
    }
    if figure == SUBDIVISION {
        print "Escher tesselation: " + STR$(maxTier) + " tiers, edge length " + STR$(edgeLength)
        DrawEscherTesselation(maxTier, model, edgeLength)
    }
    if figure == DEMONS {
    	TEXT(0, 0.91, 0.23, 1)
        print "Demons and Angels"
        TEXT(0.5, 0.5, 0.5, 1.0)
        FILL(1.0, 1.0, 1.0, 1.0)
        CIRCLE(centerX, centerY, halfSize)
        GenerateTiling(DEMONPOLYSIDES, DEMONVERTEXQ, model, figure)
    }

    // Boundary at hyperbolic infinity
    TEXT(0.5, 0.5, 0.5, 1.0)
    FILL(0.0, 0.0, 0.0, 0.0)
    CIRCLE(centerX, centerY, halfSize)

    //LOCATE 29, 1
    LOCATE 2,1
    print STR$(tileCount) + " polygons"
    LOCATE 30, 1
    print "[T=Tiling S=Tesselation D=Demons | P=Poincare K=Klein] Q=quit"
    if truncated == 1 {
        //LOCATE 28, 1
        LOCATE 3,1
        print "[TRUNCATED]"
    }

    BUFFER
    CLR

    k$ = ""
    while (k$ == "") {
        k$ = UPPER$(INKEY$)
    }

    if k$ == "T" then figure = TILING
    if k$ == "S" then figure = SUBDIVISION
    if k$ == "D" then figure = DEMONS
    if k$ == "P" then model = POINCARE
    if k$ == "K" then model = KLEIN
    if k$ == "Q" then running = 0
    if k$ == "ESC" then running = 0
}

cls
print "Farewell from Escher Poincaré! ✨"
end


// ═══════════════════════════════════════════════════════
// Function definitions
// ═══════════════════════════════════════════════════════

// ACosh — inverse hyperbolic cosine
func ACosh(x) {
    if x < 1.0 then x = 1.0
    return LOG(x + SQRT(x * x - 1.0))
}

// myHCosh — hyperbolic cosine (defensive rename)
func myHCosh(x) {
    return (EXP(x) + EXP(-x)) / 2.0
}

// myHSinh — hyperbolic sine (defensive rename)
func myHSinh(x) {
    return (EXP(x) - EXP(-x)) / 2.0
}


// ════════════════════════════════════════
// MinkDot — Minkowski inner product of two points/vectors
// ════════════════════════════════════════
func MinkDot(ax, ay, at, bx, by, bt) {
    return ax * bx + ay * by - at * bt
}

// ════════════════════════════════════════
// NormalizePoint — rebuilds t to satisfy t^2 - x^2 - y^2 = 1
// ════════════════════════════════════════
func NormalizePoint(px, py, pt) {
    var newT : Float = SQRT(1.0 + px * px + py * py)
    normPointResult[0] = px
    normPointResult[1] = py
    normPointResult[2] = newT
    return normPointResult[]
}

// ════════════════════════════════════════
// NormalizeSpaceVector — normalizes a spacelike tangent vector
// to Minkowski length +1
// ════════════════════════════════════════
func NormalizeSpaceVector(vx, vy, vt) {
    var m2 : Float = MinkDot(vx, vy, vt, vx, vy, vt)
    if m2 <= 0.0 {
        print "Bad tangent vector"
        print "X = " + STR$(vx)
        print "Y = " + STR$(vy)
        print "T = " + STR$(vt)
        print "<V,V> = " + STR$(m2)
        //END
    }
    var m : Float = SQRT(m2)
    normSpaceResult[0] = vx / m
    normSpaceResult[1] = vy / m
    normSpaceResult[2] = vt / m
    return normSpaceResult[]
}

// ════════════════════════════════════════
// ReflectPoint — reflects point p across geodesic with normal n
// ════════════════════════════════════════
func ReflectPoint(px, py, pt, nx, ny, nt) {
    var d  : Float = MinkDot(px, py, pt, nx, ny, nt)
    var rx : Float = px - 2.0 * d * nx
    var ry : Float = py - 2.0 * d * ny
    var rt : Float = pt - 2.0 * d * nt
    var normResult[3] : Float
    normResult[] = NormalizePoint(rx, ry, rt)
    reflectResult[0] = normResult[0]
    reflectResult[1] = normResult[1]
    reflectResult[2] = normResult[2]
    return reflectResult[]
}

// ════════════════════════════════════════
// EdgeNormal — Minkowski-normal vector to the plane through a and b
// ════════════════════════════════════════
func EdgeNormal(ax, ay, at, bx, by, bt) {
    var nx   : Float = at * by - ay * bt
    var ny   : Float = ax * bt - at * bx
    var nt   : Float = ax * by - ay * bx
    var mag2 : Float = MinkDot(nx, ny, nt, nx, ny, nt)
    var mag  : Float = SQRT(mag2)
    edgeNormalResult[0] = nx / mag
    edgeNormalResult[1] = ny / mag
    edgeNormalResult[2] = nt / mag
    return edgeNormalResult[]
}

// ════════════════════════════════════════
// ProjectPoint — projects a hyperboloid point to screen space
// (Klein: central projection, Poincare: stereographic)
// ════════════════════════════════════════
func ProjectPoint(px, py, pt, model) {
    var dx : Float = 0.0
    var dy : Float = 0.0
    if model == POINCARE {
        dx = px / (pt + 1.0)
        dy = py / (pt + 1.0)
    }
    if model == KLEIN {
        dx = px / pt
        dy = py / pt
    }
    projectResult[0] = centerX + halfSize * dx
    projectResult[1] = centerY - halfSize * dy
    return projectResult[]
}

// ════════════════════════════════════════
// DrawEdge — renders one hyperbolic geodesic between two
// hyperboloid points. Klein: exact straight chord.
// Poincare: interpolated arc via EDGESEGS straight segments.
// ════════════════════════════════════════
func DrawEdge(ax, ay, atv, bx, by, btv, model, cr, cg, cb, ca) {
    var p1[2] : Float
    var p2[2] : Float

    if (model == KLEIN) {
        p1[] = ProjectPoint(ax, ay, atv, model)
        p2[] = ProjectPoint(bx, by, btv, model)
        LINE(p1[0], p1[1], p2[0], p2[1], cr, cg, cb, ca)
        return 0
    }

    var c : Float = -MinkDot(ax, ay, atv, bx, by, btv)
    if c < 1.0 then c = 1.0
    var distance : Float = ACosh(c)
    if distance < 0.000000000001 then return 0

    var denom : Float = myHSinh(distance)
    var oldP[2] : Float
    oldP[] = ProjectPoint(ax, ay, atv, model)
    var oldX : Float = oldP[0]
    var oldY : Float = oldP[1]

    var u    : Float = 0.0
    var wa   : Float = 0.0
    var wb   : Float = 0.0
    var px   : Float = 0.0
    var py   : Float = 0.0
    var ptz  : Float = 0.0
    var normP[3] : Float
    var newP[2]  : Float
    var i : Int = 0

    for i = 1 to EDGESEGS
        u = i / EDGESEGS
        wa = myHSinh((1.0 - u) * distance) / denom
        wb = myHSinh(u * distance) / denom
        px = wa * ax + wb * bx
        py = wa * ay + wb * by
        ptz = wa * atv + wb * btv
        normP[] = NormalizePoint(px, py, ptz)
        newP[] = ProjectPoint(normP[0], normP[1], normP[2], model)
        LINE(oldX, oldY, newP[0], newP[1], cr, cg, cb, ca)
        oldX = newP[0]
        oldY = newP[1]
    next i
    return 0
}

// ════════════════════════════════════════
// DrawPolygon — draws polysides edges connecting vertex arrays
// ════════════════════════════════════════
func DrawPolygon(polysides, vx[], vy[], vt[], model, cr, cg, cb, ca) {
    var i : Int = 0
    var j : Int = 0
    for i = 0 to polysides - 1
        j = (i + 1) % polysides
        DrawEdge(vx[i], vy[i], vt[i], vx[j], vy[j], vt[j], model, cr, cg, cb, ca)
    next i
    return 0
}

// ════════════════════════════════════════
// AlreadySeen — checks whether a polygon centre (in Poincare
// coords) has already been visited during tiling traversal
// ════════════════════════════════════════
func AlreadySeen(px, py, pt, count, seenXArr[], seenYArr[]) {
    var ppx : Float = px / (pt + 1.0)
    var ppy : Float = py / (pt + 1.0)
    var epsilon : Float = 0.00000001
    var i : Int = 0
    var dx : Float = 0.0
    var dy : Float = 0.0
    var found : Int = 0
    while (i < count) {
        dx = ppx - seenXArr[i]
        dy = ppy - seenYArr[i]
        if (dx * dx + dy * dy < epsilon * epsilon) {
            found = 1
        }
        i = i + 1
    }
    return found
}

// ════════════════════════════════════════
// GenerateTiling — builds and draws a regular {polysides,vertexq}
// hyperbolic tiling via explicit-stack traversal + reflection.
// Writes results to tileCount / truncated globals.
// ════════════════════════════════════════
func GenerateTiling(polysides, vertexq, model, figure) {
    var firstX[8] : Float
    var firstY[8] : Float
    var firstT[8] : Float
    //var curX[8] : Float
    //var curY[8] : Float
    //var curT[8] : Float

    var stackVX[256,8] : Float
    var stackVY[256,8] : Float
    var stackVT[256,8] : Float
    var stackCX[256] : Float
    var stackCY[256] : Float
    var stackCT[256] : Float
    var stackSkip[256] : Int
    var stackParity[256] : Int

    //var seenX[1600] : Float
    //var seenY[1600] : Float

    var centreX : Float = 0.0
    var centreY : Float = 0.0
    var centreT : Float = 1.0

    var childX : Float = 0.0
    var childY : Float = 0.0
    var childT : Float = 0.0

    var normX : Float = 0.0
    var normY : Float = 0.0
    var normT : Float = 0.0

    var top : Int = 0
    var seenCount : Int = 0
    var cameFrom : Int = 0
    var tileParity : Int = 0
    var overflow : Int = 0

    var maxDist : Float = 4.7
    var ap : Float = 0.0
    var aq : Float = 0.0
    var cotp : Float = 0.0
    var cotq : Float = 0.0
    var coshR : Float = 0.0
    var sinhR : Float = 0.0
    var theta : Float = 0.0

    var i : Int = 0
    var j : Int = 0
    var edge : Int = 0
    var nextEdge : Int = 0
    var dist : Float = 0.0
    var already : Int = 0

    var reflResult[3] : Float
    var normalResult[3] : Float

    truncated = 0
    tileCount = 0

    ap = PI / polysides
    aq = PI / vertexq
    cotp = COS(ap) / SIN(ap)
    cotq = COS(aq) / SIN(aq)
    coshR = cotp * cotq

    if (coshR <= 1.0) {
        LOCATE 3, 1
        print "This {p,q} is not hyperbolic."
        return 0
    }

    sinhR = SQRT(coshR * coshR - 1.0)

    for i = 0 to polysides - 1
        theta = 2.0 * PI * i / polysides
        firstX[i] = sinhR * COS(theta)
        firstY[i] = sinhR * SIN(theta)
        firstT[i] = coshR
    next i

    top = 0
    for i = 0 to polysides - 1
        stackVX[top,i] = firstX[i]
        stackVY[top,i] = firstY[i]
        stackVT[top,i] = firstT[i]
    next i
    stackCX[top] = centreX
    stackCY[top] = centreY
    stackCT[top] = centreT
    stackSkip[top] = -1
    stackParity[top] = 1
    top = top + 1

    seenCount = 1
    seenX[0] = 0.0
    seenY[0] = 0.0

    while (top > 0) {
        top = top - 1
        for i = 0 to polysides - 1
            curX[i] = stackVX[top,i]
            curY[i] = stackVY[top,i]
            curT[i] = stackVT[top,i]
        next i
        centreX = stackCX[top]
        centreY = stackCY[top]
        centreT = stackCT[top]

        cameFrom = stackSkip[top]
        tileParity = stackParity[top]

        tileCount = tileCount + 1

        if figure == TILING then DrawPolygon(polysides, curX[], curY[], curT[], model, 1.0, 1.0, 1.0, 1.0)
        if figure == DEMONS then DrawEscherHexagon(curX[], curY[], curT[], centreX, centreY, centreT, tileParity, model, 0.0, 0.0, 0.0, 1.0)

        for edge = 0 to polysides - 1
            if (edge <> cameFrom) {
                nextEdge = (edge + 1) % polysides
                normalResult[] = EdgeNormal(curX[edge], curY[edge], curT[edge], curX[nextEdge], curY[nextEdge], curT[nextEdge])
                normX = normalResult[0]
                normY = normalResult[1]
                normT = normalResult[2]

                reflResult[] = ReflectPoint(centreX, centreY, centreT, normX, normY, normT)
                childX = reflResult[0]
                childY = reflResult[1]
                childT = reflResult[2]

                dist = ACosh(childT)

                if (dist <= maxDist) {
                    already = AlreadySeen(childX, childY, childT, seenCount, seenX[], seenY[])
                    if (already == 0) {
                        overflow = 0
                        if (seenCount >= 1600) then overflow = 1
                        if (top >= 256) then overflow = 1

                        if (overflow == 1) {
                            truncated = 1
                        }
                        if (overflow == 0) {
                            seenX[seenCount] = childX / (childT + 1.0)
                            seenY[seenCount] = childY / (childT + 1.0)
                            seenCount = seenCount + 1

                            for j = 0 to polysides - 1
                                reflResult[] = ReflectPoint(curX[j], curY[j], curT[j], normX, normY, normT)
                                stackVX[top,j] = reflResult[0]
                                stackVY[top,j] = reflResult[1]
                                stackVT[top,j] = reflResult[2]
                            next j

                            stackCX[top] = childX
                            stackCY[top] = childY
                            stackCT[top] = childT

                            stackSkip[top] = edge
                            stackParity[top] = 1 - tileParity

                            top = top + 1
                        }
                    }
                }
            }
        next edge
    }
    return 0
}

// ════════════════════════════════════════
// RingPoint — computes the point at the given tier/index on a
// ring of the Escher tesselation, spaced by edgeLength
// ════════════════════════════════════════
func RingPoint(tier, index, edgeLength) {
    var n : Int = 6 * (2 ^ tier)
    var theta : Float = 2.0 * PI * index / n
    var sinhR : Float = myHSinh(edgeLength / 2.0) / SIN(PI / n)
    var coshR : Float = SQRT(1.0 + sinhR * sinhR)
    ringPointResult[0] = sinhR * COS(theta)
    ringPointResult[1] = sinhR * SIN(theta)
    ringPointResult[2] = coshR
    return ringPointResult[]
}

// ════════════════════════════════════════
// DrawEscherTesselation — draws the tier-based Escher subdivision
// grid via RingPoint connectivity. Writes tileCount / truncated.
// ════════════════════════════════════════
func DrawEscherTesselation(maxTier, model, edgeLength) {
    var centreX : Float = 0.0
    var centreY : Float = 0.0
    var centreT : Float = 1.0

    var aResult[3]    : Float
    var bResult[3]    : Float
    var apexResult[3] : Float

    var ax   : Float = 0.0
    var ay   : Float = 0.0
    var at2  : Float = 0.0
    var bx   : Float = 0.0
    var by   : Float = 0.0
    var bt2  : Float = 0.0
    var apexX : Float = 0.0
    var apexY : Float = 0.0
    var apexT : Float = 0.0

    var cr : Float = 0.0
    var cg : Float = 0.0
    var cb : Float = 0.0

    var i : Int = 0
    var tier : Int = 0
    var n : Int = 0
    var j : Int = 0

    for i = 0 to 5
        cr = 1.0
        cg = 1.0
        cb = 1.0
        if (i % 2 == 1) {
            cr = 1.0
            cg = 0.0
            cb = 0.0
        }
        apexResult[] = RingPoint(1, 2 * i + 1, edgeLength)
        apexX = apexResult[0]
        apexY = apexResult[1]
        apexT = apexResult[2]
        DrawEdge(centreX, centreY, centreT, apexX, apexY, apexT, model, cr, cg, cb, 1.0)
    next i

    tileCount = 0
    truncated = 0

    for tier = 1 to maxTier
        n = 6 * (2 ^ tier)
        for i = 0 to n - 1
            cr = 1.0
            cg = 1.0
            cb = 1.0
            if (i % 2 == 1) {
                cr = 1.0
                cg = 0.0
                cb = 0.0
            }
            j = (i + 1) % n

            aResult[] = RingPoint(tier, i, edgeLength)
            ax = aResult[0]
            ay = aResult[1]
            at2 = aResult[2]

            bResult[] = RingPoint(tier, j, edgeLength)
            bx = bResult[0]
            by = bResult[1]
            bt2 = bResult[2]

            DrawEdge(ax, ay, at2, bx, by, bt2, model, cr, cg, cb, 1.0)

            apexResult[] = RingPoint(tier + 1, 2 * i + 1, edgeLength)
            apexX = apexResult[0]
            apexY = apexResult[1]
            apexT = apexResult[2]

            DrawEdge(ax, ay, at2, apexX, apexY, apexT, model, cr, cg, cb, 1.0)
            DrawEdge(bx, by, bt2, apexX, apexY, apexT, model, cr, cg, cb, 1.0)

            tileCount = tileCount + 1
            if (tileCount >= 1600) {
                truncated = 1
                return 0
            }
        next i
    next tier
    return 0
}

// ════════════════════════════════════════
// BuildSectorFrame — builds forward/sideways tangent-plane basis
// at centre c, oriented by edge a-b. Writes sectorFResult/sectorSResult.
// ════════════════════════════════════════
func BuildSectorFrame(cx, cy, ct, ax, ay, at2, bx, by, bt2) {
    var rx : Float = ax + bx
    var ry : Float = ay + by
    var rt : Float = at2 + bt2

    var d : Float = MinkDot(cx, cy, ct, rx, ry, rt)

    var fx : Float = rx + d * cx
    var fy : Float = ry + d * cy
    var ft : Float = rt + d * ct

    var normResult[3] : Float
    normResult[] = NormalizeSpaceVector(fx, fy, ft)
    fx = normResult[0]
    fy = normResult[1]
    ft = normResult[2]

    var sx : Float = ct * fy - cy * ft
    var sy : Float = cx * ft - ct * fx
    var st : Float = cx * fy - cy * fx

    normResult[] = NormalizeSpaceVector(sx, sy, st)
    sx = normResult[0]
    sy = normResult[1]
    st = normResult[2]

    var hintX : Float = ax - bx
    var hintY : Float = ay - by
    var hintT : Float = at2 - bt2

    d = MinkDot(cx, cy, ct, hintX, hintY, hintT)

    hintX = hintX + d * cx
    hintY = hintY + d * cy
    hintT = hintT + d * ct

    if (MinkDot(sx, sy, st, hintX, hintY, hintT) < 0.0) {
        sx = -sx
        sy = -sy
        st = -st
    }

    sectorFResult[0] = fx
    sectorFResult[1] = fy
    sectorFResult[2] = ft
    sectorSResult[0] = sx
    sectorSResult[1] = sy
    sectorSResult[2] = st
    return 0
}

// ════════════════════════════════════════
// ExpAtFrame — exponential map from tangent plane at c onto
// the hyperboloid, using forward/sideways basis f,s
// ════════════════════════════════════════
func ExpAtFrame(u, v, cx, cy, ct, fx, fy, ft, sx, sy, st) {
    var r : Float = SQRT(u * u + v * v)
    if (r < 0.000000000001) {
        expAtFrameResult[0] = cx
        expAtFrameResult[1] = cy
        expAtFrameResult[2] = ct
        return expAtFrameResult[]
    }
    var ch : Float = myHCosh(r)
    var shOverR : Float = myHSinh(r) / r

    var px : Float = ch * cx + shOverR * (u * fx + v * sx)
    var py : Float = ch * cy + shOverR * (u * fy + v * sy)
    var pt : Float = ch * ct + shOverR * (u * ft + v * st)

    var normResult[3] : Float
    normResult[] = NormalizePoint(px, py, pt)

    expAtFrameResult[0] = normResult[0]
    expAtFrameResult[1] = normResult[1]
    expAtFrameResult[2] = normResult[2]
    return expAtFrameResult[]
}

// ════════════════════════════════════════
// DrawDemonSector — draws one demon outline mapped into the
// sector spanned by centre c and edge a-b, then flood-fills it
// ════════════════════════════════════════
func DrawDemonSector(cx, cy, ct, ax, ay, at2, bx, by, bt2, model, cr, cg, cb, ca) {
    BuildSectorFrame(cx, cy, ct, ax, ay, at2, bx, by, bt2)
    var fx : Float = sectorFResult[0]
    var fy : Float = sectorFResult[1]
    var ft : Float = sectorFResult[2]
    var sx : Float = sectorSResult[0]
    var sy : Float = sectorSResult[1]
    var st : Float = sectorSResult[2]

    var p1x : Float = 0.0
    var p1y : Float = 0.0
    var p1t : Float = 0.0
    var p2x : Float = 0.0
    var p2y : Float = 0.0
    var p2t : Float = 0.0

    var expResult[3] : Float
    expResult[] = ExpAtFrame(DemonU[0], DemonV[0], cx, cy, ct, fx, fy, ft, sx, sy, st)
    p2x = expResult[0]
    p2y = expResult[1]
    p2t = expResult[2]

    var i : Int = 0
    var j : Int = 0
    var centroidU : Float = 0.0
    var centroidV : Float = 0.0

    for i = 1 to DemonCount
        j = i
        if i == DemonCount then j = 0

        p1x = p2x
        p1y = p2y
        p1t = p2t

        expResult[] = ExpAtFrame(DemonU[j], DemonV[j], cx, cy, ct, fx, fy, ft, sx, sy, st)
        p2x = expResult[0]
        p2y = expResult[1]
        p2t = expResult[2]

        DrawEdge(p1x, p1y, p1t, p2x, p2y, p2t, model, cr, cg, cb, ca)

        centroidU = centroidU + DemonU[j]
        centroidV = centroidV + DemonV[j]
    next i

    centroidU = centroidU / DemonCount
    centroidV = centroidV / DemonCount

    expResult[] = ExpAtFrame(centroidU, centroidV, cx, cy, ct, fx, fy, ft, sx, sy, st)
    var pfResult[2] : Float
    pfResult[] = ProjectPoint(expResult[0], expResult[1], expResult[2], model)

    //FLOOD(pfResult[0], pfResult[1], cr, cg, cb, ca)
    return 0
}

// ════════════════════════════════════════
// DrawEscherHexagon — draws the 3 demon sectors of a {6,4}
// hexagon (alternating demon/angel, parity toggles per hexagon)
// ════════════════════════════════════════
func DrawEscherHexagon(vx[], vy[], vt[], cx, cy, ct, parity, model, cr, cg, cb, ca) {
    var edge : Int = 0
    var nextEdge : Int = 0
    for edge = 0 to 5
        if ((edge + parity) % 2 == 0) {
            nextEdge = edge + 1
            if nextEdge == 6 then nextEdge = 0
            DrawDemonSector(cx, cy, ct, vx[edge], vy[edge], vt[edge], vx[nextEdge], vy[nextEdge], vt[nextEdge], model, cr, cg, cb, ca)
        }
    next edge
    return 0
}


// ═══════════════════════════════════════════════════
// loadDemon — populates DemonU[]/DemonV[] with the
// 92-point demon outline, transcribed from the original
// QB64 DATA statements (DemonData block).
// ═══════════════════════════════════════════════════
func loadDemon() {
    DemonU[0] = 0.867909932
    DemonV[0] = 0.0
    DemonU[1] = 0.882128971
    DemonV[1] = 0.043955949
    DemonU[2] = 0.918992066
    DemonV[2] = 0.070826638
    DemonU[3] = 1.02653730
    DemonV[3] = 0.087006719
    DemonU[4] = 1.09393406
    DemonV[4] = 0.107128876
    DemonU[5] = 1.09393406
    DemonV[5] = 0.107128876
    DemonU[6] = 1.09393406
    DemonV[6] = 0.107128495
    DemonU[7] = 1.07265040
    DemonV[7] = 0.126092059
    DemonU[8] = 1.03059491
    DemonV[8] = 0.136494138
    DemonU[9] = 0.940475521
    DemonV[9] = 0.128723795
    DemonU[10] = 0.863264163
    DemonV[10] = 0.097637657
    DemonU[11] = 0.774522004
    DemonV[11] = 0.090559706
    DemonU[12] = 0.777606462
    DemonV[12] = 0.161032866
    DemonU[13] = 0.802801818
    DemonV[13] = 0.208218255
    DemonU[14] = 0.846983206
    DemonV[14] = 0.248491164
    DemonU[15] = 0.890492253
    DemonV[15] = 0.294041845
    DemonU[16] = 0.976537195
    DemonV[16] = 0.487818109
    DemonU[17] = 0.992652031
    DemonV[17] = 0.573107917
    DemonU[18] = 0.902312644
    DemonV[18] = 0.468357222
    DemonU[19] = 0.802465087
    DemonV[19] = 0.395433240
    DemonU[20] = 0.692318044
    DemonV[20] = 0.362756431
    DemonU[21] = 0.571079858
    DemonV[21] = 0.348961308
    DemonU[22] = 0.517664962
    DemonV[22] = 0.298250384
    DemonU[23] = 0.450670705
    DemonV[23] = 0.258633549
    DemonU[24] = 0.381620590
    DemonV[24] = 0.248728268
    DemonU[25] = 0.322039359
    DemonV[25] = 0.257365054
    DemonU[26] = 0.338018717
    DemonV[26] = 0.175474294
    DemonU[27] = 0.347469642
    DemonV[27] = 0.098191218
    DemonU[28] = 0.333860086
    DemonV[28] = 0.082436066
    DemonU[29] = 0.307474946
    DemonV[29] = 0.076365057
    DemonU[30] = 0.285027317
    DemonV[30] = 0.080695364
    DemonU[31] = 0.283235907
    DemonV[31] = 0.096143782
    DemonU[32] = 0.174579461
    DemonV[32] = 0.066665854
    DemonU[33] = 0.155698938
    DemonV[33] = 0.073775832
    DemonU[34] = 0.152175607
    DemonV[34] = 0.090770121
    DemonU[35] = 0.166364340
    DemonV[35] = 0.140366680
    DemonU[36] = 0.167484533
    DemonV[36] = 0.187366198
    DemonU[37] = 0.167265658
    DemonV[37] = 0.187366198
    DemonU[38] = 0.167046782
    DemonV[38] = 0.187366198
    DemonU[39] = 0.166827907
    DemonV[39] = 0.187366198
    DemonU[40] = 0.166609032
    DemonV[40] = 0.187366198
    DemonU[41] = 0.166390156
    DemonV[41] = 0.187366198
    DemonU[42] = 0.166171281
    DemonV[42] = 0.187366198
    DemonU[43] = 0.096018933
    DemonV[43] = 0.120717778
    DemonU[44] = 0.080561845
    DemonV[44] = 0.066059249
    DemonU[45] = 0.053099165
    DemonV[45] = 0.025149804
    DemonU[46] = 0.0
    DemonV[46] = 0.0
    DemonU[47] = 0.053099165
    DemonV[47] = -0.02514980
    DemonU[48] = 0.080561845
    DemonV[48] = -0.06605925
    DemonU[49] = 0.096018933
    DemonV[49] = -0.12071778
    DemonU[50] = 0.166171281
    DemonV[50] = -0.18736620
    DemonU[51] = 0.166390156
    DemonV[51] = -0.18736620
    DemonU[52] = 0.166609032
    DemonV[52] = -0.18736620
    DemonU[53] = 0.166827907
    DemonV[53] = -0.18736620
    DemonU[54] = 0.167046782
    DemonV[54] = -0.18736620
    DemonU[55] = 0.167265658
    DemonV[55] = -0.18736620
    DemonU[56] = 0.167484533
    DemonV[56] = -0.18736620
    DemonU[57] = 0.166364340
    DemonV[57] = -0.14036668
    DemonU[58] = 0.152175607
    DemonV[58] = -0.09077012
    DemonU[59] = 0.155698938
    DemonV[59] = -0.07377583
    DemonU[60] = 0.174579461
    DemonV[60] = -0.06666585
    DemonU[61] = 0.283235907
    DemonV[61] = -0.09614378
    DemonU[62] = 0.285027317
    DemonV[62] = -0.08069536
    DemonU[63] = 0.307474946
    DemonV[63] = -0.07636506
    DemonU[64] = 0.333860086
    DemonV[64] = -0.08243607
    DemonU[65] = 0.347469642
    DemonV[65] = -0.09819122
    DemonU[66] = 0.338018717
    DemonV[66] = -0.17547429
    DemonU[67] = 0.322039359
    DemonV[67] = -0.25736505
    DemonU[68] = 0.381620590
    DemonV[68] = -0.24872827
    DemonU[69] = 0.450670705
    DemonV[69] = -0.25863355
    DemonU[70] = 0.517664962
    DemonV[70] = -0.29825038
    DemonU[71] = 0.571079858
    DemonV[71] = -0.34896131
    DemonU[72] = 0.692318044
    DemonV[72] = -0.36275643
    DemonU[73] = 0.802465087
    DemonV[73] = -0.39543324
    DemonU[74] = 0.902312644
    DemonV[74] = -0.46835722
    DemonU[75] = 0.992652031
    DemonV[75] = -0.57310792
    DemonU[76] = 0.976537195
    DemonV[76] = -0.48781811
    DemonU[77] = 0.890492253
    DemonV[77] = -0.29404185
    DemonU[78] = 0.846983206
    DemonV[78] = -0.24849116
    DemonU[79] = 0.802801818
    DemonV[79] = -0.20821825
    DemonU[80] = 0.777606462
    DemonV[80] = -0.16103287
    DemonU[81] = 0.774522004
    DemonV[81] = -0.09055971
    DemonU[82] = 0.863264163
    DemonV[82] = -0.09763766
    DemonU[83] = 0.940475521
    DemonV[83] = -0.12872380
    DemonU[84] = 1.03059491
    DemonV[84] = -0.13649414
    DemonU[85] = 1.07265040
    DemonV[85] = -0.12609206
    DemonU[86] = 1.09393406
    DemonV[86] = -0.10712849
    DemonU[87] = 1.09393406
    DemonV[87] = -0.10712888
    DemonU[88] = 1.09393406
    DemonV[88] = -0.10712888
    DemonU[89] = 1.02653730
    DemonV[89] = -0.08700672
    DemonU[90] = 0.918992066
    DemonV[90] = -0.07082664
    DemonU[91] = 0.882128971
    DemonV[91] = -0.04395595
    return 0
}
