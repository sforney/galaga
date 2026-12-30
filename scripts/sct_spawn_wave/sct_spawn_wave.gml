/// @param {Asset.GMObject} type Object of enemy to spawn
/// @param {Real} number Number of enemies to spawn
/// @param {Struct} path The entry flight the spawned enemies should take
/// @param {Real} breakaways Extra enemies that swoop at the player and leave
function spawn_wave(type, number, path, breakaways = 0) {
	var instance = instance_create_layer(0, 0, "Instances", obj_wave_spawner, 
	{number: number, path: path, spawn_obj: type, breakaways: breakaways});
}

/// @param {Asset.GMObject} type Object of enemy to spawn
/// @param {Real} number Number of enemies to spawn
/// @param {Struct} path The entry flight the spawned enemies should take
/// @param {Real} breakaways Extra enemies that swoop at the player and leave
function spawn_mixed_wave(type, number, path, breakaways = 0) {
	var instance = instance_create_layer(0, 0, "Instances", obj_wave_spawner, 
	{number: number, path: path, spawn_obj: type, mixed: true, breakaways: breakaways});
}

/// Launches one of the five waves of a stage
/// @param {Real} stage The stage number
/// @param {Real} wave Which wave, 0 to 4
function spawn_stage_wave(stage, wave) {
	if(is_challenging_stage(stage)) {
		spawn_challenge_wave(stage, wave);
		exit;
	}
	
	//the arcade cycles through three styles of entry
	var normal_stage = stage - (stage + 1) div 4; //leaves out the challenging stages
	var style = string_char_at("ABABACBACBACBACBA", (normal_stage - 1) % 17 + 1);
	var extras = count_breakaways(normal_stage, wave); //waves in pairs get half each
	//waves come from the top, left, right, top and top
	switch(style) {
		case "A": //single file
			switch(wave) {
				case 0:
					spawn_wave(obj_bee, 4, global.entry_top[1], extras / 2);
					spawn_wave(obj_butterfly, 4, global.entry_top[0], extras / 2);
					break;
				case 1:
					spawn_mixed_wave(obj_butterfly, 8, global.entry_side[0], extras);
					break;
				case 2:
					spawn_wave(obj_butterfly, 8, global.entry_side[1], extras);
					break;
				case 3:
					spawn_wave(obj_bee, 8, global.entry_top[1], extras);
					break;
				case 4:
					spawn_wave(obj_bee, 8, global.entry_top[0], extras);
					break;
			}
			break;
		case "B": //two abreast
			switch(wave) {
				case 0:
					spawn_wave(obj_bee, 4, global.entry_top_inside[1], extras / 2);
					spawn_wave(obj_butterfly, 4, global.entry_top_inside[0], extras / 2);
					break;
				case 1:
					spawn_wave(obj_boss, 4, global.entry_side_outside[0], extras / 2);
					spawn_wave(obj_butterfly, 4, global.entry_side_inside[0], extras / 2);
					break;
				case 2:
					spawn_wave(obj_butterfly, 4, global.entry_side_outside[1], extras / 2);
					spawn_wave(obj_butterfly, 4, global.entry_side_inside[1], extras / 2);
					break;
				case 3:
					spawn_wave(obj_bee, 4, global.entry_top_inside[1], extras / 2);
					spawn_wave(obj_bee, 4, global.entry_top_outside[1], extras / 2);
					break;
				case 4:
					spawn_wave(obj_bee, 4, global.entry_top_inside[0], extras / 2);
					spawn_wave(obj_bee, 4, global.entry_top_outside[0], extras / 2);
					break;
			}
			break;
		case "C": //from both sides at once
			var kinds = [obj_bee, obj_boss, obj_butterfly, obj_bee, obj_bee];
			var others = [obj_butterfly, obj_butterfly, obj_butterfly, obj_bee, obj_bee];
			var flights = (wave == 1 || wave == 2) ? global.entry_side : global.entry_top;
			spawn_wave(kinds[wave], 4, flights[0], extras / 2);
			spawn_wave(others[wave], 4, flights[1], extras / 2);
			break;
	}
}

/// How many extra enemies swoop out of a wave. They start at stage 4.
/// @param {Real} normal_stage The stage number, not counting challenging stages
/// @param {Real} wave Which wave, 0 to 4
function count_breakaways(normal_stage, wave) {
	//how many the arcade uses: 0 none, 1 a few, 2 some, 3 lots
	var amount = 3;
	if(normal_stage <= 17) {
		amount = real(string_char_at("00110122120233333", normal_stage));
	}
	switch(amount) {
		case 1:
			return (wave == 1 || wave == 2) ? 0 : 2; //only the waves from the top
		case 2:
			return 2;
		case 3:
			return 4;
	}
	return 0;
}

/// Launches one wave of a challenging stage
function spawn_challenge_wave(stage, wave) {
	var kind = (stage div 4) % 2; //two different layouts, taking turns
	var top = global.challenge_top[kind];
	var side = global.challenge_side[kind];
	switch(wave) {
		case 0:
			spawn_wave(obj_bee, 4, top[1]);
			spawn_wave(obj_butterfly, 4, top[0]);
			break;
		case 1:
			if(kind == 0) {
				spawn_mixed_wave(obj_butterfly, 8, side[0]);
			} else {
				spawn_wave(obj_boss, 4, side[0]);
				spawn_wave(obj_butterfly, 4, side[1]);
			}
			break;
		case 2:
			if(kind == 0) {
				spawn_wave(obj_butterfly, 8, side[1]);
			} else {
				spawn_wave(obj_butterfly, 4, side[0]);
				spawn_wave(obj_butterfly, 4, side[1]);
			}
			break;
		case 3:
			spawn_wave(obj_bee, 8, top[1]);
			break;
		case 4:
			spawn_wave(obj_bee, 8, top[0]);
			break;
	}
}

/// @return {Bool} True for stages 3, 7, 11 and so on
function is_challenging_stage(stage) {
	return stage % 4 == 3;
}

/// How hard a stage attacks. The delays count in ticks of 16 frames, so 15 ticks
/// is 4 seconds.
/// @param {Real} stage The stage number
/// @return {Struct} The stage's attack settings
function attack_settings(stage) {
	var level = min(6, stage div 3);
	return {
		//most enemies that can be out of formation at once, and after 30 seconds
		max_divers: min(5, 2 + stage div 6),
		max_divers_late: (stage == 1) ? 2 : min(7, 3 + stage div 9),
		//early in the stage, then after about 40 seconds, then after about 60
		bee_delay: shorten_delays([6, 5, 4], level / 2, 1),
		butterfly_delay: shorten_delays([9, 7, 5], level, 2),
		//with 0-9 enemies left, 10-19, 20-29, 30-39, and all 40
		boss_delay: shorten_delays([6, 10, 15, 15, 4], level, 4),
		//with this many enemies left, they stop going back to formation
		frenzy_at: min(11, 5 + stage div 3)
	};
}

/// @return {Array} The delays, each cut by an amount but never below the least
function shorten_delays(delays, amount, least) {
	var result = [];
	for(var i = 0; i < array_length(delays); i++) {
		array_push(result, max(least, floor(delays[i] - amount)));
	}
	return result;
}

/// Sets obj_game up for a stage. Call from obj_game.
function setup_stage(number) {
	stage = number;
	challenge = is_challenging_stage(number);
	attack = attack_settings(number);
	attacking = false; //true once every wave is in formation
	waves_done = false; //true once every wave has arrived
	frenzy = false; //true when the last few enemies attack non-stop
	stage_frames = 0;
	launch_timers = [22, 2, 2]; //boss, butterfly, bee
	clear_timer = -1; //counts down to the next stage once everything is dead
	hits = 0; //enemies shot in a challenging stage
	wave_pattern = 0;
	bee_index = 0;
	butterfly_index = 0;
	boss_index = 0;
}

/// Goes on to the next stage. Call from obj_game.
function next_stage() {
	setup_stage(stage + 1);
	with(obj_formation) {
		formation_reset();
	}
	if(challenge) {
		show_message_lines(["CHALLENGING STAGE"], 150);
		audio_play_sound(snd_challenging_stage, 1, false);
	} else {
		show_message_lines(["STAGE " + string(stage)], 120);
	}
	alarm_set(0, 150);
}

/// Checks whether the stage is over. Runs once per frame from obj_game.
function update_stage() {
	if(clear_timer > 0) {
		clear_timer--;
		if(clear_timer == 0) {
			next_stage();
		}
	} else if(waves_done && !game_over && !instance_exists(obj_enemy) &&
		is_undefined(loose_ship) &&
		obj_player.cur_state == player_state.ALIVE) {
		clear_timer = 60;
		save_high_score(); //nothing is moving now, so a pause won't show
		if(challenge) {
			show_challenge_results();
			clear_timer = 270;
		}
	}
}

function show_challenge_results() {
	if(hits == 40) {
		show_message_lines(["PERFECT!", "NUMBER OF HITS 40", "SPECIAL BONUS 10000"], 260);
		audio_play_sound(snd_challenging_stage_perfect, 1, false);
		add_points(10000);
	} else {
		show_message_lines(["NUMBER OF HITS " + string(hits), "BONUS " + string(hits * 100)], 260);
		audio_play_sound(snd_challenging_stage_over, 1, false);
		add_points(hits * 100);
	}
}

/// Shows lines of text in the middle of the screen for some frames
function show_message_lines(lines, frames) {
	message = lines;
	message_timer = frames;
}

/// Adds to the score, and gives extra lives at 20000, 70000 and every 70000 after
function add_points(amount) {
	with(obj_game) {
		points += amount;
		high_score = max(high_score, points);
		while(points >= next_extra_life) {
			lives++;
			audio_play_sound(snd_extra_life, 1, false);
			next_extra_life += (next_extra_life == 20000) ? 50000 : 70000;
		}
	}
}

function load_high_score() {
	ini_open("galaga.ini");
	var best = ini_read_real("scores", "high", 20000);
	ini_close();
	return best;
}

function save_high_score() {
	ini_open("galaga.ini");
	ini_write_real("scores", "high", obj_game.high_score);
	ini_close();
}

/// Shows some points on the screen for a second
function add_popup(px, py, text) {
	array_push(obj_game.popups, {x: px, y: py, text: text, timer: 60});
}

function update_popups() {
	for(var i = array_length(popups) - 1; i >= 0; i--) {
		popups[i].timer--;
		if(popups[i].timer <= 0) {
			array_delete(popups, i, 1);
		}
	}
}

function draw_popups() {
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	draw_set_color(c_yellow);
	for(var i = 0; i < array_length(popups); i++) {
		draw_text(popups[i].x, popups[i].y, popups[i].text);
	}
}

/// Notes any frame that took much longer than the usual 17 milliseconds
function report_slow_frame() {
	if(REPORT_SLOW_FRAMES && delta_time > 25000) {
		show_debug_message("SLOW FRAME: " + string(delta_time / 1000) + " ms, stage " +
			string(stage) + ", wave " + string(wave_pattern) + ", stage frame " +
			string(stage_frames) + ", enemies " + string(instance_number(obj_enemy)) +
			", explosions " + string(instance_number(obj_enemy_explosion)) +
			", working time " + string(1000 / max(1, fps_real)) + " ms");
	}
}

/// Leaves the title screen and starts the first stage. Call from obj_game.
function start_game() {
	title = false;
	with(obj_player) {
		cur_state = player_state.ALIVE;
		visible = true;
	}
	//plays the opening music and shows "PLAYER 1" until it finishes
	instance_create_layer(0, 0, "Instances", obj_game_start);
	alarm_set(0, 540);
}

/// Draws the title and what each enemy is worth
function draw_title() {
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	draw_set_color(c_aqua);
	draw_text_transformed(122, 72, "GALAGA", 4, 4, 0);
	
	draw_set_color(c_white);
	draw_text(116, 116, "RESTING");
	draw_text(176, 116, "FLYING");
	var wing = (title_frames div 30) % 2; //flap twice a second, like the formation
	var kinds = [spr_bee_idle, spr_butterfly_idle, spr_boss_idle];
	var resting = ["50", "80", "150"];
	var flying = ["100", "160", "400"];
	for(var i = 0; i < 3; i++) {
		var row_y = 138 + 20 * i;
		draw_sprite(kinds[i], wing, 62, row_y);
		draw_text(116, row_y, resting[i]);
		draw_text(176, row_y, flying[i]);
	}
	
	//blink the prompt
	if(title_frames % 60 < 40) {
		draw_set_color(c_yellow);
		draw_text(122, 218, "PRESS ENTER TO START");
	}
	draw_set_color(c_white);
	draw_text(122, 246, "ARROWS MOVE   SPACE FIRES");
	draw_text(122, 260, "ESC PAUSES");
}
