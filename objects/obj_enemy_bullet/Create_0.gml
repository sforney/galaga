/// @description Fall towards the player
//like the arcade, it falls at a steady speed and can only drift sideways so much
vspeed = 2.5;
hspeed = clamp(2.5 * (obj_player.x - x) / max(1, obj_player.y - y), -1.5, 1.5);
