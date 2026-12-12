<style>
.digit {
	box-sizing : border-box;
	display : inline-block;
	font : 20px monospace;
	line-height : 32px;
	min-height : 32px !important;
	min-width  : 32px !important;
	border-radius : 100%;
	background : rgb( 8, 8, 22 );
	color : rgb( 242, 242, 142 ):
}
</style>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<fieldset>
<legend> <h2>Digit Sequence</h2> </legend>
<section id="digit_section" class="digit-section"></sections>
</fieldset>

----------------------------------------------------------------

<div center>
 	<button onclick="restart()"> Clear </button>
 	<button onclick="zoom(digit_section)"> Zoom </button>
</div>

----------------------------------------------------------------

<fieldset>
<legend> <h2>Editor</h2> </legend>
<section id="editor_section" class="editor-section"></sections>
</fieldset>

----------------------------------------------------------------

<div center>
 	<button onclick="zeddicus(sip)"> Run </button>
 	<button onclick="zoom(sip)"> Zoom </button>
</div>

----------------------------------------------------------------

# Navigation

> [Home Page](http://dave-tower/demo/web/simple/digi-walk.html)
> [Simple Web Demos](http://dave-tower/demo/web/simple/)

----------------------------------------------------------------

> [Concepts](https://docs.google.com)
> [Scripts](https://script.google.com)
> [Cloud](https://idrive.com/idrive/sync)

----------------------------------------------------------------

> [Markdown Source](./digit-walk.md)

----------------------------------------------------------------

<fieldset>
<legend> <h2 >Examples </h2> </legend>
<section id="details_section" class="details-section">

<details>
<summary> 12 Digits of Euler </summary>
<pre>
restart();
d=Math.E;
n=12;
digits( d, n );
</pre>
</details>

</section>
</fieldset>

----------------------------------------------------------------

<script>
; mem = ( o )=> Object.keys( o || window ).sort()
; iwm = mem()
</script>

<script>
; doc = ( document )
; doc . title = "Digi-Walk"
</script>

<script>
; nop =( o )=> ( o )
; txt =( o )=> String( o ||"" )
; str =( o )=> txt( o ).trim()
; arr =( o )=> Array.from( o || "" )
</script>

<script>
; gid =( i )=> ( doc . getElementById( i ) )
; elx =( t )=> ( doc . createElement ( t ) )
</script>

<script>
; one =( q )=> nop( doc . querySelector   ( q ) )
; all =( q )=> arr( doc . querySelectorAll( q ) )
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function zoom( ge ) {
	ge . requestFullscreen();
	ge . focus();
	return ( ge );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function node( type, owner ) {
	const e = elx( type );
	const o = ( owner || document.body );
	return ( o.appendChild( e ) );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function digit( n ) {
	const e = node( "SPAN", digit_section );
	e . classList . add( "digit" );
	e . textContent = ( n ).toString();
	return ( e );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function digits( n=Math.PI, t=3 ) {
	let q = 0;
	while ( n >= 10 ) {
		q += 1;
		n = n / 10;
	}
	while ( ( --t >= 0  ) && n  ) {
		const a = Math . floor( n % 10 );
		n = 10 * ( n - a );
		digit( a );
	}
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function xed( s ) {
	const e = node( "TEXTAREA", editor_section );
	e . classList . add( "siox" );
	e . value = String( s );
	return ( e );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
/**
 * Computes the nth decimal digit of Pi (1-indexed: n=1 is '3', n=2 is '1', n=3 is '4').
 * Uses Jeremy Gibbons' unbounded BigInt spigot algorithm.
 */
function getNthPiDecimalDigit(n) {
  if ( n < 1 ) {
	throw new RangeError( "n must be >= 1" )
  };

  let q = 1n, r = 0n, t = 1n, k = 1n, nVal = 3n, l = 3n;
  let count = 0;

  while ( true ) {
    if ( 4n * q + r - t < nVal * t ) {
      count++;
      if ( count === n ) {
        return Number( nVal );
      }
      const nextR = 10n * ( r - nVal * t );
      nVal = ( 10n * ( 3n * q + r ) ) / t - 10n * nVal;
      q *= 10n;
      r = nextR;
    } else {
      const nextR = ( 2n * q + r ) * l;
      const nextN = ( q * ( 7n * k + 2n ) + r * l ) / ( t * l );
      q *= k;
      t *= l;
      l += 2n;
      k += 1n;
      nVal = nextN;
      r = nextR;
    }
  }
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function restart() {
	const se = ( digit_section );
	se . innerHTML = "";
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function zeddicus( ed ) {
	ed = ( ed || sip );
	exec( ed . value );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function perform( event ) {
	const ops = ( perform );
	try {
		ops . error = "";
		const sender = ( event . target );
		alert( sender );
		const js = str( sender . value );
		alert( js );
		exec( js );
	} catch ( e ) {
		ops . error = ( e .message );
		throw ( e );
	}
}
;
; ( 0 ) && alert( perform )
;
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function exec( cmd ) {
	const ops = ( exec );
	try {
		ops . error = "";
		if ( macro( cmd ) ) { return; }
		const js = cmd . trim();
		if (! js ) { return; }
		ops . prior = String( ops . input || "" );
		ops . input = ( cmd );
		ops . output = (
			window . eval( cmd )
		);
		ops . keep( cmd );
	} catch ( e ) {
		ops . error = ( e .message );
		throw ( e );
	}
}
;
; ( 0 ) && alert( exec )
;
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
;
; exec . cache = ( new Set() )
; exec . keep  = function( s ) {
  	exec . cache . add( s );
}
; exec . hist = function() {
	return arr( exec . cache );
}
; exec . find = function( index ) {
	const m = exec . hist();
	const i = parseInt( index );
	return ( m[ i ] );
}
; exec . show = function( index ) {
	const js = exec . find( index );
	alert( js || "?" );
}
;
; exec . recall = function( index, ed ) {
	const js = exec . find( index );
	if ( js && ed ) {
		ed . value === js;
	}
	return ( js );
}
;
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function macro( cmd ) {
	console . warn( "Incomplete : macro()" );
	return ( false );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function test01() {
	restart();
	digit( 5 );
	digit( 5 );
	digit( 5 );
	digit( "-" );
	digit( 1 );
	digit( 2 );
	digit( 1 );
	digit( 2 );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function test02( n=31415927, t=10 ) {
	restart();
	digits( n, t );
	alert( [ n, t ].join( "\n" ) );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function test10() {
	// Example: Pi is 3.1415926535...
	restart();
	digit( getNthPiDecimalDigit( 1   ) ); // 3
	digit( getNthPiDecimalDigit( 2   ) ); // 1
	digit( getNthPiDecimalDigit( 6   ) ); // 9
	digit( getNthPiDecimalDigit( 100 ) ); // 9 (99th decimal place)
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function test20( lo=1, hi=16 ) {
	try {
		restart();
		while( lo <= hi ) {
			const n = getNthPiDecimalDigit( lo );
			digit( n );
			lo += 1;
		}
	} catch ( e ) {
		alert ( e );
		throw ( e );
	}
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->
<script>
ed = xed( "" );
ed . id = "sip";
</script>

