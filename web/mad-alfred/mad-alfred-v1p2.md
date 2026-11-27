<head> <link rel="icon" href="./favicon.ico" /> </head>

<style>
@import url("./alfred.css");
</style>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script src="./gems/colors.js"></script>
<script src="./gems/line.js"></script>
<script src="./gems/pen.js"></script>
<script src="./gems/screen.js"></script>
<script src="./gems/text.js"></script>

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

<script src="./alfred.js"></script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>

function render() {
	let sz = Screen . size . device();
	let asp = sz.h / sz.w;
	let sw = sz.w;
	let sh = sz.h;
	let scale = Math.min( sw, sh ) / 200 ;
	Screen . size . virtual( sw, sh );
	Pen . color( 14 );
	const gfx = Screen . graphics();
	Pen . activate( gfx );
	Screen . fill( "navy", gfx );
	alfred . render( scale );
}

</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

