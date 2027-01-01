extends Node

const window_size = Vector2(384, 256)
const world_size = Vector2(256, 224)
const world_rect = Rect2(Vector2(64, 16), world_size)

const CYAN = Color("3df0e0")
const CYAN_HI = Color("c8fff8")
const ORANGE = Color("ff8a2a")
const RED = Color("ff5a4a")
const CREAM = Color("f1ead9")
const INK = Color("0a0c12")
const GOLD = Color("f2c75c")

const SAVE_PATH = "user://second_hand.cfg"

var player
var world
var player_gpos setget bad_set, get_player_gpos
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var mod = Enums.MODS.none

var env_index = -1
var env = null
var cover = []

var score = 0
var best = 0
var tags = 0
var hitstop = 0.0
var wind = Vector2.ZERO
var slow_factor = 1.0
var decoy = null # what Afterimage leaves behind; enemies aim at it while it stands
var pull = {} # the Astronomer's black hole: {"c", "k"}, drawing the player in at k a second
var spin = {} # the turning carousel: {"c", "r", "w"}, in radians a second
var ice = false # the floor is slippery
var leak = {} # the lab's time leak: {"c", "r", "k"}, where everything moves k times as fast

# Engine.time_scale as it was when this frame's delta was measured.
var frame_scale = 1.0

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	randomize()
	rng.randomize()
	load_best()

func bad_set(_n):
	return

func get_player_gpos():
	return player.global_position if player and is_instance_valid(player) else window_size / 2

# Runs before every scene node, so it sees the scale the current delta was computed with.
func _process(_delta):
	frame_scale = Engine.time_scale

# Delta that ignores slow motion, for UI and anything that should stay real-time.
# Dividing by the live Engine.time_scale is wrong: the player changes it mid-frame, and every node
# after it would then see a delta up to 50 times too long.
func real(delta):
	return delta / max(frame_scale, 0.01)

func set_env(i):
	env_index = i
	env = Environments.LIST[i]
	cover = env["cover"]
	Signals.emit_signal("env_changed")

# How far along the run is, for anything that gets harder. A boss rush counts bosses, not kills.
func heat():
	if Modes.current == "rush":
		return 14 + score * 9
	return score + 10 if Modes.current == "clock" else score

# What enemies shoot at.
func target_gpos():
	if decoy and is_instance_valid(decoy):
		return decoy.global_position
	return get_player_gpos()

# How far a turning floor moves something standing at pos.
func carry(pos, delta):
	if spin.size() == 0 or pos.distance_to(spin["c"]) > spin["r"]:
		return Vector2.ZERO
	return spin["c"] + (pos - spin["c"]).rotated(spin["w"] * delta) - pos

# Speed left to something standing at pos.
func drag(pos):
	return leak["k"] if leak.size() > 0 and pos.distance_to(leak["c"]) < leak["r"] else 1.0

func next_env():
	var forced = OS.get_environment("SH_ENV")
	if OS.is_debug_build() and forced != "":
		set_env(int(forced) % len(Environments.LIST))
		return
	if Modes.current == "tour":
		set_env(Modes.next_room(env_index))
		return
	if Modes.fixed_env() >= 0:
		set_env(Modes.fixed_env())
		return
	var i = rng.randi() % len(Environments.LIST)
	if i == env_index:
		i = (i + 1) % len(Environments.LIST)
	set_env(i)

func in_cover(pos, grow = 0.0):
	for rect in cover:
		if rect.grow(grow).has_point(pos):
			return true
	return false

# Pushes a circle of radius r out of any cover it overlaps.
func push_out(pos, r):
	var hit = false
	var normal = Vector2.ZERO
	for rect in cover:
		var g = rect.grow(r)
		if g.has_point(pos):
			var dl = pos.x - g.position.x
			var dr = g.end.x - pos.x
			var dt = pos.y - g.position.y
			var db = g.end.y - pos.y
			var m = min(min(dl, dr), min(dt, db))
			if m == dl:
				pos.x = g.position.x
				normal = Vector2.LEFT
			elif m == dr:
				pos.x = g.end.x
				normal = Vector2.RIGHT
			elif m == dt:
				pos.y = g.position.y
				normal = Vector2.UP
			else:
				pos.y = g.end.y
				normal = Vector2.DOWN
			hit = true
	return {"pos": pos, "hit": hit, "normal": normal}

func get_random_world_pos(offset = Vector2.ZERO):
	var pos = window_size / 2
	for _i in range(40):
		var x = rng.randf_range(world_rect.position.x + offset.x, world_rect.end.x - offset.x)
		var y = rng.randf_range(world_rect.position.y + offset.y, world_rect.end.y - offset.y)
		pos = Vector2(x, y)
		if not in_cover(pos, 12.0):
			break
	return pos

func load_best():
	var cfg = ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best = int(cfg.get_value("score", "best", 0))

func submit_score(value):
	if value > best:
		best = value
		var cfg = ConfigFile.new()
		cfg.set_value("score", "best", best)
		cfg.save(SAVE_PATH)
		return true
	return false
