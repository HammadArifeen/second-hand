extends Node

# The ways to play a run, and the watch the player brings along.
# Only the standard mode counts on the online leaderboard; the others keep their own bests.

const LIST = [
	{"id": "standard", "name": "STANDARD", "desc": "THE FULL RUN. COUNTS FOR THE LEADERBOARD"},
	{"id": "daily", "name": "DAILY", "desc": ""},
	{"id": "rush", "name": "BOSS RUSH", "desc": "NOTHING BUT BOSSES. START WITH THREE EDGES"},
	{"id": "oneshot", "name": "ONE SHOT", "desc": "A SINGLE LIFE, AND A FASTER WATCH"},
]

# One rule of the day each. The start edge and the location are drawn with it.
const TWISTS = {
	"rain": "HEAVY RAIN: BULLETS FLY 20% FASTER",
	"double": "FULL HOUSE: FAST WATCH, MORE ENEMIES",
	"elite": "TOP BRASS: MANY MORE ELITES",
	"loaded": "LOADED: TWO EXTRA EDGES TO START",
	"season": "OPEN SEASON: DANGER TWICE AS OFTEN",
	"lucky": "LUCKY DAY: PICKUPS TWICE AS OFTEN",
}

# "stat" and "goal" unlock a watch, the same way challenges unlock hats.
const WATCHES = [
	{"id": "pocket", "name": "POCKET WATCH", "icon": "watch", "desc": "THE ONE YOU KNOW. NO TRICKS"},
	{"id": "hour", "name": "HOURGLASS", "icon": "watch_hour", "desc": "STALLS LAST 40% LONGER, BUT IT FILLS 25% SLOWER", "need": "RETURN 300 BULLETS", "stat": "returned", "goal": 300},
	{"id": "alarm", "name": "ALARM CLOCK", "icon": "watch_alarm", "desc": "STALLS ARE 35% SHORTER AND END WITH A BLAST", "need": "BEAT 3 BOSSES", "stat": "bosses", "goal": 3},
	{"id": "stop", "name": "STOPWATCH", "icon": "watch_stop", "desc": "NEVER STALLS ON ITS OWN. SPACE STARTS IT FROM A THIRD FULL", "need": "FINISH 8 CONTRACTS", "stat": "contracts", "goal": 8},
	{"id": "step", "name": "PEDOMETER", "icon": "watch_step", "desc": "WINDS FAST WHILE YOU MOVE AND BARELY AT ALL WHILE YOU STAND", "need": "250 NEAR MISSES", "stat": "grazes", "goal": 250},
]

var current = "standard"
var watch = "pocket"
var twist = "" # only set during a daily run
var deck = RandomNumberGenerator.new() # deals edges and bosses; seeded by the date in a daily run
var day_override = - 1 # lets tests pick a date

func _ready():
	deck.randomize()
	Signals.connect("reset", self, "on_reset")

func get_def(list, id):
	for d in list:
		if d["id"] == id:
			return d
	return list[0]

func is_on(id):
	return twist == id

# Edges that would be useless, or free, with a single life.
func bans(id):
	return current == "oneshot" and id in ["life", "glass", "vampire", "spite"]

# ---------------------------------------------------------------- daily run
func today():
	return day_override if day_override >= 0 else int(OS.get_unix_time() / 86400)

# Everything the date decides, always drawn in the same order.
func daily():
	var r = RandomNumberGenerator.new()
	r.seed = hash("second hand " + str(today()))
	var out = {"twist": TWISTS.keys()[r.randi() % len(TWISTS)], "env": r.randi() % len(Environments.LIST)}
	var pool = []
	for d in Upgrades.DEFS:
		if not d.has("synergy") and not d.get("rare", false):
			pool.append(d["id"])
	out["edges"] = []
	for _i in range(3):
		var i = r.randi() % len(pool)
		out["edges"].append(pool[i])
		pool.remove(i)
	out["seed"] = r.randi()
	return out

func fixed_env():
	return daily()["env"] if current == "daily" else - 1

func on_reset():
	twist = ""
	if current == "daily":
		var d = daily()
		twist = d["twist"]
		deck.seed = d["seed"]
	else:
		deck.randomize()

# Edges handed out as the run begins.
func start_edges():
	if current != "daily":
		return []
	return daily()["edges"].slice(0, 2 if twist == "loaded" else 0)

func boss_order():
	var left = range(len(Enums.BOSS_NAMES))
	var out = []
	while len(left) > 0:
		var i = deck.randi() % len(left)
		out.append(left[i])
		left.remove(i)
	return out

func about(id):
	if id == "daily":
		var d = daily()
		return TWISTS[d["twist"]] + "\n" + Environments.LIST[d["env"]]["title"] + "  -  STARTS WITH " + Upgrades.get_def(d["edges"][0])["name"]
	return get_def(LIST, id)["desc"]

# ---------------------------------------------------------------- scores
func best(id = ""):
	if id == "":
		id = current
	return Globals.best if id == "standard" else Records.mode_best(id)

# Returns true for a new best.
func submit(score):
	if current == "standard":
		return Globals.submit_score(score)
	return Records.submit_mode(current, score)
