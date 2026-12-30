/// @description Insert description here
// You can write your code in this editor
draw_set_color(c_red) //sets the color
draw_text(25, 10, "1UP");
draw_text(120, 10, "HIGH SCORE");
draw_set_color(c_white);
draw_text(25, 20, points);
draw_text(120, 20, high_score);
if(title) {
	draw_title();
	exit;
}

for(var i = 0; i < min(lives - 1, 6); i++) {
	draw_sprite(spr_player_ship, -1, 15 + (16 * i), 280);
}

if(!isPaused) {
	draw_extra_ships();
	draw_popups();
}

//stage badges, from the right: ones, fives, then tens
var badge_x = 236;
repeat(stage % 5) {
	badge_x -= 8;
	draw_sprite(spr_stage_marker_1, -1, badge_x, 272);
}
repeat((stage % 10) div 5) {
	badge_x -= 8;
	draw_sprite(spr_stage_marker_5, -1, badge_x, 272);
}
repeat(stage div 10) {
	badge_x -= 16;
	draw_sprite(spr_stage_marker_10, -1, badge_x, 272);
}

if(message_timer > 0 || isPaused) {
	var lines = isPaused ? ["PAUSED"] : message;
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	draw_set_color(c_aqua);
	for(var i = 0; i < array_length(lines); i++) {
		draw_text(122, 140 + 16 * i, lines[i]);
	}
}

if(game_over) {
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	draw_set_color(c_red);
	draw_text(122, 140, "GAME OVER");
	draw_set_color(c_white);
	draw_text(122, 160, "PRESS ENTER");
}
