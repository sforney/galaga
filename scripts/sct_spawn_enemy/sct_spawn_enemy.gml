/// @param {Asset.GMObject} enemy The enemy to spawn
/// @param {Struct} entry The entry flight for the enemy to take
/// @return {Id.Instance} Returns the created enemy
function spawn_enemy(enemy, entry) {
	var bombs = drops_entry_bombs(enemy) ? entry_bombs(obj_game.stage) : 0;
	var slot = get_next_slot(enemy);
	var instance = instance_create_layer(x, y, "Instances", enemy,
		{cur_path : entry, formation_slot : slot, breaking_away : false, bombs_left : bombs});
	obj_game.enemies[slot] = instance;
	return instance;
}

/// The arcade always picks the same half of the enemies to drop bombs as they fly in
/// @return {Bool} True if the next enemy of this kind is one of them
function drops_entry_bombs(enemy) {
	switch(enemy) {
		case obj_bee:
			return obj_game.bee_index % 2 == 0;
		case obj_butterfly:
			//the first four are the other way round
			return obj_game.butterfly_index % 2 == (obj_game.butterfly_index < 4 ? 1 : 0);
	}
	return obj_game.boss_index % 2 == 0;
}

/// @param {Asset.GMObject} enemy_type The enemy to spawn
function get_next_slot(enemy_type) {
	var result;
	switch(enemy_type) {
		case obj_bee:
			result = obj_game.bee_slots[obj_game.bee_index];
			obj_game.bee_index++;
			if(obj_game.bee_index >= array_length(obj_game.bee_slots)) { obj_game.bee_index = 0;}
			break;
		case obj_butterfly:
			result =  obj_game.butterfly_slots[obj_game.butterfly_index];
			obj_game.butterfly_index++;
			if(obj_game.butterfly_index >= array_length(obj_game.butterfly_slots)) { obj_game.butterfly_index = 0;}
			break;
		case obj_boss:
			result =  obj_game.boss_slots[obj_game.boss_index];
			obj_game.boss_index++;
			if(obj_game.boss_index >= array_length(obj_game.boss_slots)) { obj_game.boss_index = 0;}
			break;
		default:
	}
	return result;
}

/// Spawns an extra enemy that swoops at the player and leaves instead of joining the
/// formation. Slot 0 is never used by anyone else.
function spawn_breakaway(enemy) {
	instance_create_layer(x, y, "Instances", enemy,
		{cur_path : path, formation_slot : 0, breaking_away : true, bombs_left : 0});
}
