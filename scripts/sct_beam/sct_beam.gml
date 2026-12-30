// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information

// Capturing the player's ship. The boss works through these steps in capture_step.
enum capture {
	NONE,
	PEEL_OFF,
	APPROACH,
	TURN,
	BEAM,
	PULL,
	GLOAT
}

/// Runs a boss's capture attempt once it is above the player
function update_capture() {
	switch(capture_step) {
		case capture.TURN:
			//face straight down, then switch the beam on
			var to_turn = angle_difference(270, heading);
			heading += clamp(to_turn, -3, 3);
			direction = heading;
			if(abs(to_turn) <= 3) {
				beam = instance_create_layer(x - 24, y + 8, "Instances", obj_beam);
				capture_step = capture.BEAM;
				play_beam_sound();
			}
			break;
		case capture.BEAM:
			if(!instance_exists(beam)) {
				//missed, so carry on off the bottom
				capture_step = capture.NONE;
				flight_start([[2.5, 0, lasts_until.OFF_BOTTOM]], 270, flight_side);
			} else if(beam.beam_step >= 10 && abs(obj_player.x - x) <= 20 &&
				obj_player.cur_state == player_state.ALIVE && !obj_player.dual) {
				obj_player.cur_state = player_state.CAPTURED;
				obj_player.captor = id;
				capture_step = capture.PULL;
				play_capture_sound();
			}
			break;
		case capture.PULL:
			beam.alarm[0] = 2; //keep the beam on
			if(obj_player.y <= y + 16) {
				instance_destroy(beam);
				obj_player.visible = false;
				captive = true;
				captive_x = x;
				captive_y = y + 16;
				capture_timer = 90;
				capture_step = capture.GLOAT;
				with(obj_game) {
					show_message_lines(["FIGHTER CAPTURED"], 120);
				}
			}
			break;
		case capture.GLOAT:
			capture_timer--;
			if(capture_timer <= 0) {
				stop_beam_sound();
				capture_step = capture.NONE;
				cur_state = enemy_state.FORMATION_TRANSITION;
			}
			break;
	}
}

/// Tidies up when a boss dies in the middle of a capture or while holding a ship
function release_captive() {
	if(capture_step >= capture.BEAM) {
		stop_beam_sound();
		if(instance_exists(beam)) {
			instance_destroy(beam);
		}
	}
	capture_step = capture.NONE;
	
	if(obj_player.cur_state == player_state.CAPTURED && obj_player.captor == id) {
		//shot before it got away, so the player simply gets the ship back
		captive = false;
		with(obj_player) {
			y = ystart;
			image_angle = 0;
			visible = true;
			cur_state = player_state.ALIVE;
		}
	}
	if(captive) {
		//a boss shot while diving gives the ship back; one shot in formation doesn't
		captive = false;
		obj_game.loose_ship = {
			x: captive_x,
			y: captive_y,
			angle: 0,
			rescued: cur_state != enemy_state.FORMATION,
			returning: false
		};
	}
}

/// Moves captured and freed ships. Runs once per frame from obj_game.
function update_captured_ships() {
	with(obj_enemy) {
		if(captive && hp > 0) {
			//sits above its boss in formation, and trails behind it in flight
			var to_x = x;
			var to_y = y - 16;
			if(cur_state == enemy_state.DIVE) {
				to_x = x - 16 * dcos(heading);
				to_y = y + 16 * dsin(heading);
			}
			if(abs(to_y - captive_y) > 100) {
				captive_x = to_x;
				captive_y = to_y;
			}
			captive_x += (to_x - captive_x) * 0.25;
			captive_y += (to_y - captive_y) * 0.25;
			if(ship_was_shot(captive_x, captive_y, cur_state == enemy_state.FORMATION)) {
				captive = false;
			} else {
				ship_hits_player(captive_x, captive_y);
			}
		}
	}
	
	if(is_undefined(loose_ship)) {
		exit;
	}
	var ship = loose_ship;
	if(ship.rescued) {
		if(obj_player.cur_state != player_state.ALIVE) {
			exit; //wait for the player to come back
		}
		//spin down to the player's height, then slide in alongside
		if(ship.y < obj_player.y) {
			ship.y = min(ship.y + 2, obj_player.y);
			ship.angle += 15;
		} else {
			ship.angle = 0;
			var gap = obj_player.x + 16 - ship.x;
			ship.x += clamp(gap, -3, 3);
			if(abs(gap) <= 3) {
				obj_player.dual = true;
				loose_ship = undefined;
				audio_play_sound(snd_fighter_rescued, 1, false);
			}
		}
	} else if(ship.returning) {
		update_returning_ship(ship);
	} else {
		//turned against the player: one attack, then it's away until the next stage
		ship.angle = 180;
		ship.y += 2.5;
		ship.x += clamp(obj_player.x - ship.x, -1, 1);
		ship_hits_player(ship.x, ship.y);
		if(ship.y > room_height + 12) {
			loose_ship = undefined;
			stray_ship = true;
		} else if(ship_was_shot(ship.x, ship.y)) {
			loose_ship = undefined;
		}
	}
}

/// Brings back a captured ship that got away in an earlier stage, behind the last
/// wave. Call from obj_game.
function bring_back_ship() {
	stray_ship = false;
	loose_ship = {x: 106, y: -20, angle: 180, rescued: false, returning: true, delay: 80};
}

/// Flies a returning ship up to a boss, which then holds it like any captured ship
function update_returning_ship(ship) {
	if(ship.delay > 0) {
		ship.delay--;
		exit;
	}
	//the boss that dives first, so there's a chance to rescue the ship
	var boss = noone;
	var slots = [3, 6, 4, 5];
	for(var i = 0; i < array_length(slots) && boss == noone; i++) {
		if(is_ready_to_dive(obj_formation.contents[slots[i]])) {
			boss = obj_formation.contents[slots[i]];
		}
	}
	if(boss == noone) {
		ship.returning = false; //nobody to join, so attack straight away
		exit;
	}
	var to_x = boss.x;
	var to_y = boss.y - 16;
	var gap = point_distance(ship.x, ship.y, to_x, to_y);
	if(ship_was_shot(ship.x, ship.y)) {
		loose_ship = undefined;
	} else if(gap <= 2.5) {
		boss.captive = true;
		boss.captive_x = to_x;
		boss.captive_y = to_y;
		loose_ship = undefined;
	} else {
		ship.angle = point_direction(ship.x, ship.y, to_x, to_y) - 90;
		ship.x += (to_x - ship.x) * 2.5 / gap;
		ship.y += (to_y - ship.y) * 2.5 / gap;
	}
}

/// @param {Bool} resting True if the ship is sitting in formation, where it is worth less
/// @return {Bool} True if a bullet has just destroyed the captured ship at this spot
function ship_was_shot(ship_x, ship_y, resting = false) {
	var shot = false;
	with(obj_bullet) {
		if(!shot && abs(x - ship_x) < 8 && abs(y - ship_y) < 9) {
			shot = true;
			instance_destroy();
		}
	}
	if(shot) {
		instance_create_layer(ship_x, ship_y, "Instances", obj_enemy_explosion);
		audio_play_sound(snd_explosion, 0, false);
		if(resting) {
			add_points(500);
		} else {
			add_points(1000);
			add_popup(ship_x, ship_y, "1000");
		}
	}
	return shot;
}

function ship_hits_player(ship_x, ship_y) {
	with(obj_player) {
		if(cur_state == player_state.ALIVE) {
			if(touches_ship(ship_x, ship_y, x, y)) {
				player_hit(false);
			} else if(dual && touches_ship(ship_x, ship_y, x + 16, y)) {
				player_hit(true);
			}
		}
	}
}

/// Draws captured ships in red, freed ships, and the player's second ship
function draw_extra_ships() {
	with(obj_enemy) {
		if(captive && visible) {
			draw_sprite_ext(spr_player_ship, 0, floor(captive_x), floor(captive_y),
				1, 1, cur_state == enemy_state.DIVE ? heading - 90 : 0, c_red, 1);
		}
	}
	if(!is_undefined(loose_ship)) {
		draw_sprite_ext(spr_player_ship, 0, floor(loose_ship.x), floor(loose_ship.y),
			1, 1, loose_ship.angle, loose_ship.rescued ? c_white : c_red, 1);
	}
	if(obj_player.dual && obj_player.cur_state == player_state.ALIVE) {
		draw_sprite(spr_player_ship, 0, obj_player.x + 16, obj_player.y);
	}
}
