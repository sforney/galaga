/// @description Pause or carry on
if(game_over || title) {
	exit;
}
isPaused = !isPaused;
if(isPaused) {
	saved_alarm = alarm[0];
	alarm[0] = -1;
	instance_deactivate_all(true);
	audio_pause_all();
} else {
	alarm[0] = saved_alarm;
	instance_activate_all();
	audio_resume_all();
}
