/// @description Fire
//Classic Galaga only allows 2 bullets on the screen at once, or 2 pairs with two ships
if(cur_state == player_state.ALIVE && instance_number(obj_bullet) < (dual ? 3 : 2)) {
	instance_create_layer(x, y - 4, "Instances", obj_bullet);
	if(dual) {
		instance_create_layer(x + 16, y - 4, "Instances", obj_bullet);
	}
}
