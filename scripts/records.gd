extends Node

# Lifetime stats, challenges and the hats they unlock. Kept in its own file, separate from the scores.

signal changed()

const PATH = "user://records.cfg"

# Challenge id, name, what to do, the stat it follows, the goal, and the hat it pays out.
const CHALLENGES = [
	{"id": "tophat", "name": "HOSTILE TAKEOVER", "desc": "BEAT THE BOSS", "stat": "boss_0", "goal": 1},
	{"id": "gear", "name": "OUT OF TIME", "desc": "BEAT THE CLOCKMAKER", "stat": "boss_1", "goal": 1},
	{"id": "hard", "name": "DEFUSED", "desc": "BEAT THE DEMOLITIONIST", "stat": "boss_2", "goal": 1},
	{"id": "warden", "name": "JAILBREAK", "desc": "BEAT THE WARDEN", "stat": "boss_3", "goal": 1},
	{"id": "beanie", "name": "CAUGHT RED HANDED", "desc": "STOP 10 THIEVES", "stat": "thieves", "goal": 10},
	{"id": "wizard", "name": "NO MORE TRICKS", "desc": "BEAT 15 MAGICIANS", "stat": "magicians", "goal": 15},
	{"id": "headband", "name": "CLOSE CALLS", "desc": "100 NEAR MISSES", "stat": "grazes", "goal": 100},
	{"id": "beret", "name": "RETURN TO SENDER", "desc": "RETURN 12 BULLETS AT ONCE", "stat": "best_return", "goal": 12},
	{"id": "riot", "name": "WELL TRAVELLED", "desc": "GET 10 KILLS IN EVERY LOCATION", "stat": "places", "goal": 10},
	{"id": "halo", "name": "UNTOUCHED", "desc": "25 KILLS WITHOUT A SCRATCH", "stat": "flawless", "goal": 25},
	{"id": "crown", "name": "HIGH ROLLER", "desc": "50 KILLS IN ONE RUN", "stat": "best_run", "goal": 50},
	{"id": "gold", "name": "SOLID GOLD", "desc": "100 KILLS IN ONE RUN", "stat": "best_run", "goal": 100},
]

# Where each hat sits on the player's head.
const HATS = {"fedora": - 8.0, "tophat": - 9.4, "gear": - 9.4, "hard": - 7.6, "warden": - 7.6, "beanie": - 7.0, 
	"wizard": - 9.0, "headband": - 7.6, "beret": - 8.2, "riot": - 7.4, "halo": - 9.0, "crown": - 8.6, "gold": - 8.0}

var stats = {}
var visited = []
var done = []
var seen = []
var hat = "fedora"

# this run only
var run = {}

func _ready():
	new_run()
	load_cfg()
	Signals.connect("reset", self, "new_run")
	Signals.connect("defeated", self, "on_defeated")
	Signals.connect("returned", self, "on_returned")
	Signals.connect("player_hurt", self, "on_hurt")
	Signals.connect("game_over", self, "on_game_over")

func new_run():
	run = {"grazes": 0, "best_return": 0, "bosses": 0, "seconds": 0.0, "hurt": false}

func _process(delta):
	if Globals.world and is_instance_valid(Globals.world) and not Globals.world.dead:
		run["seconds"] += Globals.real(delta)

func get_stat(id):
	if id == "places":
		return len(visited)
	return int(stats.get(id, 0))

func add(id, amount = 1):
	stats[id] = get_stat(id) + amount
	check()

func peak(id, value):
	if value > get_stat(id):
		stats[id] = value
		check()

func check():
	for c in CHALLENGES:
		if not done.has(c["id"]) and get_stat(c["stat"]) >= c["goal"]:
			done.append(c["id"])
			save()
			Signals.emit_signal("toast", c["name"], "NEW HAT UNLOCKED", c["id"])
			emit_signal("changed")

func unlocked(id):
	return id == "fedora" or done.has(id)

func wear(id):
	if unlocked(id) and HATS.has(id):
		hat = id
		save()
		emit_signal("changed")

# True the first time a given thing is met on this machine.
func first_time(id):
	if seen.has(id):
		return false
	seen.append(id)
	return true

func on_defeated(data):
	add("kills")
	if data.kind == Enums.KINDS.boss:
		run["bosses"] += 1
		add("boss_" + str(data.boss_type))
	elif data.kind == Enums.KINDS.thief:
		add("thieves")
	elif data.kind == Enums.KINDS.magician:
		add("magicians")

# Called by the world once the kill has been counted.
func on_score(score):
	peak("best_run", score)
	if not run["hurt"]:
		peak("flawless", score)
	if score >= 10 and Globals.env and not visited.has(Globals.env["key"]):
		visited.append(Globals.env["key"])
		check()

func on_returned(count, _gpos):
	if count > 0:
		add("returned", count)
		run["best_return"] = max(run["best_return"], count)
		peak("best_return", count)

func on_graze():
	run["grazes"] += 1
	add("grazes")

func on_hurt():
	run["hurt"] = true

func on_game_over():
	stats["runs"] = get_stat("runs") + 1
	stats["seconds"] = get_stat("seconds") + int(run["seconds"])
	save()

func clock(seconds):
	seconds = int(seconds)
	if seconds >= 3600:
		return "%d:%02d:%02d" % [seconds / 3600, seconds / 60 % 60, seconds % 60]
	return "%d:%02d" % [seconds / 60, seconds % 60]

func load_cfg():
	var cfg = ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	var saved = cfg.get_value("records", "stats", {})
	if saved is Dictionary:
		stats = saved
	for key in ["visited", "done", "seen"]:
		var list = cfg.get_value("records", key, [])
		if list is Array:
			set(key, list)
	hat = str(cfg.get_value("records", "hat", "fedora"))
	if not HATS.has(hat) or not unlocked(hat):
		hat = "fedora"

func save():
	var cfg = ConfigFile.new()
	cfg.set_value("records", "stats", stats)
	for key in ["visited", "done", "seen"]:
		cfg.set_value("records", key, get(key))
	cfg.set_value("records", "hat", hat)
	cfg.save(PATH)
