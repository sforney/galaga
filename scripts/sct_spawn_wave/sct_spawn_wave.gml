/// @param {Asset.GMObject} type Object of enemy to spawn
/// @param {Real} number Number of enemies to spawn
/// @param {Asset.GMPath} path The path the spawned enemies should take
function spawn_wave(type, number, path) {
	var instance = instance_create_layer(0, 0, "Instances", obj_wave_spawner, 
	{number: number, path: path, spawn_obj: type});
}

/// @param {Asset.GMObject} type Object of enemy to spawn
/// @param {Real} number Number of enemies to spawn
/// @param {Asset.GMPath} path The path the spawned enemies should take
function spawn_mixed_wave(type, number, path) {
	var instance = instance_create_layer(0, 0, "Instances", obj_wave_spawner, 
	{number: number, path: path, spawn_obj: type, mixed: true});
}

/// How hard the current stage attacks. The delays count in ticks of 16 frames,
/// so 15 ticks is 4 seconds.
/// @return {Struct} The stage's attack settings
function attack_settings() {
	return {
		//most enemies that can be out of formation at once
		max_divers: 2,
		//early in the stage, then after about 40 seconds, then after about 60
		bee_delay: [6, 5, 4],
		butterfly_delay: [9, 7, 5],
		//with 0-9 enemies left, 10-19, 20-29, 30-39, and all 40
		boss_delay: [6, 10, 15, 15, 4],
		//with this many enemies left, they stop going back to formation
		frenzy_at: 5
	};
}
