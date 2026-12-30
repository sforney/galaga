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
	IN_BEAM_RANGE = -5, //low enough for a boss to use its beam
	AT_PLAYER = -6, //turning time for a breakaway, from a list in the move
	SPLIT = -7 //not a move at all: sends out a follower with its own list of moves
}

/// Sets up every flight in the game. Turns are written for the left side; the
/// right side flies the mirror image.
function create_flights() {
	//entry flights: each is a pair, [from the left, from the right]
	//down from the top, across the screen, then loop back up
	//the second list is how a breakaway carries on instead of joining the formation, and
	//the third is a tighter, faster finish for later stages
	global.entry_top = flight_pair(106, -8, 270, [
		[2.5, 0, 8],
		[2.5, 2.109, 22],
		[2.5, 0, 25],
		[2.5, -5.625, 38]
	], 3, [
		[2.5, -5.625, 38],
		[2.5, 7.031, 19],
		[2.5, 7.031, lasts_until.AT_PLAYER, [13, 11, 10, 8, 6, 4, 3, 1]],
		[2.5, -0.352, lasts_until.OFF_SCREEN]
	], [
		[2.5, -5.625, 2],
		[4, -9.844, 24]
	]);
	//in from the side, climbing, then one full loop
	global.entry_side = flight_pair(-8, 252, 0, [
		[2.5, 0, 4],
		[2.5, 2.8125, 8],
		[2.5, 1.055, 27],
		[2.5, 2.8125, 15],
		[2.5, 7.734, 49]
	], 4, [
		[2.5, 7.734, 22],
		[2.5, 7.734, lasts_until.AT_PLAYER, [13, 12, 10, 8, 6, 4, 3, 1]],
		[2.5, -1.406, 48],
		[2.5, 0, lasts_until.OFF_SCREEN]
	], [
		[2.5, 7.734, 24],
		[4, 13.711, 14]
	]);
	
	//the same two flights for enemies flying two abreast, one on the inside of the
	//curve and a faster one on the outside
	global.entry_top_inside = flight_pair(90, -8, 270, [
		[2.5, 0, 8],
		[3, 2.109, 24],
		[2.5, 0, 24],
		[2.5, -5.625, 40]
	], 3, [
		[2.5, -5.625, 32],
		[2.5, 5.625, 13],
		[2.5, 5.625, lasts_until.AT_PLAYER, [26, 24, 21, 16, 12, 8, 5, 3]],
		[2.5, -0.703, 48],
		[2.5, 0, lasts_until.OFF_SCREEN]
	], [
		[2.5, -5.625, 8],
		[3, -11.25, 16]
	]);
	global.entry_top_outside = flight_pair(106, -8, 270, [
		[2.5, 0, 8],
		[2.5, 2.109, 24],
		[2.5, 0, 24],
		[4, -5.625, 40]
	], 3, [
		[4, -5.625, 38],
		[2.5, 5.625, 11],
		[2.5, 5.625, lasts_until.AT_PLAYER, [34, 32, 30, 27, 24, 21, 18, 16]],
		[2.5, -0.703, 48],
		[2.5, 0, lasts_until.OFF_SCREEN]
	], [
		[4, -5.625, 8],
		[6, -11.25, 16]
	]);
	global.entry_side_outside = flight_pair(-8, 252, 0, [
		[2.5, 0, 4],
		[2.5, 1.055, 24],
		[3, 1.406, 16],
		[2.5, 2.8125, 10],
		[4, 7.734, 50]
	], 4, [
		[4, 7.734, 24],
		[4, 7.734, lasts_until.AT_PLAYER, [12, 11, 10, 8, 6, 4, 2, 1]],
		[2.5, -0.703, 48],
		[2.5, 0, lasts_until.OFF_SCREEN]
	], [
		[4, 7.734, 21],
		[6, 11.25, 20]
	]);
	global.entry_side_inside = flight_pair(-8, 236, 0, [
		[2.5, 0, 4],
		[2.5, 1.055, 32],
		[2.5, 2.8125, 15],
		[2.5, 7.734, 50]
	], 3, [
		[2.5, 7.734, 19],
		[2.5, 7.734, lasts_until.AT_PLAYER, [13, 12, 11, 9, 7, 5, 3, 2]],
		[2.5, 0.703, 32],
		[2.5, -1.406, 18],
		[2.5, 0, lasts_until.OFF_SCREEN]
	], [
		[2.5, 7.734, 21],
		[4, 11.25, 20]
	]);
	
	//challenging stages: fly through without stopping. There are eight layouts, and
	//each has one flight from the top and one from the side.
	var top_1 = flight_pair(106, -8, 270, [
		[2.5, 0, 24],
		[2.5, 0.352, 64],
		[2, 4.219, 55],
		[2.5, 0, lasts_until.OFF_SCREEN]
	]);
	var side_1 = flight_pair(-8, 252, 0, [
		[2.5, 0, 4],
		[2.5, 0.703, 58],
		[2.5, 5.625, 9],
		[2.5, 0, 24],
		[2.5, 11.25, 16],
		[2.5, 0, 24],
		[2.5, 11.25, 13],
		[2.5, 0, lasts_until.OFF_SCREEN]
	]);
	var top_2 = flight_pair(106, -8, 270, [
		[2.5, 0, 24],
		[2.5, 0.352, 48],
		[0, 22.5, 8],
		[2.5, -0.352, 48],
		[2.5, 0, lasts_until.OFF_SCREEN]
	]);
	var side_2 = flight_pair(-8, 252, 0, [
		[2.5, 0, 52],
		[2.5, 1.758, 204],
		[2.5, 0, lasts_until.OFF_SCREEN]
	]);
	//here both sides start from the same spot
	var moves_3 = [
		[2.5, 0, 40],
		[2.5, 2.109, 29],
		[2.5, 0, 17],
		[0, 22.5, 8],
		[2.5, 0, 17],
		[2.5, -2.109, 29],
		[2.5, 0, lasts_until.OFF_SCREEN]
	];
	var top_3 = flight_split(106, -8, 270, moves_3);
	var top_3_last = flight_split(138, -8, 270, moves_3);
	var side_3 = flight_pair(-8, 252, 0, [
		[2.5, 0, 37],
		[0, 11.25, 16],
		[2.5, -2.812, 32],
		[2.5, -0.352, 32],
		[2.5, -2.812, 27],
		[2.5, -8.438, 11],
		[2.5, 0, 33],
		[0, 11.25, 8],
		[2.5, 0, lasts_until.OFF_SCREEN]
	]);
	//here both sides start from the same spot
	var moves_4 = [
		[2.5, 0, 8],
		[0, 11.25, 8],
		[2.5, -5.625, 32],
		[2.5, 5.625, 32],
		[2.5, -5.625, 64],
		[2.5, 5.625, 32],
		[2.5, -5.625, 32],
		[0, 11.25, 8],
		[2.5, 0, lasts_until.OFF_SCREEN]
	];
	var top_4 = flight_split(106, -8, 270, moves_4);
	var top_4_last = flight_split(138, -8, 270, moves_4);
	var side_4 = flight_pair(-8, 252, 0, [
		[2.5, 0, 4],
		[2.5, 5.625, 12],
		[2.5, 0, 32],
		[2.5, -8.438, 16],
		[2.5, -4.219, 16],
		[2.5, -8.438, 16],
		[2.5, -4.219, 50],
		[2.5, -8.438, 16],
		[2.5, -4.219, 50],
		[2.5, -8.438, 16],
		[2.5, -4.219, 16],
		[2.5, -8.438, 14],
		[2.5, 0.703, lasts_until.OFF_SCREEN]
	]);
	var top_5 = flight_pair(106, -8, 270, [
		[2.5, -5.273, 8],
		[2.5, 0, 16],
		[2.5, 1.758, 60],
		[2.5, 2.461, 66],
		[2.5, 3.516, 64],
		[2.5, 5.625, 45],
		[2.5, 11.25, 25],
		[0, -1.406, 20],
		[2.5, 0.703, lasts_until.OFF_SCREEN]
	]);
	var side_5 = flight_pair(-8, 252, 0, [
		[2.5, 0, 4],
		[2.5, 1.406, 32],
		[2.5, 0, 22],
		[2.5, -5.625, 48],
		[2.5, 0, 18],
		[2.5, 5.625, 48],
		[2.5, 0, 18],
		[2.5, 5.625, 48],
		[2.5, 0, 22],
		[2.5, 1.406, 32],
		[2.5, 0, lasts_until.OFF_SCREEN]
	]);
	var top_6 = flight_pair(106, -8, 270, [
		[2.5, 0, 21],
		[0, 11.25, 8],
		[2.5, 0, 17],
		[0, -11.25, 8],
		[2.5, 0, 24],
		[0, 11.25, 8],
		[2.5, 0, 19],
		[0, -11.25, 8],
		[2.5, 0, 31],
		[0, 11.25, 8],
		[2.5, 0, lasts_until.OFF_SCREEN]
	]);
	var side_6 = flight_pair(-8, 252, 0, [
		[2.5, 0, 4],
		[2.5, 0.703, 14],
		[2.5, 0, 52],
		[2.5, 6.328, 25],
		[2.5, 0, 32],
		[2.5, -11.25, 14],
		[2.5, 0, 18],
		[2.5, 11.25, 14],
		[2.5, 0, 12],
		[2.5, -11.25, 14],
		[2.5, 9.492, 8],
		[2.5, 0, lasts_until.OFF_SCREEN]
	]);
	var top_7 = flight_pair(106, -8, 270, [
		[2.5, 0, 13],
		[0, -22.5, 4],
		[2.5, 0, 33],
		[0, 22.5, 6],
		[2.5, 0, 81],
		[0, -22.5, 6],
		[2.5, 0, lasts_until.OFF_SCREEN]
	]);
	var side_7 = flight_pair(-8, 252, 0, [
		[2.5, 0, 4],
		[2.5, 2.812, 32],
		[2.5, 0, 22],
		[2.5, -11.25, 12],
		[2.5, 0.703, 11],
		[2.5, 5.977, 12],
		[2.5, 0.703, 11],
		[2.5, -11.25, 12],
		[2.5, 0, 22],
		[2.5, 2.812, lasts_until.OFF_SCREEN]
	]);
	var top_8 = flight_pair(106, -8, 270, [
		[2.5, 0, 27],
		[2.5, -5.625, 64],
		[2.5, 0, 9],
		[2.5, 1.758, 17],
		[2.5, 0, 16],
		[2.5, 5.625, 64],
		[2.5, 1.406, lasts_until.OFF_SCREEN]
	]);
	var side_8 = flight_pair(-8, 252, 0, [
		[2.5, 0, 4],
		[2.5, 0.703, 53],
		[2.5, 2.812, 16],
		[2.5, 5.625, 60],
		[2.5, 0, lasts_until.OFF_SCREEN]
	]);
	
	//the five waves of each layout: the flights for the first and second kind of enemy,
	//and whether they fly side by side (true) or take turns in one line (false)
	global.challenge_layouts = [
		[
			[top_1[0], top_1[1], true],
			[side_1[0], side_1[0], false],
			[side_1[1], side_1[1], false],
			[top_1[1], top_1[1], false],
			[top_1[0], top_1[0], false]
		],
		[
			[top_2[0], top_2[1], true],
			[side_2[0], side_2[1], true],
			[side_2[0], side_2[1], true],
			[top_2[1], top_2[1], false],
			[top_2[0], top_2[0], false]
		],
		[
			[top_3[0], top_3[1], false],
			[side_3[0], side_3[1], true],
			[side_3[0], side_3[1], true],
			[top_3[0], top_3[1], false],
			[top_3_last[0], top_3_last[1], false]
		],
		[
			[top_4[0], top_4[1], true],
			[side_4[0], side_4[0], false],
			[side_4[1], side_4[1], false],
			[top_4[0], top_4[1], true],
			[top_4_last[0], top_4_last[1], true]
		],
		[
			[top_5[0], top_5[0], false],
			[side_5[0], side_5[0], false],
			[side_5[1], side_5[1], false],
			[top_5[0], top_5[0], false],
			[top_5[1], top_5[1], false]
		],
		[
			[top_6[0], top_6[0], false],
			[side_6[0], side_6[1], true],
			[side_6[0], side_6[1], true],
			[top_6[1], top_6[1], false],
			[top_6[0], top_6[0], false]
		],
		[
			[top_7[0], top_7[0], false],
			[side_7[0], side_7[0], false],
			[side_7[1], side_7[1], false],
			[top_7[1], top_7[1], false],
			[top_7[0], top_7[0], false]
		],
		[
			[top_8[0], top_8[1], true],
			[side_8[0], side_8[0], false],
			[side_8[1], side_8[1], false],
			[top_8[0], top_8[1], true],
			[top_8[0], top_8[1], true]
		]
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
	
	//from stage 12, enemies that attack non-stop fly these faster dives
	global.bee_again_fast = [
		[2.5, 2.8125, 30],
		[2.5, 0, 25],
		[2.5, -2.8125, 22],
		[2.5, 0, lasts_until.LOW],
		[2.5, -3.164, 38]
	];
	global.bee_leave_fast = [[2.5, -5.625, 10], [2.5, -3.867, 49], [2.5, 0, lasts_until.OFF_BOTTOM]];
	global.butterfly_again_fast = [ //two different ones, taking turns
		[
			[2.5, 2.8125, 16],
			[2.5, 0, 35],
			[2.5, -2.8125, 15],
			[2.5, 0, lasts_until.OFF_BOTTOM]
		], [
			[2.5, 2.8125, 32],
			[2.5, 0, 8],
			[2.5, -2.8125, lasts_until.AIMED, [54, 51, 47, 43, 36, 40, 33, 26]],
			[2.5, 2.8125, 24],
			[2.5, -2.8125, 24],
			[2.5, 0, lasts_until.OFF_BOTTOM]
		]
	];
	global.boss_again_fast = [
		[2.5, 1.406, 26],
		[2.5, 1.055, 29],
		[2.5, 9.141, 37],
		[2.5, 1.055, 16],
		[2.5, -1.055, 72],
		[2.5, 0, lasts_until.OFF_BOTTOM]
	];
	
	//scorpions: one enemy splits into three. The leader ends up underneath the player,
	//like a bee, and the followers fly away.
	var leader_swoop = [
		[1.5, -1.758, 38],
		[1.5, 0, lasts_until.LOW],
		[1.5, -2.109, 60],
		[1.5, -2.8125, 16]
	];
	var follower_swoop = [
		[1.5, -1.758, 38],
		[1.5, 0, lasts_until.LOW],
		[1.5, -2.109, 24],
		[1.5, 0, lasts_until.OFF_SCREEN]
	];
	var in_line = array_concat([[1.5, 0, 44]], follower_swoop);
	var outer = array_concat([[1.5, 0, 16], [1.5, 8.4375, 11], [1.5, 0, 34]], follower_swoop);
	var middle = array_concat([[1.5, 0, 8], [1.5, 8.4375, 11], [1.5, 0, 40]], follower_swoop);
	var dart = [
		[1.5, -10.547, lasts_until.AIMED, [9, 8, 7, 6, 5, 4, 3, 2]],
		[2.5, 0, lasts_until.OFF_SCREEN]
	];
	global.special_dives = [
		//stages 12 to 14: the followers dart straight at the player
		array_concat([
			[1.5, 8.4375, 30],
			[1.5, 0, 20],
			[0, 0, lasts_until.SPLIT, dart],
			[1.5, 0, 8],
			[0, 0, lasts_until.SPLIT, dart],
			[1.5, 0, 24]
		], leader_swoop),
		//stages 4 to 6: one behind the other
		array_concat([
			[1.5, 8.4375, 30],
			[1.5, 0, 8],
			[0, 0, lasts_until.SPLIT, in_line],
			[0, 0, 10],
			[0, 0, lasts_until.SPLIT, in_line],
			[0, 0, 10],
			[1.5, 0, 44]
		], leader_swoop),
		//stages 8 to 10: side by side
		array_concat([
			[1.5, 8.4375, 19],
			[0, 0, lasts_until.SPLIT, outer],
			[0, 0, 8],
			[0, 0, lasts_until.SPLIT, middle],
			[0, 0, 8],
			[1.5, 8.4375, 11],
			[1.5, 0, 52]
		], leader_swoop)
	];
}

/// Makes an entry flight and its mirror image
/// @param {Real} keep How many of the moves a breakaway shares before it peels off
/// @param {Array} breakaway The moves a breakaway makes from then on
/// @param {Array} finish A faster way to finish, for later stages
/// @return {Array} [from the left, from the right]
function flight_pair(px, py, start_heading, moves, keep = 0, breakaway = [], finish = []) {
	var leaving = [];
	for(var i = 0; i < keep; i++) {
		array_push(leaving, moves[i]);
	}
	var fast = array_concat(leaving, finish);
	leaving = array_concat(leaving, breakaway);
	return [
		{x: px, y: py, heading: start_heading, side: 1, moves: moves,
			leaving: leaving, fast: fast},
		{x: room_width - px, y: py, heading: 180 - start_heading, side: -1, moves: moves,
			leaving: leaving, fast: fast}
	];
}

/// Makes a flight and its mirror image that both start from the same spot
/// @return {Array} [turning one way, turning the other]
function flight_split(px, py, start_heading, moves) {
	var pair = flight_pair(px, py, start_heading, moves);
	pair[1].x = px;
	return pair;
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
	if(flight_left == lasts_until.SPLIT) {
		spawn_follower(flight[flight_index][3]);
		flight_next_move();
		exit;
	}
	if(flight_left == lasts_until.AIMED) {
		//the further the player is behind it, the longer it keeps turning
		var ahead = (obj_player.x - real_x) * flight_side;
		var frames = [65, 61, 56, 52, 42, 40, 38, 36];
		if(array_length(flight[flight_index]) > 3) {
			frames = flight[flight_index][3];
		}
		flight_left = frames[clamp(floor((ahead + 96) / 24), 0, 7)];
	} else if(flight_left == lasts_until.AT_PLAYER) {
		//the nearer the player is to the side it came from, the longer it turns
		var reach = (flight_side == 1) ? 257 - obj_player.x : obj_player.x + 13;
		flight_left = flight[flight_index][3][clamp(reach div 30, 1, 8) - 1];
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
