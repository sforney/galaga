// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information

// Enemies fly the way they do in the arcade game: every frame, step forward, then
// turn a little. A flight is a list of moves, each one [speed, degrees to turn per
// frame, frames]. Instead of a number of frames, a move can last until something
// happens:
enum lasts_until {
	LOW = -1, //just above the player's height
	OFF_BOTTOM = -2, //below the bottom of the screen
	AIMED = -3, //turning time depends on where the player is
	OFF_SCREEN = -4, //past any edge of the screen
	IN_BEAM_RANGE = -5 //low enough for a boss to use its beam
}

/// Sets up every flight in the game. Turns are written for the left side; the
/// right side flies the mirror image.
function create_flights() {
	//entry flights: each is a pair, [from the left, from the right]
	//down from the top, across the screen, then loop back up
	global.entry_top = flight_pair(106, -8, 270, [
		[2.5, 0, 8],
		[2.5, 2.109, 22],
		[2.5, 0, 25],
		[2.5, -5.625, 38]
	]);
	//in from the side, climbing, then one full loop
	global.entry_side = flight_pair(-8, 252, 0, [
		[2.5, 0, 4],
		[2.5, 2.8125, 8],
		[2.5, 1.055, 27],
		[2.5, 2.8125, 15],
		[2.5, 7.734, 49]
	]);
	
	//the same two flights for enemies flying two abreast, one on the inside of the
	//curve and a faster one on the outside
	global.entry_top_inside = flight_pair(90, -8, 270, [
		[2.5, 0, 8],
		[3, 2.109, 24],
		[2.5, 0, 24],
		[2.5, -5.625, 40]
	]);
	global.entry_top_outside = flight_pair(106, -8, 270, [
		[2.5, 0, 8],
		[2.5, 2.109, 24],
		[2.5, 0, 24],
		[4, -5.625, 40]
	]);
	global.entry_side_outside = flight_pair(-8, 252, 0, [
		[2.5, 0, 4],
		[2.5, 1.055, 24],
		[3, 1.406, 16],
		[2.5, 2.8125, 10],
		[4, 7.734, 50]
	]);
	global.entry_side_inside = flight_pair(-8, 236, 0, [
		[2.5, 0, 4],
		[2.5, 1.055, 32],
		[2.5, 2.8125, 15],
		[2.5, 7.734, 50]
	]);
	
	//challenging stages: fly through without stopping
	global.challenge_top = [
		flight_pair(106, -8, 270, [
			[2.5, 0, 24],
			[2.5, 0.352, 64],
			[2, 4.219, 55],
			[2.5, 0, lasts_until.OFF_SCREEN]
		]),
		flight_pair(106, -8, 270, [
			[2.5, 0, 24],
			[2.5, 0.352, 48],
			[0, 22.5, 8],
			[2.5, -0.352, 48],
			[2.5, 0, lasts_until.OFF_SCREEN]
		])
	];
	global.challenge_side = [
		flight_pair(-8, 252, 0, [
			[2.5, 0, 4],
			[2.5, 0.703, 58],
			[2.5, 5.625, 9],
			[2.5, 0, 24],
			[2.5, 11.25, 16],
			[2.5, 0, 24],
			[2.5, 11.25, 13],
			[2.5, 0, lasts_until.OFF_SCREEN]
		]),
		flight_pair(-8, 252, 0, [
			[2.5, 0, 52],
			[2.5, 1.758, 204],
			[2.5, 0, lasts_until.OFF_SCREEN]
		])
	];
	
	//bees: peel off, swoop, then swing around underneath the player
	var bee_swoop = [
		[1.5, 0, 52],
		[1.5, -1.758, 38],
		[1.5, 0, lasts_until.LOW],
		[1.5, -2.109, 60],
		[1.5, -2.8125, 16]
	];
	global.bee_dive = array_concat([[1.5, 8.4375, 30]], bee_swoop);
	global.bee_again = array_concat([[1.5, 0.352, 40], [1.5, 3.516, 24]], bee_swoop);
	//then either climb back up, or keep turning and drop off the bottom
	global.bee_climb = [[1.5, 0, 64]];
	global.bee_leave = [[1.5, -2.109, 92], [1.5, 0, lasts_until.OFF_BOTTOM]];
	
	//butterflies: peel off, turn towards the player, then weave down
	var butterfly_swoop = [
		[1.5, 0, 40],
		[1.5, -2.109, lasts_until.AIMED],
		[1.5, 1.406, 48],
		[1.5, -1.406, 48],
		[1.5, 0, lasts_until.OFF_BOTTOM]
	];
	global.butterfly_dive = array_concat([[1.5, 8.4375, 29]], butterfly_swoop);
	global.butterfly_again = array_concat([[1.5, 0.352, 40], [1.5, 3.516, 21]], butterfly_swoop);
	
	//bosses: peel off, one full loop, then a long curve down
	var boss_swoop = [
		[1.5, 1.055, 42],
		[1.5, 5.625, 64],
		[1.5, 0.352, 32],
		[1.5, -0.703, 113],
		[1.5, 0, lasts_until.OFF_BOTTOM]
	];
	global.boss_dive = array_concat([[1.5, 8.4375, 20]], boss_swoop);
	global.boss_again = array_concat([[1.5, 0.703, 32]], boss_swoop);
}

/// Makes an entry flight and its mirror image
/// @return {Array} [from the left, from the right]
function flight_pair(px, py, start_heading, moves) {
	return [
		{x: px, y: py, heading: start_heading, side: 1, moves: moves},
		{x: room_width - px, y: py, heading: 180 - start_heading, side: -1, moves: moves}
	];
}

/// Starts the calling enemy on a flight from where it is now
/// @param {Array} moves The flight's list of moves
/// @param {Real} start_heading Starting direction in degrees (0 right, 90 up)
/// @param {Real} side 1 to fly it as written, -1 to fly the mirror image
function flight_start(moves, start_heading, side) {
	flight = moves;
	flight_side = side;
	flight_index = -1;
	heading = start_heading;
	real_x = x;
	real_y = y;
	flight_next_move();
}

/// Moves on to the next move in the flight
function flight_next_move() {
	flight_index++;
	if(flight_index >= array_length(flight)) {
		exit;
	}
	flight_left = flight[flight_index][2];
	if(flight_left == lasts_until.AIMED) {
		//the further the player is behind it, the longer it keeps turning
		var ahead = (obj_player.x - real_x) * flight_side;
		var frames = [65, 61, 56, 52, 42, 40, 38, 36];
		flight_left = frames[clamp(floor((ahead + 96) / 24), 0, 7)];
	}
}

/// Flies one frame of the current flight
/// @return {Bool} True once the flight has finished
function flight_update() {
	var move = flight[flight_index];
	fly_forward(move[0]);
	heading += move[1] * flight_side;
	
	var finished;
	switch(flight_left) {
		case lasts_until.LOW:
			finished = real_y >= 230;
			break;
		case lasts_until.OFF_BOTTOM:
			finished = real_y > room_height + 12;
			break;
		case lasts_until.IN_BEAM_RANGE:
			finished = real_y >= 178;
			break;
		case lasts_until.OFF_SCREEN:
			finished = real_x < -12 || real_x > room_width + 12 ||
				real_y < -12 || real_y > room_height + 12;
			break;
		default:
			flight_left--;
			finished = flight_left == 0;
	}
	if(finished) {
		flight_next_move();
	}
	return flight_index >= array_length(flight);
}

/// Steps the calling enemy forward along its heading. Like the arcade, the longer
/// axis always moves at full speed, so diagonals are slightly faster and loops
/// slightly squarish. The enemy is drawn on whole pixels so it stays sharp.
function fly_forward(spd) {
	var dir_x = dcos(heading);
	var dir_y = -dsin(heading);
	var wide = abs(dir_x);
	var tall = abs(dir_y);
	//0 when moving straight along one axis, up to 1 on an exact diagonal
	var slant = darctan(min(wide, tall) / max(wide, tall)) / 45;
	real_x += sign(dir_x) * spd * (wide >= tall ? 1 : slant);
	real_y += sign(dir_y) * spd * (tall >= wide ? 1 : slant);
	x = floor(real_x);
	y = floor(real_y);
	direction = heading;
}
