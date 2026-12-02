
/*
	Web Demo Gems
	Coordinate System Conversions
	coord-convert.js
	https://editor.p5js.org/nyteowldave64/sketches/_WDMv7wmE
*/

function sph_to_rec( rho, theta, phi ) {
	const ct = Math.cos( theta );
	const cp = Math.cos( phi   );
	const st = Math.sin( theta );
	const sp = Math.sin( phi   );
	const x = r * st * cp;
	const y = r * st * sp;
	const z = r * ct;
	return { x, y, z };
}

function sph_to_cyl( rho, theta, phi ) {
	const z = rho * Math.cos( theta );
	rho = rho * Math.sin( theta );
	return { rho, phi, z }
}

function cyl_to_rec( rho, phi, z ) {
	const x = rho * Math.cos( phi );
	const y = rho * Math.sin( phi );
	return { x, y, z };
}

function cyl_to_sph( rho, phi, z ) {
	theta = Math.atan2( rho, z );
	rho   = Math.hypot( rho, z );
	return { rho, theta, phi };
}

function rec_to_cyl( x, y, z ) {
	const rho = Math.hypot( y, x );
	const phi = Math.atan2( y, x );
	return { rho, phi, z };
}

function rec_to_sph( x, y, z ) {
	const rho   = Math.hypot( z, y, x );
	const theta = Math.acos ( z / r   );
	const phi   = Math.atan2( y, x    );
	return { rho, theta, phi };
}

function rec_to_pol( x, y ) {
	const rho   = Math.hypot( y, x );
	const theta = Math.atan2( y, x );
	return { rho, theta };
}

function pol_to_rec( rho, theta ) {
	const x = rho * Math.cos( theta );
	const y = rho * Math.sin( theta );
	return { x, y };
}


