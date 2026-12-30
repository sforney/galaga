/// @description Spawn the next enemy in the wave
if(irandom(number + breakaways - 1) < breakaways) {
	//an extra, somewhere among the others
	spawn_breakaway(spawn_obj);
	breakaways--;
} else {
	//take turns between the two kinds, starting with the first
	if(number % 2 == 0) {
		spawn_enemy(spawn_obj, path);
	} else {
		spawn_enemy(second_obj, second_path);
	}
	number--;
}

if(number + breakaways == 0) {
	instance_destroy();
} else {
	alarm_set(0, 8);
}
