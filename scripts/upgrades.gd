extends Node

# id, display name, description, max level.
# "rare" cards only turn up now and then (and after a boss); "synergy" ones are granted
# automatically once both listed upgrades are owned; "curse" ones are the pawnbroker's bargains.
const DEFS = [
	{"id": "quick", "name": "QUICK WIND", "desc": "WATCH CHARGES\n20% FASTER", "max": 3},
	{"id": "long", "name": "LONG SECOND", "desc": "TIME STALL LASTS\n30% LONGER", "max": 3},
	{"id": "wide", "name": "WIDE REACH", "desc": "TAG RING IS\n35% BIGGER", "max": 3},
	{"id": "heavy", "name": "HEAVY RETURN", "desc": "RETURNED SHOTS\nHIT 50% HARDER", "max": 3},
	{"id": "pierce", "name": "CLEAN THROUGH", "desc": "RETURNED SHOTS\nPIERCE +1 TARGET", "max": 2},
	{"id": "split", "name": "DOUBLE BACK", "desc": "EACH RETURN\nFIRES +1 SHOT", "max": 2},
	{"id": "homing", "name": "MARKED", "desc": "RETURNED SHOTS\nCURVE TO TARGETS", "max": 2},
	{"id": "life", "name": "SPARE LIFE", "desc": "+1 MAX LIFE\nAND A FULL HEAL", "max": 3},
	{"id": "shock", "name": "AFTERSHOCK", "desc": "RESUMING TIME\nBLASTS NEARBY FOES", "max": 2},
	{"id": "speed", "name": "LIGHT FEET", "desc": "MOVE 12%\nFASTER", "max": 3},
	{"id": "shield", "name": "PARADOX", "desc": "UNDO ONE HIT\nEVERY 20 SECONDS", "max": 1},
	{"id": "ricochet", "name": "RICOCHET", "desc": "RETURNED SHOTS\nBOUNCE +1 TIME", "max": 2},
	{"id": "shave", "name": "CLOSE SHAVE", "desc": "NEAR MISSES WIND\nTHE WATCH FASTER", "max": 2},
	{"id": "borrowed", "name": "BORROWED TIME", "desc": "EACH TAG MAKES\nTHE STALL LONGER", "max": 2},
	{"id": "cold", "name": "COLD SNAP", "desc": "ENEMY BULLETS\nFLY 10% SLOWER", "max": 3},
	{"id": "gravity", "name": "GRAVITY WELL", "desc": "STALLED BULLETS\nDRIFT TOWARD YOU", "max": 2},
	{"id": "frost", "name": "FROSTBITE", "desc": "RETURNED SHOTS SLOW\nWHOEVER THEY HIT", "max": 2},
	{"id": "spite", "name": "SPITE", "desc": "LOSING A LIFE CLEARS\nTHE ROOM OF BULLETS", "max": 1},
	{"id": "pockets", "name": "DEEP POCKETS", "desc": "PICKUPS LAST\n50% LONGER", "max": 2},
	{"id": "hunter", "name": "BOUNTY HUNTER", "desc": "ELITES AND BOSSES\nTAKE 40% MORE", "max": 2},
	{"id": "decoy", "name": "AFTERIMAGE", "desc": "A STALL LEAVES A DECOY\nTHAT DRAWS FIRE", "max": 2},
	{"id": "last", "name": "LAST MINUTE", "desc": "ON YOUR LAST LIFE\nTHE WATCH IS 40% FASTER", "max": 2},
	{"id": "chain", "name": "CHAIN REACTION", "desc": "A KILLING RETURN FLIES\nON TO THE NEXT TARGET", "max": 2},
	{"id": "first", "name": "FIRST IMPRESSION", "desc": "RETURNS HIT THE\nUNHURT 50% HARDER", "max": 2},
	{"id": "encore", "name": "ENCORE", "desc": "RETURNING 5 OR MORE\nWINDS 25% OF THE WATCH", "max": 2},
	{"id": "interest", "name": "INTEREST", "desc": "EARN 50%\nMORE COGS", "max": 2},
	{"id": "glass", "name": "GLASS CANNON", "desc": "RETURNS HIT TWICE\nAS HARD. -1 MAX LIFE", "max": 1, "rare": true},
	{"id": "greed", "name": "GREED", "desc": "PICKUPS TWICE AS OFTEN\nWATCH 15% SLOWER", "max": 1, "rare": true},
	{"id": "overclock", "name": "OVERCLOCK", "desc": "WATCH 40% FASTER\nSTALL 25% SHORTER", "max": 1, "rare": true},
	{"id": "vampire", "name": "LEECH", "desc": "EVERY 12TH KILL\nHEALS ONE LIFE", "max": 1, "rare": true},
	{"id": "second", "name": "SECOND WIND", "desc": "SURVIVE ONE FATAL HIT\nWITH A FULL WATCH", "max": 1, "rare": true},
	{"id": "echo", "name": "ECHO", "desc": "EVERY RETURN FIRES\nAGAIN AT HALF POWER", "max": 1, "rare": true},
	{"id": "orbit", "name": "SATELLITES", "desc": "TWO STONES CIRCLE YOU\nAND STOP BULLETS", "max": 1, "rare": true},
	{"id": "swarm", "name": "SWARM", "desc": "+1 RETURN SHOT\nSTRONGER HOMING", "max": 1, "synergy": ["split", "homing"]},
	{"id": "storm", "name": "STORM", "desc": "BIGGER AFTERSHOCK\nTHAT EATS BULLETS", "max": 1, "synergy": ["shock", "wide"]},
	{"id": "pinball", "name": "PINBALL", "desc": "+2 BOUNCES, AND EACH\nONE HITS HARDER", "max": 1, "synergy": ["ricochet", "pierce"]},
	{"id": "slipstream", "name": "SLIPSTREAM", "desc": "NEAR MISSES GIVE\nA BURST OF SPEED", "max": 1, "synergy": ["shave", "speed"]},
	{"id": "perpetual", "name": "PERPETUAL MOTION", "desc": "EVERY KILL\nWINDS THE WATCH", "max": 1, "synergy": ["quick", "borrowed"]},
	{"id": "zero", "name": "ABSOLUTE ZERO", "desc": "SLOWED ENEMIES\nTAKE 50% MORE", "max": 1, "synergy": ["cold", "frost"]},
	{"id": "mirage", "name": "MIRAGE", "desc": "DECOYS LAST LONGER\nAND GO OFF WITH A BANG", "max": 1, "synergy": ["decoy", "shock"]},
	{"id": "hot", "name": "HOT GOODS", "desc": "RETURNS HIT 60% HARDER\n\nENEMY BULLETS FLY\n15% FASTER", "max": 1, "curse": true},
	{"id": "crowd", "name": "BAD COMPANY", "desc": "TWICE THE COGS\n\nONE MORE ENEMY\nAT A TIME", "max": 1, "curse": true},
	{"id": "cracked", "name": "CRACKED GLASS", "desc": "STALLS LAST 50% LONGER\n\nHEARTS STOP\nTURNING UP", "max": 1, "curse": true},
	{"id": "blood", "name": "BLOOD MONEY", "desc": "TWO RARE EDGES NOW\n\n-1 MAX LIFE", "max": 1, "curse": true},
	{"id": "jinx", "name": "JINXED", "desc": "PICKUPS LAST\nTWICE AS LONG\n\nDANGER TWICE AS OFTEN", "max": 1, "curse": true},
]

var levels = {}
var order = []
var force_rare = false

func _ready():
	Signals.connect("reset", self, "reset")

func reset():
	levels = {}
	order = []
	force_rare = false

func level(id):
	return levels.get(id, 0)

func get_def(id):
	for d in DEFS:
		if d["id"] == id:
			return d
	return null

func add(id):
	if not levels.has(id):
		order.append(id)
	levels[id] = level(id) + 1
	Signals.emit_signal("upgrade_picked", id)
	for d in DEFS:
		if d.has("synergy") and level(d["id"]) == 0 and level(d["synergy"][0]) > 0 and level(d["synergy"][1]) > 0:
			levels[d["id"]] = 1
			order.append(d["id"])
			Signals.emit_signal("upgrade_picked", d["id"])
			Signals.emit_signal("announce", "SYNERGY: " + d["name"])
	if id == "blood":
		for _i in range(2):
			var gift = shelf("rare", [])
			if gift:
				add(gift["id"])

# One edge for the pawnbroker's counter: "edge", "rare" or "curse". Null when none are left.
func shelf(kind, taken):
	var pool = []
	for d in DEFS:
		if d.has("synergy") or level(d["id"]) >= d["max"] or Modes.bans(d["id"]) or d["id"] in taken:
			continue
		var its = "curse" if d.get("curse", false) else ("rare" if d.get("rare", false) else "edge")
		if its == kind:
			pool.append(d)
	return pool[Modes.deck.randi() % len(pool)] if len(pool) > 0 else null

func roll(count):
	var pool = []
	var rares = []
	for d in DEFS:
		if d.has("synergy") or d.has("curse") or level(d["id"]) >= d["max"] or Modes.bans(d["id"]):
			continue
		if d.get("rare", false):
			rares.append(d)
		else:
			pool.append(d)
	var picks = []
	while len(picks) < count and len(pool) + len(rares) > 0:
		var want_rare = (force_rare and len(picks) == 0) or (Globals.heat() >= 20 and Modes.deck.randf() < 0.18)
		var from = rares if (want_rare and len(rares) > 0) or len(pool) == 0 else pool
		var i = Modes.deck.randi() % len(from)
		picks.insert(Modes.deck.randi() % (len(picks) + 1), from[i])
		from.remove(i)
	force_rare = false
	return picks
