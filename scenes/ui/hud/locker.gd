extends Node2D

# Hats, the challenges that unlock them, and lifetime records.

const ST = preload("res://scripts/stroke_text.gd")
const Rig = preload("res://scripts/rig.gd")
const MUTED = Color("7d8799")
const CX = 192.0
const COLS = 10
const CELL = Vector2(28, 21)
const MID = Vector2(224, 46) # middle of the grid's first row
const CLOSE = Rect2(330, 8, 46, 16)

var open = false
var list = []
var icons = []
var selected = 0
var opened_at = 0
var rig
var t = 0.0
var title
var detail
var progress
var numbers = []

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	visible = false
	list = [{"id": "fedora", "name": "THE CLASSIC", "desc": "YOURS FROM THE START"}] + Records.CHALLENGES
	text("HATS", 10, Globals.CREAM, Vector2(CX, 14), 1)
	text("CLOSE", 4.6, MUTED, CLOSE.position + Vector2(23, 6), 1)
	for i in range(len(list)):
		var s = Sprite.new()
		s.texture = load("res://assets/gfx/p_hat_" + list[i]["id"] + ".png")
		s.scale = Vector2(0.2, 0.2)
		s.position = cell(i)
		add_child(s)
		icons.append(s)
	rig = Rig.new()
	add_child(rig)
	rig.setup("hitman", 2.0)
	rig.position = Vector2(46, 72)
	title = text("", 6, Globals.GOLD, Vector2(CX, 108), 1)
	detail = text("", 4.4, Globals.CREAM, Vector2(CX, 120), 1)
	progress = text("", 4, MUTED, Vector2(CX, 138), 1)
	text("RECORDS", 6, Globals.CREAM, Vector2(CX, 154), 1)
	for i in range(12):
		var x = 70.0 + (i % 2) * 130.0
		var y = 167.0 + (i / 2) * 10.0
		numbers.append([text("", 4.2, MUTED, Vector2(x, y)), text("", 4.2, Globals.CREAM, Vector2(x + 114, y), 2)])
	text("ARROWS OR WASD TO LOOK  -  SPACE TO WEAR  -  ESC TO CLOSE", 3.6, MUTED, Vector2(CX, 232), 1)

func text(string, size, color, pos, align = 0):
	var node = ST.new()
	node.setup(string, size, color, align, 0.16)
	node.position = pos
	add_child(node)
	return node

# The middle of each hat's square. A shorter last row is centred.
func cell(i):
	var row = i / COLS
	var in_row = min(COLS, len(list) - row * COLS)
	return Vector2(MID.x + (i % COLS - (in_row - 1) / 2.0) * CELL.x, MID.y + row * CELL.y)

func show_locker():
	if open:
		return
	open = true
	visible = true
	opened_at = OS.get_ticks_msec()
	for i in range(len(list)):
		if list[i]["id"] == Records.hat:
			selected = i
	get_tree().paused = true
	Sfx.play("ui_select", 0.8)
	refresh()

func hide_locker():
	if not open:
		return
	open = false
	visible = false
	get_tree().paused = false
	Sfx.play("ui_move")

func refresh():
	var c = list[selected]
	var have = Records.unlocked(c["id"])
	for i in range(len(list)):
		icons[i].modulate = Color(1, 1, 1) if Records.unlocked(list[i]["id"]) else Color(0.1, 0.12, 0.16)
	title.text = c["name"]
	title.color = Globals.GOLD if have else Globals.CREAM
	detail.text = c["desc"]
	if c["id"] == Records.hat:
		progress.text = "WEARING IT"
	elif have:
		progress.text = "SPACE TO WEAR"
	else:
		progress.text = "%d / %d" % [min(Records.get_stat(c["stat"]), c["goal"]), c["goal"]]
	rig.set_hat("hat_" + (c["id"] if have else Records.hat), Records.HATS[c["id"] if have else Records.hat])
	var bosses = Records.get_stat("bosses")
	var rows = [["RUNS", Records.get_stat("runs")], ["TIME PLAYED", Records.clock(Records.get_stat("seconds"))], 
		["KILLS", Records.get_stat("kills")], ["BOSSES BEATEN", bosses], 
		["BULLETS RETURNED", Records.get_stat("returned")], ["BEST RETURN", "X" + str(Records.get_stat("best_return"))], 
		["NEAR MISSES", Records.get_stat("grazes")], ["LOCATIONS MASTERED", "%d / %d" % [len(Records.visited), len(Environments.LIST)]], 
		["CONTRACTS PAID", Records.get_stat("contracts")], ["BEST BOSS RUSH", Records.get_stat("best_rush")], 
		["BEST TWO MINUTES", Records.get_stat("best_clock")], ["LONGEST TOUR", "%d STOPS" % Records.get_stat("best_tour")]]
	for i in range(len(rows)):
		numbers[i][0].text = rows[i][0]
		numbers[i][1].text = str(rows[i][1])
	update()

func select(i):
	i = int(clamp(i, 0, len(list) - 1))
	if i != selected:
		selected = i
		Sfx.play("ui_move")
		refresh()

func wear():
	if OS.get_ticks_msec() - opened_at < 150:
		return
	var id = list[selected]["id"]
	if Records.unlocked(id):
		Records.wear(id)
		Sfx.play("ui_select")
		rig.pop(0.35)
	else:
		Sfx.play("cover_hit")
	refresh()

func _process(delta):
	if not open:
		return
	var rdelta = Globals.real(delta)
	t += rdelta
	rig.aim = Vector2(sin(t * 0.9), 0.5)
	rig.tick(rdelta)
	for i in range(len(icons)):
		icons[i].scale = Vector2(0.2, 0.2) * (1.2 + 0.05 * sin(t * 5.0) if i == selected else 1.0)
	if Input.is_action_just_pressed("left"):
		select(selected - 1)
	elif Input.is_action_just_pressed("right"):
		select(selected + 1)
	elif Input.is_action_just_pressed("up"):
		select(selected - COLS)
	elif Input.is_action_just_pressed("down"):
		select(selected + COLS)

# Called by the HUD for every event while the locker is open.
func handle(event):
	if event.is_action_pressed("pause") or (event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_L):
		hide_locker()
	elif event.is_action_pressed("release") or (event is InputEventKey and event.pressed and not event.echo and event.scancode in [KEY_ENTER, KEY_KP_ENTER]):
		wear()
	elif event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		var m = event.position
		if CLOSE.has_point(m):
			hide_locker()
			return
		for i in range(len(list)):
			if Rect2(cell(i) - CELL / 2, CELL).has_point(m):
				select(i)
				wear()
				return

func _draw():
	draw_rect(Rect2(Vector2.ZERO, Globals.window_size), Color(0.035, 0.045, 0.07, 0.96))
	draw_rect(Rect2(18, 38, 56, 60), Color(0.08, 0.11, 0.15))
	draw_rect(CLOSE, Color(0.1, 0.13, 0.18))
	for i in range(len(list)):
		var r = Rect2(cell(i) - CELL / 2 + Vector2(1.5, 1.5), CELL - Vector2(3, 3))
		draw_rect(r, Color(0.12, 0.16, 0.21) if Records.unlocked(list[i]["id"]) else Color(0.065, 0.085, 0.12))
		if list[i]["id"] == Records.hat:
			draw_rect(r, Globals.GOLD, false, 1.0)
		if i == selected:
			draw_rect(r.grow(1.0), Globals.CYAN, false, 1.4)
	var c = list[selected]
	if not Records.unlocked(c["id"]):
		var k = clamp(float(Records.get_stat(c["stat"])) / c["goal"], 0.0, 1.0)
		draw_rect(Rect2(CX - 50, 130, 100, 4), Color(0.16, 0.2, 0.26))
		draw_rect(Rect2(CX - 50, 130, 100 * k, 4), Globals.CYAN)
	draw_line(Vector2(66, 151), Vector2(318, 151), Color(1, 1, 1, 0.1), 1.0)
