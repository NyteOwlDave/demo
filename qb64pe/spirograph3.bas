_Title "Spirograph 3 ~ NyteOwlDave"

Dim Shared SLICES As Integer
Dim Shared START As Integer
Dim Shared GAP As Integer
Dim Shared ACCEL As Integer
Dim Shared RHO As Integer
Dim Shared PHI As Single
Dim Shared TAU As Single

Dim Shared Buf&
Dim Shared RandMode%

Randomize Timer

PHI = 2 * _Pi
TAU = _Pi / 2

Buf& = _NewImage(800, 800, 32)

100 Flip

Color _RGB32(255, 205, 15)

Print
Indent: Print "Enter Nothing to Use Defaults"
Indent: Print "Enter -1 for SLICES to Use Random Mode"
Print

' Try These :
'  777 , 77 ,  7 , 11
'  777 , 11 , 77 ,  7
' 1235 , 11 , 99 , 11
'  222 , 2  , 15 , 57

Indent: Input "SLICES > ", SLICES

If SLICES = -1 Then
    RandMode% = 1
    RandParams
Else
    RandMode% = 0
    Indent: Input "START  > ", START
    Indent: Input "GAP    > ", GAP
    Indent: Input "ACCEL  > ", ACCEL
End If

RHO = 90

Print
Indent: Input "Animate? (y/N) ", A$
A$ = UCase$(A$)

If (A$ = "Y") Then
    Animate
Else
    DrawFigure
End If

Snooze

Color _RGB32(255, 205, 15)
Indent: Input "Again? (Y/n) ", A$
A$ = UCase$(A$)
If A$ <> "N" Then GoTo 100

End

Sub Animate ()
    FRAMES = 0
    DR = -1
    DG = 1
    Do
        _Delay 0.025
        DrawFigure
        If RHO < 10 Then DR = 1
        If RHO > 90 Then DR = -1
        RHO = RHO + DR
        If GAP < 2 Then DG = 1
        If GAP > (SLICES - 2) Then DG = -1
        GAP = GAP + DG
        START = (START + 1) Mod SLICES
        If InKey$ <> "" Then
            While InKey$ <> "": Wend
            Exit Do
        End If
        If RandMode% <> 0 Then
            FRAMES = FRAMES + 1
            If FRAMES > 250 Then
                FRAMES = 0
                RandParams
            End If
        End If
    Loop
End Sub

Sub DrawFigure ()

    Flip

    R% = 255
    G% = 205
    B% = 15

    If SLICES < 1 Then SLICES = 99
    If START < 1 Then START = 0
    If GAP < 1 Then GAP = 23

    START = START Mod SLICES
    GAP = GAP Mod SLICES
    ACCEL = ACCEL Mod SLICES

    DT = PHI / SLICES

    S1 = START

    Circle (0, 0), RHO

    For x = 1 To SLICES
        S2 = S1 + GAP
        t1 = S1 * DT + TAU + x * DT
        x1 = RHO * Cos(t1)
        y1 = RHO * Sin(t1)
        t2 = S2 * DT + TAU + x * DT
        x2 = RHO * Cos(t2)
        y2 = RHO * Sin(t2)
        Color _RGB32(R%, G%, B%)
        Line (x1, y1)-(x2, y2)
        S1 = S1 + 1
        GAP = (GAP + ACCEL) Mod SLICES
        R% = NextAfter%(G%, 7)
        G% = NextAfter%(B%, 5)
        B% = NextAfter%(R%, 3)
    Next x

    Readout

End Sub

Function NextAfter% (C%, I%)
    C% = (C% + I%)
    NextAfter% = C% Mod 255
End Function

Function RAND% (lo%, hi%)
    Let diff% = hi% - lo%
    Let n = Rnd * diff%
    RAND% = lo% + Int(n) - 1
End Function

Sub RandParams ()
    SLICES = RAND(1, 999)
    START = RAND(1, SLICES - 1)
    GAP = RAND(1, SLICES - 1)
    ACCEL = RAND(1, GAP)
End Sub

Sub Indent ()
    Locate , 5
End Sub

Sub Flip ()
    Screen Buf&: Cls
    Window (-100, 100)-(100, -100)
End Sub

Sub Snooze ()
    Sleep
    While InKey$ <> "": Wend
End Sub

Sub Readout ()
    Color _RGB32(255, 205, 15)
    Locate 48, 2
    Print "["; SLICES; " : ";
    Print START; " : ";
    Print GAP; " : ";
    Print ACCEL; "]"
End Sub

