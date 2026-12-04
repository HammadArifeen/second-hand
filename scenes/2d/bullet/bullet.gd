extends Area2D

const TEX_ENEMY = preload("res://assets/gfx/p_bullet_enemy.png")
const TEX_SNIPER = preload("res://assets/gfx/p_bullet_sniper.png")
const TEX_TAG = preload("res://assets/gfx/p_bullet_tag.png")
const TEX_RETURN = preload("res://assets/gfx/p_bullet_return.png")
const TEX_KIND = {
	"bomb": preload("res://assets/gfx/p_bullet_bomb.png"), 
	"explosive": preload("res://assets/gfx/p_bullet_explosive.png"), 
	"gold": preload("res://assets/gfx/p_bullet_gold.png"), 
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
var kind = ""

var sprite: Sprite
var born = 0.0
var trail = 0.0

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

# Makes this a returned (player-owned) bullet with the current upgrades applied.
func arm_return():
	state = STATES.shot_player
	sprite.texture = TEX_KIND[kind] if kind != "" else TEX_RETURN
	sprite.scale = Vector2(0.25, 0.25)
	damage = 10.0 * (1.0 + 0.5 * Upgrades.level("heavy"))
	if Globals.tags >= 5:
		damage *= 1.5
	if Upgrades.level("glass") > 0:
		damage *= 2.0
	if kind == "bomb":
		damage *= 2.0
	if Globals.player and is_instance_valid(Globals.player) and Globals.player.rush_t > 0.0:
		player_speed = 480
	pierce = Upgrades.level("pierce")
	homing = Upgrades.level("homing") + Upgrades.level("swarm")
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
		enemy_speed = 150 * time * time
	
	if state == STATES.shot_player and homing > 0:
		steer(delta)
	
	if state == STATES.shot_enemy or state == STATES.shot_player:
		real_pos += dir * (player_speed if state == STATES.shot_player else enemy_speed) * delta + Globals.wind * delta
		if not Globals.world_rect.has_point(global_position):
			die()
			return
		if Globals.in_cover(global_position, - 1.0):
			Sfx.play("cover_hit", 1.0, 0.25, 0.0, 40)
			die()
			return
	
	self.position = real_pos
	if mod == Enums.MODS.wavy and state == STATES.shot_enemy:
		self.position += Vector2(0, wave_len) * sin(TAU * time)
	
	$CollisionShape2D.scale = size / 16.0
	$CollisionShape2D.rotation = dir.angle()
	
	if state == STATES.idle:
		born = min(1.0, born + Globals.real(delta) * 9.0)
		sprite.rotation = 0.0
		var pulse = 1.0 + 0.14 * sin(OS.get_ticks_msec() * 0.02)
		sprite.scale = Vector2(0.25, 0.25) * pulse * (1.0 + 0.8 * (1.0 - born))
	else:
		born = min(1.0, born + delta * 9.0)
		sprite.rotation = dir.angle()
		var wob = 0.06 * sin(time * 30.0)
		var k = 0.25 * (1.0 + 0.7 * (1.0 - born))
		if state == STATES.shot_player:
			sprite.scale = Vector2(k * 1.45, k * 0.85)
			trail -= delta
			if trail <= 0.0:
				trail = 0.022
				Fx.puff(global_position - dir * 4.0, Globals.CYAN, 2.4, 0.16)
		else:
			sprite.scale = Vector2(k * (1.1 + wob), k * (1.0 - wob))
		if mod == Enums.MODS.wide and state == STATES.shot_enemy:
			sprite.rotation += PI / 2
			sprite.scale *= 1.2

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
		Sfx.play("tag", 0.85 + min(Globals.tags, 14) * 0.045, 0.02, 0.0, 20)
		state = STATES.idle
		born = 0.0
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
	Sfx.play("shot_shotgun", 1.3, 0.1)
	Signals.emit_signal("shake", 1.5)
	die()

func blast(first):
	var radius = 46.0 if kind == "bomb" else 36.0
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if enemy != first and is_instance_valid(enemy) and not enemy.dead and enemy.global_position.distance_to(global_position) < radius:
			enemy.knock(global_position.direction_to(enemy.global_position), 0.8)
			enemy.hp -= damage
	Fx.puff(global_position, Globals.ORANGE, radius * 0.8, 0.2)
	Fx.ring(global_position, Globals.ORANGE, 8, radius, 0.3, false)
	Fx.chunks(global_position, Color("ff4a3a"), 8, 220, 1.1)
	Sfx.play("kill_drone", 0.8, 0.1)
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
			Sfx.play("cover_hit", 1.25, 0.1)
			Fx.puff(global_position, Color(0.75, 0.9, 1.0), 9, 0.1)
			Fx.chunks(global_position, Color("5d8fe0"), 3, 120, 0.6)
			die()
			return
		area.hp -= damage
		if kind == "explosive" or kind == "bomb":
			blast(area)
		elif kind == "gold":
			Signals.emit_signal("drop", global_position, "random")
		Fx.chunks(global_position, Globals.CYAN, 4, 140, 0.7)
		Fx.puff(global_position, Color(1, 1, 1), 9, 0.1)
		if pierce > 0:
			pierce -= 1
		else:
			die()
