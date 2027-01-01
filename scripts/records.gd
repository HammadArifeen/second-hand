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
	{"id": "visor", "name": "HOUSE LOSES", "desc": "BEAT THE DEALER", "stat": "boss_4", "goal": 1},
	{"id": "double", "name": "ONLY ONE OF ME", "desc": "BEAT THE DOUBLE", "stat": "boss_5", "goal": 1},
	{"id": "maestro", "name": "OUT OF TUNE", "desc": "BEAT THE CONDUCTOR", "stat": "boss_6", "goal": 1},
	{"id": "planet", "name": "LIGHTS OUT", "desc": "BEAT THE ASTRONOMER", "stat": "boss_7", "goal": 1},
	{"id": "beanie", "name": "CAUGHT RED HANDED", "desc": "STOP 10 THIEVES", "stat": "thieves", "goal": 10},
	{"id": "wizard", "name": "NO MORE TRICKS", "desc": "BEAT 15 MAGICIANS", "stat": "magicians", "goal": 15},
	{"id": "bowler", "name": "OUT OF OFFICE", "desc": "BEAT 15 TIME AGENTS", "stat": "agents", "goal": 15},
	{"id": "cap", "name": "UNION DISPUTE", "desc": "BEAT 10 ENGINEERS", "stat": "engineers", "goal": 10},
	{"id": "jester", "name": "DROPPED ONE", "desc": "BEAT 15 JUGGLERS", "stat": "jugglers", "goal": 15},
	{"id": "admiral", "name": "MUTINY", "desc": "BEAT 10 CAPTAINS", "stat": "captains", "goal": 10},
	{"id": "scarf", "name": "ALL THE WAY DOWN", "desc": "OPEN 10 NESTING DOLLS TO THE LAST ONE", "stat": "dolls", "goal": 10},
	{"id": "headband", "name": "CLOSE CALLS", "desc": "100 NEAR MISSES", "stat": "grazes", "goal": 100},
	{"id": "beret", "name": "RETURN TO SENDER", "desc": "RETURN 12 BULLETS AT ONCE", "stat": "best_return", "goal": 12},
	{"id": "riot", "name": "WELL TRAVELLED", "desc": "GET 10 KILLS IN EVERY LOCATION", "stat": "places", "goal": 14},
	{"id": "broker", "name": "GOOD CUSTOMER", "desc": "BUY 12 THINGS FROM THE PAWNBROKER", "stat": "bought", "goal": 12},
	{"id": "cowboy", "name": "HIGH NOON", "desc": "BEAT 5 BOSSES IN ONE BOSS RUSH", "stat": "best_rush", "goal": 5},
	{"id": "propeller", "name": "AGAINST THE CLOCK", "desc": "25 KILLS IN TWO MINUTES", "stat": "best_clock", "goal": 25},
	{"id": "explorer", "name": "FREQUENT FLYER", "desc": "REACH THE 6TH STOP OF A WORLD TOUR", "stat": "best_tour", "goal": 6},
	{"id": "party", "name": "REGULAR", "desc": "GET 10 KILLS IN 5 DAILY RUNS", "stat": "dailies", "goal": 5},
	{"id": "scholar", "name": "WELL READ", "desc": "BEAT ONE OF EVERYTHING IN THE ALMANAC", "stat": "almanac", "goal": 23},
	{"id": "halo", "name": "UNTOUCHED", "desc": "25 KILLS WITHOUT A SCRATCH", "stat": "flawless", "goal": 25},
	{"id": "crown", "name": "HIGH ROLLER", "desc": "50 KILLS IN ONE RUN", "stat": "best_run", "goal": 50},
	{"id": "gold", "name": "SOLID GOLD", "desc": "100 KILLS IN ONE RUN", "stat": "best_run", "goal": 100},
]

# Where each hat sits on the player's head.
const HATS = {"fedora": - 8.0, "tophat": - 9.4, "gear": - 9.4, "hard": - 7.6, "warden": - 7.6, "beanie": - 7.0, 
	"wizard": - 9.0, "headband": - 7.6, "beret": - 8.2, "riot": - 7.4, "halo": - 9.0, "crown": - 8.6, "gold": - 8.0, 
	"visor": - 7.6, "double": - 8.2, "bowler": - 8.0, "cap": - 7.0, "cowboy": - 8.0, "party": - 9.0, 
	"maestro": - 7.4, "planet": - 8.8, "jester": - 7.4, "admiral": - 7.8, "scarf": - 5.4, "propeller": - 7.6, 
	"explorer": - 7.8, "broker": - 8.8, "scholar": - 7.8}

# Kinds with a counter of their own, for the challenges.
const COUNTERS = {Enums.KINDS.thief: "thieves", Enums.KINDS.magician: "magicians", Enums.KINDS.agent: "agents", 
	Enums.KINDS.engineer: "engineers", Enums.KINDS.juggler: "jugglers", Enums.KINDS.captain: "captains", Enums.KINDS.doll: "dolls"}

var stats = {}
var visited = []
var done = []
var seen = []
var hat = "fedora"
var bests = {} # best score of each mode that is not on the leaderboard
var daily_day = 0 # the day bests["daily"] belongs to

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
	Signals.connect("contract_over", self, "on_contract_over")

func new_run():
	run = {"grazes": 0, "best_return": 0, "bosses": 0, "contracts": 0, "seconds": 0.0, "hurt": false}

func _process(delta):
	if Globals.world and is_instance_valid(Globals.world) and not Globals.world.dead:
		run["seconds"] += Globals.real(delta)

func get_stat(id):
	if id == "places":
		return len(visited)
	if id == "almanac":
		var met = 0
		for k in Enums.KINDS.values():
			met += 1 if k != Enums.KINDS.boss and beaten(k) > 0 else 0
		for i in range(len(Enums.BOSS_NAMES)):
			met += 1 if int(stats.get("boss_" + str(i), 0)) > 0 else 0
		return met
	if id == "bosses":
		var n = 0
		for i in range(len(Enums.BOSS_NAMES)):
			n += int(stats.get("boss_" + str(i), 0))
		return n
	return int(stats.get(id, 0))

# How many of a kind have been beaten. Saves from before the almanac only counted some of them.
func beaten(kind):
	return int(max(int(stats.get("kind_" + str(kind), 0)), int(stats.get(COUNTERS[kind], 0)) if COUNTERS.has(kind) else 0))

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
			Signals.emit_signal("toast", c["name"], "NEW HAT UNLOCKED", "hat_" + c["id"])
			emit_signal("changed")
	for w in Modes.WATCHES:
		var key = "watch_" + w["id"]
		if w.has("stat") and not done.has(key) and get_stat(w["stat"]) >= w["goal"]:
			done.append(key)
			save()
			Signals.emit_signal("toast", w["name"], "NEW WATCH UNLOCKED", w["icon"])
			emit_signal("changed")

func has_watch(id):
	return id == "pocket" or done.has("watch_" + id)

func pick(mode, watch):
	Modes.current = mode
	if has_watch(watch):
		Modes.watch = watch
	save()

# Each day's daily run starts from nothing.
func mode_best(id):
	if id == "daily" and daily_day != Modes.today():
		return 0
	return int(bests.get(id, 0))

func submit_mode(id, score):
	var better = score > mode_best(id)
	if better:
		bests[id] = score
		if id == "daily":
			daily_day = Modes.today()
		save()
	return better

func on_contract_over(_contract, won):
	if won:
		run["contracts"] += 1
		add("contracts")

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
		return
	stats["kind_" + str(data.kind)] = beaten(data.kind) + 1
	if COUNTERS.has(data.kind):
		add(COUNTERS[data.kind])
	check()

# Called by the world once the kill has been counted.
func on_score(score):
	if Modes.current == "rush":
		peak("best_rush", score)
		return
	if Modes.current == "clock":
		peak("best_clock", score)
		return
	if Modes.current == "daily" and score >= 10 and get_stat("last_daily") != Modes.today():
		stats["last_daily"] = Modes.today()
		add("dailies")
	peak("best_run", score)
	if not run["hurt"]:
		peak("flawless", score)
	if score >= 10 and Modes.current != "tour" and Globals.env and not visited.has(Globals.env["key"]):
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
	for key in ["bests", "daily_day"]:
		var value = cfg.get_value("records", key, get(key))
		if typeof(value) == typeof(get(key)):
			set(key, value)
	hat = str(cfg.get_value("records", "hat", "fedora"))
	if not HATS.has(hat) or not unlocked(hat):
		hat = "fedora"
	Modes.current = Modes.get_def(Modes.LIST, str(cfg.get_value("records", "mode", "standard")))["id"]
	Modes.watch = Modes.get_def(Modes.WATCHES, str(cfg.get_value("records", "watch", "pocket")))["id"]
	if not has_watch(Modes.watch):
		Modes.watch = "pocket"
	check() # an older save may already have earned something new

func save():
	var cfg = ConfigFile.new()
	cfg.set_value("records", "stats", stats)
	for key in ["visited", "done", "seen", "bests", "daily_day"]:
		cfg.set_value("records", key, get(key))
	cfg.set_value("records", "hat", hat)
	cfg.set_value("records", "mode", Modes.current)
	cfg.set_value("records", "watch", Modes.watch)
	cfg.save(PATH)
