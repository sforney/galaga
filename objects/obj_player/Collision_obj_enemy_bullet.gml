/// @description Insert description here
// You can write your code in this editor
if(cur_state == player_state.ALIVE && touches_ship(other.x, other.y, x, y)) {
	instance_destroy(other);
	player_hit(false);
}









