<script>
document . title = "CMYK Sandbox";
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

### ~~( CMYK Sandbox )~~

> [Tower](http://dave-tower/demo/web/simple/)
> [Omega](http://dave-omega/demo/web/simple/)

----------------------------------------------------------------

# Some Handy Links

> [CMYK Wiki](./)
> [CMYK Picker](https://www.google.com/search?q=cmyk+color+picker)
> [CMYK Diagram](https://image.wordlayouts.com/wp-content/uploads/2024/11/color-wheel.png)
> [Google Search](https://google.com)

----------------------------------------------------------------

# Fractions of 255

----------------------------------------------------------------

| #  |  K   | K * 255 | % |
|----|------|---------|---|
|  0 | 0.0  |  00.0   |   |
|  1 | 0.1  |  19.8   |   |
|  2 | 0.2  |  33.0   |   |
|  3 | 0.3  |  4C.8   |   |
|  4 | 0.4  |  66.0   |   |
|  5 | 0.5  |  7F.8   |   |
|  6 | 0.6  |  99.0   |   |
|  7 | 0.7  |  B2.8   |   |
|  8 | 0.8  |  CC.0   |   |
|  9 | 0.9  |  E5.8   |   |
| 10 | 1.0  |  FF.0   |   |

----------------------------------------------------------------

# CMYK Color Wheel

<div center>
 <img src="https://image.wordlayouts.com/wp-content/uploads/2024/11/color-wheel.png" />
</div>

----------------------------------------------------------------

<script>
; doc = ( document )
</script>

<script>
function init() {
	const m = all( "TD" );
	m . forEach( editmode );
}
function all( q ) {
	return arr( doc . querySelectorAll( q ) );
}
function arr( o ) {
	return Array.from( o || [] );
}
function editmode( o ) {
	o . contentEditable = true;
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function bummer( e ) {
	console . error ( e );
	window  . alert ( e );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
try {
	init();
} catch ( e ) {
	bummer ( e )
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function append_column() {
	const be = one( "TBODY" );
	const extend =( re )=> {
		const ce = re . insertCell();
		ce . texContent = "?";
	};
	const m = arr( be . rows );
	m.forEach( extend );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function append_row( items ) {
	const be = one( "TBODY" );
	const re = be . insertRow();
	const add =( s )=> {
		const ce = re . insertCell();
		cd . textContent = ( str( s ) || "?" );
	};
	items .forEach( add );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

