<style>
@import url("http://dave-tower/demo/web/gems/paper.css");
</style>

<style>

#paper {
	border     : 1px dashed gold;
	background : rgba( 0, 0, 0, 0.4242 );
	box-sizing : border-box;
	position   : fixed;
	z-index    : 100;
}

#paper {
	top        : 82px;
	left       : 80px;
	width      : calc( 100vw - 160px );
	height     : calc( 100vh - 160px );
}

</style>

<style>
[action] {
	border     : 1px dashed gold;
	background : rgba( 0, 0, 0, 0.4242 );
	box-sizing : border-box;
	position   : fixed;
	z-index    : 84;
}
[action] {
	border-radius : 100%;
	width  : 60px;
	height : 60px;
	font-size   : 42px;
	line-height : 42px;
	text-align  : center;
	padding     : 8px;
}
</style>

<style>
[r0] { top :  80px; }
[r1] { top : 160px; }
[r2] { top : 240px; }
[r3] { top : 320px; }
[r4] { top : 400px; }
[r5] { top : 480px; }
[r6] { top : 560px; }
[r7] { top : 640px; }
[r8] { top : 720px; }
[r9] { top : 800px; }
</style>

<style>
[lm] { left  : 10px; }
[rm] { right : 10px; }
</style>

<canvas id="paper"></canvas>

<section hint="Left Margin">
 <div action lm r0>A</div>
 <div action lm r1>B</div>
 <div action lm r2>C</div>
 <div action lm r3>D</div>
 <div action lm r4>E</div>
 <div action lm r5>F</div>
 <div action lm r6>G</div>
<!--
 <div action lm r7>H</div>
 <div action lm r8>I</div>
 <div action lm r9>J</div>
-->
</section>

<section hint="Right Margin">
 <div action rm r0>A</div>
 <div action rm r1>B</div>
 <div action rm r2>C</div>
 <div action rm r3>D</div>
 <div action rm r4>E</div>
 <div action rm r5>F</div>
 <div action rm r6>G</div>
<!--
 <div action rm r7>H</div>
 <div action rm r8>I</div>
 <div action rm r9>J</div>
-->
</section>

<script>
function draw_euler_circle( ctx, cx, cy, r, steps = 200 ) {
  const h = (2 * Math.PI) / steps;
  let x = r;
  let y = 0;

  ctx.beginPath();
  ctx.moveTo(cx + x, cy + y);

  for (let i = 0; i < steps; i++) {
    // Symplectic update: use the new x immediately to calculate y
    x = x - h * y;
    y = y + h * x;
    ctx.lineTo(cx + x, cy + y);
  }

  ctx.closePath();
  ctx.stroke();
}
</script>

<script>
const doc = document;
const gfx = paper.getContext( "2d" );
</script>

<script>
doc . title = "Euler Circle";
</script>

<script>
function metroid( gadget ) {
	gadget = ( gadget || paper );
	const rc = gadget . getBoundingClientRect();
	const x = rc . left   ;
	const y = rc . top    ;
	const w = rc . width  ; gadget . width  = ( w );
	const h = rc . height ; gadget . height = ( h );
	const view = { x, y, w, h };
	const cx = ( 0.5 * w );
	const cy = ( 0.5 * h );
	const center    = { cx, cy };
	const slope     = ( h / w );
	const aspect    = ( w / h );
	const area      = ( w * h );
	const perimeter = ( 2 * ( w + h ) );
	const diagonal  = Math . hypot( w, h );
	const min = Math . min( w, h );
	const max = Math . max( w, h );
	const limits  = { min, max };
	const metrics = {
		view  , center
	  , slope , aspect
	  , area  , limits
      , perimeter
	  , diagonal
	};
	gadget . metrics = ( metrics );
	return ( metrics );
}
</script>

<script>
function render( steps = 200 ) {
	const mt = metroid( paper );
	const cx = mt . center . cx;
	const cy = mt . center . cy;
	const r  = mt . limits . min * 0.42;
	gfx . strokeStyle = "gold";
	draw_euler_circle( gfx, cx, cy, r, steps );
}
</script>

<script>
function main( event ) {
	try {
		render();
	} catch ( e ) {
		alert ( e );
		throw ( e );
	}
}
</script>

<script>
addEventListener( "load", main );
</script>


