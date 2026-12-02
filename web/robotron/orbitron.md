<style>
#view_screen {
	position   : fixed;
	box-sizing : border-box;
	left       : 0;
	top        : 0;
	width      : 100vw;
	height     : 100vh;
	z-index    : -10;
}
</style>

<script>
class Screen {
	constructor() {
		const id = Screen.ID;
		let ge = gid( id );
		if (! ge ) {
			ge = elx( "DIV" );
			ge . id = ( id );
			doc . body . appendChild( ge );
		}
		this . gadget = ( ge );
	}
	get width() {
		const rc = this.rect;
		return ( rc . width );
	}
	get height() {
		const rc = this.rect;
		return ( rc . height );
	}
	get size() {
		const rc = this.rect;
		const w = rc. width;
		const h = rc . height;
		return { w, h };
	}
	get rect() {
		const ge = this . gadget;
		return ge . getBoundingClientRect();
	}
	get center() {
		const sz = this . size;
		const cx = Math.floor( 0.5 * sz . w );
		const cy = Math.floor( 0.5 * sz . h );
		return { cx, cy };
	}
	get area() {
		const sz = this . size;
		return ( sz . w * sz . h );
	}
	get slope() {
		const sz = this . size;
		return ( sz . h / sz . w );
	}
	get aspect() {
		const sz = this . size;
		return ( sz . w / sz . h );
	}
	get diagonal() {
		const sz = this . size;
		return Math.hypot( sz . w , sz . h );
	}
	read_theme() {
		const ge = this . gadget;
	}
}
Screen.ID = "view_screen";
</script>

<script>
class Computer {
	constructor( hostname ) {
		const decal = "🖥️";
		this.state = { hostname };
	}
	get decal() {}
	get hostname() {
		return this.state.hostname;
	}
	icon() {}
	
}
</script>

<script>
class Circle {
	constructor( center, radius ) {
		this.state = { center, radius };
	}
	get radius() {
		return this.state.radius;
	}
	get center() {
		return this.state.center;
	}
	draw( gfx ) {
		const v = this.center;
		const r = this.radius;
		gfx . beginPath();
		gfx . ellipse( v.x, v.y, r, r, 0, 2*PI, 0 );
		gfx . stroke();
	}
	gadget( owner ) {
		const v = this.center;
		const r = this.radius;
		const ge = elx( "DIV" );
		ge . shape = this;
		ge . classList . add( "circle" );
		owner = ( owner || doc . body );
		return ( owner . appendChild( ge ) );
	}
}
</script>

<script>
class Workgroup {
	constructor() {
		this . state = {};
		this . state . computers = [];
	}
	add( computer ) {
		const k = computer.hostname;
		let co = this . choose( k );
		if ( co ) {}
	}
	remove( hostname ) {
	}
	choose( hostname ) {
	}
	render() {
	}
}
</script>

<script>
class Color {
	constructor( r, g, b, a ) {
		this.rgba( r, g, b, a );
	}
	fgnd( gadget ) {
		gadget . style . color = this . value;
	}
	bgnd( gadget ) {
		gadget . style . background = this . value;
	}
	rgba( r, g, b, a ) {
		const s = [
			`rgba(`
			, r, g, b, a
			`)`
		] . join( "," );
		this . value = ( s );
		return ( s );
	}
	byte( n ) {
		let s = str( n );
		n = parseInt( s ) || 0;
		n = Math . max( 0, n );
		return Math . min( 255, n );
	}
	shade( s ) {
		s = str( s );
	}
}
</script>

