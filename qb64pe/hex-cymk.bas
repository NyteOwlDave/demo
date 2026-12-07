'CMYK colors as a hexidecimal string with single values for each color channel
'
'this demo program let's the user type in a hexidecimal code for a a CMYK color
'and see the results   4 digits for no alpha, 5 digits for alpha
'type quit to exit
'
' i'm using cmyk colors in a program so i felt like sharing
'
'code is for QB64
'
Screen _NewImage(1024, 600, 32)
Cls , cmyk("0000")
Randomize Timer
Do
    Color cmyk("000D"), cmyk("0000")
    Locate 1, 1
    Input "enter cmyk ", hk$
    hk$ = UCase$(hk$)
    Cls , cmyk("0000")
    Locate 2, 2: Print hk$
    If hk$ <> "QUIT" Then
        Line (150, 100)-(350, 500), cmyk(hk$), BF
        Line (350, 100)-(360, 450), _RGB32(127, 0, 0), BF
        Line (360, 100)-(370, 450), _RGB32(255, 0, 0), BF
        Line (370, 100)-(380, 450), cmyk("0700"), BF
        Line (380, 100)-(390, 450), cmyk("0F00"), BF
        Line (450, 100)-(460, 450), _RGB32(0, 127, 0), BF
        Line (460, 100)-(470, 450), _RGB32(0, 255, 0), BF
        Line (470, 100)-(480, 450), cmyk("0070"), BF
        Line (480, 100)-(490, 450), cmyk("00F0"), BF
        Line (550, 100)-(560, 450), _RGB32(0, 0, 127), BF
        Line (560, 100)-(570, 450), _RGB32(0, 0, 255), BF
        Line (570, 100)-(580, 450), cmyk("7000"), BF
        Line (580, 100)-(590, 450), cmyk("F000"), BF
        Line (350, 250)-(900, 500), cmykA(hk$), BF
    End If
Loop Until hk$ = "QUIT"
For reps = 1 To 8
    _Limit 5
    xx = 0: yy = 0
    For c = 0 To 15
        For y = 0 To 15
            For m = 0 To 15
                Line (xx, yy)-(xx + 5, yy + 39), cmykA(Hex$(c) + Hex$(m) + Hex$(y) + Hex$(Int(Rnd * 16)) + Hex$(Int(Rnd * 16))), BF
                xx = xx + 4
                If xx >= _Width Then
                    xx = 0
                    yy = yy + 40
                End If
            Next
        Next
    Next
Next reps
System
Function cmyk~& (hk$)
    'colors defined by hexidecimal string 0000 to FFFF  for values cmyk
    'c - cyan    m - magenta    y - yellow     k -  black
    '
    c = Val("&H" + Mid$(hk$, 1, 1))
    m = Val("&H" + Mid$(hk$, 2, 1))
    y = Val("&H" + Mid$(hk$, 3, 1))
    k = Val("&H" + Mid$(hk$, 4, 1))
    r = 255 * (1 - (c / 15)) * (1 - (k / 15))
    g = 255 * (1 - (m / 15)) * (1 - (k / 15))
    b = 255 * (1 - (y / 15)) * (1 - (k / 15))
    cmyk~& = _RGB32(r, g, b)
End Function
Function cmykA~& (hk$)
    'colors defined by hexidecimal string 00000 to FFFFF  for values cmykA
    'c - cyan    m - magenta    y - yellow     k -  black   A - alpha
    '
    c = Val("&H" + Mid$(hk$, 1, 1))
    m = Val("&H" + Mid$(hk$, 2, 1))
    y = Val("&H" + Mid$(hk$, 3, 1))
    k = Val("&H" + Mid$(hk$, 4, 1))
    A = 255 * (1 - (Val("&H" + Mid$(hk$, 5, 1))) / 15)
    r = 255 * (1 - (c / 15)) * (1 - (k / 15))
    g = 255 * (1 - (m / 15)) * (1 - (k / 15))
    b = 255 * (1 - (y / 15)) * (1 - (k / 15))
    cmykA~& = _RGBA32(r, g, b, A)
End Function

