REM HTML Drive Letter Buttons: Compose DOS Drive Letter HTML Buttons in Two Parts

dim shared drives( 26 ) as String

100 cls : input "Part A or B ? "; part$

part$ = ucase$( part$ )

if ( "A" = part$ ) then
    defineDriveGroupA()
    goto 200
end if

if ( "B" = part$ ) then
    defineDriveGroupB()
    goto 200
end if

print "Sorry, please try again"
end

200 sleep 700
input "Press ENTER to Restart"; none$
goto 100

sub defineDriveGroupA() 
    defineDrives (1, 13)
end sub

sub defineDriveGroupB()
   defineDrives (14, 26)
end sub

sub defineDrives( lo, hi )
    cls
    for x = lo to hi
        defineDrive ( x )
    next x
end sub 

sub defineDrive( n )
    let d$ = chr$( n + 96 )
    let id$ = quote(d$ + "_drive")
    let cn$ = quote("drive")
    let o$ = block( "div id=" + id$ + " class=" + cn$ )
    let i$ = ucase$( d$ ) + ":"
    let c$ = block( "/div" )
    drives( n ) = o$+i$+c$
    print drives( n )
end sub

function bracket( s$, o$, c$ )
     bracket = ( o$ + s$ + c$ )
end function

function quote( s$ )
    let q$ = chr$(34)
    quote = bracket( s$ , q$, q$ )
end function

function block( s$ )
     block = bracket( s$ , "<", ">" )
end function

