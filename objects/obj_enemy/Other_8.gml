/// @description End of an entry flight or dive: head for the formation
release_path();
if(cur_state == enemy_state.DIVE && y > room_height) {
	//went off the bottom, so come back in at the top above its own column
	x = obj_formation.formation_coords[formation_slot].x_form;
	y = -10;
	if(obj_game.frenzy) {
		dive_path_again();
		exit;
	}
}
cur_state = enemy_state.FORMATION_TRANSITION;
