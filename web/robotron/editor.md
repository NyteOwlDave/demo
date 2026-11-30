<head>
 <link rel="icon" href="./favicon.ico" />
 <meta charset="utf-8" />
</head>

<style>
@import url("./robotron.css");
</style>

<style>
#sip {
	min-height : 60px  !important;
	max-height : calc( 100vh - 120px ) !important;
	resize     : both  !important;
	overflow   : scroll;
}
</style>

<style>
.logo-icon {
	width : 100px;
	border-radius : 19px;
	box-shadow : 0px 0px 19px gold;
}
</style>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

[me-tower]:
<http://dave-tower/demo/web/robotron/>
"Tower Edition"

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

# Robotron Font

<div center>
 <img class="logo-icon" src="./robotron.png" />
</div>

----------------------------------------------------------------

## Editions

> [Tower][me-tower]
> [File System](./)

----------------------------------------------------------------

<div center>
  <textarea id="sip" class="siox" wrap="off"></textarea>
</div>

----------------------------------------------------------------

<div center>
 <select id="font_family">
Sperrschrift
  <option value="robotronfontelit"> Robotron Elite  </option>
  <option value="robotronfontpica"> Robotron Pica </option>
  <option value="robotronfontsper"> Robotron Sperrschrift </option>
 </select>
 <input id="font_pixels" type="number" value="32" />
</div>

----------------------------------------------------------------

<div center>
 <button onclick="update(event)">Update</button>
</div>

----------------------------------------------------------------

# More Stuff

> [Robo-Type](./robotype.html)

----------------------------------------------------------------

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
; doc = ( document )
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function main( event ) {
	const _c = ( console );
	const _w = ( window  );
	try {
		doc . title = "Robotron Font";
		sip . value = "NyteOwl Computer Software";
		_update();
	} catch ( e ) {
		_c . error ( e );
		_w . alert ( e );
	}
}

addEventListener( "load", main );
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function _update() {
	const st = sip.style;
	st . fontFamily = font_family . value;
	st . fontSize = read_int( font_pixels, 8, 256 ) + "px";
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function update( event ) {
	const _c = ( console );
	const _w = ( window  );
	try {
		_update();
	} catch ( e ) {
		_c . error ( e );
		_w . alert ( e );
	}
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

<script>
function read_int( ge, lo, hi ) {
	let n = Math.abs( parseFloat( ge.value ) );
	if ( isFinite( n ) ) {
		n = Math.min( n, hi );
		return Math.max( n, lo );
	}
	return ( lo );
}
</script>

<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->


<!-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ -->

