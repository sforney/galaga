/// @description Insert description here
// You can write your code in this editor
if(isPaused) {
	exit;
}

if(title) {
	title_frames++;
	if(keyboard_check_pressed(vk_enter)) {
		start_game();
	}
	exit;
}

if(game_over && keyboard_check_pressed(vk_enter)) {
	audio_stop_all();
	room_restart();
}

update_restart();
if(wave_pattern > 0) {
	update_attacks();
	update_special();
	update_stage();
}
if(message_timer > 0) {
	message_timer--;
}
update_captured_ships();
update_popups();
update_clips();
report_slow_frame();
