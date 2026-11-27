
// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Screen = {};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Screen.create = function() {
	const d = document;
	const e = d . createElement( "CANVAS" );
	return ( d . body . appendChild( e ) );
};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Screen.paper = function() {
	const d = document;
	const id = "id_paper";
	let e = d . getElementById( id );
	if ( e ) { return ( e ); }
	e = Screen.create();
	e . id = ( id );
	return ( e );
};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Screen.graphics = function() {
	const e = Screen.paper();
	return ( e.getContext( "2d" ) );
};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Screen.size = function() {
	const ops = Screen;
	const paper = ( ops . paper() );
	const w = parseInt( paper . width  );
	const h = parseInt( paper . height );
	return { w, h };
};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Screen.size.pixel = function() {
	const ops = screen();
	const paper = ( ops . paper() );
	const wv = parseInt( paper . width  );
	const hv = parseInt( paper . height );
	const rc = paper.getBoundingClientRect();
	const wd = Math.round( rc . width  );
	const hd = Math.round( rc . height );
	const w = ( wd / wv );
	const h = ( hd / hv );
	return { w, h };
};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Screen.size.virtual = function( w, h ) {
	const ops = Screen;
	const paper = ( ops . paper() );
	w = parseInt( w );
	h = parseInt( h );
	paper . width  = ( w || paper.width  );
	paper . height = ( h || paper.height );
	return ( paper );
};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Screen.size.device = function() {
	const ops = Screen;
	const paper = ( ops . paper() );
	const rc = paper.getBoundingClientRect();
	const w = Math.round( rc . width  );
	const h = Math.round( rc . height );
	return { w, h };
};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Screen.clear = function( gfx ) {
	const ops = Screen;
	gfx = ( gfx || ops . graphics() );
	const sz = ( ops . size() );
	gfx . clearRect( 0, 0, sz.w, sz.h );
	return ( gfx );
};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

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

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

