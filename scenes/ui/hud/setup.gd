extends Node2D

# Choose how to play: the mode in the top row, the watch in the bottom one.

const ST = preload("res://scripts/stroke_text.gd")
const MUTED = Color("7d8799")
const CX = 192.0
const CLOSE = Rect2(330, 8, 46, 16)
const START = Rect2(142, 196, 100, 19)

var open = false
var row = 0
var cursor = [0, 0]
var opened_at = 0
var t = 0.0
var texts = {}
var icons = []

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	visible = false
	text("NEW RUN", 10, Globals.CREAM, Vector2(CX, 14), 1)
	text("CLOSE", 4.6, MUTED, CLOSE.position + Vector2(23, 6), 1)
	text("MODE", 4.4, MUTED, Vector2(28, 36))
	text("WATCH", 4.4, MUTED, Vector2(28, 109))
	for i in range(len(Modes.LIST)):
		var r = box(0, i)
		texts["m%d" % i] = text(Modes.LIST[i]["name"], 4, Globals.CREAM, Vector2(r.position.x + r.size.x / 2, r.position.y + 7), 1)
		texts["b%d" % i] = text("", 3.8, MUTED, Vector2(r.position.x + r.size.x / 2, r.position.y + 18), 1)
	for i in range(len(Modes.WATCHES)):
		var r = box(1, i)
		var s = Sprite.new()
		s.texture = load("res://assets/gfx/p_" + Modes.WATCHES[i]["icon"] + ".png")
		s.position = Vector2(r.position.x + r.size.x / 2, r.position.y + 15)
		add_child(s)
		icons.append(s)
		texts["w%d" % i] = text(Modes.WATCHES[i]["name"], 3.3, Globals.CREAM, Vector2(r.position.x + r.size.x / 2, r.position.y + 31), 1)
	texts["mode"] = text("", 4.4, Globals.CREAM, Vector2(CX, 85), 1)
	texts["watch"] = text("", 4.0, Globals.CREAM, Vector2(CX, 167), 1)
	texts["need"] = text("", 4, Globals.GOLD, Vector2(CX, 179), 1)
	text("START", 6.5, Globals.INK, START.position + Vector2(START.size.x / 2, 6), 1)
	texts["hint"] = text("", 3.6, MUTED, Vector2(CX, 228), 1)

func text(string, size, color, pos, align = 0):
	var node = ST.new()
	node.setup(string, size, color, align, 0.16)
	node.position = pos
	add_child(node)
	return node

func box(which, i):
	return Rect2(28 + i * 55.2, 45, 52, 29) if which == 0 else Rect2(28 + i * 55.2, 118, 52, 40)

func list(which):
	return Modes.LIST if which == 0 else Modes.WATCHES

func show_setup():
	if open:
		return
	open = true
	visible = true
	opened_at = OS.get_ticks_msec()
	row = 0
	for i in range(len(Modes.LIST)):
		if Modes.LIST[i]["id"] == Modes.current:
			cursor[0] = i
	for i in range(len(Modes.WATCHES)):
		if Modes.WATCHES[i]["id"] == Modes.watch:
			cursor[1] = i
	get_tree().paused = true
	Sfx.play("ui_select", 0.8)
	refresh()

func hide_setup():
	if not open:
		return
	open = false
	visible = false
	get_tree().paused = false
	Sfx.play("ui_move")

func refresh():
	for i in range(len(Modes.LIST)):
		var id = Modes.LIST[i]["id"]
		var best = Modes.best(id)
		texts["m%d" % i].color = Globals.CYAN if id == Modes.current else Globals.CREAM
		texts["b%d" % i].text = ("TODAY %d" if id == "daily" else "BEST %d") % best if best > 0 else "-"
	for i in range(len(Modes.WATCHES)):
		var id = Modes.WATCHES[i]["id"]
		var have = Records.has_watch(id)
		icons[i].modulate = Color(1, 1, 1) if have else Color(0.1, 0.12, 0.16)
		texts["w%d" % i].color = (Globals.CYAN if id == Modes.watch else Globals.CREAM) if have else MUTED
	texts["mode"].text = Modes.about(Modes.LIST[cursor[0]]["id"])
	var w = Modes.WATCHES[cursor[1]]
	texts["watch"].text = w["desc"]
	texts["need"].text = "" if Records.has_watch(w["id"]) else "TO UNLOCK: %s  %d / %d" % [w["need"], min(Records.get_stat(w["stat"]), w["goal"]), w["goal"]]
	texts["hint"].text = "TAP TO CHOOSE" if get_parent().touch.used else "ARROWS OR WASD TO CHOOSE  -  SPACE TO START  -  ESC TO CLOSE"
	update()

# Looking at a locked watch leaves the one in use alone.
func select(which, i):
	i = int(clamp(i, 0, len(list(which)) - 1))
	if which == row and i == cursor[which]:
		return
	row = which
	cursor[which] = i
	Records.pick(Modes.LIST[cursor[0]]["id"], Modes.WATCHES[cursor[1]]["id"])
	Sfx.play("ui_move")
	refresh()

func begin():
	if OS.get_ticks_msec() - opened_at < 150:
		return
	hide_setup()
	get_parent().start_run()

func _process(delta):
	if not open:
		return
	t += Globals.real(delta)
	for i in range(len(icons)):
		icons[i].scale = Vector2(1, 1) * (0.5 + (0.04 * sin(t * 5.0) if row == 1 and i == cursor[1] else 0.0))
	if Input.is_action_just_pressed("left"):
		select(row, cursor[row] - 1)
	elif Input.is_action_just_pressed("right"):
		select(row, cursor[row] + 1)
	elif Input.is_action_just_pressed("up"):
		select(0, cursor[0])
	elif Input.is_action_just_pressed("down"):
		select(1, cursor[1])
	update()

# Called by the HUD for every event while this is open.
func handle(event):
	if event.is_action_pressed("pause") or (event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_M):
		hide_setup()
	elif event.is_action_pressed("release") or (event is InputEventKey and event.pressed and not event.echo and event.scancode in [KEY_ENTER, KEY_KP_ENTER]):
		begin()
	elif event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		if CLOSE.has_point(event.position):
			hide_setup()
		elif START.grow(3).has_point(event.position):
			begin()
		else:
			for which in range(2):
				for i in range(len(list(which))):
					if box(which, i).has_point(event.position):
						select(which, i)

func _draw():
	draw_rect(Rect2(Vector2.ZERO, Globals.window_size), Color(0.035, 0.045, 0.07, 0.96))
	draw_rect(CLOSE, Color(0.1, 0.13, 0.18))
	draw_rect(START, Globals.CYAN.linear_interpolate(Color(1, 1, 1), 0.15 + 0.15 * sin(t * 4.0)))
	for which in range(2):
		for i in range(len(list(which))):
			var r = box(which, i)
			var id = list(which)[i]["id"]
			var have = which == 0 or Records.has_watch(id)
			var on = id == (Modes.current if which == 0 else Modes.watch)
			draw_rect(r, Color(0.12, 0.16, 0.21) if have else Color(0.065, 0.085, 0.12))
			if on:
				draw_rect(r, Globals.GOLD, false, 1.0)
			if i == cursor[which] and which == row:
				draw_rect(r.grow(1.5), Globals.CYAN, false, 1.4)
