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
	boss, 
	thief, 
	magician
}

enum MODS{
	none, 
	wavy, 
	fast, 
	rockets, 
	wide, 
	bouncy, 
	curving
}

const MOD_NAMES = ["", "WAVY ROUNDS", "HOT ROUNDS", "ROCKET ROUNDS", "WIDE ROUNDS", "BOUNCING ROUNDS", "CURVING ROUNDS"]

# The four bosses, indexed by EnemyData.boss_type.
const BOSS_NAMES = ["THE BOSS", "THE CLOCKMAKER", "THE DEMOLITIONIST", "THE WARDEN"]
