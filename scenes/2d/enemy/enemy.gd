extends Area2D

const Rig = preload("res://scripts/rig.gd")
const KIND_NAMES = ["guard", "shotgunner", "sniper", "drone", "shield", "bomber", "runner", "medic", "boss"]
const KIND_COLORS = [Color("e0343c"), Color("4a4f60"), Color("f6efdc"), Color("ff9a2e"), Color("2f5fb0"), Color("6b7a3a"), Color("f2c230"), Color("f4f6fb"), Color("5b2a86")]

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
	rig.setup(KIND_NAMES[data.kind], 1.5 if data.boss else 1.0)
	if data.elite:
		rig.add_crown()
	rig.size = 0.0

func _process(delta):
	if not data:
		return
	
	if dead:
		speed = 0
	elif state == STATES.attack:
		speed = data.run_speed
		
		if data.ai == Enums.ENEMY_AI.stop:
			speed = 0
		elif data.ai == Enums.ENEMY_AI.bounce:
			dir_bounce()
		elif data.ai == Enums.ENEMY_AI.patrol:
			patrol(delta)
		elif data.ai == Enums.ENEMY_AI.chase:
			chase(delta)
	elif state == STATES.knock:
		speed -= data.knock_decel * delta
		dir_bounce()
		
		if speed <= 0:
			self.state = STATES.attack
	
	self.position += dir * speed * delta * Globals.slow_factor
	if data.kind == Enums.KINDS.medic and not dead:
		medic(delta)
	var res = Globals.push_out(self.position, 9.0)
	if res["hit"]:
		self.position = res["pos"]
		if data.ai == Enums.ENEMY_AI.patrol and state == STATES.attack:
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

# Runners head straight for the player, so walk them along any cover that is in the way.
func slide_round(normal, delta):
	var along = normal.tangent()
	if slide == 0.0:
		slide = 1.0 if along.dot(Globals.player_gpos - global_position) >= 0.0 else - 1.0
	self.position += along * slide * speed * delta * Globals.slow_factor

# Keeps enemies from standing inside each other.
func spread_out(delta):
	for e in get_tree().get_nodes_in_group("enemy"):
		if e == self or not is_instance_valid(e) or e.dead:
			continue
		var away = global_position - e.global_position
		var d = away.length()
		if d < 15.0 and d > 0.01:
			self.position += away / d * (15.0 - d) * min(1.0, delta * 5.0)

func chase(delta):
	melee_cd = max(0.0, melee_cd - delta)
	var p = Globals.player
	if not p or not is_instance_valid(p) or p.dead:
		speed = 0
		return
	var to = p.global_position - global_position
	dir = to.normalized()
	if to.length() < 11.0 and melee_cd <= 0.0:
		melee_cd = 0.8
		rig.shoot()
		if p.state == p.STATES.slowdown:
			knock( - dir, 1.2)
			Fx.puff(global_position, Globals.CYAN, 10, 0.12)
		elif p.melee_hit():
			knock( - dir, 1.0)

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
	return data.kind == Enums.KINDS.shield and not dead and $Turret.dir.dot( - bullet_dir) > 0.35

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

func animate(delta):
	if not rig:
		return
	appear = min(1.0, appear + delta * 5.0)
	hit_flash = max(0.0, hit_flash - delta * 6.0)
	# overshooting pop-in
	var grow = 1.0 + 0.35 * sin(appear * PI) if appear < 1.0 else 1.0
	rig.size = ease(appear, 0.5) * grow * (0.5 + 0.5 * fade)
	rig.alpha = fade
	rig.moving = speed > 1.0 and not dead
	rig.lean_x = dir.x if speed > 1.0 else 0.0
	if not dead:
		rig.aim = $Turret.dir
	else:
		rig.rotation += delta * 9.0
	rig.flash = 1.0 if dead else hit_flash
	rig.tick(delta)

func _draw():
	if dead or not data:
		return
	var prog = float(hp) / data.max_hp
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
		$Turret.queue_free()
		if loud:
			var drone = data.kind == Enums.KINDS.drone
			Sfx.play_at("kill_drone" if drone else "kill_guard", global_position, 1.0, 0.15)
			var color = KIND_COLORS[data.kind]
			Globals.hitstop = max(Globals.hitstop, 0.07)
			Signals.emit_signal("shake", 2.2)
			Fx.puff(global_position, Color(1, 1, 1), 20, 0.14)
			Fx.ring(global_position, Color(1, 1, 1), 8, 34, 0.25, false)
			Fx.chunks(global_position, color, 9, 230, 1.2)
			Fx.chunks(global_position, Globals.CREAM, 5, 170, 0.8)
			Fx.splat(global_position, color, 2.2 if data.boss else 1.0)
			if data.elite:
				Signals.emit_signal("drop", global_position, "random")
			if data.boss:
				Globals.hitstop = 0.3
				Signals.emit_signal("shake", 5.0)
				Fx.puff(global_position, Color(1, 1, 1), 46, 0.3)
				Fx.chunks(global_position, Globals.GOLD, 16, 300, 1.5)
				Fx.chunks(global_position, color, 14, 260, 1.6)
				Fx.ring(global_position, Globals.GOLD, 10, 90, 0.5)
				Signals.emit_signal("boss_killed", global_position)
			Signals.emit_signal("enemy_killed")
		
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
