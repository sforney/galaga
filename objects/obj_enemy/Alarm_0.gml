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
	//a dead enemy must not keep flying, rotating or shooting
	release_path();
	alarm_set(1, -1);
	alarm_set(2, -1);
	alarm_set(4, -1);
	obj_formation.contents[formation_slot] = noone;
	if(self.cur_state == enemy_state.FORMATION) {
		obj_game.points += 50;
	} else {
		obj_game.points += 100;
	}
	
	if audio_is_playing(die_sound) {
		audio_stop_sound(die_sound);
	}
	audio_play_sound(die_sound, 0, false);
	
	if(max_health > 1) {
		visible = false;
		alarm_set(3, 60);
	} else {
		cur_state = enemy_state.DEAD;
	}
}




