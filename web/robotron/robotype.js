/*
	Web Demo Project
	Robotron Typewriter
	robotype.js
*/

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

function main( event ) {
	try {
		canedit( caption );
		canedit( content );
		content . focus();
	} catch ( e ) {
		alert ( e );
		throw ( e );
	}
}

addEventListener( "load", main );

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

function canedit( ge, en = 1 ) {
	if ( en ) {
		en = "true";
	} else {
		en = "false";
	}
	ge . contentEditable = ( en );
}

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

function zoom( ge ) {
	ge . requestFullscreen();
	ge . focus();
}

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

function acquire( url ) {
	const d = document;
	const e = d . createElement( "SCRIPT" );
	let o = (
		gid( "script_section" ) || gid( ) || d. body
	);
	e . src = ( url );
	return ( o . appendChild( e ) );
}

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

class RoboStore {
	constructor() { this.init(); }
	init() { this . state = {};	}
	get volume() {
	}
	get label() {
	}
	read( doc ) {}
	write( doc ) {}
	persist() {}
	recover() {}
	nas() {}
	primary() {}
}

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

class RoboDoc {
	constructor() { this.init(); 	}
	init() {
		this . state = {
			title : "" ,
			value : ""
		};
	}
	read_caption( gadget ) {
		const read  = RoboDoc . read;
		return ( read . caption( gadget ) );
	}
	read_content( gadget ) {
	}
	read( gadgets ) {
		const state = this . state;
		state . title = this . read_text( gadgets . caption );
		state . value = this . read_text( gadgets . content );
	}
	write(  ) {
		gadgets . caption . textContent = ( state . title );
		gadgets . content . innerText   = ( state . value );
	}
	get title() {
		const safe  = RoboDoc . safe;
		const state = this . state;
		return safe . title( state . title );
	}
	get value() {
		const safe  = RoboDoc . safe;
		const state = this . state;
		return safe.value( state . title );
	}
	set title( s ) {
		const safe  = RoboDoc . safe;
		const state = this . state;
		state . title = safe . title( s );
	}
	set value( s ) {
		const safe  = RoboDoc . safe;
		const state = this . state;
		state . value = safe . value( s );
	}
	recover() {}
	persist() {}
}
;
( ( ops ) => {

const UNTITLED$ = "Untitled RoboDoc";

const txt =( s )=> String( s || "" );

function _resolve( o ) {
	if ( o instanceof HTMLElement ) {
		return ( o );
	}
	const s = str( o );
	if ( s ) {
		return gid( s );
	}
}

function _safe_title( o ) {
	const wanted =( ch )=> {
		ch = ch.codePointAt( 0 );
		if ( ch > 31 ) return ( ch );
		if ( [ 9, 10, 13 ].includes( ch ) ) {
			return ( " " );
		}
		return ( "" );
	};
	let s = str( o );
	let t = s . split( "" );
	t = t . map( wanted ) . filter( nop );
	s = ( t.join( "" ) );
	return ( s || UNTITLED$ );
}

function _safe_value( o ) {
	let s = txt( o );
	return ( s );
}

function _read_caption( ge ) {
	let s = ( ge . textContent );
	return _safe_title( s );
}

function _read_content( ge ) {
	let s = ( gadget . innerText );
	return _safe_value( s );
}

function _write_caption( ge, s ) {
	ge = _resolve( ge );
	ge . textContent = _safe_caption( s );
}

function _write_content( ge, s ) {
	ge = _resolve( ge );
	ge . innerText = _safe_value( s );
}

ops . resolve = ( _resolve );

ops . safe = {
    title : _safe_title
  , value : _safe_value
};

ops . read = {
    caption : _read_caption
  , caption : _read_content
};

ops . write = {
    caption : _write_caption
  , caption : _write_content
};

} )
( RoboDoc )
;

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

acquire( "./google-apps.js" );

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

