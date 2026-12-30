//Testing switch: while true, dying costs no lives and the game never ends.
//False is the real game, with lives and game over.
#macro INFINITE_LIVES false

//Writes a line to the Output window whenever a frame takes too long to draw
#macro REPORT_SLOW_FRAMES false

enum translate_dir {
	RIGHT, LEFT
}

enum spread_dir {
	IN, OUT
}

enum enemy_state {
	FLYIN, FORMATION, DIVE, DEAD, FORMATION_TRANSITION, START_DIVE
}

enum player_state {
	ALIVE, DYING, DEAD, CAPTURED
}