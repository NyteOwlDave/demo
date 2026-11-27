
<style>
#sop ,
#id_paper {
	box-sizing : border-box;
	position   : fixed;
	width      : 100vw;
	height     : 100vh;
	left       : 0px;
	top        : 0px;
}
</style>

<style>
#sop {
	border     : none;
	outline    : none;
	color      : mintcream;
	background : midnightblue;
	overflow   : scroll;
	resize     : none;
	font       : 12pt monospace;
	padding    : 0.42ch 1.42ch;
	tab-size   : 4;
}
</style>

<style>
#id_paper {
	z-index    : 10;
	background : black;
}
</style>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>

Colors = {};

Colors . CGA = [
  "black"    , "darkblue"    , "darkgreen" , "darkcyan"
, "darkred"  , "darkmagenta" , "brown"     , "gray"
, "darkgray" , "blue"        , "green"     , "cyan"
, "red"      , "magenta"     , "yellow"    , "white"
];

</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>

Pen = {};

Pen . state = {
  index  : 0
, colors : ( Colors . CGA )
};

Pen . colors = function() {
	return ( Pen . state . colors );
};

Pen . activate = function( gfx ) {
	gfx = ( gfx || Screen . graphics() );
	const state = Pen . state;
	const n = ( state . index );
	const c = ( state . colors[ n ] );
	gfx . strokeStyle = ( c );
	return ( gfx );
};

Pen . color = function( n ) {
	const state = Pen . state;
	n = parseInt( n );
	if ( isFinite( n ) ) {
		const max = ( Pen . colors() . length );
		n = ( n % max ) + ( ( n < 0 ) ? max : 0 );
		state . index = n;
	} else {
		n = ( state . index );
	}
	return ( n );
};

</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>

Line = {};

Line . draw = function( x1, y1, x2, y2, gfx ) {
	gfx = ( gfx || Screen . graphics() );
	gfx . beginPath();
	gfx . moveTo( x1, y1 );
	gfx . lineTo( x2, y2 );
	gfx . stroke();
	return ( gfx );
};

</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>

Screen = {};

Screen.create = function() {
	const d = document;
	const e = d . createElement( "CANVAS" );
	return ( d . body . appendChild( e ) );
};

Screen.paper = function() {
	const d = document;
	const id = "id_paper";
	let e = d . getElementById( id );
	if ( e ) { return ( e ); }
	e = Screen.create();
	e . id = ( id );
	return ( e );
};

Screen.graphics = function() {
	const e = Screen.paper();
	return ( e.getContext( "2d" ) );
};

Screen.size = function() {
	const ops = Screen;
	const paper = ( ops . paper() );
	const w = parseInt( paper . width  );
	const h = parseInt( paper . height );
	return { w, h };
};

Screen.size.virtual = function( w, h ) {
	const ops = Screen;
	const paper = ( ops . paper() );
	w = parseInt( w );
	h = parseInt( h );
	paper . width  = ( w || paper.width  );
	paper . height = ( h || paper.height );
	return ( paper );
};

Screen.size.physical = function() {
	const ops = Screen;
	const paper = ( ops . paper() );
	const rc = paper.getBoundingClientRect();
	const w = ( rc . width  );
	const h = ( rc . height );
	return ( ops . size . virtual( w, h ) );
};

Screen.clear = function( gfx ) {
	const ops = Screen;
	gfx = ( gfx || ops . graphics() );
	const sz = ( ops . size() );
	gfx . clearRect( 0, 0, sz.w, sz.h );
	return ( gfx );
};

Screen.fill = function( style, gfx ) {
	const ops = Screen;
	gfx = ( gfx || ops . graphics() );
	if ( "string" === typeof style ) {
		gfx . fillStyle = ( style );
	}
	const sz = ( ops . size() );
	gfx . fillRect( 0, 0, sz.w, sz.h );
	return ( gfx );
};

</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>

Text . metrics = function( gfx ) {
};

Text . cell_size = function( gfx ) {
};

Text . locate = function( row, col ) {
};

Text . print = function( msg ) {
};

</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function bummer( e ) {
	const _w = ( window  );
	const _c = ( console );
	_c . error ( e );
	_w . alert ( e );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function main( event ) {
	try {
		// test_01();
		render();
	} catch ( e ) {
		bummer ( e );
	}
}
</script>

<script>
addEventListener( "load", main );
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function test_01() {
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script src="./alfred.js"></script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>

function render() {
	Screen . size . virtual( 1260, 800 );
	Pen . color( 14 );
	const gfx = Screen . graphics();
	Pen . activate( gfx );
	Screen . fill( "navy", gfx );
	alfred . render();
}

</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

