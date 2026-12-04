extends Node

enum TURRET_MODES{
	target, 
	rotate
}

enum ENEMY_AI{
	stop, 
	patrol, 
	bounce, 
	chase
}

enum KINDS{
	guard, 
	shotgunner, 
	sniper, 
	drone, 
	shield, 
	bomber, 
	runner, 
	medic, 
	boss
}

enum MODS{
	none, 
	wavy, 
	fast, 
	rockets, 
	wide
}

const MOD_NAMES = ["", "WAVY ROUNDS", "HOT ROUNDS", "ROCKET ROUNDS", "WIDE ROUNDS"]
