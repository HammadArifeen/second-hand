extends Node

# Short goals offered in the middle of a run. Meeting one in time pays out a pickup.

const KINDS = ["return", "graze", "kill", "safe", "tag", "cogs"]
const REST = 14.0 # breather between two contracts

var active = null # {"kind", "text", "goal", "have", "time", "limit"}
var rest = 0.0
var order = []
var graze_base = 0
var cogs_base = 0
var due = false

func _ready():
	name = "Contracts"
	Signals.connect("reset", self, "clear")
	Signals.connect("game_over", self, "clear")
	Signals.connect("returned", self, "on_returned")
	Signals.connect("enemy_killed", self, "on_kill")
	Signals.connect("player_hurt", self, "on_hurt")
	Signals.connect("tagged", self, "on_tagged")

func clear():
	active = null
	due = false
	rest = REST

# The world asks for one every ten kills. It waits for a boss fight to finish.
func offer():
	due = true

func _process(delta):
	if not Globals.world or Globals.world.dead:
		return
	rest = max(0.0, rest - delta)
	if active == null:
		if due and rest <= 0.0 and not Globals.world.boss_alive and not Globals.world.boss_due:
			start(next_kind())
		return
	active["time"] -= delta
	if active["kind"] == "graze":
		count(Records.run["grazes"] - graze_base)
	elif active["kind"] == "cogs":
		count(Globals.world.earned - cogs_base)
	elif active["kind"] == "safe":
		active["have"] = min(active["goal"], int(active["limit"] - active["time"]))
	if active == null:
		return
	if active["time"] <= 0.0:
		finish(active["kind"] == "safe")

func next_kind():
	if len(order) == 0:
		order = KINDS.duplicate()
		order.shuffle()
	return order.pop_front()

func start(kind):
	due = false
	var hard = int(clamp(Globals.heat() / 25, 0, 3)) # asks for a little more as the run goes on
	var goal = 0
	var limit = 30.0
	var text = ""
	if kind == "return":
		goal = 5 + hard
		limit = 32.0
		text = "RETURN %d\nAT ONCE" % goal
	elif kind == "graze":
		goal = 4 + hard
		text = "%d NEAR\nMISSES" % goal
		graze_base = Records.run["grazes"]
	elif kind == "kill":
		goal = 5 + hard
		text = "%d KILLS" % goal
	elif kind == "cogs":
		goal = 9 + 2 * hard
		text = "EARN %d\nCOGS" % goal
		cogs_base = Globals.world.earned
	elif kind == "tag":
		goal = 12 + 4 * hard
		text = "TAG %d\nBULLETS" % goal
	else:
		goal = 20 + 3 * hard
		limit = float(goal)
		text = "DO NOT\nGET HIT"
	active = {"kind": kind, "text": text, "goal": goal, "have": 0, "time": limit, "limit": limit}
	Sfx.play("contract")
	Signals.emit_signal("announce", "CONTRACT: " + text.replace("\n", " "))
	Signals.emit_signal("contract_started", active)

func count(value):
	active["have"] = min(value, active["goal"])
	if value >= active["goal"]:
		finish(true)

func finish(won):
	var done = active
	active = null
	rest = REST
	Signals.emit_signal("contract_over", done, won)
	if not won:
		Signals.emit_signal("announce", "CONTRACT LOST")
		return
	Sfx.play("paid")
	Signals.emit_signal("announce", "CONTRACT PAID")
	var p = Globals.player
	var at = Globals.get_random_world_pos(Vector2(40, 40))
	for _i in range(20):
		if at.distance_to(p.global_position) < 90.0 and at.distance_to(p.global_position) > 24.0:
			break
		at = Globals.get_random_world_pos(Vector2(40, 40))
	Signals.emit_signal("drop", at, "heart" if p.hp < p.max_hp else "random")

func on_returned(amount, _gpos):
	if active and active["kind"] == "return":
		# the best single return so far
		count(max(amount, active["have"]))

func on_kill():
	if active and active["kind"] == "kill":
		count(active["have"] + 1)

func on_tagged(_gpos):
	if active and active["kind"] == "tag":
		count(active["have"] + 1)

func on_hurt():
	if active and active["kind"] == "safe":
		finish(false)
