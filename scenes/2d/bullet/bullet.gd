extends Area2D

const TEX_ENEMY = preload("res://assets/gfx/p_bullet_enemy.png")
const TEX_SNIPER = preload("res://assets/gfx/p_bullet_sniper.png")
const TEX_TAG = preload("res://assets/gfx/p_bullet_tag.png")
const TEX_RETURN = preload("res://assets/gfx/p_bullet_return.png")
const TEX_KIND = {
	"bomb": preload("res://assets/gfx/p_bullet_bomb.png"), 
	"explosive": preload("res://assets/gfx/p_bullet_explosive.png"), 
	"gold": preload("res://assets/gfx/p_bullet_gold.png"), 
	"magic": preload("res://assets/gfx/p_bullet_magic.png"), 
	"card": preload("res://assets/gfx/p_bullet_card.png"), 
	"pin": preload("res://assets/gfx/p_bullet_pin.png"), 
	"note": preload("res://assets/gfx/p_bullet_note.png"), 
	"planet": preload("res://assets/gfx/p_bullet_planet.png"), 
	"star": preload("res://assets/gfx/p_bullet_star.png"), 
}

var sender

var enemy_speed = 80
var player_speed = 300
var dir = Vector2.RIGHT
var size = Vector2(12, 8)
var sniper = false

enum STATES{shot_enemy, idle, shot_player}
var state = STATES.shot_enemy

var mod = Enums.MODS.none

var dead = false

var time = 0

const wave_len = 16.0

var real_pos = Vector2.ZERO

var damage = 10.0
var pierce = 0
var homing = 0
var hit_list = []
var is_clone = false
var echo = false # Echo's second, weaker shot
var kind = ""
var bounces = 0 # times it can still come off a wall
var curve = 0.0 # radians per second it bends while fresh
var hang = 0.0 # when set, it stops at this age, then takes aim at the player
const CURVE_TIME = 1.7
const HANG_TIME = 0.75
var pause = HANG_TIME # how long it hangs there
var boom = false # flies out, stops, and comes back to whoever threw it
var orbit = {} # circles its sender first: {"a", "r", "w", "t"}, for t seconds
const BOOM_OUT = 1.1
var links = 0 # times Chain Reaction has passed this one on

var sprite: Sprite
var born = 0.0
var streak = [] # recent positions of a returned bullet
var near = 1000.0 # closest it has come to the player
var grazed = false
var aim_end = null # while tagged: where the return will land
var aim_blocked = false
var aim_t = 0.0
const GRAZE_R = 11.0

func _ready():
	Signals.connect("game_over", self, "die")
	Signals.connect("slowdown_over", self, "on_slowdown_over")
	real_pos = position
	sprite = Sprite.new()
	sprite.scale = Vector2(0.25, 0.25)
	add_child(sprite)
	if state == STATES.shot_player:
		arm_return()
		return
	sprite.texture = TEX_KIND[kind] if kind != "" else (TEX_SNIPER if sniper else TEX_ENEMY)
	mod = Globals.mod
	if mod == Enums.MODS.fast:
		enemy_speed *= 1.8
	if mod == Enums.MODS.rockets and not sniper:
		enemy_speed = 0
	if mod == Enums.MODS.wide:
		size = Vector2(14, 10)
	if mod == Enums.MODS.bouncy:
		bounces = 1
	if mod == Enums.MODS.curving and curve == 0.0:
		curve = 0.9 if Globals.rng.randf() < 0.5 else - 0.9
	enemy_speed *= slowed()
	if Modes.is_on("rain"):
		enemy_speed *= 1.2
	if Upgrades.level("hot") > 0:
		enemy_speed *= 1.15

# Cold Snap takes a tenth off every enemy bullet's speed per level.
func slowed():
	return pow(0.9, Upgrades.level("cold"))

# Makes this a returned (player-owned) bullet with the current upgrades applied.
func arm_return():
	state = STATES.shot_player
	if kind in ["magic", "card", "pin", "note", "planet", "star"]:
		kind = ""
	sprite.texture = TEX_KIND[kind] if kind != "" else TEX_RETURN
	sprite.scale = Vector2(0.25, 0.25)
	damage = 10.0 * (1.0 + 0.5 * Upgrades.level("heavy"))
	if Globals.tags >= 5:
		damage *= 1.5
	if Upgrades.level("glass") > 0:
		damage *= 2.0
	if Upgrades.level("hot") > 0:
		damage *= 1.6
	if kind == "bomb":
		damage *= 2.0
	if echo:
		damage *= 0.5
		sprite.modulate.a = 0.6
	if Globals.player and is_instance_valid(Globals.player) and Globals.player.rush_t > 0.0:
		player_speed = 480
	pierce = Upgrades.level("pierce")
	homing = Upgrades.level("homing") + Upgrades.level("swarm")
	bounces = Upgrades.level("ricochet") + 2 * Upgrades.level("pinball")
	size = Vector2(12, 8)
	mod = Enums.MODS.none

func _process(delta):
	time += delta
	
	if kind == "bomb" and state == STATES.shot_enemy:
		enemy_speed = max(8.0, enemy_speed - 26.0 * delta)
		sprite.modulate = Color(1.6, 1.3, 1.3) if time > 1.1 and int(time * 14.0) % 2 == 0 else Color(1, 1, 1)
		if time > 1.7:
			burst()
			return
	
	if mod == Enums.MODS.rockets and state == STATES.shot_enemy and not sniper:
		enemy_speed = 150 * time * time * slowed()
	
	if state == STATES.shot_player and homing > 0:
		steer(delta)
	
	var hanging = false
	if state == STATES.shot_enemy:
		if curve != 0.0 and time < CURVE_TIME:
			dir = dir.rotated(curve * delta)
		if hang > 0.0 and time > hang:
			hanging = time < hang + pause
			if not hanging:
				hang = 0.0
				dir = global_position.direction_to(Globals.target_gpos())
				Fx.flash(global_position, Globals.ORANGE, 8, 0.12)
	
		if orbit.size() > 0:
			hanging = circle()
	
	if (state == STATES.shot_enemy or state == STATES.shot_player) and not hanging:
		var flying = player_speed if state == STATES.shot_player else enemy_speed * Globals.drag(global_position)
		if state == STATES.shot_enemy:
			if boom:
				flying *= come_back()
				if dead:
					return
			if Globals.spin.size() > 0:
				var turned = Globals.carry(real_pos, delta)
				if turned != Vector2.ZERO:
					real_pos += turned
					dir = dir.rotated(Globals.spin["w"] * delta)
		real_pos += dir * flying * delta + Globals.wind * delta
		if state == STATES.shot_enemy and Upgrades.level("gravity") > 0:
			fall_in(delta)
		if bounces > 0:
			bounce()
		elif not Globals.world_rect.has_point(global_position):
			die()
			return
		elif Globals.in_cover(global_position, - 1.0):
			Sfx.play_at("cover_hit", global_position, 1.0, 0.25, 0.0, 40)
			die()
			return
	
	self.position = real_pos
	if mod == Enums.MODS.wavy and state == STATES.shot_enemy:
		self.position += dir.tangent() * wave_len * sin(TAU * time)
	if state == STATES.shot_enemy and not grazed:
		check_graze()
	
	$CollisionShape2D.scale = size / 16.0
	$CollisionShape2D.rotation = dir.angle()
	
	if state == STATES.idle:
		born = min(1.0, born + Globals.real(delta) * 9.0)
		sprite.rotation = 0.0
		var pulse = 1.0 + 0.14 * sin(OS.get_ticks_msec() * 0.02)
		sprite.scale = Vector2(0.25, 0.25) * pulse * (1.0 + 0.8 * (1.0 - born))
		aim_t -= Globals.real(delta)
		if aim_t <= 0.0:
			aim_t = 0.12
			trace_return()
		update()
	else:
		born = min(1.0, born + delta * 9.0)
		sprite.rotation = dir.angle()
		var wob = 0.06 * sin(time * 30.0)
		var k = 0.25 * (1.0 + 0.7 * (1.0 - born))
		if state == STATES.shot_player:
			sprite.scale = Vector2(k * 1.45, k * 0.85)
			streak.push_front(global_position)
			if len(streak) > 9:
				streak.pop_back()
			update()
		else:
			sprite.scale = Vector2(k * (1.1 + wob), k * (1.0 - wob))
		if state == STATES.shot_enemy:
			if kind == "pin":
				sprite.rotation = time * 15.0
			elif kind == "note" or kind == "planet":
				sprite.rotation = 0.25 * sin(time * 9.0)
		if mod == Enums.MODS.wide and state == STATES.shot_enemy:
			sprite.rotation += PI / 2
			sprite.scale *= 1.2

# A juggler's pin slows to a stop, then heads home. Returns its speed as a share of the full one.
func come_back():
	if time < BOOM_OUT:
		return 1.0 - time / BOOM_OUT
	if sender and is_instance_valid(sender):
		dir = global_position.direction_to(sender.global_position)
		if global_position.distance_to(sender.global_position) < 9.0:
			die()
	elif time - BOOM_OUT < 0.05:
		dir = - dir
	if time > 6.0:
		die()
	return min(1.0, (time - BOOM_OUT) / BOOM_OUT)

# One step of a planet's orbit. False once it is free to fly.
func circle():
	if time >= orbit["t"] or not sender or not is_instance_valid(sender):
		orbit = {}
		dir = global_position.direction_to(Globals.target_gpos())
		return false
	var out = orbit["r"] * ease(min(1.0, time * 2.2), 0.5)
	real_pos = sender.global_position + Vector2.RIGHT.rotated(orbit["a"] + orbit["w"] * time) * out
	return true

# Chain Reaction: a return that kills goes on to whoever is nearest.
func pass_on(from):
	var best = null
	var best_d = 130.0
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if enemy == from or not is_instance_valid(enemy) or enemy.dead or not enemy.data:
			continue
		var d = enemy.global_position.distance_to(global_position)
		if d < best_d:
			best_d = d
			best = enemy
	if not best:
		return
	var next = load("res://scenes/2d/bullet/bullet.tscn").instance()
	next.state = STATES.shot_player
	next.is_clone = true
	next.links = links + 1
	next.dir = global_position.direction_to(best.global_position)
	Signals.emit_signal("spawn", next, global_position)
	Fx.flash(global_position, Globals.CYAN_HI, 10, 0.15)

# Gravity Well: during a stall, bullets nearby drift to the player.
func fall_in(delta):
	var p = Globals.player
	if not p or not is_instance_valid(p) or p.dead or p.state != p.STATES.slowdown:
		return
	var lvl = Upgrades.level("gravity")
	if p.global_position.distance_to(real_pos) < 34.0 + 26.0 * lvl:
		real_pos += real_pos.direction_to(p.global_position) * 26.0 * lvl * Globals.real(delta)

# Comes off the walls and the furniture instead of stopping there.
func bounce():
	var r = Globals.world_rect
	var normal = Vector2.ZERO
	if real_pos.x < r.position.x:
		normal = Vector2.RIGHT
	elif real_pos.x > r.end.x:
		normal = Vector2.LEFT
	elif real_pos.y < r.position.y:
		normal = Vector2.DOWN
	elif real_pos.y > r.end.y:
		normal = Vector2.UP
	else:
		var out = Globals.push_out(real_pos, 1.0)
		if not out["hit"]:
			return
		normal = out["normal"]
		real_pos = out["pos"]
	real_pos.x = clamp(real_pos.x, r.position.x + 0.5, r.end.x - 0.5)
	real_pos.y = clamp(real_pos.y, r.position.y + 0.5, r.end.y - 0.5)
	if dir.dot(normal) < 0.0:
		dir = dir.bounce(normal)
	bounces -= 1
	Sfx.play_at("bounce", real_pos, 1.0, 0.15, - 4.0, 40)
	Fx.flash(real_pos, Globals.CYAN if state == STATES.shot_player else Globals.ORANGE, 7, 0.12)
	if state == STATES.shot_player and Upgrades.level("pinball") > 0:
		damage *= 1.3
		hit_list = []

# Counts once the bullet has started moving away again, so only real misses score.
func check_graze():
	var d = global_position.distance_to(Globals.player_gpos)
	if d < near:
		near = d
	elif near < GRAZE_R and d > near + 0.5:
		grazed = true
		if Globals.player and is_instance_valid(Globals.player):
			Globals.player.graze(global_position)

# Where this bullet will go when time resumes, stopping at the first cover in the way.
func trace_return():
	aim_blocked = false
	if sender and is_instance_valid(sender):
		aim_end = sender.global_position
	else:
		aim_end = global_position - dir * 40.0
	var step = global_position.direction_to(aim_end) * 5.0
	var p = global_position
	for _i in range(int(global_position.distance_to(aim_end) / 5.0)):
		p += step
		if Globals.in_cover(p, - 1.0):
			aim_end = p
			aim_blocked = true
			return

func _draw():
	if dead:
		return
	if state == STATES.shot_player:
		for i in range(1, len(streak)):
			var k = 1.0 - float(i) / len(streak)
			draw_line(streak[i - 1] - global_position, streak[i] - global_position, Color(0.24, 0.94, 0.88, 0.75 * k), 5.0 * k + 0.5, true)
	elif state == STATES.idle and aim_end:
		# marching dashes toward whoever fired it; grey with a cross if cover is in the way
		var to = aim_end - global_position
		var n = to.normalized()
		var c = Color(0.75, 0.8, 0.88, 0.75) if aim_blocked else Color(0.45, 1.0, 0.94, 0.95)
		var at = 5.0 + fposmod(OS.get_ticks_msec() * 0.018, 7.0)
		while at < to.length():
			draw_line(n * at, n * min(at + 3.6, to.length()), c, 1.5, true)
			at += 7.0
		if aim_blocked:
			draw_line(to + Vector2( - 2, - 2), to + Vector2(2, 2), c, 1.2, true)
			draw_line(to + Vector2(2, - 2), to + Vector2( - 2, 2), c, 1.2, true)

func steer(delta):
	var best = null
	var best_d = 110.0
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if not is_instance_valid(enemy) or enemy.dead or hit_list.has(enemy):
			continue
		var d = enemy.global_position.distance_to(global_position)
		if d < best_d:
			best_d = d
			best = enemy
	if best:
		var want = global_position.direction_to(best.global_position).angle()
		var turn = 4.0 * homing * delta
		dir = Vector2.RIGHT.rotated(dir.angle() + clamp(wrapf(want - dir.angle(), - PI, PI), - turn, turn))

func send_back(_ignore = null):
	if state == STATES.shot_enemy:
		Globals.tags += 1
		if Globals.player and is_instance_valid(Globals.player):
			Globals.player.on_tag()
		Sfx.play("tag", 0.85 + min(Globals.tags, 14) * 0.045, 0.02, 0.0, 20)
		state = STATES.idle
		born = 0.0
		real_pos = position # a wavy bullet is off its straight path; keep it where it was touched
		sprite.modulate = Color(1, 1, 1) # a bomb may be mid-blink
		sprite.texture = TEX_TAG
		Fx.ring(global_position, Globals.CYAN, 2, 12, 0.035)
		Signals.emit_signal("tagged", global_position)

func on_slowdown_over():
	if state == STATES.idle:
		if sender and is_instance_valid(sender):
			dir = global_position.direction_to(sender.global_position)
		else:
			dir = - dir
		arm_return()
		Fx.flash(global_position, Globals.CYAN, 10, 0.15)
		var extra = Upgrades.level("split") + Upgrades.level("swarm")
		if Globals.player and is_instance_valid(Globals.player):
			if Globals.player.double_t > 0.0:
				extra += 1
			Globals.player.remember(global_position, dir, sender)
		for i in range(extra):
			var clone = load("res://scenes/2d/bullet/bullet.tscn").instance()
			clone.state = STATES.shot_player
			clone.is_clone = true
			var side = 1 if i % 2 == 0 else - 1
			clone.dir = dir.rotated(side * deg2rad(14.0) * (1 + i / 2))
			clone.sender = sender
			Signals.emit_signal("spawn", clone, global_position)

# A bomb that was not tagged in time bursts into a ring of ordinary bullets.
func burst():
	for i in range(8):
		var b = load("res://scenes/2d/bullet/bullet.tscn").instance()
		b.dir = Vector2.RIGHT.rotated(i * TAU / 8.0 + 0.2)
		b.sender = sender
		b.enemy_speed = 75
		Signals.emit_signal("spawn", b, global_position)
	Fx.puff(global_position, Globals.ORANGE, 18, 0.16)
	Fx.chunks(global_position, Color("2b2f3a"), 6, 160, 0.9)
	Sfx.play_at("shot_shotgun", global_position, 1.3, 0.1)
	Fx.splat(global_position, Color("20222c"), 1.3)
	Signals.emit_signal("shake", 1.5)
	die()

func blast(first):
	var radius = 46.0 if kind == "bomb" else 36.0
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if enemy != first and is_instance_valid(enemy) and not enemy.dead and enemy.global_position.distance_to(global_position) < radius:
			enemy.knock(global_position.direction_to(enemy.global_position), 0.8)
			enemy.hp -= damage * enemy.hurt_mult()
	Fx.puff(global_position, Globals.ORANGE, radius * 0.8, 0.2)
	Fx.ring(global_position, Globals.ORANGE, 8, radius, 0.3, false)
	Fx.chunks(global_position, Color("ff4a3a"), 8, 220, 1.1)
	Sfx.play_at("kill_drone", global_position, 0.8, 0.1)
	Fx.splat(global_position, Color("20222c"), 1.3)
	Signals.emit_signal("shake", 2.5)

func hurts_player():
	return self.state == STATES.shot_enemy

func die():
	if not dead:
		dead = true
		var color = Globals.ORANGE if state == STATES.shot_enemy else Globals.CYAN
		if sniper and state == STATES.shot_enemy:
			color = Globals.RED
		Fx.puff(global_position, color, 5, 0.12)
		visible = false
		queue_free()

func _on_Bullet_area_entered(area):
	if dead:
		return
	if state == STATES.shot_player and area.is_in_group("enemy") and not hit_list.has(area) and not area.dead:
		hit_list.append(area)
		if area.blocks(dir):
			if area.data.boss:
				area.hp -= damage * 0.4 * area.hurt_mult() # the Warden's shield only softens it
			Sfx.play_at("block", global_position, 1.0, 0.08)
			Fx.puff(global_position, Color(0.75, 0.9, 1.0), 9, 0.1)
			Fx.chunks(global_position, Color("5d8fe0"), 3, 120, 0.6)
			die()
			return
		var hit = damage * area.hurt_mult()
		if Upgrades.level("frost") > 0:
			area.chill = max(area.chill, 2.0 * Upgrades.level("frost"))
		area.hp -= hit
		if kind == "explosive" or kind == "bomb":
			blast(area)
		elif kind == "gold":
			Signals.emit_signal("drop", global_position, "random")
		if area.dead and links < Upgrades.level("chain"):
			pass_on(area)
		Fx.chunks(global_position, Globals.CYAN, 4, 140, 0.7)
		Fx.puff(global_position, Color(1, 1, 1), 9, 0.1)
		if pierce > 0:
			pierce -= 1
		else:
			die()
