/// Launches a line of enemies that are all the same
/// @param {Asset.GMObject} type Object of enemy to spawn
/// @param {Real} number Number of enemies to spawn
/// @param {Struct} path The entry flight the spawned enemies should take
/// @param {Real} breakaways Extra enemies that swoop at the player and leave
function spawn_wave(type, number, path, breakaways = 0) {
	spawn_two_kinds(type, type, number, path, path, breakaways);
}

/// Launches a line of enemies with every second one a boss
function spawn_mixed_wave(type, number, path, breakaways = 0) {
	spawn_two_kinds(type, obj_boss, number, path, path, breakaways);
}

/// Launches a line of enemies that takes turns between two kinds and two flights
function spawn_two_kinds(first, second, number, first_path, second_path, breakaways = 0) {
	instance_create_layer(0, 0, "Instances", obj_wave_spawner, {
		number: number, path: first_path, spawn_obj: first,
		second_path: second_path, second_obj: second, breakaways: breakaways
	});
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
	var normal_stage = count_normal_stages(stage);
	var style = string_char_at("ABABACBACBACBACBA", normal_stage);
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

/// Numbers the stages leaving out the challenging ones. Like the arcade, the last
/// three kinds of stage repeat forever once they've all been seen.
/// @return {Real} 1 to 17
function count_normal_stages(stage) {
	var normal_stage = stage - (stage + 1) div 4;
	if(normal_stage > 17) {
		normal_stage = 15 + (normal_stage - 15) % 3;
	}
	return normal_stage;
}

/// From stage 8, enemies finish flying in with a tighter turn and race to their places
function has_fast_entries(stage) {
	return stage >= 8 && stage != 14 && !is_challenging_stage(stage);
}

/// How many bombs an enemy drops while flying in, if it's one that drops them
function entry_bombs(stage) {
	if(is_challenging_stage(stage)) {
		return 0;
	}
	return real(string_char_at("01110111110111222", count_normal_stages(stage)));
}

/// How many extra enemies swoop out of a wave. They start at stage 4.
/// @param {Real} normal_stage The stage number, not counting challenging stages
/// @param {Real} wave Which wave, 0 to 4
function count_breakaways(normal_stage, wave) {
	//how many the arcade uses: 0 none, 1 a few, 2 some, 3 lots
	var amount = real(string_char_at("00110122120233333", normal_stage));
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
	obj_game.wave_hits = 0;
	var firsts = [obj_butterfly, obj_boss, obj_butterfly, obj_bee, obj_bee];
	var seconds = [obj_bee, obj_butterfly, obj_butterfly, obj_bee, obj_bee];
	var layout = global.challenge_layouts[(stage div 4) % 8];
	var plan = layout[wave];
	if(plan[2]) {
		spawn_wave(firsts[wave], 4, plan[0]);
		spawn_wave(seconds[wave], 4, plan[1]);
	} else {
		spawn_two_kinds(firsts[wave], seconds[wave], 8, plan[0], plan[1]);
	}
}

/// Counts a hit in a challenging stage, with a bonus for shooting a whole wave
function count_challenge_hit(px, py) {
	with(obj_game) {
		hits++;
		wave_hits++;
		if(challenge && wave_hits == 8) {
			var bonuses = [1000, 1500, 2000, 3000];
			var bonus = bonuses[min(3, stage div 8)];
			add_points(bonus);
			add_popup(px, py - 12, string(bonus));
		}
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
		frenzy_at: min(11, 5 + stage div 3),
		//picks the row of dive_bombs() to use
		bomb_level: (stage > 26) ? 6 : real(string_char_at("00011002220231033304450566", stage))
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
	wave_hits = 0; //and in its current wave
	enemies_left = 0;
	special_timer = 0; //counts down while an enemy flashes; -1 once that's over
	flasher = noone; //the enemy that is about to turn into scorpions
	specials_left = 0; //scorpions still to shoot for the bonus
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
			play_extra_life_sound();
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
	for(var i = 0; i < array_length(popups); i++) {
		draw_score(popups[i].x, popups[i].y, popups[i].text);
	}
}

/// Makes the shapes of the digits used in scores: seven rows each, 1 where it's lit.
/// They match spr_400.
function create_score_digits() {
	global.score_digits = [
		["0110", "1001", "1001", "1001", "1001", "1001", "0110"], //0
		["010", "110", "010", "010", "010", "010", "111"],
		["0110", "1001", "0001", "0010", "0100", "1000", "1111"],
		["1110", "0001", "0001", "0110", "0001", "0001", "1110"],
		["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
		["1111", "1000", "1110", "0001", "0001", "1001", "0110"], //5
		["0110", "1000", "1000", "1110", "1001", "1001", "0110"],
		["1111", "0001", "0001", "0010", "0010", "0100", "0100"],
		["0110", "1001", "1001", "0110", "1001", "1001", "0110"],
		["0110", "1001", "1001", "0111", "0001", "0001", "0110"]
	];
}

/// Draws a score in small digits, centered on a spot
/// @param {String} text The number to draw
function draw_score(px, py, text) {
	var shapes = [];
	var width = -1; //there's a gap of one pixel between digits
	for(var i = 1; i <= string_length(text); i++) {
		var shape = global.score_digits[real(string_char_at(text, i))];
		array_push(shapes, shape);
		width += string_length(shape[0]) + 1;
	}
	
	var color = (real(text) >= 1600) ? c_yellow : c_aqua;
	var left = floor(px) - width div 2;
	var top = floor(py) - 3;
	for(var i = 0; i < array_length(shapes); i++) {
		var shape = shapes[i];
		var columns = string_length(shape[0]);
		for(var row = 0; row < 7; row++) {
			for(var column = 0; column < columns; column++) {
				if(string_char_at(shape[row], column + 1) == "1") {
					//one white pixel of the player's ship, colored in
					draw_sprite_part_ext(spr_player_ship, 0, 7, 0, 1, 1,
						left + column, top + row, 1, 1, color, 1);
				}
			}
		}
		left += columns + 1;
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

// Sound10 is a recording of the arcade's sounds, one after another. Each clip below
// starts part of the way through it, and has to be stopped before the next sound.

/// @param {Real} from Where the clip starts, in seconds
/// @param {Real} volume 0 to 1
/// @return {Id.Sound} The playing clip
function play_clip(from, volume) {
	return audio_play_sound(Sound10, 1, false, volume, from);
}

function stop_clip(clip) {
	if(clip != -1 && audio_is_playing(clip)) {
		audio_stop_sound(clip);
	}
}

/// The tractor beam: 13.74 to 18.74 seconds, a little longer than our beam lasts
function play_beam_sound() {
	stop_clip(obj_game.beam_clip);
	obj_game.beam_clip = play_clip(13.74, 0.5);
}

/// The beam pulling in a ship: 22.34 to 25.47 seconds
function play_capture_sound() {
	stop_clip(obj_game.beam_clip);
	obj_game.beam_clip = play_clip(22.34, 0.5);
}

function stop_beam_sound() {
	stop_clip(obj_game.beam_clip);
	obj_game.beam_clip = -1;
}

/// The jingle for an extra life (see ARCADE_JINGLES)
function play_extra_life_sound() {
	if(ARCADE_JINGLES) {
		audio_play_sound(snd_extra_life, 1, false);
	} else {
		play_special_sound();
	}
}

/// The jingle for an enemy that starts flashing
function play_flashing_sound() {
	if(ARCADE_JINGLES) {
		play_special_sound();
	} else {
		audio_play_sound(snd_extra_life, 1, false);
	}
}

/// The jingle at 27.04 to 27.58 seconds
function play_special_sound() {
	stop_clip(obj_game.special_clip);
	obj_game.special_clip = play_clip(27.04, 0.5);
	obj_game.special_clip_left = 60;
}

function stop_special_sound() {
	stop_clip(obj_game.special_clip);
	obj_game.special_clip = -1;
}

/// The whistle of an enemy diving: 10.14 to 12.16 seconds
function play_dive_sound() {
	with(obj_game) {
		stop_clip(dive_clip);
		dive_clip = play_clip(10.14, 0.6);
		dive_clip_left = 140;
	}
}

/// The hum of the formation, which rises and falls as it spreads out and closes up.
/// Called each time the formation changes direction.
/// @param {Bool} spreading True if it is starting to spread out
function play_formation_sound(spreading) {
	with(obj_game) {
		stop_clip(formation_clip);
		formation_clip = -1;
		if(attacking && !game_over && enemies_left > attack.frenzy_at) {
			formation_clip = play_clip(spreading ? 35 : 32.89, 0.3);
		}
	}
}

/// Stops clips that are over. Runs once per frame from obj_game.
function update_clips() {
	if(dive_clip_left > 0) {
		dive_clip_left--;
		if(dive_clip_left == 0) {
			stop_clip(dive_clip);
			dive_clip = -1;
		}
	}
	if(special_clip_left > 0) {
		special_clip_left--;
		if(special_clip_left == 0) {
			stop_special_sound();
		}
	}
	//the hum stops when the last few enemies attack non-stop
	if(formation_clip != -1 && (!attacking || frenzy || game_over)) {
		stop_clip(formation_clip);
		formation_clip = -1;
	}
}
