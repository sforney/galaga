/// @description Insert description here
// You can write your code in this editor
//how fast it flies to its slot, in pixels per frame
home_speed = 2.5;
climbing = false;
//cur_path is one of the entry flights from create_flights()
x = cur_path.x;
y = cur_path.y;
flight_start(cur_path.moves, cur_path.heading, cur_path.side);



