
----------------------------------------------------------------

# Punch Tape Demo

> by Bobby Brightling

----------------------------------------------------------------

# C-64 Source

----------------------------------------------------------------

```basic
10 REM punched tape marquee.
20 REM reset memory, set color to green, and clear screen.
30 POKE 52, 48: POKE 56, 48: CLR: PRINT CHR$(153) CHR$(147);
40 REM define the marquee text.
50 t$="merry christmas! ** happy new year! ** "
60 REM define memory constants and chars. used for punch holes.
70 sm=1024: ac=12288: f=40: sd=34: bl=28: s(0)=81: s(1)=bl
80 POKE 53280, 2: POKE 53281, 0
90 REM create a bit access array.
100 FOR i=0 TO 7: bm(i)=2^(7-i): NEXT
110 REM make a string to move the text left.
120 dn$=CHR$(17): hm$=CHR$(19): hd$=hm$+dn$+dn$+dn$+dn$+dn$
130 FOR z=1 TO 9: d$=d$+" "+CHR$(20)+dn$: NEXT z: d$=d$+" "+CHR$(20)
140 REM copy 1024 bytes of rom characters to ram using a system call for speed.
150 REM interrupts are turned off when switching in rom.
160 POKE 56334,PEEK(56334) AND 254: POKE 1,PEEK(1) AND 251: REM int. off.
170 FOR i=0 TO 3
180 POKE 88,0: POKE 89,48+i: POKE 90,0:POKE 91,208+i : REM to and from addrs.
190 POKE 781,1: POKE 782,0: sys 41964 : REM block size and system call.
200 NEXT
210 POKE 1,PEEK(1) OR 4: POKE 56334,PEEK(56334) OR 1: REM int. back on.
220 POKE 53272,(PEEK(53272)and240)+12: REM switch to ram chars.
230 POKE 53270,192: REM use 38 columns to make tape smoothly enter screen.
240 REM modify the characters used to render the punched tape.
250 FOR j=1 TO 3:READ nc: FOR i=0 TO 7: READ cv: POKE ac+nc*8+i,cv: NEXT: NEXT
260 REM begin the marquee loop.
270 FOR ic=1 TO LEN(t$)
280 c1=ASC(MID$(t$,ic,1)):IF c1>63 THEN c1=c1-64
290 m=ac+c1*8
300 REM create the hole pattern using bits from ram char. definitions.
310 FOR b=0 TO 7: m1=sm+239
320 POKE m1,111:m1=m1+f: REM draw upper edge of tape.
330 FOR i=0 TO 2:POKE m1,s(-((PEEK(m+i) AND bm(b))=0)):m1=m1+f:NEXT
340 POKE m1,sd:m1=m1+f: REM draw sprocket hole.
350 FOR i=3 TO 6:POKE m1,s(-((PEEK(m+i) AND bm(b))=0)):m1=m1+f:NEXT
360 POKE m1,28:m1=m1+f: REM draw lower edge of tape.
370 PRINT hd$d$;
380 NEXT
390 NEXT :REM get the next character.
400 GOTO 270 :REM loop back to the beginning.
410 REM custom chars. pound->inv space, quote->sm dot, lg dot->inverted.
420 DATA 28,255,255,255,255,255,255,255,255
430 DATA 34,255,255,231,195,195,231,255,255
440 DATA 81,255,195,129,129,129,129,195,255
```

----------------------------------------------------------------

> <button onclick="do_copy(event)"> Copy </button>

----------------------------------------------------------------

# Details

----------------------------------------------------------------

| Item     | Value |
|----------|----------------------------------------------|
| Author   | Bobby Brightling                             |
| Date     | 2026-DEC-04                                  |
| Group    | BASIC Progamming on Facebook                 |
| Language | BASIC                                        |
| Platform | Commodore 64                                 |
| Purpose  | Scrolling Punch Table Demo                   |
| IDE      | https://stigc.dk/c64/basic/                  |
| Comment  | Untested                                     |

----------------------------------------------------------------

[whn-0010]: <https://dave-omega/demo/>
[whn-0020]: <https://dave-omega/demo/c64/>

# Wellsted Home LAN

> [C-64 Demo Workspace ~ Omega][whn-0020]
> [Demo Workspace ~ Omega][whn-0010]

----------------------------------------------------------------

[fso-0010]: </home/dave/Mount/REPO/demo/>
[fso-0020]: </home/dave/Mount/REPO/demo/c64>

# Local Folders

> [C-64 Demo Workspace][fso-0020]
> [Demo Workspace][fso-0010]

----------------------------------------------------------------

<textarea id="ghost_editor" class="ghost"></textarea>

----------------------------------------------------------------

<script>
function find_gadgets( query ) {
    const doc = document;
    const arr =( o )=> Array.from( o );
    const m = doc . querySelectorAll( query );
    return arr( m );
}
</script>

<script>
function find_previews() {
    return find_gadgets( "PRE" );
}
</script>

<script>
function find_preview( index=0 ) {
    const i = parseInt( index );
    const m = find_previews();
    const v =( m[ i ] );
    if ( v ) { return ( v ); }
    const msg = ( "Invalid Preview Index : " + index );
    throw new Error( msg );
}
</script>

<script>
function _do_copy( event ) {
    const ed = ghost_editor;
    ed . value = find_preview( 0 ).innerText;
    ed . focus();
    ed . select();
    document . execCommand( "copy" );
    alert( "Copied to Clipboard" );
}
</script>

<script>
function do_copy( event ) {
    try {
        _do_copy( event )
    } catch ( e ) {
        alert ( e );
        throw ( e );
    }
}
</script>



