' https://libertybasic.com/
' inspired by cogburn and gordon sweet and others
' corrections via Richard
' morse tone frequency
    freq=1000
' 20 wpm is the standard for the morse test
' change this wpm value to slow or speed the morse
    wpm=10
' how long a dot is for the given wpm
    baseTimeUnit=1200/wpm
    dot=baseTimeUnit
    dash=baseTimeUnit*3
    word=baseTimeUnit*7
    dim morse$(2,100)
    gosub [morsearray]
    phrase$="WELL HELLO AR"
    gosub [playmessage]
    wait
[playmessage]
    'parse message for special character pairs ar,sk and de
    phrase$=phrase$+" "
    while instr(phrase$," AR ",1)>0
        phrase$=left$(phrase$,instr(phrase$," AR ",1))+"a"+_
        right$(phrase$,len(phrase$)-instr(phrase$," AR ",1)-2)
    wend
    while instr(phrase$," SK ",1)>0
        phrase$=left$(phrase$,instr(phrase$," SK ",1))+"s"+_
        right$(phrase$,len(phrase$)-instr(phrase$," SK ",1)-2)
    wend
    while instr(phrase$," DE ",1)>0
        phrase$=left$(phrase$,instr(phrase$," DE ",1))+"d"+_
        right$(phrase$,len(phrase$)-instr(phrase$," DE ",1)-2)
    wend
    'play the message
    for n = 1 to len(phrase$)
        letter$ = mid$(phrase$,n,1)
        if letter$=" " then
            CallDLL #kernel32, "Sleep", word As long, ret As void
            print
        else
            m$=""
            for m=1 to maxmorse
                if letter$=morse$(1,m) then m$=morse$(2,m) : exit for
            next
            print letter$,morse$(1,m),morse$(2,m)
            for k=1 to len(m$)
                dotdash$=mid$(m$,k,1)
                if dotdash$="." then
                    CallDLL #kernel32, "Beep", freq As ulong, dot_
                    As ulong, ret As long
                    CallDLL #kernel32, "Sleep", dot As long, ret_
                    As void
                else
                    CallDLL #kernel32, "Beep", freq As ulong, dash_
                    As ulong, ret As long
                    CallDLL #kernel32, "Sleep", dot As long, ret_
                    As void
                end if
                scan
            next
            CallDLL #kernel32, "Sleep", dash As long, ret As void
        end if
    next
    return
[quit]
    end
[morsearray]
    for n= 1 to 100
        read a$
        read m$
        if a$="End" then exit for
        morse$(1,n)=a$
        morse$(2,n)=m$
        maxmorse=n
    next
    return
data "A", ".-", "B", "-...", "C", "-.-.", "D", "-..", "E", "."
data "F", "..-.", "G", "--."
data "H", "....", "I", "..", "J", ".---", "K", "-.-", "L", ".-.."
data "M", "--", "N", "-."
data "O", "---", "P", ".--.", "Q", "--.-", "R", ".-.", "S", "..."
data "T", "-", "U", "..-"
data "V", "...-", "W", ".--", "X", "-..-", "Y", "-.--", "Z", "--.."
data "", "--.-", "", ".-.-"
data "@", ".--.-.", "a", ".-.-.", "s", "...-.-", "d", "-...", "1"
data ".----", "2", "..---"
data "3", "...--", "4", "....-", "5", ".....", "6", "-....", "7", "--..."
data "8", "---.."
data "9", "----.", "0", "-----", ",", "--..--", ".", ".-.-.-", "?"
data "..--..", ";", "-.-.-"
data ":", "---...", "/", "-..-.", "-", "-....-", "'", ".----.", "+", ".-.-."
data "", ".-..-."
data "(", "-.--.", ")", "-.--.-", "_", "..--.-", "$", "...-..-", "&", ".-..."
data "=", "-...-", "!", "..--.", " ", " ", "End", ""


