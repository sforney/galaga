// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information
function player_destroy(){
	cur_state = player_state.DYING;
	if !audio_is_playing(snd_player_die) {
		audio_play_sound(snd_player_die, 0, false);
	}
	sprite_index = spr_player_death;
	image_index = 0;
	image_speed = 1;
}

/// The arcade is forgiving: something only hits a ship if it gets close to the middle
/// @return {Bool} True if something at one spot hits a ship at the other
function touches_ship(thing_x, thing_y, ship_x, ship_y) {
	return abs(thing_x - ship_x) <= 6 && abs(thing_y - ship_y) <= 7;
}

/// Hits the player. With two ships, only the one that was hit is lost.
/// @param {Bool} right True if it was the right-hand ship
function player_hit(right) {
	if(!dual) {
		player_destroy();
		exit;
	}
	dual = false;
	instance_create_layer(right ? x + 16 : x, y, "Instances", obj_enemy_explosion);
	audio_play_sound(snd_explosion, 0, false);
	if(!right) {
		x += 16; //the right-hand ship carries on
	}
}

/// Uses up a life after the ship is destroyed or captured
function player_next_life() {
	sprite_index = spr_player_ship;
	image_angle = 0;
	dual = false;
	if(!INFINITE_LIVES) {
		lives--;
	}
	if(lives > 0) {
		//respawn at the starting position
		x = xstart;
		y = ystart;
		visible = true;
		cur_state = player_state.ALIVE;
	} else {
		//hide rather than destroy, because enemies still aim at obj_player
		cur_state = player_state.DEAD;
		visible = false;
		obj_game.game_over = true;
		save_high_score();
	}
}

/// Checks whether anything has hit the right-hand ship
function check_second_ship() {
	var ship_x = x + 16;
	var ship_y = y;
	var struck = false;
	with(obj_enemy_bullet) {
		if(!struck && touches_ship(x, y, ship_x, ship_y)) {
			struck = true;
			instance_destroy();
		}
	}
	with(obj_enemy) {
		if(!struck && hp > 0 && touches_ship(x, y, ship_x, ship_y)) {
			struck = true;
			hp = 0;
			sprite_index = move_hit_sprite;
			alarm_set(0, 4);
		}
	}
	if(struck) {
		player_hit(true);
	}
}
