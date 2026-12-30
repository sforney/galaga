// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information
/// @param {Asset.GMSprite} sprite The object's sprite sheet
function animate_enemy(sprite) {
	var angle = direction;
	image_speed = 0; //disable animation
	sprite_index = sprite;
	if(angle >= 0 and angle < 180) {
		image_yscale = 1;
		if(angle >= 0 and angle < 7.5) {
			image_index = 12;
		} else if(angle >= 7.5 and angle < 22.5) {
			image_index = 11;
		} else if(angle >= 22.5 and angle < 37.5) {
			image_index = 10;
		} else if(angle >= 37.5 and angle < 52.5) {
			image_index = 9;
		} else if(angle >= 52.5 and angle < 67.5) {
			image_index = 8;
		} else if(angle >= 67.5 and angle < 82.5) {
			image_index = 7;
		} else if(angle >= 82.5 and angle < 97.5) {
			image_index = 6;
		} else if(angle >= 97.5 and angle < 112.5) {
			image_index = 5;
		} else if(angle >= 112.5 and angle < 127.5) {
			image_index = 4;
		} else if(angle >= 127.5 and angle < 142.5) {
			image_index = 3;
		} else if(angle >= 142.5 and angle < 157.5) {
			image_index = 2;
		} else if(angle >= 157.5 and angle < 172.5) {
			image_index = 1;
		} else if(angle >= 172.5 and angle < 180) {
			image_index = 0;
		}
	} else if(angle >= 180 and angle < 360) {
		image_yscale = -1;
		if(angle >= 180 and angle < 187.5) {
			image_index = 0;
		} else if(angle >= 187.5 and angle < 202.5) {
			image_index = 1;
		} else if(angle >= 202.5 and angle < 217.5) {
			image_index = 2;
		} else if(angle >= 217.5 and angle < 232.5) {
			image_index = 3;
		} else if(angle >= 232.5 and angle < 247.5) {
			image_index = 4;
		} else if(angle >= 247.5 and angle < 262.5) {
			image_index = 5;
		} else if(angle >= 262.5 and angle < 277.5) {
			image_index = 6;
		}  else if(angle >= 277.5 and angle < 292.5) {
			image_index = 7;
		}  else if(angle >= 292.5 and angle < 307.5) {
			image_index = 8;
		}  else if(angle >= 307.5 and angle < 322.5) {
			image_index = 9;
		}  else if(angle >= 322.5 and angle < 337.5) {
			image_index = 10;
		}  else if(angle >= 337.5 and angle < 352.5) {
			image_index = 11;
		}  else if(angle >= 352.5 and angle < 360) {
			image_index = 12;
		}
	}
}

/// Flies one step towards this enemy's slot. It aims again every frame, because
/// the formation keeps moving while the enemy is on its way.
function fly_home() {
	var slot = obj_formation.formation_coords[formation_slot];
	if(point_distance(x, y, slot.x_form, slot.y_form) > home_speed) {
		direction = point_direction(x, y, slot.x_form, slot.y_form);
		x += lengthdir_x(home_speed, direction);
		y += lengthdir_y(home_speed, direction);
	} else {
		x = slot.x_form;
		y = slot.y_form;
		cur_state = enemy_state.FORMATION;
		obj_formation.contents[formation_slot] = id;
		alarm_set(1, 3); //start turning upright
	}
}

/// Turns an enemy in formation one notch towards facing up
/// @return {Bool} True once it is upright
function enter_formation() {
	var to_turn = angle_difference(90, direction);
	direction += clamp(to_turn, -15, 15);
	animate_enemy(hp == max_health ? move_sprite : move_damaged_sprite);
	return abs(to_turn) <= 15;
}

/// Peels out of formation and dives
/// @param {Bool} reverse True to peel off to the right instead of the left
function dive_path_create(reverse) {
	dive_side = reverse ? -1 : 1;
	var path = dive_path_new();
	var pen = {x: x, y: y, heading: 90};
	var peel = 30;
	if(object_index == obj_butterfly) {
		peel = 29;
	} else if(object_index == obj_boss) {
		peel = 20;
	}
	flight_move(path, pen, 1.5, 8.4375 * dive_side, peel, false);
	dive_path_finish(path, pen);
}

/// Dives again from the top of the screen without going back to formation
function dive_path_again() {
	var path = dive_path_new();
	//come in heading away from the dive's side, then swing round into it
	var lean = (object_index == obj_butterfly) ? 22.5 : 29.5;
	var pen = {x: x, y: y, heading: 270 - lean * dive_side};
	if(object_index == obj_boss) {
		flight_move(path, pen, 1.5, 0.703 * dive_side, 32, false);
	} else {
		flight_move(path, pen, 1.5, 0.352 * dive_side, 40, false);
		flight_move(path, pen, 1.5, 3.516 * dive_side, object_index == obj_bee ? 24 : 21, false);
	}
	dive_path_finish(path, pen);
}

/// Starts an empty dive path at the enemy's position
function dive_path_new() {
	var path = path_add();
	path_set_kind(path, 0);
	path_set_closed(path, false);
	path_add_point(path, x, y, 100);
	return path;
}

/// Adds the main part of the dive, which is different for each kind of enemy,
/// then starts it
function dive_path_finish(path, pen) {
	var side = dive_side;
	var spd = 1.5;
	switch(object_index) {
		case obj_bee:
			flight_move(path, pen, spd, 0, 52, false);
			flight_move(path, pen, spd, -1.758 * side, 38, false);
			//straight down to just above the player
			while(pen.y < 230) {
				flight_step(path, pen, spd, 0, false);
			}
			//swing around underneath
			flight_move(path, pen, spd, -2.109 * side, 60, false);
			flight_move(path, pen, spd, -2.8125 * side, 16, false);
			if(obj_game.frenzy) {
				//keep turning and drop off the bottom
				flight_move(path, pen, spd, -2.109 * side, 92, false);
				flight_off_bottom(path, pen, spd);
			} else {
				//climb back up
				flight_move(path, pen, spd, 0, 64, false);
			}
			break;
		case obj_butterfly:
			flight_move(path, pen, spd, 0, 40, false);
			//the further the player is behind it, the longer it keeps turning
			var ahead = (obj_player.x - pen.x) * side;
			var swing = [65, 61, 56, 52, 42, 40, 38, 36];
			flight_move(path, pen, spd, -2.109 * side, swing[clamp(floor((ahead + 96) / 24), 0, 7)], false);
			//weave on the way down
			flight_move(path, pen, spd, 1.406 * side, 48, false);
			flight_move(path, pen, spd, -1.406 * side, 48, false);
			flight_off_bottom(path, pen, spd);
			break;
		default: //boss
			flight_move(path, pen, spd, 1.055 * side, 42, false);
			flight_move(path, pen, spd, 5.625 * side, 64, false); //one full loop
			flight_move(path, pen, spd, 0.352 * side, 32, false);
			flight_move(path, pen, spd, -0.703 * side, 113, false);
			flight_off_bottom(path, pen, spd);
	}
	
	alarm_set(1, -1); //stop turning upright
	alarm_set(2, 30);
	alarm_set(4, 50);
	cur_path = path;
	owns_path = true;
	home_speed = 1.7;
	obj_formation.contents[formation_slot] = noone;
	path_start(path, 3, path_action_stop, true);	
}

/// Carries on in a straight line until below the bottom of the screen
function flight_off_bottom(path, pen, spd) {
	repeat(300) {
		if(pen.y > room_height + 12) {
			break;
		}
		flight_step(path, pen, spd, 0, false);
	}
}

/// Runs once per frame from obj_game. Each kind of enemy has its own launch timer,
/// but nothing launches while too many are already out of formation.
function update_attacks() {
	stage_frames++;
	
	var alive = 0;
	var flying = 0;
	with(obj_enemy) {
		if(hp > 0) {
			alive++;
			if(cur_state != enemy_state.FORMATION) {
				flying++;
			}
		}
	}
	frenzy = !game_over && attacking && alive <= attack.frenzy_at;
	
	if(!attacking || game_over || obj_player.cur_state != player_state.ALIVE ||
		stage_frames % 16 != 0) {
		exit;
	}
	
	//how far the stage has gone on: under 40 seconds, under 60, or longer
	var phase = 0;
	if(stage_frames > 3840) {
		phase = 2;
	} else if(stage_frames > 2560) {
		phase = 1;
	}
	
	//bosses first, then butterflies, then bees; only one can launch per tick
	var order = [obj_boss, obj_butterfly, obj_bee];
	var delays = [
		attack.boss_delay[min(alive div 10, 4)],
		attack.butterfly_delay[phase],
		attack.bee_delay[phase]
	];
	for(var i = 0; i < 3; i++) {
		launch_timers[i]--;
		if(launch_timers[i] <= 0) {
			if(flying >= attack.max_divers) {
				launch_timers[i] = 1; //try again next tick
			} else {
				launch_timers[i] = frenzy ? 2 : delays[i];
				launch_diver(order[i]);
			}
			exit;
		}
	}
}

/// Sends the first enemy of this kind that is ready, working from the outside
/// of the formation inwards
function launch_diver(kind) {
	var slots;
	switch(kind) {
		case obj_bee:
			slots = [30, 39, 40, 49, 31, 38, 41, 48, 32, 37, 42, 47, 33, 36, 43, 46, 34, 35, 44, 45];
			break;
		case obj_butterfly:
			slots = [11, 18, 21, 28, 12, 17, 22, 27, 13, 16, 23, 26, 14, 15, 24, 25];
			break;
		default:
			slots = [3, 6, 4, 5];
	}
	for(var i = 0; i < array_length(slots); i++) {
		var enemy = obj_formation.contents[slots[i]];
		if(enemy != noone && enemy.cur_state == enemy_state.FORMATION &&
			enemy.hp > 0 && enemy.alarm[1] <= 0) {
			enemy.cur_state = enemy_state.START_DIVE;
			exit;
		}
	}
}
