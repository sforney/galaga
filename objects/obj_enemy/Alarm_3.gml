/// @description Display score
// You can write your code in this editor
if(escorts == 0) {
	instance_create_layer(x, y, "Instances", obj_400);
} else {
	add_popup(x, y, escorts == 1 ? "800" : "1600");
}
cur_state = enemy_state.DEAD;





