// ===================================================================
// Particle Network Demo
// Ported from Paul Dunn's Particle Network (2019) / Michel Vilain's
// BASIC256 adaptation, into pBasic.
// ===================================================================

clr
buffer
clr
buffer
cls

// ─────────────────────────────────────────────
// Particle data
// ─────────────────────────────────────────────
var np : Int = 100
var md : Float = 170.0
var speedMult : Float = 6.0    // 4x-8x range; adjust to taste

var P[100, 5] : Float      // columns: x, y, r, dx, dy
var pRed[100]   : Float
var pGreen[100] : Float
var pBlue[100]  : Float

// named column indices for P[]
var cX  : Int = 0
var cY  : Int = 1
var cR  : Int = 2
var cDX : Int = 3
var cDY : Int = 4

// ─────────────────────────────────────────────
// HSB globals (per supplied HSB → RGB conversion)
// ─────────────────────────────────────────────
var hsbH   : Float = 0.0
var hsbV   : Float = 0.0
var hsbRR  : Float = 0.0
var hsbGG  : Float = 0.0
var hsbBB  : Float = 0.0
var hsbSector : Float = 0.0
var hsbF   : Float = 0.0
var hsbQ   : Float = 0.0
var hsbT   : Float = 0.0

// ─────────────────────────────────────────────
// Setup
// ─────────────────────────────────────────────
initParticles()

TEXT(0, 0.91, 0.23, 1)
print "Particle Network • ESC to quit"

// ─────────────────────────────────────────────
// Main loop
// ─────────────────────────────────────────────
while (INKEY$ <> "ESC") {
    //BUFFER
    //CLR

    // 1. move + bounce
    for i = 0 to np-1
        P[i,cX] = P[i,cX] + P[i,cDX]
        P[i,cY] = P[i,cY] + P[i,cDY]
        if (P[i,cX] < 0 || P[i,cX] > 1260) then P[i,cDX] = -P[i,cDX]
        if (P[i,cY] < 0 || P[i,cY] > 1000) then P[i,cDY] = -P[i,cDY]
    next i

    // 2. connecting lines
    //PEN 2.0
	PEN 4.0
    for i = 0 to np-2
        for j = i+1 to np-1
            var d : Float = DIST(P[i,cX], P[i,cY], P[j,cX], P[j,cY])
            if (d < md) {
                var alpha : Float = (md - d) / md
                LINE(P[i,cX], P[i,cY], P[j,cX], P[j,cY], pRed[i], pGreen[i], pBlue[i], alpha)
            }
        next j
    next i

    // 3. plot particles
    for n = 0 to np-1
        //PEN P[n,cR]
		PEN 12.0
        POINT(P[n,cX], P[n,cY], pRed[n], pGreen[n], pBlue[n], 1.0)
    next n

    BUFFER
	CLR
}

cls
print "Particle Network — Complete"
end


// ─────────────────────────────────────────────
// Function definitions
// ─────────────────────────────────────────────

func initParticles() {
    for n = 0 to np-1
        P[n,cR] = 2 + RND(0)*3
        P[n,cX] = RND(0)*1260
        P[n,cY] = RND(0)*1000
        hsbH = RND(0)*360
        hsbV = 1.0
        calcHSB()
        pRed[n]   = hsbRR
        pGreen[n] = hsbGG
        pBlue[n]  = hsbBB
        //P[n,cDX] = (RND(0)*5) - 2.5
        //P[n,cDY] = (RND(0)*5) - 2.5
		P[n,cDX] = ((RND(0)*5) - 2.5) * speedMult
        P[n,cDY] = ((RND(0)*5) - 2.5) * speedMult

    next n
    return 0
}


// ===================================================================
// HSB → RGB conversion (extracted & adapted from lissajous3D.bas)
// Saturation fixed at 1.0, Value = hsbV (0.0–1.0)
// Stores result in hsbRR, hsbGG, hsbBB
// ===================================================================

func calcHSB() {
    if hsbV <= 0.0 then setBlack()
    if hsbV <= 0.0 then return 0

    var hn : Float = hsbH / 60.0
    hsbSector = INT(hn)
    hsbF = hn - hsbSector
    hsbQ = hsbV * (1.0 - hsbF)
    hsbT = hsbV * hsbF

    if hsbSector == 0.0 then setSector0()
    if hsbSector == 1.0 then setSector1()
    if hsbSector == 2.0 then setSector2()
    if hsbSector == 3.0 then setSector3()
    if hsbSector == 4.0 then setSector4()
    if hsbSector == 5.0 then setSector5()

    return 0
}

func setBlack() {
    hsbRR = 0.0
    hsbGG = 0.0
    hsbBB = 0.0
    return 0
}

func setSector0() {
    hsbRR = hsbV
    hsbGG = hsbT
    hsbBB = 0.0
    return 0
}

func setSector1() {
    hsbRR = hsbQ
    hsbGG = hsbV
    hsbBB = 0.0
    return 0
}

func setSector2() {
    hsbRR = 0.0
    hsbGG = hsbV
    hsbBB = hsbT
    return 0
}

func setSector3() {
    hsbRR = 0.0
    hsbGG = hsbQ
    hsbBB = hsbV
    return 0
}

func setSector4() {
    hsbRR = hsbT
    hsbGG = 0.0
    hsbBB = hsbV
    return 0
}

func setSector5() {
    hsbRR = hsbV
    hsbGG = 0.0
    hsbBB = hsbQ
    return 0
}




