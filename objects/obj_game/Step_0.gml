/// @description Insert description here
// You can write your code in this editor
if(isPaused) {
	exit;
}

if(game_over && keyboard_check_pressed(vk_enter)) {
	audio_stop_all();
	room_restart();
}

if(wave_pattern > 0) {
	update_attacks();
	update_stage();
}
if(message_timer > 0) {
	message_timer--;
}

//Add 2 new stars per tick
for(var i = 0; i < 2; i += 1) {
	instance_create_layer(random(room_width), random(room_height), "Instances", obj_star);
}
