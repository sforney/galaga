/// @description Insert description here
// You can write your code in this editor
//true only when cur_path was made with path_add() for this enemy
owns_path = false;
//how fast it flies to its slot, in pixels per frame
home_speed = 3;
//which way it peels off: 1 for left, -1 for right
dive_side = 1;
path_start(cur_path, 3, path_action_stop, true);



