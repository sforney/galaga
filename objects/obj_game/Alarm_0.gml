/// @description Spawn Attack Wave
// You can write your code in this editor

if(instance_exists(obj_wave_spawner)) {
	instance_destroy(obj_wave_spawner);
}
switch(wave_pattern) {
	case 0:
		spawn_wave(obj_bee, 4, global.flight_top_right);
		spawn_wave(obj_butterfly, 4, global.flight_top_left);
		wave_pattern++;
		break;
	case 1:
		spawn_mixed_wave(obj_butterfly, 8, global.flight_left_side);
		wave_pattern++;
		break;
	case 2:
		spawn_wave(obj_butterfly, 8, global.flight_right_side);
		wave_pattern++;
		break;
	case 3:
		spawn_wave(obj_bee, 8, global.flight_top_right);
		wave_pattern++;
		break;
	case 4:
		spawn_wave(obj_bee, 8, global.flight_top_left);
		wave_pattern++;
		break;
	case 5:
		//everyone has arrived, so start the attacks (see update_attacks)
		attacking = true;
		lock_formation();
		wave_pattern++;
		break;
	default:
}
if(!attacking) {
	alarm_set(0, 210);
}
