//Testing switch: while true, dying costs no lives and the game never ends.
//Set to false to play with real lives and game over.
#macro INFINITE_LIVES true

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
	ALIVE, DYING, DEAD
}