/// @description Insert description here
// You can write your code in this editor
if(cur_state == player_state.DYING) {
	sprite_index = spr_player_ship;
	if(!INFINITE_LIVES) {
		lives--;
	}
	if(lives > 0) {
		//respawn at the starting position
		x = xstart;
		y = ystart;
		cur_state = player_state.ALIVE;
	} else {
		//hide rather than destroy, because enemies still aim at obj_player
		cur_state = player_state.DEAD;
		visible = false;
		obj_game.game_over = true;
		save_high_score();
	}
}









