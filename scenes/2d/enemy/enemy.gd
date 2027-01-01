extends Area2D

const Rig = preload("res://scripts/rig.gd")
const KIND_NAMES = ["guard", "shotgunner", "sniper", "drone", "shield", "bomber", "runner", "medic", "boss", "thief", "magician", "agent", "engineer", "sentry", "juggler", "captain", "doll"]
const BOSS_RIGS = ["boss", "boss_clock", "boss_demo", "boss_warden", "boss_dealer", "boss_double", "boss_conductor", "boss_astronomer"]
const BOSS_COLORS = [Color("5b2a86"), Color("6b4326"), Color("ff8a2a"), Color("26386b"), Color("2f9a5c"), Color("f4f6fb"), Color("1c1e2b"), Color("2b2f7a")]
const KIND_COLORS = [Color("e0343c"), Color("4a4f60"), Color("f6efdc"), Color("ff9a2e"), Color("2f5fb0"), Color("6b7a3a"), Color("f2c230"), Color("f4f6fb"), Color("5b2a86"), Color("2b2f3a"), Color("3b3f9c"), Color("2a556e"), Color("f2b83a"), Color("565c6e"), Color("ff5fb0"), Color("26457f"), Color("d8323c")]

export (Resource) var data setget set_data

var hp setget set_hp
var size
var speed = 0.0
var dir = Vector2.RIGHT

enum STATES{attack, knock}
var state = STATES.attack

var offset
var bounds

var dead = false

var rig
var hit_flash = 0.0
var appear = 0.0
var walk_t = 0.0
var waypoint = Vector2.ZERO
var wait = 0.0
var fade = 1.0
var heal_t = 2.0
var heal_to = null
var heal_show = 0.0
var melee_cd = 0.0
var slide = 0.0
var goal = Vector2.ZERO # where a chaser is heading
var loot = 0.0 # watch charge a thief has taken
var carrying = false
var carry_t = 0.0
var blink_t = 3.0 # until a magician's next vanishing act
var gone = 0.0
var frozen = 0.0 # seconds left of a deep freeze
var chill = 0.0 # seconds left of being slowed
var build_t = 2.0 # until an engineer puts up the next sentry
var sentries = []
var rally = 0.0 # seconds left of hearing a captain
const RALLY_PACE = 1.5
const RALLY_R = 78.0
const DOLL_SIZE = [0.78, 1.0, 1.25]
const CHILL_PACE = 0.5
const AGENT_SPEED = 52.0
const MIRROR_SPEED = 74.0

func _ready():
	self.data = data
	dir = Vector2.RIGHT.rotated(Globals.rng.randf() * TAU)
	Signals.connect("game_over", self, "game_over")

func set_data(new):
	data = new
	
	if not data or not is_inside_tree():
		return
	
	hp = data.max_hp
	size = data.size
	speed = data.run_speed
	offset = Vector2(10, 10)
	bounds = Rect2(Globals.world_rect.position + offset, Globals.world_size - 2 * offset)
	waypoint = position
	
	$Turret.data = data
	build()

func build():
	rig = Rig.new()
	add_child(rig)
	var big = 1.5 if data.boss else (DOLL_SIZE[data.tier] if data.kind == Enums.KINDS.doll else 1.0)
	rig.setup(BOSS_RIGS[data.boss_type] if data.boss else KIND_NAMES[data.kind], big)
	if data.elite:
		rig.add_crown()
	rig.size = 0.0

func _process(delta):
	if not data:
		return
	
	# time agents answer to their own clock
	var hunting = not dead and data.kind == Enums.KINDS.agent and stalled()
	if hunting:
		delta = Globals.real(delta)
	if not dead:
		chill = max(0.0, chill - delta)
		rally = max(0.0, rally - delta)
		$Turret.pace = CHILL_PACE if chill > 0.0 else (RALLY_PACE if rally > 0.0 else 1.0)
		if frozen > 0.0:
			frozen -= delta
			$Turret.hold(frozen > 0.0)
			animate(delta, true)
			update()
			return
	
	if dead:
		speed = 0
	elif state == STATES.attack:
		speed = data.run_speed
		
		if data.ai == Enums.ENEMY_AI.stop:
			speed = 0
		elif data.ai == Enums.ENEMY_AI.bounce:
			dir_bounce()
		elif hunting:
			hunt(delta)
		elif data.boss and data.boss_type == 5:
			mirror()
		elif data.ai == Enums.ENEMY_AI.patrol:
			patrol(delta)
		elif data.ai == Enums.ENEMY_AI.chase:
			if data.kind == Enums.KINDS.thief:
				thief(delta)
			else:
				chase(delta)
	elif state == STATES.knock:
		speed -= data.knock_decel * delta
		dir_bounce()
		
		if speed <= 0:
			self.state = STATES.attack
	
	var pace = Globals.slow_factor * Globals.drag(global_position) * (CHILL_PACE if chill > 0.0 else 1.0)
	self.position += dir * speed * delta * pace + Globals.carry(global_position, delta)
	if data.boss and data.boss_type == 7:
		# the black hole lasts as long as the attack
		Globals.pull = {"c": global_position, "k": 34.0} if not dead and $Turret.pattern == 3 and $Turret.burst_left > 0 else {}
	if data.kind == Enums.KINDS.captain and not dead:
		lead()
	if data.kind == Enums.KINDS.engineer and not dead:
		engineer(delta)
	if data.kind == Enums.KINDS.medic and not dead:
		medic(delta)
	if data.kind == Enums.KINDS.magician and not dead:
		vanish(delta)
	if carrying and not dead and not Globals.world_rect.grow( - 3.0).has_point(position):
		escape()
		return
	var res = Globals.push_out(self.position, 9.0)
	if res["hit"]:
		self.position = res["pos"]
		if hunting or (data.boss and data.boss_type == 5):
			slide_round(res["normal"], delta)
		elif data.ai == Enums.ENEMY_AI.patrol and state == STATES.attack:
			pick_waypoint()
		elif data.ai == Enums.ENEMY_AI.chase and state == STATES.attack:
			slide_round(res["normal"], delta)
		else:
			dir = dir.bounce(res["normal"])
	
	if res["hit"] == false:
		slide = 0.0
	if not dead:
		spread_out(delta)
	
	$CollisionShape2D.scale = size / 16.0
	animate(delta)
	update()

# Runners and thieves head straight for their goal, so walk them along any cover that is in the way.
func slide_round(normal, delta):
	var along = normal.tangent()
	if slide == 0.0:
		slide = 1.0 if along.dot(goal - global_position) >= 0.0 else - 1.0
	self.position += along * slide * speed * delta * Globals.slow_factor * Globals.drag(global_position)

# Keeps enemies from standing inside each other.
func spread_out(delta):
	for e in get_tree().get_nodes_in_group("enemy"):
		if e == self or not is_instance_valid(e) or e.dead:
			continue
		var away = global_position - e.global_position
		var d = away.length()
		if d < 15.0 and d > 0.01:
			self.position += away / d * (15.0 - d) * min(1.0, delta * 5.0)

func stalled():
	var p = Globals.player
	return p and is_instance_valid(p) and not p.dead and p.state == p.STATES.slowdown

# While time is stalled a time agent walks on as normal. If it reaches the player, the stall is over.
func hunt(delta):
	melee_cd = max(0.0, melee_cd - delta)
	var p = Globals.player
	goal = p.global_position
	var to = goal - global_position
	dir = to.normalized()
	speed = AGENT_SPEED
	if to.length() < 12.0 and melee_cd <= 0.0:
		melee_cd = 1.0
		p.release = true
		rig.shoot()
		knock( - dir, 1.0)
		Signals.emit_signal("popup", "STALL CUT SHORT", p.global_position, Globals.RED)
		Sfx.play_at("steal", global_position, 0.8)

# The Double stands wherever the player would be in a mirror.
func mirror():
	goal = Globals.world_rect.position + Globals.world_rect.end - Globals.player_gpos
	var to = goal - position
	dir = to.normalized()
	speed = MIRROR_SPEED if to.length() > 3.0 else 0.0

# Engineers keep up to two sentries running. Without their engineer the sentries blow up.
func engineer(delta):
	build_t -= delta * (CHILL_PACE if chill > 0.0 else 1.0)
	if build_t > 0.0:
		return
	build_t = 5.5
	for s in sentries.duplicate():
		if not is_instance_valid(s) or s.dead:
			sentries.erase(s)
	if len(sentries) >= 2:
		return
	var sentry_data = EnemyData.new()
	sentry_data.roll(Enums.KINDS.sentry)
	sentry_data.summoned = true
	var sentry = load("res://scenes/2d/enemy/enemy.tscn").instance()
	sentry.data = sentry_data
	sentries.append(sentry)
	var at = Globals.push_out(global_position + $Turret.dir * 17.0, 9.0)["pos"]
	at.x = clamp(at.x, bounds.position.x, bounds.end.x)
	at.y = clamp(at.y, bounds.position.y, bounds.end.y)
	Signals.emit_signal("spawn", sentry, at)
	rig.shoot()
	Sfx.play_at("build", global_position, 1.0, 0.05)
	Fx.puff(at, Color("ffe27a"), 12, 0.15)

# Everyone within earshot of a captain fires faster.
func lead():
	for e in get_tree().get_nodes_in_group("enemy"):
		if e == self or not is_instance_valid(e) or e.dead or not e.data or e.data.boss or e.data.kind == Enums.KINDS.captain:
			continue
		if e.global_position.distance_to(global_position) < RALLY_R:
			e.rally = 0.25

# The next doll climbs out of this one.
func open_up():
	var inner = EnemyData.new()
	inner.roll(Enums.KINDS.doll)
	inner.nest(data.tier - 1)
	var doll = load("res://scenes/2d/enemy/enemy.tscn").instance()
	doll.data = inner
	Signals.emit_signal("spawn", doll, global_position)
	Sfx.play_at("pop", global_position, 1.0 if data.tier == 2 else 1.3, 0.05)

# How much harder a returned shot hits this one.
func hurt_mult():
	var k = 1.0
	if data.elite or data.boss:
		k += 0.4 * Upgrades.level("hunter")
	if hp >= data.max_hp:
		k += 0.5 * Upgrades.level("first")
	if chill > 0.0 and Upgrades.level("zero") > 0:
		k *= 1.5
	return k

# Bosses shrug a freeze off and are only slowed.
func freeze(seconds):
	if data.boss:
		chill = max(chill, seconds)
	else:
		frozen = seconds
	Fx.puff(global_position, Color("9fe4ff"), 14, 0.2)

func chase(delta):
	melee_cd = max(0.0, melee_cd - delta)
	var p = Globals.player
	if not p or not is_instance_valid(p) or p.dead:
		speed = 0
		return
	goal = p.global_position
	var to = goal - global_position
	dir = to.normalized()
	if to.length() < 11.0 and melee_cd <= 0.0:
		melee_cd = 0.8
		rig.shoot()
		if p.state == p.STATES.slowdown:
			knock( - dir, 1.2)
			Fx.puff(global_position, Globals.CYAN, 10, 0.12)
		elif p.melee_hit():
			knock( - dir, 1.0)

# Thieves never shoot. They run in, lift charge out of the watch and make for the nearest edge.
# Touching one during a stall, or once it is running off with the loot, catches it.
func thief(delta):
	melee_cd = max(0.0, melee_cd - delta)
	var p = Globals.player
	if not p or not is_instance_valid(p) or p.dead:
		speed = 0
		return
	var near = p.global_position.distance_to(global_position) < 12.0
	if carrying:
		carry_t += delta
	else:
		goal = p.global_position
	var to = goal - global_position
	dir = to.normalized()
	if not near:
		return
	if p.state == p.STATES.slowdown or (carrying and carry_t > 0.7):
		Signals.emit_signal("popup", "CAUGHT!", global_position, Globals.GOLD)
		self.hp -= hp
	elif not carrying and melee_cd <= 0.0 and p.state == p.STATES.dodge:
		carrying = true
		loot = p.time * 0.6
		p.time -= loot
		Signals.emit_signal("popup", "ROBBED!", p.global_position, Globals.RED)
		Sfx.play_at("steal", global_position)
		Fx.burst(p.global_position, Globals.CYAN, 8, 120)
		rig.pop(0.3)
		pick_exit(p.global_position)

# The way out that is close to the thief and far from the player.
func pick_exit(from):
	var r = Globals.world_rect
	var best = - 9999.0
	for way in [Vector2(r.position.x - 4, position.y), Vector2(r.end.x + 4, position.y), Vector2(position.x, r.position.y - 4), Vector2(position.x, r.end.y + 4)]:
		var s = way.distance_to(from) - 0.6 * way.distance_to(position)
		if s > best:
			best = s
			goal = way

# Gone with the loot: no kill, but the spot frees up for someone else.
func escape():
	Signals.emit_signal("popup", "GOT AWAY", position, Globals.RED)
	Globals.world.enemy_count -= 1
	die(false)

# Magicians shrink away to nothing and pop up somewhere else.
func vanish(delta):
	blink_t -= delta
	if blink_t < 0.35:
		gone = clamp(1.0 - blink_t / 0.35, 0.0, 1.0)
	if blink_t > 0.0:
		return
	blink_t = Globals.rng.randf_range(2.8, 4.2)
	gone = 0.0
	appear = 0.0
	puff_away()
	for _i in range(20):
		var spot = Globals.get_random_world_pos(Vector2(20, 20))
		if spot.distance_to(Globals.player_gpos) > 60.0 and spot.distance_to(position) > 50.0:
			position = spot
			break
	puff_away()
	pick_waypoint()
	Sfx.play_at("blink", global_position, 1.0, 0.08)

func puff_away():
	Fx.puff(global_position, Color("b98cff"), 16, 0.18)
	Fx.burst(global_position, Color("ffcf4a"), 7, 130)

func medic(delta):
	heal_show = max(0.0, heal_show - delta)
	heal_t -= delta
	if heal_t > 0.0:
		return
	heal_t = 2.5
	var best = null
	var best_r = 0.999
	for e in get_tree().get_nodes_in_group("enemy"):
		if e == self or not is_instance_valid(e) or e.dead or not e.data:
			continue
		if e.global_position.distance_to(global_position) > 110.0:
			continue
		var r = float(e.hp) / e.data.max_hp
		if r < best_r:
			best_r = r
			best = e
	if best:
		best.heal(12.0)
		heal_to = best
		heal_show = 0.4
		rig.shoot()
		Sfx.play_at("pickup", global_position, 1.5, 0.05, - 8.0)

func heal(amount):
	hp = min(data.max_hp, hp + amount)
	Fx.puff(global_position, Color("3fd67a"), 12, 0.2)
	Fx.ring(global_position, Color("3fd67a"), 16, 6, 0.3, false)

# A riot shield stops returned shots that come in from the front.
func blocks(bullet_dir):
	var guarded = data.kind == Enums.KINDS.shield or (data.boss and data.boss_type == 3)
	return guarded and not dead and $Turret.dir.dot( - bullet_dir) > 0.35

func patrol(delta):
	if wait > 0:
		wait -= delta
		speed = 0
		if wait <= 0:
			pick_waypoint()
		return
	var to = waypoint - position
	if to.length() < 4.0:
		wait = Globals.rng.randf_range(0.4, 1.6)
		speed = 0
	else:
		dir = to.normalized()

func pick_waypoint():
	for _i in range(12):
		var p = Globals.get_random_world_pos(Vector2(16, 16))
		if p.distance_to(position) > 40 and p.distance_to(position) < 130:
			waypoint = p
			return
	waypoint = Globals.get_random_world_pos(Vector2(16, 16))

func animate(delta, still = false):
	if not rig:
		return
	appear = min(1.0, appear + delta * 5.0)
	hit_flash = max(0.0, hit_flash - delta * 6.0)
	# overshooting pop-in
	var grow = 1.0 + 0.35 * sin(appear * PI) if appear < 1.0 else 1.0
	rig.size = ease(appear, 0.5) * grow * (0.5 + 0.5 * fade) * (1.0 - gone)
	rig.alpha = fade
	rig.moving = speed > 1.0 and not dead and not still
	rig.lean_x = dir.x if speed > 1.0 else 0.0
	if not dead:
		rig.aim = dir if data.no_gun else $Turret.dir
	else:
		rig.rotation += delta * 9.0
	rig.flash = 1.0 if dead else max(hit_flash, 0.4 if still else 0.0)
	rig.tick(0.0 if still else delta)
	# set after tick, which only touches the alpha
	var cold = Color(0.75, 0.95, 1.2) if still else (Color(0.72, 0.9, 1.15) if chill > 0.0 else Color(1, 1, 1))
	rig.modulate = Color(cold.r, cold.g, cold.b, rig.modulate.a)

func _draw():
	if dead or not data:
		return
	var prog = float(hp) / data.max_hp
	if carrying:
		# the stolen seconds, bobbing over the thief's head
		var c = Vector2(0, - 27 + sin(carry_t * 9.0))
		draw_circle(c, 5.0, Globals.INK)
		draw_circle(c, 4.0, Globals.CYAN)
		draw_line(c, c + Vector2(0, - 2.8), Globals.INK, 1.0)
		draw_line(c, c + Vector2(2.0, 0.6), Globals.INK, 1.0)
	if data.kind == Enums.KINDS.agent and stalled():
		# a ring that shows he is still moving
		draw_arc(Vector2(0, 2), 12.0, 0, TAU, 28, Color(1, 0.35, 0.3, 0.8), 1.2, true)
	if data.kind == Enums.KINDS.captain:
		var beat = fmod(OS.get_ticks_msec() * 0.001, 1.0)
		draw_arc(Vector2(0, 2), RALLY_R * beat, 0, TAU, 48, Color(1, 0.82, 0.25, 0.35 * (1.0 - beat)), 1.2, true)
	if rally > 0.0:
		# chevrons over whoever is being urged on
		for i in range(2):
			var y = - 24.0 - i * 3.0 - 1.5 * sin(OS.get_ticks_msec() * 0.012)
			draw_line(Vector2( - 3, y + 2), Vector2(0, y), Globals.GOLD, 1.2, true)
			draw_line(Vector2(3, y + 2), Vector2(0, y), Globals.GOLD, 1.2, true)
	if data.boss and data.boss_type == 7 and Globals.pull.size() > 0:
		for i in range(4):
			var k = 1.0 - fposmod(OS.get_ticks_msec() * 0.0009 + i * 0.25, 1.0)
			draw_arc(Vector2(0, 2), 24.0 + 80.0 * k, 0, TAU, 56, Color(0.7, 0.6, 1.0, 0.45 * (1.0 - k)), 1.4, true)
	if frozen > 0.0:
		draw_rect(Rect2( - 9, - 13, 18, 24), Color(0.6, 0.9, 1.0, 0.35))
		draw_rect(Rect2( - 9, - 13, 18, 24), Color(0.85, 0.97, 1.0, 0.8), false, 1.0)
	for s in sentries:
		if is_instance_valid(s) and not s.dead and s.is_inside_tree():
			draw_line(Vector2(0, 2), s.global_position - global_position, Color(1, 0.85, 0.35, 0.35), 1.0, true)
	if heal_show > 0.0 and heal_to and is_instance_valid(heal_to):
		draw_line(Vector2(0, 2), heal_to.global_position - global_position, Color(0.25, 0.84, 0.48, heal_show * 2.0), 2.4, true)
	if prog < 1.0 and not data.boss: # the boss has its own bar in the HUD
		var w = 14.0
		draw_rect(Rect2( - w / 2 - 1, - 27, w + 2, 4.0), Globals.INK)
		draw_rect(Rect2( - w / 2, - 26, w, 2.0), Color("3a3f4c"))
		draw_rect(Rect2( - w / 2, - 26, w * prog, 2.0), Globals.GOLD if data.elite else Globals.ORANGE)
	var charge = $Turret.get_charge()
	if charge > 0.0:
		var d = $Turret.dir
		var from = rig.muzzle(d, 14.0)
		var p = from
		for _i in range(80):
			p += d * 4.0
			if not Globals.world_rect.has_point(global_position + p) or Globals.in_cover(global_position + p):
				break
		var c = Globals.RED
		c.a = 0.15 + 0.75 * charge
		draw_line(from, p, c, 0.6 + 0.8 * charge, true)
		draw_circle(p, 1.0 + charge, c)

func knock(knock_dir = null, power = 1.0):
	if knock_dir:
		dir = knock_dir
	speed = data.knock_speed * power
	self.state = STATES.knock

func dir_bounce():
	if position.x < bounds.position.x:
		dir.x = abs(dir.x)
		return true
	elif position.x > bounds.end.x:
		dir.x = - abs(dir.x)
		return true
	elif position.y < bounds.position.y:
		dir.y = abs(dir.y)
		return true
	elif position.y > bounds.end.y:
		dir.y = - abs(dir.y)
		return true
	return false

func set_hp(new):
	var diff = new - hp
	hp = new
	
	if not is_inside_tree() or dead:
		return
	
	if hp <= 0:
		die()
	elif diff < 0:
		hit_flash = 1.0
		rig.hit()
		if data.boss and hp < data.max_hp * 0.5:
			$Turret.enrage()
		Sfx.play_at("hit_enemy", global_position, 1.0, 0.2)

func die(loud = true):
	if not dead:
		dead = true
		z_index = 1
		if data.boss and data.boss_type == 7:
			Globals.pull = {}
		$Turret.queue_free()
		if loud:
			var drone = data.kind == Enums.KINDS.drone
			Sfx.play_at("kill_drone" if drone else "kill_guard", global_position, 1.0, 0.15)
			var color = BOSS_COLORS[data.boss_type] if data.boss else KIND_COLORS[data.kind]
			Globals.hitstop = max(Globals.hitstop, 0.07)
			Signals.emit_signal("shake", 2.2)
			Fx.puff(global_position, Color(1, 1, 1), 20, 0.14)
			Fx.ring(global_position, Color(1, 1, 1), 8, 34, 0.25, false)
			Fx.chunks(global_position, color, 9, 230, 1.2)
			Fx.chunks(global_position, Globals.CREAM, 5, 170, 0.8)
			Fx.splat(global_position, color, 2.2 if data.boss else 1.0)
			for s in sentries:
				if is_instance_valid(s) and not s.dead and s.is_inside_tree():
					s.hp -= s.hp
			if data.kind == Enums.KINDS.doll and data.tier > 0:
				open_up()
			if data.elite or carrying:
				Signals.emit_signal("drop", global_position, "random")
			if data.boss:
				Globals.hitstop = 0.3
				Signals.emit_signal("shake", 5.0)
				Fx.puff(global_position, Color(1, 1, 1), 46, 0.3)
				Fx.chunks(global_position, Globals.GOLD, 16, 300, 1.5)
				Fx.chunks(global_position, color, 14, 260, 1.6)
				Fx.ring(global_position, Globals.GOLD, 10, 90, 0.5)
				Signals.emit_signal("boss_killed", global_position)
			if loot > 0.0 and is_instance_valid(Globals.player):
				Globals.player.time = min(Globals.player.time + loot, Globals.player.max_time)
			if not data.summoned:
				Signals.emit_signal("enemy_killed")
				Signals.emit_signal("defeated", data)
		
		$Tween.stop_all()
		$Tween.interpolate_property(self, "fade", 1.0, 0.0, 0.3, Tween.TRANS_QUAD, Tween.EASE_IN)
		$Tween.start()
		yield($Tween, "tween_all_completed")
		queue_free()

func _on_Turret_shot():
	if rig:
		rig.shoot()

func game_over():
	die(false)
