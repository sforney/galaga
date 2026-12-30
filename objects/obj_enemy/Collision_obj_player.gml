/// @description Insert description here
// You can write your code in this editor
if(hp > 0 && obj_player.cur_state == player_state.ALIVE &&
	touches_ship(x, y, obj_player.x, obj_player.y)) {
	hp = 0;
	if(cur_state == enemy_state.FLYIN || 
		cur_state == enemy_state.DIVE ||
		cur_state == enemy_state.FORMATION_TRANSITION) {
		sprite_index = move_hit_sprite;
	} else {
		sprite_index = hit_sprite;
	}
	alarm_set(0, 4);
	//handled here so the result doesn't depend on which object's event runs first
	with(obj_player) {
		player_hit(false);
	}
}









