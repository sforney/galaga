/// @description Insert description here
// You can write your code in this editor
enemies = array_create(50, -1);
butterfly_slots = [14, 15, 24, 25, 13, 23, 16, 26, 12, 22, 17, 27, 11, 21, 18, 28, 10, 20, 19, 29];
bee_slots = [34, 35, 44, 45, 33, 43, 36, 46, 32, 42, 37, 47, 31, 41, 38, 48, 30, 40, 39, 49];
boss_slots = [4, 5, 3, 6];
lives = 3;
points = 0;
game_over = false;
create_flights();
create_score_digits();

high_score = load_high_score();
next_extra_life = 20000;
message = []; //lines of text for the middle of the screen
message_timer = 0;
saved_alarm = -1; //the wave alarm, while the game is paused
setup_stage(1);

boss_launches = 0;
loose_ship = undefined; //a captured ship whose boss has been shot
//clips from Sound10 that are playing, or -1 (see play_clip)
beam_clip = -1;
dive_clip = -1;
special_clip = -1;
special_clip_left = 0;
dive_clip_left = 0; //frames until it has to stop
formation_clip = -1;
restart_timer = 0; //counts down to the next ship after one is lost
stray_ship = false; //true once one has got away, until it comes back
popups = []; //points shown where something was shot

//each star moves itself somewhere new when it finishes twinkling
repeat(86) {
	var star = instance_create_layer(random(room_width), random(room_height), "Instances", obj_star);
	star.image_index = random(5);
}

draw_set_font(fnt_joystix);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

//the title screen shows until the player presses Enter (see start_game)
title = true;
title_frames = 0;
with(obj_player) {
	cur_state = player_state.DEAD;
	visible = false;
}