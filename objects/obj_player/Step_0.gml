/// @description Insert description here
// You can write your code in this editor
if(cur_state == player_state.ALIVE || (cur_state == player_state.WAITING && visible)) {
	if keyboard_check(vk_left) {
		x -= 2;
	} else if keyboard_check(vk_right) {
		x += 2;
	}

	x = clamp(x, 8, room_width - (dual ? 24 : 8));
	y = clamp(y, 0, room_height); 
	if(dual) {
		check_second_ship();
	}
} else if(cur_state == player_state.CAPTURED && visible) {
	//spin up the beam to the boss
	image_angle += 15;
	x += clamp(captor.x - x, -1, 1);
	y -= 1;
}
