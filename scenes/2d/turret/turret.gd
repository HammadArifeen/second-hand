extends Node2D

signal shot()

export (Resource) var data setget set_data

var dir = Vector2.RIGHT
var shots_left
var charge_played = false

# boss attack state
var boss_t = 2.0
var boss_step = 0
var pattern = 0
var burst_left = 0
var burst_gap = 0.0
var spiral_a = 0.0
var enraged = false

const bullet_scene = preload("res://scenes/2d/bullet/bullet.tscn")
# indexed by Enums.KINDS: guard, shotgunner, sniper, drone, shield, bomber, runner, medic, boss
const SOUNDS = ["shot_pistol", "shot_shotgun", "shot_sniper", "shot_drone", "shot_pistol", "shot_shotgun", "shot_pistol", "shot_pistol", "shot_pistol"]
const MUZZLE = [18.0, 26.0, 29.0, 14.0, 14.0, 26.0, 10.0, 18.0, 38.0]
const ORIGIN = [Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, - 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 4)]

func _ready():
	self.data = data

func get_reload_time():
	return data.reload_time if data.reload_time > data.fire_time else data.fire_time

func set_data(new):
	data = new

	if not data or not is_inside_tree():
		return

	shots_left = data.ammo
	if data.no_gun or data.boss:
		return
	if data.kind == Enums.KINDS.sniper:
		$ReloadTimer.start(get_reload_time())
	else:
		$FireTimer.start(data.fire_time + 0.35)

# 0..1 while a sniper is lining up a shot.
func get_charge():
	if not data or data.kind != Enums.KINDS.sniper or $ReloadTimer.is_stopped():
		return 0.0
	return clamp(1.0 - $ReloadTimer.time_left / 1.2, 0.0, 1.0)

func _process(delta):
	if data.mode == Enums.TURRET_MODES.target:
		var want = global_position.direction_to(Globals.player_gpos)
		if data.kind == Enums.KINDS.shield:
			# the shield turns slowly, so it can be flanked
			dir = Vector2.RIGHT.rotated(lerp_angle(dir.angle(), want.angle(), min(1.0, delta * 1.6)))
		else:
			dir = want
	elif data.mode == Enums.TURRET_MODES.rotate:
		dir = dir.rotated(TAU * data.rot_speed * delta)
	if data.kind == Enums.KINDS.sniper and not charge_played and not $ReloadTimer.is_stopped() and $ReloadTimer.time_left < 0.8:
		charge_played = true
		Sfx.play_at("sniper_charge", global_position)
	if data.boss:
		boss_process(delta)

func pick_kind():
	if data.kind == Enums.KINDS.bomber:
		return "bomb"
	if data.kind == Enums.KINDS.sniper or data.boss:
		return ""
	var r = Globals.rng.randf()
	if Globals.score >= 8 and r < 0.04:
		return "gold"
	if Globals.score >= 30 and r < 0.13:
		return "explosive"
	return ""

func emit_bullet(bullet_dir, speed, from_dir = null):
	var bullet = bullet_scene.instance()
	bullet.dir = bullet_dir
	bullet.sender = self
	bullet.enemy_speed = speed
	bullet.sniper = data.kind == Enums.KINDS.sniper
	bullet.kind = pick_kind()
	var from = global_position + ORIGIN[data.kind] + (from_dir if from_dir else bullet_dir) * MUZZLE[data.kind]
	Signals.emit_signal("spawn", bullet, from)
	return from

func _on_FireTimer_timeout():
	if data.no_gun or data.boss:
		return
	var muzzle = MUZZLE[data.kind]
	for i in range(data.bullets_per_fire):
		var bullet_dir = dir
		if data.mode == Enums.TURRET_MODES.target:
			bullet_dir = bullet_dir.rotated((i - (data.bullets_per_fire - 1) / 2.0) * deg2rad(data.spread_angle))
			emit_bullet(bullet_dir, data.bullet_speed, dir)
		elif data.mode == Enums.TURRET_MODES.rotate:
			bullet_dir = bullet_dir.rotated(i * TAU / data.bullets_per_fire)
			var from = emit_bullet(bullet_dir, data.bullet_speed)
			Fx.puff(from, Color(1, 0.95, 0.75), 5, 0.08)
	if data.mode == Enums.TURRET_MODES.target:
		Fx.puff(global_position + ORIGIN[data.kind] + dir * (muzzle + 1.0), Color(1, 0.95, 0.75), 8 if data.kind != Enums.KINDS.guard else 6, 0.09)
	emit_signal("shot")
	Sfx.play_at(SOUNDS[data.kind], global_position, 1.0, 0.08)
	charge_played = false
	shots_left -= 1
	if shots_left > 0:
		$FireTimer.start(data.fire_time)
	else:
		$ReloadTimer.start(get_reload_time())

func _on_ReloadTimer_timeout():
	shots_left = data.ammo
	_on_FireTimer_timeout()

# ---------------------------------------------------------------- boss
# Cycles three patterns, each built to be tagged in bulk: a ring, an aimed burst, a spiral.
# Below half health it rests less between them and adds a fourth, a slowly turning cross.
func enrage():
	if enraged:
		return
	enraged = true
	boss_t = 1.6
	burst_left = 0
	boss_step = 3
	Signals.emit_signal("announce", "THE BOSS IS FURIOUS")
	Signals.emit_signal("shake", 4.0)
	Sfx.play("boss_intro", 1.25)
	Fx.ring(global_position, Globals.RED, 10, 80, 0.5)

func boss_process(delta):
	if burst_left > 0:
		burst_gap -= delta
		if burst_gap > 0.0:
			return
		burst_left -= 1
		if pattern == 0:
			for i in range(22):
				emit_bullet(Vector2.RIGHT.rotated(i * TAU / 22.0 + spiral_a), 62.0)
			spiral_a += 0.14
			Sfx.play_at("shot_shotgun", global_position, 0.8, 0.05)
			Signals.emit_signal("shake", 1.5)
			burst_gap = 0.7
		elif pattern == 1:
			emit_bullet(dir.rotated(Globals.rng.randf_range( - 0.26, 0.26)), 112.0, dir)
			Fx.puff(global_position + ORIGIN[data.kind] + dir * (MUZZLE[data.kind] + 1.0), Color(1, 0.95, 0.75), 8, 0.08)
			Sfx.play_at("shot_pistol", global_position, 1.15, 0.08)
			burst_gap = 0.085
		elif pattern == 3:
			for k in range(4):
				emit_bullet(Vector2.RIGHT.rotated(spiral_a + k * PI / 2.0), 84.0)
			spiral_a += 0.09
			Sfx.play_at("shot_drone", global_position, 0.8, 0.1)
			burst_gap = 0.13
		else:
			for k in range(2):
				emit_bullet(Vector2.RIGHT.rotated(spiral_a + k * PI), 72.0)
			spiral_a += 0.42
			Sfx.play_at("shot_drone", global_position, 1.0, 0.1)
			burst_gap = 0.075
		emit_signal("shot")
		if burst_left == 0:
			boss_t = 1.3 if enraged else 2.1
		return
	boss_t -= delta
	if boss_t <= 0.0:
		pattern = boss_step % (4 if enraged else 3)
		boss_step += 1
		burst_left = [2, 14, 26, 16][pattern]
		burst_gap = 0.0
