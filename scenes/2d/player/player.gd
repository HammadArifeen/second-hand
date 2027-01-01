extends Area2D

const Rig = preload("res://scripts/rig.gd")
const DECOY = preload("res://scenes/2d/player/decoy.gd")

const HURT_R = 2.6
const BASE_TAG_R = 7.0
const BASE_SPEED = 90.0
const BASE_DASH_SPEED = 120.0
const BASE_CHARGE_TIME = 3.0
const GHOST_TIME = 1.0
const SHIELD_RECHARGE = 20.0

var speed = BASE_SPEED
var dash_speed = BASE_DASH_SPEED
var dash_slowdown = 0.1
var tag_r = BASE_TAG_R
var base_tag_r = BASE_TAG_R
var rush_t = 0.0
var magnet_t = 0.0
var double_t = 0.0 # every return fires twice
var most = {"rush": 1.0, "magnet": 1.0, "double": 1.0} # how long each lasted when picked up
const RUSH_TIME = 8.0
const MAGNET_TIME = 10.0
const DOUBLE_TIME = 12.0
const FREEZE_TIME = 4.0
var trail = [] # where the player has been, a point every tenth of a second, newest first
var trail_t = 0.0
var walking = false
var echoes = [] # shots Echo will repeat: [position, direction, sender]
var echo_t = 0.0
const ECHO_TIME = 0.45
var glide = Vector2.ZERO # current velocity; only differs from the one asked for on ice
var stall_n = 0 # stalls so far, for the cuckoo clock
var stall_from = Vector2.ZERO # where the current stall began
var stones = [0.0, 0.0] # seconds until each satellite is back
var stone_a = 0.0
const STONE_R = 19.0
const STONE_TIME = 4.0
const STOPWATCH_MIN = 0.34 # charge the stopwatch needs before it can start
var max_hp = 3

enum STATES{dodge, slowdown, ghost}
var state = STATES.dodge setget set_state

var hp = 3 setget set_hp

var time = 0.0
var max_time = BASE_CHARGE_TIME
var slow_stretch = 1.0

var offset = Vector2(8, 8)
var bounds = Rect2(Globals.world_rect.position + offset, Globals.world_size - 2 * offset)

var dead = true

var ghost_left = 0.0
var walk_t = 0.0
var facing = - PI / 2
var aura = 0.0
var flash = 0.0
var shield_ready = false
var shield_timer = 0.0
var slip_t = 0.0 # Slipstream burst after a near miss
var second_used = false
var release = false # the player asked to let time go early
var next_tick = 0
var beat_t = 0.0
var ribbon = [] # recent positions, drawn as a streak while time is stalled
const TICKS = [0.9, 0.6, 0.3] # seconds before a stall at which the watch ticks
const GRAZE_WIND = 0.04 # share of a full watch gained by a near miss
const BORROW_TIME = 0.14 # seconds each tag adds to a stall, per level
const SLIP_TIME = 1.2
const RELEASE_KEEP = 0.5 # share of the unused stall that carries over as charge

var rig
var look = Vector2.DOWN
var tag_ring: Sprite
var ticks: Sprite
var glow: Sprite
var shield_ring: Sprite

const key_to_dir = {
	"up": Vector2.UP, 
	"down": Vector2.DOWN, 
	"left": Vector2.LEFT, 
	"right": Vector2.RIGHT
}

func _ready():
	Globals.player = self
	Signals.connect("reset", self, "on_reset")
	Signals.connect("upgrade_picked", self, "on_upgrade")
	Signals.connect("enemy_killed", self, "on_kill")
	build()

func build():
	glow = Sprite.new()
	glow.texture = preload("res://assets/gfx/glow.png")
	glow.material = Fx.add_material
	glow.modulate = Globals.CYAN
	glow.z_as_relative = false
	glow.z_index = 0
	add_child(glow)
	
	ticks = Sprite.new()
	ticks.texture = preload("res://assets/gfx/ring_ticks.png")
	ticks.material = Fx.add_material
	ticks.modulate = Globals.CYAN
	add_child(ticks)
	
	tag_ring = Sprite.new()
	tag_ring.texture = preload("res://assets/gfx/ring.png")
	tag_ring.material = Fx.add_material
	tag_ring.modulate = Globals.CYAN_HI
	add_child(tag_ring)
	
	shield_ring = Sprite.new()
	shield_ring.texture = preload("res://assets/gfx/ring.png")
	shield_ring.modulate = Globals.GOLD
	shield_ring.scale = Vector2(1, 1) * 11.0 * 0.25 / 29.0
	shield_ring.visible = false
	add_child(shield_ring)
	
	rig = Rig.new()
	add_child(rig)
	rig.setup("hitman")
	dress()
	Records.connect("changed", self, "dress")

func dress():
	rig.set_hat("hat_" + Records.hat, Records.HATS[Records.hat])
	rig.item.texture = load("res://assets/gfx/p_" + Modes.get_def(Modes.WATCHES, Modes.watch)["icon"] + ".png")

func get_bar_prog():
	return time / max_time

func apply_upgrades():
	max_time = BASE_CHARGE_TIME * pow(0.8, Upgrades.level("quick"))
	slow_stretch = 1.0 + 0.3 * Upgrades.level("long")
	if Upgrades.level("overclock") > 0:
		max_time *= 0.6
		slow_stretch *= 0.75
	if Upgrades.level("greed") > 0:
		max_time *= 1.15
	if Modes.watch == "hour":
		max_time *= 1.25
		slow_stretch *= 1.4
	elif Modes.watch == "alarm":
		slow_stretch *= 0.65
	if Upgrades.level("cracked") > 0:
		slow_stretch *= 1.5
	if Modes.current == "oneshot":
		max_time *= 0.75
	if Modes.is_on("double"):
		max_time *= 0.7
	base_tag_r = BASE_TAG_R * (1.0 + 0.35 * Upgrades.level("wide"))
	var move = 1.0 + 0.12 * Upgrades.level("speed")
	speed = BASE_SPEED * move
	dash_speed = BASE_DASH_SPEED * move
	max_hp = max(1, 3 + Upgrades.level("life") - Upgrades.level("glass") - Upgrades.level("blood"))
	if Modes.current in ["oneshot", "clock"]:
		max_hp = 1

# Deep Pockets makes everything that runs on a timer last longer.
func lasting():
	return (1.0 + 0.5 * Upgrades.level("pockets")) * (1 + Upgrades.level("jinx"))

# The cuckoo clock saves up: every third stall is the long one.
func grand():
	return Modes.watch == "cuckoo" and stall_n % 3 == 0

# How long this stall is, next to an ordinary one.
func stretch():
	if Modes.watch != "cuckoo":
		return slow_stretch
	return slow_stretch * (2.0 if grand() else 0.8)

# The stopwatch waits for the player instead of going off by itself.
func by_hand():
	return Modes.watch == "stop"

func ready_to_stall():
	return by_hand() and state == STATES.dodge and time >= max_time * STOPWATCH_MIN

func on_upgrade(id):
	apply_upgrades()
	if id == "life":
		self.hp = max_hp
	if id == "glass" or id == "blood":
		hp = min(hp, max_hp)
	if id == "shield":
		shield_ready = true
	time = min(time, max_time)

func _process(delta):
	var rdelta = Globals.real(delta)
	rush_t = max(0.0, rush_t - rdelta)
	magnet_t = max(0.0, magnet_t - rdelta)
	double_t = max(0.0, double_t - rdelta)
	slip_t = max(0.0, slip_t - rdelta)
	tag_r = base_tag_r * (1.8 if magnet_t > 0.0 else 1.0)
	update()
	
	if not dead:
		if self.state == STATES.dodge and not by_hand() and $GhostBuffer.is_stopped() and max_time - time < $GhostBuffer.wait_time:
			$GhostBuffer.start()
		
		if (self.state != STATES.slowdown and not by_hand() and time >= max_time) or (release and ready_to_stall()):
			self.state = STATES.slowdown
			Globals.tags = 0
			stall_n += 1
			stall_from = global_position
			Sfx.play("slow_start")
			if grand():
				Sfx.play("cuckoo")
				Signals.emit_signal("popup", "CUCKOO!", global_position, Globals.GOLD)
			rig.pop(0.4)
			Signals.emit_signal("shake", 2.0)
			Signals.emit_signal("slowdown_started")
			Fx.ring(global_position, Globals.CYAN, 6, 150, 0.09)
		elif self.state == STATES.slowdown and (time == 0.0 or release):
			echoes = []
			echo_t = ECHO_TIME
			time *= RELEASE_KEEP
			self.state = STATES.dodge
			rig.pop( - 0.3)
			Signals.emit_signal("shake", 2.5 if Globals.tags > 0 else 1.5)
			Sfx.play("slow_end")
			if Globals.tags > 0:
				Sfx.play("return")
			Signals.emit_signal("slowdown_over")
			Signals.emit_signal("returned", Globals.tags, global_position)
			Fx.ring(global_position, Globals.CYAN, tag_r, 60, 0.35)
			aftershock()
			if Globals.tags >= 5:
				time = min(max_time * 0.9, time + 0.25 * Upgrades.level("encore") * max_time)
			leave_decoy()
			$GhostBuffer.start()
		
		release = false
		if self.state == STATES.slowdown:
			# a stall always lasts BASE_CHARGE_TIME * slow_stretch real seconds, however fast the watch winds
			time -= delta / dash_slowdown / stretch() * max_time / BASE_CHARGE_TIME
		else:
			time += delta * winding()
			if not by_hand():
				count_in()
		time = clamp(time, 0, max_time)
		heartbeat(rdelta)
		repeat_shots(delta)
		keep_trail(rdelta)
		if Upgrades.level("orbit") > 0:
			turn_stones(delta)
		
		if Upgrades.level("shield") > 0 and not shield_ready:
			shield_timer -= delta
			if shield_timer <= 0:
				shield_ready = true
				Fx.ring(global_position, Globals.GOLD, 20, 10, 0.3, false)
		
		if self.state == STATES.ghost:
			ghost_left -= rdelta
			if ghost_left <= 0:
				self.state = STATES.dodge
	else:
		time = 0
		self.state = STATES.dodge
	
	var dir = Vector2.ZERO
	for key in key_to_dir:
		dir += key_to_dir[key] * Input.get_action_strength(key)
	dir = dir.limit_length(1.0)
	walking = dir.length() > 0.2
	
	if not dead or $DieTimer.is_stopped():
		var want = dir * (dash_speed if state == STATES.slowdown else speed) * (1.35 if rush_t > 0.0 else 1.0) * (1.3 if slip_t > 0.0 else 1.0) * Globals.slow_factor * Globals.drag(global_position)
		# on fresh ice it takes a while to get going, and to stop
		glide = glide.linear_interpolate(want, min(1.0, rdelta * (4.0 if state == STATES.slowdown else 1.9))) if Globals.ice else want
		self.position += glide * rdelta + Globals.carry(global_position, delta)
		if Globals.pull.size() > 0 and not dead and global_position.distance_to(Globals.pull["c"]) > 18.0:
			self.position += global_position.direction_to(Globals.pull["c"]) * Globals.pull["k"] * delta
	self.position.x = clamp(self.position.x, bounds.position.x, bounds.end.x)
	self.position.y = clamp(self.position.y, bounds.position.y, bounds.end.y)
	self.position = Globals.push_out(self.position, 5.0)["pos"]
	
	if Globals.hitstop > 0.0:
		Globals.hitstop -= rdelta
		Engine.time_scale = 0.02
	elif state == STATES.slowdown:
		Engine.time_scale = dash_slowdown
	elif dead and not $DieTimer.is_stopped():
		Engine.time_scale = 0.2
	else:
		Engine.time_scale = 1.0
	
	$CollisionShape2D.shape.radius = tag_r if state == STATES.slowdown else HURT_R
	
	animate(dir, rdelta)

# Bullets already touching the player when time stalls never "enter" the tag ring, so ask for them.
func _physics_process(_delta):
	if state == STATES.slowdown and not dead:
		for area in get_overlapping_areas():
			if area.has_method("hurts_player") and area.hurts_player():
				area.send_back()

func _unhandled_input(event):
	if not dead and event.is_action_pressed("release"):
		press()

# Space, a gamepad button or a second finger: lets time go early, or starts the stopwatch.
func press():
	if state == STATES.slowdown or ready_to_stall():
		release = true

func winding():
	var k = 1.0 + 0.4 * Upgrades.level("last") if hp == 1 and max_hp > 1 else 1.0
	if Modes.watch == "step":
		k *= 1.6 if walking else 0.2
	return k

# Afterimage.
func leave_decoy():
	var lvl = Upgrades.level("decoy")
	if lvl <= 0:
		return
	var decoy = Node2D.new()
	decoy.set_script(DECOY)
	decoy.left = 2.0 * lvl + (1.0 if Upgrades.level("mirage") > 0 else 0.0)
	decoy.bang = Upgrades.level("mirage") > 0
	Signals.emit_signal("spawn", decoy, stall_from)

func stone_at(i):
	return Vector2.RIGHT.rotated(stone_a + i * PI) * STONE_R

# Satellites. They let bullets be during a stall, when the player wants to tag them.
func turn_stones(delta):
	stone_a = fmod(stone_a + delta * 3.4, TAU)
	for i in range(len(stones)):
		stones[i] = max(0.0, stones[i] - delta)
	if state == STATES.slowdown:
		return
	for node in Globals.world.get_children():
		if not node.has_method("hurts_player") or node.dead or not node.hurts_player():
			continue
		for i in range(len(stones)):
			if stones[i] <= 0.0 and node.global_position.distance_to(global_position + stone_at(i)) < 6.5:
				stones[i] = STONE_TIME
				Sfx.play_at("block", node.global_position, 1.4, 0.05)
				Fx.chunks(node.global_position, Color("b98cff"), 5, 130, 0.7)
				node.die()
				break

func keep_trail(rdelta):
	trail_t -= rdelta
	if trail_t <= 0.0:
		trail_t = 0.1
		trail.push_front(global_position)
		if len(trail) > 30:
			trail.pop_back()

# Bullets report here as they leave, in case Echo wants to repeat them.
func remember(gpos, shot_dir, sender):
	if Upgrades.level("echo") > 0 and len(echoes) < 30:
		if len(echoes) == 0:
			echo_t = ECHO_TIME
		echoes.append([gpos, shot_dir, sender])

func repeat_shots(delta):
	if len(echoes) == 0 or state == STATES.slowdown:
		return
	echo_t -= delta
	if echo_t > 0.0:
		return
	for e in echoes:
		var shot = load("res://scenes/2d/bullet/bullet.tscn").instance()
		shot.state = shot.STATES.shot_player
		shot.is_clone = true
		shot.echo = true
		shot.sender = e[2]
		shot.dir = e[0].direction_to(e[2].global_position) if is_instance_valid(e[2]) else e[1]
		Signals.emit_signal("spawn", shot, e[0])
	echoes = []
	Sfx.play("return", 1.3, 0.0, - 4.0)

# Perpetual Motion.
func on_kill():
	if Upgrades.level("perpetual") > 0 and state != STATES.slowdown:
		time = min(max_time, time + 0.1 * max_time)

# The watch ticks three times just before time stalls.
func count_in():
	var left = max_time - time
	if left > TICKS[0]:
		next_tick = 0
	elif next_tick < len(TICKS) and left <= TICKS[next_tick]:
		Sfx.play("tick", 1.0 + 0.12 * next_tick, 0.0, 6.0)
		next_tick += 1

func heartbeat(rdelta):
	if hp > 1 or max_hp <= 1:
		beat_t = 0.0
		return
	beat_t -= rdelta
	if beat_t <= 0.0:
		beat_t = 1.25
		Sfx.play("heartbeat")

# A bullet went by without hitting: the scare winds the watch a little.
func graze(gpos):
	if dead or state != STATES.dodge or not $GhostBuffer.is_stopped():
		return
	Records.on_graze()
	time = min(time + max_time * GRAZE_WIND * (1 + Upgrades.level("shave")), max_time)
	if Upgrades.level("slipstream") > 0:
		slip_t = SLIP_TIME
	Sfx.play("graze", 1.0, 0.12, 0.0, 50)
	Fx.flash(gpos, Globals.CYAN_HI, 7, 0.16)
	Fx.burst(global_position, Globals.CYAN_HI, 3, 90, "spark", 0.25, 0.7)

# Borrowed Time: every bullet tagged buys a little more of the stall.
func on_tag():
	var lvl = Upgrades.level("borrowed")
	if lvl > 0 and state == STATES.slowdown:
		time = min(max_time, time + BORROW_TIME * lvl * max_time / BASE_CHARGE_TIME / stretch())

# Ends the run from the pause menu.
func give_up():
	if not dead:
		second_used = true
		hp = 1
		self.hp = 0

func animate(dir, rdelta):
	if dir != Vector2.ZERO:
		look = dir
	# after the death burst the hitman comes back as a see-through ghost, so you can steer to the rewind mark
	var ghost = dead and not Globals.world.first_run and $DieTimer.is_stopped()
	rig.visible = not dead or ghost
	rig.moving = dir != Vector2.ZERO
	rig.lean_x = dir.x
	rig.aim = look
	rig.stall = state == STATES.slowdown and not dead
	
	var blink = 1.0
	if state == STATES.ghost:
		blink = 0.35 if int(ghost_left * 12.0) % 2 == 0 else 0.9
	rig.alpha = 0.5 + 0.12 * sin(OS.get_ticks_msec() * 0.008) if ghost else blink
	
	flash = max(0.0, flash - rdelta * 5.0)
	rig.flash = flash
	rig.tick(min(rdelta, 0.05) if Globals.hitstop <= 0.0 else 0.0)
	
	var target = 1.0 if state == STATES.slowdown and not dead else 0.0
	aura = move_toward(aura, target, rdelta * 7.0)
	var pulse = 0.5 + 0.5 * sin(OS.get_ticks_msec() * 0.012)
	tag_ring.visible = aura > 0.01
	ticks.visible = aura > 0.01
	glow.visible = aura > 0.01
	tag_ring.scale = Vector2(1, 1) * tag_r * (0.6 + 0.4 * aura) * 0.25 / 29.0
	tag_ring.modulate.a = aura * (0.75 + 0.25 * pulse)
	ticks.scale = Vector2(1, 1) * (tag_r + 9.0) * 0.25 / 29.0
	ticks.rotation -= rdelta * 0.5
	ticks.modulate.a = aura * 0.7
	glow.scale = Vector2(1, 1) * (tag_r + 14.0) / 16.0 * 0.25
	glow.modulate.a = aura * 0.4
	
	if state == STATES.slowdown and not dead:
		ribbon.push_front(global_position + Vector2(0, 5))
		if len(ribbon) > 14:
			ribbon.pop_back()
	elif len(ribbon) > 0:
		ribbon.pop_back()
	
	shield_ring.visible = shield_ready and not dead
	shield_ring.rotation += rdelta

func aftershock():
	var lvl = Upgrades.level("shock") + (2 if Modes.watch == "alarm" else 0)
	if lvl <= 0:
		return
	var radius = 56.0 * (1.6 if Upgrades.level("storm") > 0 else 1.0)
	if Upgrades.level("storm") > 0:
		for node in Globals.world.get_children():
			if node.has_method("hurts_player") and node.hurts_player() and node.global_position.distance_to(global_position) < radius:
				node.die()
	Fx.ring(global_position, Globals.GOLD, 8, radius, 0.3)
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if is_instance_valid(enemy) and not enemy.dead and enemy.global_position.distance_to(global_position) < radius:
			enemy.knock(global_position.direction_to(enemy.global_position))
			enemy.hp -= 10 * lvl

func _on_Player_area_entered(area):
	if not area.has_method("hurts_player") or not area.hurts_player():
		return
	
	if state == STATES.slowdown:
		area.send_back()
	elif melee_hit():
		area.die()

# Takes a hit if vulnerable (used by bullets, runners and hazards). Returns true if it landed.
func melee_hit():
	if state != STATES.dodge or not $GhostBuffer.is_stopped() or dead:
		return false
	if shield_ready:
		shield_ready = false
		shield_timer = SHIELD_RECHARGE
		Sfx.play("slow_end", 1.4)
		Fx.ring(global_position, Globals.GOLD, 6, 40, 0.3)
		Fx.chunks(global_position, Globals.GOLD, 8, 160)
		self.state = STATES.ghost
		return true
	if Modes.current == "clock":
		# nothing to lose here but time
		Globals.world.lose_time()
		hurt()
		return true
	self.hp -= 1
	return true

# Timed pickups.
func give(kind):
	rig.pop(0.3)
	if kind == "wind":
		time = max_time
		Signals.emit_signal("popup", "FULL WIND", global_position, Globals.CYAN_HI)
	elif kind == "rush":
		rush_t = RUSH_TIME * lasting()
		most["rush"] = rush_t
		Signals.emit_signal("popup", "RUSH", global_position, Globals.ORANGE)
	elif kind == "magnet":
		magnet_t = MAGNET_TIME * lasting()
		most["magnet"] = magnet_t
		Signals.emit_signal("popup", "MAGNET", global_position, Color("b98cff"))
	elif kind == "armor":
		shield_ready = true
		Signals.emit_signal("popup", "ARMOR", global_position, Globals.GOLD)
	elif kind == "recall":
		recall()
	elif kind == "purse":
		Globals.world.earn(8)
		Sfx.play("coin")
		Signals.emit_signal("popup", "COG POUCH", global_position, Globals.GOLD)
	elif kind == "double":
		double_t = DOUBLE_TIME * lasting()
		most["double"] = double_t
		Signals.emit_signal("popup", "DOUBLE SHOT", global_position, Color("ff8aa0"))
	elif kind == "freeze":
		for enemy in get_tree().get_nodes_in_group("enemy"):
			if is_instance_valid(enemy) and not enemy.dead:
				enemy.freeze(FREEZE_TIME * lasting())
		Sfx.play("freeze")
		Fx.ring(global_position, Color("9fe4ff"), 8, 170, 0.45)
		Signals.emit_signal("popup", "DEEP FREEZE", global_position, Color("9fe4ff"))

# Sends back every bullet in the room. During a stall it tags them instead, and they leave with the rest.
func recall():
	var stalled = state == STATES.slowdown
	if not stalled:
		Globals.tags = 0
	var sent = []
	for node in Globals.world.get_children():
		if node.has_method("hurts_player") and not node.dead and node.hurts_player():
			node.send_back()
			sent.append(node)
	Sfx.play("recall")
	Fx.ring(global_position, Globals.CYAN, 8, 170, 0.45)
	if not stalled:
		for node in sent:
			node.on_slowdown_over()
		Signals.emit_signal("returned", len(sent), global_position)
	Signals.emit_signal("popup", "RECALL", global_position + Vector2(0, 14), Globals.CYAN_HI)

func _draw():
	if dead:
		return
	for i in range(1, len(ribbon)):
		var k = 1.0 - float(i) / len(ribbon)
		draw_line(ribbon[i - 1] - global_position, ribbon[i] - global_position, Color(0.24, 0.94, 0.88, 0.45 * k), 9.0 * k, true)
	if rush_t > 0.0:
		draw_arc(Vector2.ZERO, 13.0, - PI / 2, - PI / 2 + TAU * rush_t / most["rush"], 32, Globals.ORANGE, 1.6, true)
	if magnet_t > 0.0:
		draw_arc(Vector2.ZERO, 15.5, - PI / 2, - PI / 2 + TAU * magnet_t / most["magnet"], 32, Color("b98cff"), 1.6, true)
	if double_t > 0.0:
		draw_arc(Vector2.ZERO, 18.0, - PI / 2, - PI / 2 + TAU * double_t / most["double"], 32, Color("ff8aa0"), 1.6, true)
	if Upgrades.level("orbit") > 0:
		for i in range(len(stones)):
			var k = 1.0 if stones[i] <= 0.0 else 0.35
			draw_circle(stone_at(i), 3.9 * k, Globals.INK)
			draw_circle(stone_at(i), 2.9 * k, Color(0.73, 0.55, 1.0, 1.0 if k == 1.0 and state != STATES.slowdown else 0.5))

func set_hp(new):
	new = min(new, max_hp)
	if new < hp and OS.is_debug_build() and OS.get_environment("SH_GOD") != "":
		return
	if new <= 0 and not dead and not second_used and Upgrades.level("second") > 0:
		# Second Wind: back on one life with the watch full
		second_used = true
		new = 1
		hp = 2
		time = max_time
		Signals.emit_signal("edge_spent", "second")
		Signals.emit_signal("announce", "SECOND WIND")
		Sfx.play("recall", 0.8)
		Fx.ring(global_position, Globals.CYAN, 6, 120, 0.5)
	var diff = new - hp
	hp = new
	
	if not is_inside_tree():
		return
	
	if hp <= 0:
		if not dead:
			dead = true
			Sfx.play("death")
			Fx.chunks(global_position, Globals.CYAN, 14, 240, 1.3)
			Fx.chunks(global_position, Color("2b2f3a"), 8, 180, 1.1)
			Fx.puff(global_position, Color(1, 1, 1), 22, 0.16)
			Fx.ring(global_position, Globals.CYAN, 6, 90, 0.5)
			Fx.flash(global_position, Color(1, 1, 1), 60, 0.25)
			$DieTimer.start()
			Signals.emit_signal("shake", 4.0)
			Signals.emit_signal("player_hurt")
			Signals.emit_signal("game_over")
	elif diff < 0:
		if Upgrades.level("spite") > 0:
			spite()
		hurt()

func hurt():
	Sfx.play("hurt")
	flash = 1.0
	rig.hit()
	Globals.hitstop = 0.12
	self.state = STATES.ghost
	Fx.chunks(global_position, Globals.RED, 8, 190, 1.0)
	Fx.puff(global_position, Color(1, 1, 1), 14, 0.12)
	Fx.ring(global_position, Globals.RED, 6, 46, 0.3)
	Signals.emit_signal("shake", 3.0)
	Signals.emit_signal("player_hurt")

func spite():
	for node in Globals.world.get_children():
		if node.has_method("hurts_player") and not node.dead and node.hurts_player():
			node.die()
	Fx.ring(global_position, Globals.RED, 8, 190, 0.4)
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if is_instance_valid(enemy) and not enemy.dead:
			enemy.hp -= 10

func set_state(new):
	if new == state:
		return
	state = new
	if state == STATES.ghost:
		ghost_left = GHOST_TIME

func on_reset():
	apply_upgrades()
	dress()
	shield_ready = false
	shield_timer = 0.0
	rush_t = 0.0
	magnet_t = 0.0
	double_t = 0.0
	trail = []
	echoes = []
	slip_t = 0.0
	stall_n = 0
	glide = Vector2.ZERO
	stones = [0.0, 0.0]
	second_used = false
	self.hp = max_hp
	dead = false
	time = 0.0
	release = false
	ribbon = []
