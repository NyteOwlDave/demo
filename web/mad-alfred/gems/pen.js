
// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Pen = {};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Pen . state = {
  index  : 0
, colors : ( Colors . CGA )
};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Pen . colors = function() {
	return ( Pen . state . colors );
};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Pen . activate = function( gfx ) {
	gfx = ( gfx || Screen . graphics() );
	const state = Pen . state;
	const n = ( state . index );
	const c = ( state . colors[ n ] );
	gfx . strokeStyle = ( c );
	return ( gfx );
};

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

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

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


