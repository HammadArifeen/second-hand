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
var pace = 1.0 # below 1 while its owner is slowed

const bullet_scene = preload("res://scenes/2d/bullet/bullet.tscn")
# indexed by Enums.KINDS
const SOUNDS = ["shot_pistol", "shot_shotgun", "shot_sniper", "shot_drone", "shot_pistol", "shot_shotgun", "shot_pistol", "shot_pistol", "shot_pistol", "shot_pistol", "shot_drone", "shot_pistol", "shot_pistol", "shot_drone", "whirl", "shot_pistol", "shot_drone"]
const MUZZLE = [18.0, 26.0, 29.0, 14.0, 14.0, 26.0, 10.0, 18.0, 38.0, 10.0, 20.0, 18.0, 18.0, 13.0, 12.0, 18.0, 10.0]
const ORIGIN = [Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, - 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 4), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6), Vector2(0, 2.6)]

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

# Deep freeze: nothing ticks until it thaws.
func hold(on):
	$FireTimer.paused = on
	$ReloadTimer.paused = on
	set_process(not on)

# 0..1 while a sniper is lining up a shot.
func get_charge():
	if not data or data.kind != Enums.KINDS.sniper or $ReloadTimer.is_stopped():
		return 0.0
	return clamp(1.0 - $ReloadTimer.time_left / 1.2, 0.0, 1.0)

func _process(delta):
	if pace != 1.0:
		# hand back part of the time that just went by, or take a little extra
		for timer in [$FireTimer, $ReloadTimer]:
			if not timer.is_stopped():
				timer.start(max(0.01, timer.time_left + delta * (1.0 - pace)))
	if data.mode == Enums.TURRET_MODES.target:
		var want = global_position.direction_to(Globals.target_gpos())
		if data.kind == Enums.KINDS.shield:
			# the shield turns slowly, so it can be flanked
			dir = Vector2.RIGHT.rotated(lerp_angle(dir.angle(), want.angle(), min(1.0, delta * 1.6)))
		elif data.boss and data.boss_type == 3:
			dir = Vector2.RIGHT.rotated(lerp_angle(dir.angle(), want.angle(), min(1.0, delta * 1.1)))
		else:
			dir = want
	elif data.mode == Enums.TURRET_MODES.rotate:
		dir = dir.rotated(TAU * data.rot_speed * delta)
	if data.kind == Enums.KINDS.sniper and not charge_played and not $ReloadTimer.is_stopped() and $ReloadTimer.time_left < 0.8:
		charge_played = true
		Sfx.play_at("sniper_charge", global_position)
	if data.boss:
		boss_process(delta * pace)

func pick_kind():
	if data.kind == Enums.KINDS.bomber:
		return "bomb"
	if data.kind == Enums.KINDS.magician:
		return "magic"
	if data.kind == Enums.KINDS.juggler:
		return "pin"
	if data.kind == Enums.KINDS.sniper or data.boss:
		return ""
	var r = Globals.rng.randf()
	if Globals.heat() >= 8 and r < 0.04:
		return "gold"
	if Globals.heat() >= 30 and r < 0.13:
		return "explosive"
	return ""

# opts: extra bullet properties, e.g. {"kind": "bomb"}. at: a starting point other than the muzzle.
func emit_bullet(bullet_dir, speed, from_dir = null, opts = {}, at = null):
	var bullet = bullet_scene.instance()
	bullet.dir = bullet_dir
	bullet.sender = self
	bullet.enemy_speed = speed
	bullet.sniper = data.kind == Enums.KINDS.sniper
	bullet.kind = pick_kind()
	for key in opts:
		bullet.set(key, opts[key])
	var from = global_position + ORIGIN[data.kind] + (from_dir if from_dir else bullet_dir) * MUZZLE[data.kind]
	if at != null:
		from = at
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
			var opts = {}
			if data.kind == Enums.KINDS.magician:
				opts["curve"] = 1.1 if shots_left % 2 == 0 else - 1.1
			elif data.kind == Enums.KINDS.juggler:
				opts["boom"] = true
			emit_bullet(bullet_dir, data.bullet_speed, dir, opts)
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
# Every boss cycles three patterns, each built to be tagged in bulk. Below half health it rests less
# between them and adds a fourth. BURSTS holds how many volleys each pattern has, per boss.
const BURSTS = [[2, 14, 26, 16], [12, 3, 18, 30], [3, 3, 7, 2], [2, 3, 12, 2], [4, 3, 24, 2], [9, 6, 6, 14], [9, 4, 14, 6], [2, 26, 2, 40]]
const ATTACKS = ["attack_boss", "attack_clock", "attack_demo", "attack_warden", "attack_dealer", "attack_double", "attack_conductor", "attack_astronomer"]

func enrage():
	if enraged:
		return
	enraged = true
	boss_t = 1.6
	burst_left = 0
	boss_step = 3
	Signals.emit_signal("announce", Enums.BOSS_NAMES[data.boss_type] + " IS FURIOUS")
	Signals.emit_signal("shake", 4.0)
	Sfx.play("boss_intro", 1.25)
	Fx.ring(global_position, Globals.RED, 10, 80, 0.5)

func boss_process(delta):
	if burst_left > 0:
		burst_gap -= delta
		if burst_gap > 0.0:
			return
		burst_left -= 1
		burst_gap = call(ATTACKS[data.boss_type])
		emit_signal("shot")
		if burst_left == 0:
			boss_t = 1.3 if enraged else 2.1
		return
	boss_t -= delta
	if boss_t <= 0.0:
		pattern = boss_step % (4 if enraged else 3)
		boss_step += 1
		burst_left = BURSTS[data.boss_type][pattern]
		burst_gap = 0.0

func flash_muzzle():
	Fx.puff(global_position + ORIGIN[data.kind] + dir * (MUZZLE[data.kind] + 1.0), Color(1, 0.95, 0.75), 8, 0.08)

func ring(count, speed, opts = {}):
	for i in range(count):
		emit_bullet(Vector2.RIGHT.rotated(i * TAU / count + spiral_a), speed, null, opts)
	Signals.emit_signal("shake", 1.5)

# Each attack fires one volley and returns the pause before the next.
# The Boss: a ring, an aimed burst, a spiral; then a slowly turning cross.
func attack_boss():
	if pattern == 0:
		ring(22, 62.0)
		spiral_a += 0.14
		Sfx.play_at("shot_shotgun", global_position, 0.8, 0.05)
		return 0.7
	elif pattern == 1:
		emit_bullet(dir.rotated(Globals.rng.randf_range( - 0.26, 0.26)), 112.0, dir)
		flash_muzzle()
		Sfx.play_at("shot_pistol", global_position, 1.15, 0.08)
		return 0.085
	elif pattern == 3:
		for k in range(4):
			emit_bullet(Vector2.RIGHT.rotated(spiral_a + k * PI / 2.0), 84.0)
		spiral_a += 0.09
		Sfx.play_at("shot_drone", global_position, 0.8, 0.1)
		return 0.13
	for k in range(2):
		emit_bullet(Vector2.RIGHT.rotated(spiral_a + k * PI), 72.0)
	spiral_a += 0.42
	Sfx.play_at("shot_drone", global_position, 1.0, 0.1)
	return 0.075

# The Clockmaker: clock hands ticking round, rings that freeze and then take aim, a pendulum of
# shots; then two spirals winding against each other.
func attack_clock():
	if pattern == 0:
		for speed in [58.0, 76.0, 94.0]:
			emit_bullet(Vector2.UP.rotated(spiral_a), speed)
			emit_bullet(Vector2.UP.rotated(spiral_a / 12.0 + PI), speed)
		for k in [1, 2]:
			emit_bullet(Vector2.UP.rotated(spiral_a + k * TAU / 3.0), 70.0)
		spiral_a += TAU / 12.0
		Sfx.play_at("tick", global_position, 0.8 if burst_left % 2 == 0 else 1.0, 0.0, 4.0)
		return 0.24
	elif pattern == 1:
		ring(14, 88.0, {"hang": 0.55})
		spiral_a += 0.22
		Sfx.play_at("bell", global_position, 1.4, 0.03)
		return 0.95
	elif pattern == 3:
		emit_bullet(Vector2.RIGHT.rotated(spiral_a), 76.0)
		emit_bullet(Vector2.RIGHT.rotated( - spiral_a + PI), 76.0)
		spiral_a += 0.37
		Sfx.play_at("shot_drone", global_position, 1.2, 0.1)
		return 0.075
	emit_bullet(dir.rotated(sin(burst_left * 0.5) * 0.9), 96.0, dir)
	Sfx.play_at("shot_pistol", global_position, 1.3, 0.05)
	return 0.1

# The Demolitionist: lobbed bombs, wide blasts, a carpet of bombs all round; then rings of rockets.
func attack_demo():
	if pattern == 0:
		emit_bullet(dir.rotated((burst_left - 1) * 0.45), Globals.rng.randf_range(62.0, 88.0), dir, {"kind": "bomb"})
		flash_muzzle()
		Sfx.play_at("shot_shotgun", global_position, 0.9, 0.05)
		return 0.45
	elif pattern == 1:
		for i in range(7):
			emit_bullet(dir.rotated((i - 3) * 0.23), 88.0, dir)
		flash_muzzle()
		Signals.emit_signal("shake", 1.5)
		Sfx.play_at("shot_shotgun", global_position, 0.75, 0.05)
		return 0.65
	elif pattern == 3:
		ring(12, 70.0, {"kind": "explosive"})
		spiral_a += PI / 12.0
		Sfx.play_at("shot_shotgun", global_position, 0.65, 0.05)
		return 0.8
	emit_bullet(Vector2.RIGHT.rotated(spiral_a), 50.0 + 12.0 * (burst_left % 3), null, {"kind": "bomb"})
	spiral_a += TAU * 0.382
	Sfx.play_at("shot_shotgun", global_position, 1.1, 0.05)
	return 0.2

# The Warden, behind a riot shield: a cage that closes in with one way out, a wall of shots, paired
# bursts; then walls from the sides of the room, each with a gap.
func attack_warden():
	if pattern == 0:
		cage()
		Sfx.play_at("block", Globals.player_gpos, 0.6, 0.0, 4.0)
		return 1.6
	elif pattern == 1:
		var side = dir.tangent()
		var from = global_position + ORIGIN[data.kind] + dir * 26.0
		for i in range( - 4, 5):
			emit_bullet(dir, 82.0, dir, {}, from + side * i * 11.0)
		Signals.emit_signal("shake", 1.5)
		Sfx.play_at("shot_shotgun", global_position, 0.85, 0.05)
		return 0.75
	elif pattern == 3:
		side_wall(burst_left % 2 == 0)
		Sfx.play("shot_shotgun", 0.6, 0.05)
		return 1.3
	for s in [ - 1, 1]:
		emit_bullet(dir.rotated(s * (0.1 + 0.03 * (burst_left % 4))), 104.0, dir)
	flash_muzzle()
	Sfx.play_at("shot_pistol", global_position, 1.0, 0.08)
	return 0.13

func cage():
	var count = 18
	var gap = Globals.rng.randi() % count
	var c = Globals.player_gpos
	for i in range(count):
		if (i - gap + count) % count < 4:
			continue
		var out = Vector2.RIGHT.rotated(i * TAU / count)
		var at = c + out * 74.0
		if Globals.world_rect.grow( - 3.0).has_point(at) and not Globals.in_cover(at, 2.0):
			emit_bullet( - out, 36.0, null, {}, at)

func side_wall(from_left):
	var r = Globals.world_rect
	var count = 15 if from_left else 17
	var step = (r.size.y if from_left else r.size.x) / count
	var gap = 1 + Globals.rng.randi() % (count - 5)
	for i in range(count):
		if i >= gap and i < gap + 4:
			continue
		var at = r.position + (Vector2(4, (i + 0.5) * step) if from_left else Vector2((i + 0.5) * step, 4))
		emit_bullet(Vector2.RIGHT if from_left else Vector2.DOWN, 58.0, null, {}, at)

# The Dealer throws cards: fans that curl both ways, a hand laid out in the air before it flies, a
# roulette spin that changes direction; then rings of cards that come off the walls.
func attack_dealer():
	if pattern == 0:
		for i in range(7):
			emit_bullet(dir.rotated((i - 3) * 0.2), 86.0, dir, {"kind": "card", "curve": 0.8 if burst_left % 2 == 0 else - 0.8})
		Sfx.play_at("deal", global_position, 0.8, 0.05)
		return 0.65
	elif pattern == 1:
		var from = global_position + ORIGIN[data.kind]
		for i in range(7):
			emit_bullet(dir.rotated((i - 3) * 0.42), 104.0, null, {"kind": "card", "hang": 0.32 + 0.05 * i}, from)
		Sfx.play_at("deal", global_position, 1.0, 0.05)
		return 1.0
	elif pattern == 3:
		ring(18, 74.0, {"kind": "card", "bounces": 1})
		spiral_a += TAU / 36.0
		Sfx.play_at("deal", global_position, 0.6, 0.05)
		return 1.0
	for k in range(3):
		emit_bullet(Vector2.RIGHT.rotated(spiral_a + k * TAU / 3.0), 74.0, null, {"kind": "card"})
	spiral_a += 0.24 if burst_left % 16 >= 8 else - 0.24
	Sfx.play_at("tick", global_position, 1.3, 0.05, 2.0)
	return 0.11

# The Double turns the player's own path against them: shots laid along it, shots fired from both
# sides of the mirror, shots from all four reflections; then two spirals and the path together.
func attack_double():
	if pattern == 0:
		lay_shot()
		return 0.2
	elif pattern == 1:
		var r = Globals.world_rect
		var other = Vector2(r.position.x + r.end.x - global_position.x, global_position.y)
		for s in [ - 1, 0, 1]:
			emit_bullet(dir.rotated(s * 0.2), 92.0, dir)
			if not Globals.in_cover(other, 3.0) and other.distance_to(Globals.player_gpos) > 40.0:
				emit_bullet(other.direction_to(Globals.player_gpos).rotated(s * 0.2), 92.0, null, {}, other)
		flash_muzzle()
		Fx.puff(other, Color(1, 1, 1), 8, 0.1)
		Sfx.play_at("shot_pistol", global_position, 0.85, 0.05)
		return 0.45
	elif pattern == 2:
		var c = Globals.world_rect.position + Globals.world_size / 2.0
		var off = Globals.player_gpos - c
		for m in [Vector2( - 1, 1), Vector2(1, - 1), Vector2( - 1, - 1)]:
			lay_at(c + off * m)
		Sfx.play_at("blink", global_position, 1.2, 0.05)
		return 0.5
	for k in range(2):
		emit_bullet(Vector2.RIGHT.rotated(spiral_a * (1 if k == 0 else - 1) + k * PI), 76.0)
	spiral_a += 0.45
	if burst_left % 3 == 0:
		lay_shot()
	Sfx.play_at("shot_drone", global_position, 1.1, 0.1)
	return 0.16

# A shot that waits where the player was a moment ago, then takes aim.
func lay_shot():
	var trail = Globals.player.trail
	var i = 6 + (burst_left % 4) * 5
	if i < len(trail):
		lay_at(trail[i])
	Sfx.play_at("blink", global_position, 1.5, 0.08, - 4.0)

func lay_at(at):
	# never right on top of the player
	if at.distance_to(Globals.player_gpos) < 26.0:
		at = Globals.player_gpos + Vector2.RIGHT.rotated(Globals.rng.randf() * TAU) * 46.0
	if Globals.world_rect.grow( - 3.0).has_point(at) and not Globals.in_cover(at, 2.0):
		emit_bullet(at.direction_to(Globals.player_gpos), 92.0, null, {"hang": 0.02}, at)
		Fx.flash(at, Color(1, 0.4, 0.4), 9, 0.2)

# The Conductor plays everything to a beat: five-line staves that sway, rings that swell, a fan that
# keeps time from side to side; then notes that gather all round the player and come in together.
const SCALE = [1.0, 1.122, 1.26, 1.335, 1.498, 1.682, 1.888, 2.0]

func attack_conductor():
	if pattern == 0:
		var side = dir.tangent()
		var from = global_position + ORIGIN[data.kind] + dir * 24.0 + side * sin(burst_left * 0.85) * 30.0
		for i in range( - 2, 3):
			emit_bullet(dir, 92.0, dir, {"kind": "note"}, from + side * i * 9.0)
		play_note(burst_left)
		return 0.26
	elif pattern == 1:
		var k = 3 - burst_left
		ring(10 + 4 * k, 54.0 + 13.0 * k, {"kind": "note"})
		spiral_a += 0.3
		play_note(k * 2, 0.5)
		return 0.5
	elif pattern == 3:
		var c = Globals.player_gpos
		for i in range(9):
			var at = c + Vector2.RIGHT.rotated(i * TAU / 9.0 + burst_left * 0.35) * 70.0
			if Globals.world_rect.grow( - 3.0).has_point(at) and not Globals.in_cover(at, 2.0):
				emit_bullet(at.direction_to(c), 90.0, null, {"kind": "note", "hang": 0.02}, at)
				Fx.flash(at, Color("ff6ab0"), 8, 0.2)
		play_note(burst_left, 0.75)
		return 0.8
	var swing = 0.55 if burst_left % 2 == 0 else - 0.55
	for i in range( - 2, 3):
		emit_bullet(dir.rotated(swing + i * 0.13), 100.0, dir, {"kind": "note"})
	flash_muzzle()
	play_note(4 if burst_left % 2 == 0 else 0)
	return 0.3

func play_note(step, pitch = 1.0):
	Sfx.play_at("note", global_position, pitch * SCALE[int(abs(step)) % len(SCALE)], 0.0, 2.0)

# The Astronomer: planets that circle and then fly off, a meteor shower across the room, a
# constellation that fires star by star; then a black hole that drags the player in.
func attack_astronomer():
	if pattern == 0:
		for i in range(14):
			var outer = i % 2 == 0
			emit_bullet(dir, 104.0 if outer else 84.0, null, {"kind": "planet", "orbit": {"a": i * TAU / 14.0, "r": 48.0 if outer else 30.0, "w": 2.2 if outer else - 2.8, "t": 1.3 + 0.06 * i}}, global_position)
		Sfx.play_at("blink", global_position, 0.7, 0.03)
		return 2.0
	elif pattern == 1:
		var r = Globals.world_rect
		var slant = 0.5 if boss_step % 2 == 0 else - 0.5
		var x = Globals.rng.randf_range(r.position.x - 60.0 * max(slant, 0.0) * 2.0, r.end.x + 60.0 * max( - slant, 0.0) * 2.0)
		x = clamp(x, r.position.x + 3.0, r.end.x - 3.0)
		emit_bullet(Vector2(slant, 1.0).normalized(), 112.0, null, {"kind": "star"}, Vector2(x, r.position.y + 3.0))
		if burst_left % 3 == 0:
			Sfx.play_at("whirl", Vector2(x, 20), 1.3, 0.1)
		return 0.11
	elif pattern == 3:
		for k in range(3):
			emit_bullet(Vector2.RIGHT.rotated(spiral_a + k * TAU / 3.0), 70.0, null, {"kind": "planet"})
		spiral_a += 0.31
		if burst_left % 4 == 0:
			Sfx.play_at("whirl", global_position, 0.6, 0.05)
		return 0.15
	var c = Globals.player_gpos
	var turn = Globals.rng.randf() * TAU
	for i in range(7):
		var at = c + Vector2.RIGHT.rotated(turn + i * TAU * 3.0 / 7.0) * 72.0
		if Globals.world_rect.grow( - 3.0).has_point(at) and not Globals.in_cover(at, 2.0):
			emit_bullet(at.direction_to(c), 118.0, null, {"kind": "star", "hang": 0.02, "pause": 0.55 + 0.16 * i}, at)
			Fx.flash(at, Color("ffe27a"), 9, 0.25)
	Sfx.play_at("bell", c, 1.6, 0.03)
	return 1.9
