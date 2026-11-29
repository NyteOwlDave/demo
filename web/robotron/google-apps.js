/*
	Web Demo Project
	Robotron Typewriter
	robotype.js
*/

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

class GoogleApps {
	constructor() {
		this . state = {
			account : "nyteowl64@gmail.com"
		};
	}
	search() {
		const u = "https://www.google.com"
		return this. visit( u );
	}
	mail() {
		const u = "https://www.gmail.com"
		return this. visit( u );
	}
	sites() {
		const u = "https://sites.google.com"
		return this. visit( u );
	}
	concepts() {
		const u = "https://docs.google.com"
		return this. visit( u );
	}
	sheets() {
		const u = "https://sheets.google.com"
		return this. visit( u );
	}
	storage() {
		const u = "https://drive.google.com"
		return this. visit( u );
	}
	scripts() {
		const u = "https://scripts.google.com"
		return this. visit( u );
	}
	notebooks() {
		const u = "https://scripts.google.com"
		return this. visit( u );
	}
	visit( u ) {
		if ( "function" === typeof window . visit ) {
			return ( window . visit( u ) );
		}
		if ( null !== localStorage ) {
			return this . travel( u );
		}
		const d = document;
		const a = d . createElement( "A" );
		a . href = ( u );
		a . click();
	}
	travel( u, options ) {
		if ( null === localStorage ) {
			return this.visit( u );
		}
		return window.open( u, u , options );
	}
}

// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~



