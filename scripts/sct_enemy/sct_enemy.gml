// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information
/// @param {Asset.GMSprite} sprite The object's sprite sheet
function animate_enemy(sprite) {
	var angle = direction;
	image_speed = 0; //disable animation
	sprite_index = sprite;
	if(special) {
		//there's only one picture of a scorpion, so turn that
		image_index = 0;
		image_yscale = 1;
		image_angle = angle - 90;
		exit;
	}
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
	if(point_distance(real_x, real_y, slot.x_form, slot.y_form) > home_speed) {
		heading = point_direction(real_x, real_y, slot.x_form, slot.y_form);
		fly_forward(home_speed);
	} else {
		cur_state = enemy_state.FORMATION;
		if(special) {
			become_usual();
		}
		stay_in_slot();
		obj_formation.contents[formation_slot] = id;
		alarm_set(1, 3); //start turning upright
		escorting = false;
		escorts = 0;
		lead_side = 0;
		if(captive && obj_player.cur_state == player_state.CAPTURED && obj_player.captor == id) {
			//the captured ship is home, so the player gets the next one
			with(obj_player) {
				player_next_life();
			}
		}
	}
}

/// Moves with the formation
function stay_in_slot() {
	var slot = obj_formation.formation_coords[formation_slot];
	x = floor(slot.x_form);
	y = floor(slot.y_form);
}

/// Turns an enemy in formation one notch towards facing up
/// @return {Bool} True once it is upright
function enter_formation() {
	var to_turn = angle_difference(90, direction);
	direction += clamp(to_turn, -15, 15);
	animate_enemy(hp == max_health ? move_sprite : move_damaged_sprite);
	return abs(to_turn) <= 15;
}

/// Gets the calling enemy ready to drop bombs
/// @param {Real} bombs How many
/// @param {Real} delay Frames until the first one
function arm_bombs(bombs, delay) {
	bombs_left = bombs;
	alarm_set(2, bombs > 0 ? delay : -1);
}

/// Drops a bomb, unless the enemy is too low, there are too many bombs already or
/// there's nobody to aim at. Either way, that's one fewer left to drop.
function drop_bomb() {
	if(hp > 0 && cur_state != enemy_state.FORMATION && y <= 170 &&
		obj_player.cur_state == player_state.ALIVE && instance_number(obj_enemy_bullet) < 8) {
		instance_create_layer(x, y, "Instances", obj_enemy_bullet);
	}
	bombs_left--;
	if(bombs_left > 0) {
		alarm_set(2, 20);
	}
}

/// How many bombs a diving enemy drops: more in later stages, and more as the
/// stage empties out
function dive_bombs() {
	//with 0-9 enemies left, 10-19, 20-29, 30-39, and all 40
	var amounts = [
		[2, 2, 1, 1, 2],
		[2, 2, 2, 1, 3],
		[3, 2, 2, 1, 3],
		[3, 2, 2, 2, 3],
		[3, 3, 2, 2, 4],
		[4, 3, 2, 2, 4],
		[4, 3, 3, 2, 4]
	];
	var row = amounts[obj_game.attack.bomb_level];
	return row[min(obj_game.enemies_left div 10, 4)];
}

/// Peels out of formation and dives
function dive_start() {
	//towards the nearest side of the screen, unless following a boss
	var side = lead_side;
	if(side == 0) {
		side = (x > room_width / 2) ? -1 : 1;
	}
	var moves = global.boss_dive; //butterflies following a boss fly this too
	if(capture_step == capture.PEEL_OFF) {
		moves = [[1.5, 8.4375, 20]];
	} else if(special) {
		moves = global.special_dives[(obj_game.stage div 4) % 3];
	} else if(object_index == obj_bee) {
		moves = global.bee_dive;
	} else if(object_index == obj_butterfly && !escorting) {
		moves = global.butterfly_dive;
	}
	flight_start(moves, 90, side);
	home_speed = 1.5;
	climbing = false;
	flying_fast = false;
	fast_dives = 0;
	obj_formation.contents[formation_slot] = noone;
	alarm_set(1, -1); //stop turning upright
	if(capture_step == capture.NONE) {
		arm_bombs(dive_bombs(), 30);
	}
}

/// @return {Bool} True for bees, and for anything while it's a scorpion
function flies_like_bee() {
	return special || object_index == obj_bee;
}

/// Dives again from the top of the screen without going back to formation
function dive_again() {
	escorting = false;
	escorts = 0;
	//come in heading away from the dive's side, then swing round into it
	var moves = global.boss_again;
	var lean = 29.5;
	flying_fast = obj_game.stage >= 12;
	if(flies_like_bee()) {
		moves = flying_fast ? global.bee_again_fast : global.bee_again;
	} else if(object_index == obj_butterfly) {
		moves = global.butterfly_again;
		lean = 22.5;
		if(flying_fast) {
			//two fast dives, then a slow one
			var turn = fast_dives % 3;
			if(turn < 2) {
				moves = global.butterfly_again_fast[turn];
				lean = (turn == 0) ? 0 : 22.5;
			}
		}
	} else if(flying_fast) {
		moves = global.boss_again_fast;
	}
	if(flying_fast && object_index != obj_butterfly) {
		lean = 22.5;
	}
	fast_dives++;
	flight_start(moves, 270 - lean * flight_side, flight_side);
	play_dive_sound();
	arm_bombs(dive_bombs(), 30);
}

/// Scores a kill. Enemies are worth more when they're not sitting in formation.
function score_kill() {
	if(special) {
		add_points(160);
		exit;
	}
	var resting = cur_state == enemy_state.FORMATION;
	switch(object_index) {
		case obj_bee:
			add_points(resting ? 50 : 100);
			break;
		case obj_butterfly:
			add_points(resting ? 80 : 160);
			break;
		case obj_boss:
			//worth more if it brought escorts
			var values = [400, 800, 1600];
			add_points(resting ? 150 : values[escorts]);
			break;
	}
}

/// Decides what to do when an entry flight or part of a dive finishes
function flight_finished() {
	if(obj_game.challenge || breaking_away) {
		cur_state = enemy_state.DEAD; //flew away
		exit;
	}
	if(capture_step == capture.PEEL_OFF) {
		//head for a spot above the player
		var target_x = clamp(obj_player.x, 30, room_width - 30);
		flight_start([[1.5, 0, lasts_until.IN_BEAM_RANGE]],
			point_direction(real_x, real_y, target_x, 178), flight_side);
		capture_step = capture.APPROACH;
		exit;
	}
	if(capture_step == capture.APPROACH) {
		capture_step = capture.TURN;
		exit;
	}
	if(cur_state == enemy_state.DIVE) {
		if(y > room_height) {
			//went off the bottom, so come back in at the top above its own column
			x = floor(obj_formation.formation_coords[formation_slot].x_form);
			y = -10;
			real_x = x;
			real_y = y;
			if(obj_game.frenzy) {
				dive_again();
				exit;
			}
		} else if(flies_like_bee() && !climbing) {
			//a bee underneath the player climbs home, unless it's in a frenzy
			climbing = !obj_game.frenzy;
			var next = global.bee_climb;
			if(!climbing) {
				next = flying_fast ? global.bee_leave_fast : global.bee_leave;
			}
			flight_start(next, heading, flight_side);
			exit;
		}
	}
	cur_state = enemy_state.FORMATION_TRANSITION;
}

/// Runs once per frame from obj_game. Each kind of enemy has its own launch timer,
/// but nothing launches while too many are already out of formation.
function update_attacks() {
	stage_frames++;
	
	var alive = 0;
	var flying = 0;
	with(obj_enemy) {
		if(hp > 0 && !breaking_away) {
			alive++;
			if(cur_state != enemy_state.FORMATION) {
				flying++;
			}
		}
	}
	enemies_left = alive;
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
			if(flying >= (stage_frames > 1920 ? attack.max_divers_late : attack.max_divers)) {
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
		if(is_ready_to_dive(enemy)) {
			enemy.cur_state = enemy_state.START_DIVE;
			play_dive_sound();
			if(kind == obj_boss) {
				brief_boss(enemy);
			}
			exit;
		}
	}
}

/// @return {Bool} True for a living enemy that is settled in formation
function is_ready_to_dive(enemy) {
	return enemy != noone && enemy.cur_state == enemy_state.FORMATION &&
		enemy.hp > 0 && enemy.alarm[1] <= 0 && enemy != obj_game.flasher;
}

/// Decides how a boss attacks: every other one tries to capture the player's ship,
/// and the rest bring up to two butterflies from the row below
function brief_boss(boss) {
	boss_launches++;
	if(boss_launches % 2 == 0 && can_capture()) {
		boss.capture_step = capture.PEEL_OFF;
		exit;
	}
	
	var side = (boss.x > room_width / 2) ? -1 : 1;
	var found = 0;
	for(var column = boss.formation_slot - 1; column <= boss.formation_slot + 1; column++) {
		var butterfly = obj_formation.contents[10 + column];
		if(found < 2 && is_ready_to_dive(butterfly)) {
			butterfly.escorting = true;
			butterfly.lead_side = side;
			butterfly.cur_state = enemy_state.START_DIVE;
			found++;
		}
	}
	boss.lead_side = side;
	boss.escorts = found;
}

/// @return {Bool} True unless a ship is already captured or being captured
function can_capture() {
	if(obj_player.dual || !is_undefined(loose_ship) || stray_ship) {
		return false;
	}
	var possible = true;
	with(obj_enemy) {
		if(captive || capture_step != capture.NONE) {
			possible = false;
		}
	}
	return possible;
}

/// Scorpions. Once in each stage from stage 4, when fewer than ten enemies are left,
/// one starts flashing. If it isn't shot in time it turns into three scorpions. Runs
/// once per frame from obj_game.
function update_special() {
	if(special_timer < 0 || !attacking || challenge || stage < 4 || game_over) {
		exit;
	}
	if(special_timer == 0) {
		if(enemies_left > 0 && enemies_left < 10) {
			var found = find_flasher();
			if(found != noone) {
				flasher = found;
				special_timer = 63;
				play_special_sound();
			}
		}
		exit;
	}
	
	var ready = false;
	if(instance_exists(flasher)) {
		ready = flasher.hp > 0 && flasher.cur_state == enemy_state.FORMATION;
	}
	if(!ready) {
		special_timer = -1; //shot in time
		flasher = noone;
		stop_special_sound();
		exit;
	}
	special_timer--;
	flasher.image_blend = ((special_timer div 16) % 2 == 0) ? c_red : c_white;
	if(special_timer == 0) {
		stop_special_sound();
		if(obj_player.cur_state != player_state.ALIVE) {
			special_timer = 31; //wait for the player to come back
			exit;
		}
		with(flasher) {
			become_special();
			cur_state = enemy_state.START_DIVE;
		}
		play_dive_sound();
		flasher = noone;
		special_timer = -1;
		specials_left = 3;
	}
}

/// @return {Id.Instance} A bee sitting in formation, or else a butterfly, or noone
function find_flasher() {
	for(var i = 49; i >= 10; i--) {
		if(is_ready_to_dive(obj_formation.contents[i])) {
			return obj_formation.contents[i];
		}
	}
	return noone;
}

/// Turns the calling enemy into a scorpion
function become_special() {
	special = true;
	usual_sprites = [idle_sprite, move_sprite, hit_sprite, move_hit_sprite];
	idle_sprite = spr_scorpion_idle;
	move_sprite = spr_scorpion_idle;
	hit_sprite = spr_scorpion_idle;
	move_hit_sprite = spr_scorpion_idle;
	sprite_index = spr_scorpion_idle;
	image_blend = c_white;
}

/// Turns a scorpion that made it home back into what it was
function become_usual() {
	special = false;
	idle_sprite = usual_sprites[0];
	move_sprite = usual_sprites[1];
	hit_sprite = usual_sprites[2];
	move_hit_sprite = usual_sprites[3];
	image_angle = 0;
}

/// Sends another scorpion out of the calling one. It flies away at the end.
/// @param {Array} moves The follower's own flight
function spawn_follower(moves) {
	var start = {x: real_x, y: real_y, heading: heading, side: flight_side,
		moves: moves, leaving: moves, fast: moves};
	var bombs = bombs_left;
	var delay = max(1, alarm[2]);
	var follower = instance_create_layer(real_x, real_y, "Instances", object_index,
		{cur_path: start, formation_slot: 0, breaking_away: true, bombs_left: 0});
	with(follower) {
		become_special();
		arm_bombs(bombs, delay);
	}
}

/// Gives a bonus for shooting all three scorpions
function count_special_hit(px, py) {
	with(obj_game) {
		specials_left--;
		if(specials_left == 0) {
			var bonuses = [3000, 1000, 2000]; //in the same order as special_dives
			var bonus = bonuses[(stage div 4) % 3];
			add_points(bonus);
			add_popup(px, py - 12, string(bonus));
		}
	}
}
