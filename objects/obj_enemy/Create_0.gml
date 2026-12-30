/// @description Insert description here
// You can write your code in this editor
//how fast it flies to its slot, in pixels per frame
home_speed = 2.5;
climbing = false;
flying_fast = false; //true in one of the faster dives
fast_dives = 0; //how many times it has dived without going home
special = false; //true while it's a scorpion (see become_special)
//bosses: capturing the player's ship (see sct_beam)
capture_step = capture.NONE;
capture_timer = 0;
beam = noone;
captive = false;
captive_x = 0;
captive_y = 0;
//bosses diving with butterflies
escorts = 0; //how many butterflies are following this boss
escorting = false; //true for a butterfly following a boss
lead_side = 0; //which way to peel off when following, or 0 to choose
//cur_path is one of the entry flights from create_flights()
x = cur_path.x;
y = cur_path.y;
//bombs on the way in: soon for enemies from the top, later for those from the sides
arm_bombs(bombs_left, (cur_path.y < 0) ? 8 : 72);
var entry = cur_path.moves;
if(breaking_away) {
	entry = cur_path.leaving;
} else if(has_fast_entries(obj_game.stage)) {
	entry = cur_path.fast;
	home_speed = 4;
}
flight_start(entry, cur_path.heading, cur_path.side);



