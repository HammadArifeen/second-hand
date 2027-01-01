extends Node

# The ways to play a run, and the watch the player brings along.
# Only the standard mode counts on the online leaderboard; the others keep their own bests.

const LIST = [
	{"id": "standard", "name": "STANDARD", "desc": "THE FULL RUN. COUNTS FOR THE LEADERBOARD"},
	{"id": "daily", "name": "DAILY", "desc": ""},
	{"id": "rush", "name": "BOSS RUSH", "desc": "NOTHING BUT BOSSES. START WITH THREE EDGES"},
	{"id": "oneshot", "name": "ONE SHOT", "desc": "A SINGLE LIFE, AND A FASTER WATCH"},
	{"id": "clock", "name": "TWO MINUTES", "desc": "AS MANY KILLS AS YOU CAN. STALLS HOLD THE CLOCK, HITS COST 5 SECONDS"},
	{"id": "tour", "name": "WORLD TOUR", "desc": "ON TO A NEW LOCATION EVERY 12 KILLS"},
]

# One rule of the day each. The start edge and the location are drawn with it.
const TWISTS = {
	"rain": "HEAVY RAIN: BULLETS FLY 20% FASTER",
	"double": "FULL HOUSE: FAST WATCH, MORE ENEMIES",
	"elite": "TOP BRASS: MANY MORE ELITES",
	"loaded": "LOADED: TWO EXTRA EDGES TO START",
	"season": "OPEN SEASON: DANGER TWICE AS OFTEN",
	"lucky": "LUCKY DAY: PICKUPS TWICE AS OFTEN",
	"market": "MARKET DAY: EVERYTHING PAYS TWICE THE COGS",
}

# "stat" and "goal" unlock a watch, the same way challenges unlock hats.
const WATCHES = [
	{"id": "pocket", "name": "POCKET WATCH", "icon": "watch", "desc": "THE ONE YOU KNOW. NO TRICKS"},
	{"id": "hour", "name": "HOURGLASS", "icon": "watch_hour", "desc": "STALLS LAST 40% LONGER, BUT IT FILLS 25% SLOWER", "need": "RETURN 300 BULLETS", "stat": "returned", "goal": 300},
	{"id": "alarm", "name": "ALARM CLOCK", "icon": "watch_alarm", "desc": "STALLS ARE 35% SHORTER AND END WITH A BLAST", "need": "BEAT 3 BOSSES", "stat": "bosses", "goal": 3},
	{"id": "stop", "name": "STOPWATCH", "icon": "watch_stop", "desc": "NEVER STALLS ON ITS OWN. SPACE STARTS IT FROM A THIRD FULL", "need": "FINISH 8 CONTRACTS", "stat": "contracts", "goal": 8},
	{"id": "step", "name": "PEDOMETER", "icon": "watch_step", "desc": "WINDS FAST WHILE YOU MOVE AND BARELY AT ALL WHILE YOU STAND", "need": "250 NEAR MISSES", "stat": "grazes", "goal": 250},
	{"id": "cuckoo", "name": "CUCKOO CLOCK", "icon": "watch_cuckoo", "desc": "TWO SHORTER STALLS, THEN ONE THAT LASTS TWICE AS LONG", "need": "SPEND 150 COGS", "stat": "spent", "goal": 150},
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

# Edges that would be useless, or free, with a single life or none to lose.
func bans(id):
	if current == "oneshot":
		return id in ["life", "glass", "vampire", "spite", "last", "blood", "cracked"]
	if current == "clock":
		return id in ["life", "glass", "vampire", "spite", "last", "blood", "cracked", "second", "interest", "crowd"]
	return false

# World tour: every location once, in a new order each time round.
var rooms = []
var laps = 0

func next_room(from):
	if len(rooms) == 0:
		rooms = range(len(Environments.LIST))
		if laps > 0:
			rooms.erase(from) # not the same place twice running
		laps += 1
		for i in range(len(rooms) - 1, 0, - 1):
			var k = deck.randi() % (i + 1)
			var held = rooms[i]
			rooms[i] = rooms[k]
			rooms[k] = held
	return rooms.pop_front()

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
		if not d.has("synergy") and not d.get("rare", false) and not d.get("curse", false):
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
	rooms = []
	laps = 0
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
