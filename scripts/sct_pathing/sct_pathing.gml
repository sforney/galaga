// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information

/// Builds a path the way the arcade game moves its enemies: every frame, turn a
/// little, then step forward. A steady turn rate gives an evenly round loop.
/// @param {Real} px Starting x
/// @param {Real} py Starting y
/// @param {Real} heading Starting direction in degrees (0 right, 90 up)
/// @param {Array} moves Array of [speed, degrees to turn per frame, frames]
/// @param {Bool} mirror True to flip the flight left to right across the room
function flight_path(px, py, heading, moves, mirror) {
	var path = path_add();
	path_set_kind(path, 0); //the points are close enough together to not need smoothing
	path_set_closed(path, false);
	var pen = {x: px, y: py, heading: heading};
	path_add_point(path, mirror ? room_width - px : px, py, 100);
	for(var i = 0; i < array_length(moves); i++) {
		flight_move(path, pen, moves[i][0], moves[i][1], moves[i][2], mirror);
	}
	return path;
}

/// Adds several frames of the same movement to a path.
function flight_move(path, pen, spd, turn, frames, mirror) {
	repeat(frames) {
		flight_step(path, pen, spd, turn, mirror);
	}
}

/// Adds one frame of movement to a path. Like the arcade, the longer axis always
/// moves at full speed, so diagonals are slightly faster and loops slightly squarish.
/// Assumes the path is started at a speed of 3.
function flight_step(path, pen, spd, turn, mirror) {
	var dir_x = dcos(pen.heading);
	var dir_y = -dsin(pen.heading);
	var wide = abs(dir_x);
	var tall = abs(dir_y);
	//0 when moving straight along one axis, up to 1 on an exact diagonal
	var slant = darctan(min(wide, tall) / max(wide, tall)) / 45;
	var step_x = sign(dir_x) * spd * (wide >= tall ? 1 : slant);
	var step_y = sign(dir_y) * spd * (tall >= wide ? 1 : slant);
	pen.x += step_x;
	pen.y += step_y;
	pen.heading += turn;
	var percent = 100 * point_distance(0, 0, step_x, step_y) / 3;
	path_add_point(path, mirror ? room_width - pen.x : pen.x, pen.y, percent);
}

/// Builds the four entry flights once. Each side is a mirror image of the other.
function create_entry_flights() {
	if(variable_global_exists("flight_top_left")) {
		exit;
	}
	//down from the top, across the screen, then loop back up
	var top = [
		[2.5, 0, 8],
		[2.5, 2.109, 22],
		[2.5, 0, 25],
		[2.5, -5.625, 38]
	];
	//in from the side, climbing, then one full loop
	var side = [
		[2.5, 0, 4],
		[2.5, 2.8125, 8],
		[2.5, 1.055, 27],
		[2.5, 2.8125, 15],
		[2.5, 7.734, 49]
	];
	global.flight_top_left = flight_path(106, -8, 270, top, false);
	global.flight_top_right = flight_path(106, -8, 270, top, true);
	global.flight_left_side = flight_path(-8, 252, 0, side, false);
	global.flight_right_side = flight_path(-8, 252, 0, side, true);
}

/// Stops the calling enemy's path. Only deletes it if it was made for this enemy;
/// the entry flights are shared and must never be deleted.
function release_path() {
	path_end();
	if(owns_path) {
		path_delete(cur_path);
		owns_path = false;
	}
}
