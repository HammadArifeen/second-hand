extends Resource
class_name EnemyData

export (Vector2) var size
export (float) var max_hp
export (int) var run_speed = 45

export (Enums.KINDS) var kind
export (Enums.ENEMY_AI) var ai

export (Enums.TURRET_MODES) var mode
export (int) var bullets_per_fire = 1
export (int) var ammo = 6
export (float) var spread_angle = 0.0
export (float) var rot_speed = 0.0
export (float) var fire_time = 0.2
export (float) var reload_time = 1.0
export (float) var bullet_speed = 80.0

var elite = false
var no_gun = false
var boss = false
var summoned = false # built by an engineer: worth no kill and takes nobody's place
var boss_type = 0 # index into Enums.BOSS_NAMES

var tier = 0 # how many smaller ones a nesting doll still holds

const knock_speed = 150
const knock_decel = 400
const shot_size_mult = 1.25


func get_power():
	var power = 0
	var bps = bullets_per_fire * ammo / (ammo * fire_time + reload_time)
	power += bps
	power += max_hp / 20.0
	if mode == Enums.TURRET_MODES.target:
		power += 2.0
	if kind == Enums.KINDS.sniper:
		power += 4.0
	if kind == Enums.KINDS.runner or kind == Enums.KINDS.shield or kind == Enums.KINDS.bomber or kind == Enums.KINDS.thief:
		power += 3.0
	
	return power

func available_kinds(score):
	var kinds = [Enums.KINDS.guard]
	if score >= 3:
		kinds.append(Enums.KINDS.drone)
	if score >= 12:
		kinds.append(Enums.KINDS.shotgunner)
	if score >= 20:
		kinds.append(Enums.KINDS.sniper)
	if score >= 8:
		kinds.append(Enums.KINDS.runner)
	if score >= 16:
		kinds.append(Enums.KINDS.shield)
	if score >= 26:
		kinds.append(Enums.KINDS.bomber)
	if score >= 32:
		kinds.append(Enums.KINDS.medic)
	if score >= 14:
		kinds.append(Enums.KINDS.thief)
	if score >= 23:
		kinds.append(Enums.KINDS.magician)
	if score >= 18:
		kinds.append(Enums.KINDS.engineer)
	if score >= 28:
		kinds.append(Enums.KINDS.agent)
	if score >= 10:
		kinds.append(Enums.KINDS.juggler)
	if score >= 15:
		kinds.append(Enums.KINDS.doll)
	if score >= 30:
		kinds.append(Enums.KINDS.captain)
	return kinds

func roll(new_kind):
	var rng = Globals.rng
	kind = new_kind
	size = Vector2(14, 14)
	bullet_speed = 80.0
	rot_speed = 0.0
	no_gun = false
	boss = false
	summoned = false
	if kind == Enums.KINDS.shield:
		ai = Enums.ENEMY_AI.patrol
		mode = Enums.TURRET_MODES.target
		max_hp = rng.randf_range(30, 40)
		run_speed = rng.randf_range(14, 22)
		bullets_per_fire = 1
		ammo = rng.randi() % 2 + 2
		spread_angle = 0.0
		fire_time = 0.5
		reload_time = rng.randf_range(1.6, 2.4)
	elif kind == Enums.KINDS.bomber:
		ai = Enums.ENEMY_AI.patrol
		mode = Enums.TURRET_MODES.target
		max_hp = rng.randf_range(25, 35)
		run_speed = rng.randf_range(10, 18)
		bullets_per_fire = 1
		ammo = 1
		spread_angle = 0.0
		fire_time = 0.5
		reload_time = rng.randf_range(2.6, 3.4)
		bullet_speed = 58.0
	elif kind == Enums.KINDS.runner:
		ai = Enums.ENEMY_AI.chase
		mode = Enums.TURRET_MODES.target
		max_hp = 10
		run_speed = rng.randf_range(54, 66)
		bullets_per_fire = 0
		ammo = 1
		fire_time = 1.0
		reload_time = 1.0
		no_gun = true
	elif kind == Enums.KINDS.thief:
		ai = Enums.ENEMY_AI.chase
		mode = Enums.TURRET_MODES.target
		max_hp = 10
		run_speed = rng.randf_range(62, 70)
		bullets_per_fire = 0
		ammo = 1
		fire_time = 1.0
		reload_time = 1.0
		no_gun = true
	elif kind == Enums.KINDS.magician:
		ai = Enums.ENEMY_AI.patrol
		mode = Enums.TURRET_MODES.target
		max_hp = rng.randf_range(20, 28)
		run_speed = rng.randf_range(12, 20)
		bullets_per_fire = rng.randi() % 3 + 3
		ammo = 2
		spread_angle = rng.randf_range(24, 34)
		fire_time = 0.45
		reload_time = rng.randf_range(2.0, 2.8)
		bullet_speed = 74.0
	elif kind == Enums.KINDS.agent:
		ai = Enums.ENEMY_AI.patrol
		mode = Enums.TURRET_MODES.target
		max_hp = rng.randf_range(24, 32)
		run_speed = rng.randf_range(24, 32)
		bullets_per_fire = 1
		ammo = rng.randi() % 2 + 2
		spread_angle = 0.0
		fire_time = 0.28
		reload_time = rng.randf_range(1.6, 2.4)
		bullet_speed = 96.0
	elif kind == Enums.KINDS.engineer:
		ai = Enums.ENEMY_AI.patrol
		mode = Enums.TURRET_MODES.target
		max_hp = rng.randf_range(24, 32)
		run_speed = rng.randf_range(22, 30)
		bullets_per_fire = 1
		ammo = 1
		spread_angle = 0.0
		fire_time = 0.4
		reload_time = rng.randf_range(2.0, 2.8)
	elif kind == Enums.KINDS.sentry:
		ai = Enums.ENEMY_AI.stop
		mode = Enums.TURRET_MODES.target
		max_hp = 15
		run_speed = 0
		bullets_per_fire = 1
		ammo = 3
		spread_angle = 0.0
		fire_time = 0.22
		reload_time = rng.randf_range(2.2, 3.0)
	elif kind == Enums.KINDS.juggler:
		ai = Enums.ENEMY_AI.patrol
		mode = Enums.TURRET_MODES.target
		max_hp = rng.randf_range(20, 28)
		run_speed = rng.randf_range(22, 32)
		bullets_per_fire = 3
		ammo = 1
		spread_angle = rng.randf_range(24, 36)
		fire_time = 0.5
		reload_time = rng.randf_range(2.5, 3.2)
		bullet_speed = 150.0
	elif kind == Enums.KINDS.captain:
		ai = Enums.ENEMY_AI.patrol
		mode = Enums.TURRET_MODES.target
		max_hp = rng.randf_range(26, 34)
		run_speed = rng.randf_range(16, 24)
		bullets_per_fire = 1
		ammo = 2
		spread_angle = 0.0
		fire_time = 0.3
		reload_time = rng.randf_range(2.0, 2.8)
	elif kind == Enums.KINDS.doll:
		nest(2)
	elif kind == Enums.KINDS.medic:
		ai = Enums.ENEMY_AI.patrol
		mode = Enums.TURRET_MODES.target
		max_hp = rng.randf_range(20, 26)
		run_speed = rng.randf_range(20, 30)
		bullets_per_fire = 1
		ammo = 1
		spread_angle = 0.0
		fire_time = 0.4
		reload_time = rng.randf_range(2.2, 3.0)
	elif kind == Enums.KINDS.boss:
		ai = Enums.ENEMY_AI.patrol
		mode = Enums.TURRET_MODES.target
		size = Vector2(24, 24)
		max_hp = 220
		run_speed = 14
		bullets_per_fire = 1
		ammo = 1
		boss = true
	elif kind == Enums.KINDS.guard:
		ai = Enums.ENEMY_AI.patrol
		mode = Enums.TURRET_MODES.target
		max_hp = rng.randf_range(20, 30)
		run_speed = rng.randf_range(18, 34)
		bullets_per_fire = rng.randi() % 2 + 1
		ammo = rng.randi() % 5 + 2
		spread_angle = rng.randf_range(15, 35)
		fire_time = rng.randf_range(0.2, 0.4)
		reload_time = rng.randf_range(0.7, 2.0)
	elif kind == Enums.KINDS.shotgunner:
		ai = Enums.ENEMY_AI.patrol
		mode = Enums.TURRET_MODES.target
		max_hp = rng.randf_range(30, 40)
		run_speed = rng.randf_range(12, 22)
		bullets_per_fire = rng.randi() % 5 + 3
		ammo = rng.randi() % 2 + 1
		spread_angle = rng.randf_range(14, 26)
		fire_time = rng.randf_range(0.35, 0.5)
		reload_time = rng.randf_range(1.3, 2.4)
	elif kind == Enums.KINDS.sniper:
		ai = Enums.ENEMY_AI.stop
		mode = Enums.TURRET_MODES.target
		max_hp = 20
		run_speed = 0
		bullets_per_fire = 1
		ammo = 1
		spread_angle = 0.0
		fire_time = 0.3
		reload_time = rng.randf_range(2.2, 3.2)
		bullet_speed = 230.0
	else:
		ai = Enums.ENEMY_AI.bounce
		mode = Enums.TURRET_MODES.rotate
		max_hp = rng.randf_range(20, 30)
		run_speed = rng.randf_range(15, 55)
		bullets_per_fire = rng.randi() % 6 + 2
		ammo = rng.randi() % 7 + 2
		rot_speed = rng.randf_range(0.03, 0.4)
		fire_time = rng.randf_range(0.2, 0.4)
		reload_time = rng.randf_range(0.5, 2.0)

# A nesting doll with `inside` more in it: the smaller, the quicker. Only the last one is a kill.
func nest(inside):
	tier = inside
	summoned = inside > 0
	ai = Enums.ENEMY_AI.patrol
	mode = Enums.TURRET_MODES.rotate
	size = Vector2(14, 14) * [0.85, 1.0, 1.25][inside]
	max_hp = [10, 15, 20][inside]
	run_speed = [46, 34, 22][inside]
	bullets_per_fire = 3 + 2 * inside
	ammo = 1
	rot_speed = 0.12
	spread_angle = 0.0
	fire_time = 0.5
	reload_time = Globals.rng.randf_range(1.5, 2.1)
	bullet_speed = 66.0

# How often each kind turns up relative to the others. Guards thin out as a run goes on.
func pick_weighted(kinds, score):
	var weights = []
	var total = 0.0
	for k in kinds:
		var w = 1.0
		if k == Enums.KINDS.guard:
			w = lerp(3.0, 0.8, clamp(score / 60.0, 0.0, 1.0))
		elif k == Enums.KINDS.drone:
			w = 1.3
		elif k in [Enums.KINDS.medic, Enums.KINDS.thief, Enums.KINDS.engineer, Enums.KINDS.captain, Enums.KINDS.doll]:
			w = 0.6
		weights.append(w)
		total += w
	var r = Globals.rng.randf() * total
	for i in range(len(kinds)):
		r -= weights[i]
		if r <= 0.0:
			return kinds[i]
	return kinds[-1]

const STATS = ["size", "max_hp", "run_speed", "ai", "mode", "bullets_per_fire", "ammo", "spread_angle", 
	"rot_speed", "fire_time", "reload_time", "bullet_speed", "no_gun", "boss", "kind", "summoned", "tier"]

# Picks a kind first, then rolls that kind a few times and keeps a stronger or weaker roll to match
# the score. (Filtering all kinds by one power range left only drones able to pass it past ~40 kills.)
func generate(score = 0):
	var forced = OS.get_environment("SH_KIND")
	if OS.is_debug_build() and forced != "":
		roll(int(forced))
		return self
	var new_kind = pick_weighted(available_kinds(score), score)
	var rolls = []
	for _i in range(5):
		roll(new_kind)
		var saved = {"power": get_power()}
		for s in STATS:
			saved[s] = get(s)
		rolls.append(saved)
	rolls.sort_custom(self, "weaker")
	var want = clamp(score / 90.0, 0.0, 1.0) * (len(rolls) - 1) + Globals.rng.randf_range( - 1.0, 1.0)
	var chosen = rolls[int(clamp(round(want), 0, len(rolls) - 1))]
	for s in STATS:
		set(s, chosen[s])
	return self

func weaker(a, b):
	return a["power"] < b["power"]
