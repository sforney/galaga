/// @description Insert description here
// You can write your code in this editor
if(cur_state == enemy_state.DEAD) {
	obj_game.enemies[formation_slot] = -1;
	instance_destroy();	
} else if(cur_state == enemy_state.FORMATION) {
	x = obj_formation.formation_coords[formation_slot].x_form;
	y = obj_formation.formation_coords[formation_slot].y_form;
	if(sprite_index == idle_sprite || sprite_index == damaged_sprite) {
		image_index = obj_formation.idle_frame;
	}
} else if(cur_state == enemy_state.FLYIN || 
	cur_state == enemy_state.DIVE ||
	cur_state == enemy_state.FORMATION_TRANSITION) {
	if(hp > 0) {
		if(cur_state == enemy_state.FORMATION_TRANSITION) {
			fly_home();
		}
		if(hp == max_health) {
			animate_enemy(move_sprite);
		} else {
			animate_enemy(move_damaged_sprite);
		}
	}
} else if(cur_state == enemy_state.START_DIVE) {
	//peel off towards the nearest side of the screen
	dive_path_create(x > room_width / 2);
	cur_state = enemy_state.DIVE;
}

