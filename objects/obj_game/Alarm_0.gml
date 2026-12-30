/// @description Launch the next wave
//wait until the last wave has finished flying in
//or until the player has a ship again
var arriving = instance_exists(obj_wave_spawner) || player_is_restarting() ||
	(!is_undefined(loose_ship) && loose_ship.returning);
with(obj_enemy) {
	if(hp > 0 && (cur_state == enemy_state.FLYIN ||
		cur_state == enemy_state.FORMATION_TRANSITION)) {
		arriving = true;
	}
}

if(arriving) {
	alarm_set(0, 16);
} else if(wave_pattern < 5) {
	spawn_stage_wave(stage, wave_pattern);
	if(wave_pattern == 4 && stray_ship && !challenge) {
		bring_back_ship();
	}
	wave_pattern++;
	alarm_set(0, 16);
} else {
	waves_done = true;
	if(!challenge) {
		//everyone is here, so start the attacks (see update_attacks)
		attacking = true;
		lock_formation();
	}
}
