/// @description Insert description here
// You can write your code in this editor
if(hp > 0) {
	hp--;
	if(cur_state == enemy_state.FLYIN || 
		cur_state == enemy_state.DIVE ||
		cur_state == enemy_state.FORMATION_TRANSITION) {
		sprite_index = move_hit_sprite;
	} else {
		sprite_index = hit_sprite;
	}
	instance_destroy(other);
	alarm_set(0, 4);
}





