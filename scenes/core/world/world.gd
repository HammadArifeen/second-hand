extends Node2D

const enemy_scene = preload("res://scenes/2d/enemy/enemy.tscn")
const wave_scene = preload("res://scenes/2d/wave/wave.tscn")
const pickup_scene = preload("res://scenes/2d/pickup/pickup.tscn")

var enemy_count = 0
var max_enemies = 2
var pos_queue = []

var mods = []
var mod_i = 0

var score = 0

var spawn_r = 64

var dead = true
var first_run = true
var pending_upgrades = 0
var boss_due = false
var boss_alive = false
var boss_n = 0
var boss = null
var decals
var heart_base = 10.0
const TIMED = ["wind", "rush", "magnet", "recall", "armor", "freeze", "double"]
var kills = 0 # every kill, also in a boss rush, where the score counts bosses
var contracts
var boss_order = [] # the bosses, shuffled for each run

var bg: Sprite
var textures = {}

func _ready():
	Globals.world = self
	Signals.connect("spawn", self, "spawn")
	Signals.connect("enemy_killed", self, "on_enemy_killed")
	Signals.connect("game_over", self, "on_game_over")
	Signals.connect("reset", self, "on_reset")
	Signals.connect("env_changed", self, "on_env_changed")
	Signals.connect("upgrade_picked", self, "on_upgrade_picked")
	Signals.connect("drop", self, "on_drop")
	Signals.connect("boss_killed", self, "on_boss_killed")
	heart_base = $HeartTimer.wait_time
	for mod in Enums.MODS.values():
		if mod != Enums.MODS.none:
			mods.append(mod)
	
	bg = Sprite.new()
	bg.centered = false
	bg.scale = Vector2(0.25, 0.25)
	bg.z_index = - 50
	add_child(bg)
	decals = Node2D.new()
	decals.set_script(preload("res://scenes/core/world/decals.gd"))
	add_child(decals)
	for e in Environments.LIST:
		textures[e["key"]] = load(e["texture"])
	Globals.next_env()
	var ambient = Node2D.new()
	ambient.set_script(preload("res://scenes/core/world/ambient.gd"))
	add_child(ambient)
	var hazards = Node2D.new()
	hazards.set_script(preload("res://scenes/core/world/hazards.gd"))
	add_child(hazards)
	contracts = Node.new()
	contracts.set_script(preload("res://scenes/core/world/contracts.gd"))
	add_child(contracts)

func on_env_changed():
	bg.texture = textures[Globals.env["key"]]

func _process(_delta):
	if dead:
		return
	
	# the Warden keeps two guards around, the others one
	var cap = max_enemies
	if boss_alive:
		cap = min(max_enemies, 3 if boss and is_instance_valid(boss) and boss.data.boss_type == 3 else 2)
	if enemy_count < cap and $EnemyTimer.is_stopped():
		$EnemyTimer.start()

func spawn_enemy():
	enemy_count += 1
	
	var data = EnemyData.new()
	if boss_due and not boss_alive:
		boss_due = false
		boss_alive = true
		boss_n += 1
		data.roll(Enums.KINDS.boss)
		if len(boss_order) == 0:
			boss_order = Modes.boss_order()
		data.boss_type = boss_order.pop_front()
		data.max_hp = 130 + 45 * boss_n if Modes.current == "rush" else 160 + 60 * boss_n
		Signals.emit_signal("announce", Enums.BOSS_NAMES[data.boss_type])
		Sfx.play("boss_intro")
	else:
		data.generate(Globals.heat())
		# the ones that do not shoot need company, and one of each at a time is plenty
		if data.no_gun and (enemy_count <= 1 or count_kind(Enums.KINDS.runner) + count_kind(Enums.KINDS.thief) >= 1):
			data.roll(Enums.KINDS.guard)
		if data.kind in [Enums.KINDS.medic, Enums.KINDS.magician, Enums.KINDS.agent, Enums.KINDS.engineer] and count_kind(data.kind) >= 1:
			data.roll(Enums.KINDS.guard)
		if data.kind == Enums.KINDS.thief and Records.first_time("thief"):
			Signals.emit_signal("announce", "THIEF! CATCH IT DURING A STALL")
		elif data.kind == Enums.KINDS.magician and Records.first_time("magician"):
			Signals.emit_signal("announce", "A MAGICIAN: WATCH THE CURVE")
		elif data.kind == Enums.KINDS.agent and Records.first_time("agent"):
			Signals.emit_signal("announce", "TIME AGENT: STALLS DO NOT STOP HIM")
		elif data.kind == Enums.KINDS.engineer and Records.first_time("engineer"):
			Signals.emit_signal("announce", "ENGINEER: BEAT HIM TO STOP HIS SENTRIES")
		var heat = Globals.heat()
		var odds = clamp(0.12 + (heat - 60) * 0.002, 0.12, 0.3)
		if Modes.is_on("elite"):
			odds = 0.4
		if heat >= (5 if Modes.is_on("elite") else 15) and Globals.rng.randf() < odds:
			data.elite = true
			data.max_hp *= 2.0
			data.fire_time *= 0.8
	var enemy = enemy_scene.instance()
	enemy.data = data
	if data.boss:
		boss = enemy
	var wave = wave_scene.instance()
	wave.enemy = enemy
	
	spawn(wave, get_pos())

func count_kind(kind):
	var n = 0
	for e in get_tree().get_nodes_in_group("enemy"):
		if is_instance_valid(e) and not e.dead and e.data and e.data.kind == kind:
			n += 1
	return n

func on_drop(gpos, kind):
	if dead:
		return
	if kind == "random":
		kind = TIMED[Globals.rng.randi() % len(TIMED)]
	var p = pickup_scene.instance()
	p.kind = kind
	var pos = Globals.push_out(gpos, 10.0)["pos"]
	pos.x = clamp(pos.x, Globals.world_rect.position.x + 10, Globals.world_rect.end.x - 10)
	pos.y = clamp(pos.y, Globals.world_rect.position.y + 10, Globals.world_rect.end.y - 10)
	spawn(p, pos)

func on_boss_killed(gpos):
	if Modes.current == "rush":
		boss_due = true
		set_score(score + 1)
	boss_alive = false
	boss = null
	on_drop(gpos, "heart")
	Upgrades.force_rare = true
	pending_upgrades += 1
	if $UpgradeTimer.is_stopped():
		$UpgradeTimer.start()
	Signals.emit_signal("announce", "BOSS DOWN")

func get_pos():
	var pos
	for _i in range(100):
		pos = Globals.get_random_world_pos(Vector2(32, 32))
		var failed = false
		if pos.distance_to(Globals.player_gpos) < spawn_r:
			failed = true
		for other_pos in pos_queue:
			if pos.distance_to(other_pos) < spawn_r:
				failed = true
		if not failed:
			break
	
	pos_queue.append(pos)
	if len(pos_queue) >= max_enemies:
		pos_queue.pop_front()
	return pos

func on_enemy_killed():
	enemy_count -= 1
	kills += 1
	if Upgrades.level("vampire") > 0 and kills % 12 == 0 and Globals.player:
		Globals.player.hp += 1
		Signals.emit_signal("popup", "LEECH", Globals.player_gpos, Globals.RED)
	if Modes.current == "rush":
		return
	set_score(score + 1)
	if score > 200:
		max_enemies = 6
	elif score > 100:
		max_enemies = 5
	elif score > 50:
		max_enemies = 4
	elif score > 5:
		max_enemies = 3
	if Modes.is_on("double") and score > 5:
		max_enemies += 1
	
	if score % 25 == 0:
		boss_due = true
	if score % 10 == 0:
		pending_upgrades += 1
		if $UpgradeTimer.is_stopped():
			$UpgradeTimer.start()
	elif score % 10 == 5 and score >= 15:
		Globals.mod = mods[mod_i]
		mod_i = (mod_i + 1) % len(mods)
		Sfx.play("hazard")
		Signals.emit_signal("mod_changed", Globals.mod)
		$ModTimer.start()
	elif score % 10 == 2 and score >= 12:
		contracts.offer()

func set_score(value):
	score = value
	Globals.score = score
	Records.on_score(score)

func _on_UpgradeTimer_timeout():
	if dead or pending_upgrades <= 0:
		pending_upgrades = 0
		return
	pending_upgrades -= 1
	Signals.emit_signal("upgrade_offer")

func pace_pickups():
	$HeartTimer.wait_time = heart_base * (0.5 if Upgrades.level("greed") > 0 else 1.0) * (0.5 if Modes.is_on("lucky") else 1.0)

func on_upgrade_picked(_id):
	pace_pickups()
	if pending_upgrades > 0 and not dead:
		$UpgradeTimer.start()

func on_game_over():
	dead = true
	pending_upgrades = 0
	$HeartTimer.stop()
	$ModTimer.stop()
	$UpgradeTimer.stop()
	$RestartTimer.start()
	if Globals.mod != Enums.MODS.none:
		Globals.mod = Enums.MODS.none
		Signals.emit_signal("mod_changed", Globals.mod)

func spawn(node, gpos):
	node.position = gpos
	call_deferred("add_child", node)

func _on_EnemyTimer_timeout():
	if not dead:
		spawn_enemy()

func _on_HeartTimer_timeout():
	var p = pickup_scene.instance()
	if Globals.heat() >= 6 and Globals.rng.randf() < 0.35:
		p.kind = TIMED[Globals.rng.randi() % len(TIMED)]
	spawn(p, get_pos())

func on_reset():
	# starting again from a menu can beat the rewind mark to it
	$RestartTimer.stop()
	if not first_run or Modes.fixed_env() >= 0:
		Globals.next_env()
	if not first_run:
		Sfx.play("rewind")
		$Player.position = Vector2(192, 212)
		Globals.player.position = Globals.push_out($Player.position, 6.0)["pos"]
	first_run = false
	dead = false
	score = 0
	kills = 0
	Globals.score = 0
	enemy_count = 0
	max_enemies = 2
	mod_i = 0
	pos_queue = []
	boss_due = Modes.current == "rush"
	boss_alive = false
	boss = null
	boss_n = 0
	boss_order = []
	pace_pickups()
	Globals.mod = Enums.MODS.none
	$HeartTimer.start()
	for id in Modes.start_edges():
		Upgrades.add(id)
	pending_upgrades = 3 if Modes.current == "rush" else 0
	if pending_upgrades > 0:
		$UpgradeTimer.start()

func _on_RestartTimer_timeout():
	var restart = pickup_scene.instance()
	restart.restart = true
	pos_queue = []
	var pos
	for _i in range(50):
		pos = get_pos()
		if pos.distance_to(Globals.player_gpos) > 70:
			break
	spawn(restart, pos)

func _on_ModTimer_timeout():
	Globals.mod = Enums.MODS.none
	Signals.emit_signal("mod_changed", Globals.mod)
