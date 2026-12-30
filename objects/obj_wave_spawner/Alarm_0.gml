/// @description Spawn the next enemy in the wave
if(irandom(number + breakaways - 1) < breakaways) {
	//an extra, somewhere among the others
	spawn_breakaway(spawn_obj);
	breakaways--;
} else {
	if(mixed && number % 2 == 1) {
		spawn_enemy(obj_boss);
	} else {
		spawn_enemy(spawn_obj);
	}
	number--;
}

if(number + breakaways == 0) {
	instance_destroy();
} else {
	alarm_set(0, 8);
}
