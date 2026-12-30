/// @description Damage or destroy
if (hp > 0) {
	if(cur_state == enemy_state.FORMATION) {
		sprite_index = damaged_sprite;
	} else {
		sprite_index = move_damaged_sprite;
	}
	if audio_is_playing(damaged_sound) {
		audio_stop_sound(damaged_sound);
	}
	audio_play_sound(damaged_sound, 0, false);
} else {
	instance_create_layer(x, y, "Instances", obj_enemy_explosion);
	//a dead enemy must not keep turning or shooting
	alarm_set(1, -1);
	alarm_set(2, -1);
	obj_formation.contents[formation_slot] = noone;
	score_kill();
	if(special) {
		count_special_hit(x, y);
	}
	release_captive();
	count_challenge_hit(x, y);
	
	if audio_is_playing(die_sound) {
		audio_stop_sound(die_sound);
	}
	audio_play_sound(die_sound, 0, false);
	
	if(max_health > 1 && cur_state != enemy_state.FORMATION) {
		//show the points once the explosion is over
		visible = false;
		alarm_set(3, 60);
	} else {
		cur_state = enemy_state.DEAD;
	}
}




