extends Node2D

# Pause screen with the options. The HUD decides when it may open.

const ST = preload("res://scripts/stroke_text.gd")
const MUTED = Color("7d8799")
const CX = 192.0
const TOP = 82.0
const STEP = 15.5

var open = false
var in_run = false
var rows = []
var selected = 0
var title
var hint
var opened_at = 0
var highlight

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	visible = false
	var back = ColorRect.new()
	back.color = Color(0.02, 0.03, 0.05, 0.78)
	back.rect_size = Globals.window_size
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	highlight = ColorRect.new()
	highlight.color = Color(0.24, 0.94, 0.88, 0.14)
	highlight.rect_size = Vector2(140, 14)
	highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(highlight)
	title = text("PAUSED", 12, Globals.CREAM, Vector2(CX, 54), 1)
	hint = text("", 3.8, MUTED, Vector2(CX, 198), 1)
	for id in ["resume", "music", "sound", "shake", "setup", "locker", "almanac", "end"]:
		rows.append({"id": id, "label": text("", 6, Globals.CREAM, Vector2.ZERO), "value": text("", 6, Globals.CREAM, Vector2.ZERO, 2)})

func text(string, size, color, pos, align = 0):
	var node = ST.new()
	node.setup(string, size, color, align, 0.16)
	node.position = pos
	add_child(node)
	return node

func show_menu(running):
	if open:
		return
	open = true
	in_run = running
	selected = 0
	opened_at = OS.get_ticks_msec()
	visible = true
	title.text = "PAUSED" if in_run else "OPTIONS"
	hint.text = "ARROWS OR WASD TO CHANGE  -  SPACE TO CONFIRM  -  ESC TO CLOSE"
	get_tree().paused = true
	Sfx.play("ui_select", 0.8)
	refresh()

func hide_menu():
	if not open:
		return
	open = false
	visible = false
	get_tree().paused = false
	Sfx.play("ui_move")

func shown():
	var out = []
	for r in rows:
		if (r["id"] != "end" or in_run) and (not r["id"] in ["locker", "setup"] or not in_run):
			out.append(r)
	return out

func refresh():
	for r in rows:
		r["label"].visible = false
		r["value"].visible = false
	var list = shown()
	for i in range(len(list)):
		var r = list[i]
		var y = TOP + i * STEP
		r["label"].visible = true
		r["value"].visible = true
		r["label"].position = Vector2(CX - 62, y)
		r["value"].position = Vector2(CX + 62, y)
		var id = r["id"]
		r["label"].text = {"resume": "RESUME" if in_run else "BACK", "music": "MUSIC", "sound": "SOUND", "shake": "SCREEN SHAKE", "setup": "MODE AND WATCH", "locker": "HATS AND RECORDS", "almanac": "ALMANAC", "end": "END THIS RUN"}[id]
		var value = ""
		if id == "music" or id == "sound":
			var v = Settings.get(id)
			value = "OFF" if v == 0 else str(v)
			if i == selected:
				value = "< " + value + " >"
		elif id == "shake":
			value = "ON" if Settings.shake else "OFF"
		r["value"].text = value
		var color = Globals.CYAN if i == selected else Globals.CREAM
		r["label"].color = color
		r["value"].color = color
	highlight.rect_position = Vector2(CX - 70, TOP + selected * STEP - 4)

func change(step):
	var id = shown()[selected]["id"]
	if id == "music" or id == "sound":
		Settings.set(id, int(clamp(Settings.get(id) + step, 0, Settings.MAX_VOL)))
		Settings.save()
	elif id == "shake":
		Settings.shake = not Settings.shake
		Settings.save()
	else:
		return
	Sfx.play("ui_move")
	refresh()

func confirm():
	# swallow the key press that opened the menu
	if OS.get_ticks_msec() - opened_at < 150:
		return
	var id = shown()[selected]["id"]
	if id == "resume":
		hide_menu()
	elif id == "end":
		hide_menu()
		Globals.player.give_up()
	elif id == "shake":
		change(1)
	elif id == "locker":
		hide_menu()
		get_parent().locker.show_locker()
	elif id == "almanac":
		hide_menu()
		get_parent().almanac.show_almanac(in_run)
	elif id == "setup":
		hide_menu()
		get_parent().setup.show_setup()

func move(step):
	selected = int(clamp(selected + step, 0, len(shown()) - 1))
	Sfx.play("ui_move")
	refresh()

func _process(_delta):
	if not open:
		return
	if Input.is_action_just_pressed("up"):
		move( - 1)
	elif Input.is_action_just_pressed("down"):
		move(1)
	elif Input.is_action_just_pressed("left"):
		change( - 1)
	elif Input.is_action_just_pressed("right"):
		change(1)

# Called by the HUD for every event while the menu is open.
func handle(event):
	if event.is_action_pressed("pause"):
		hide_menu()
	elif event.is_action_pressed("release") or (event is InputEventKey and event.pressed and not event.echo and event.scancode in [KEY_ENTER, KEY_KP_ENTER]):
		confirm()
	elif event is InputEventMouse:
		var m = event.position
		for i in range(len(shown())):
			if Rect2(CX - 70, TOP + i * STEP - 5, 140, STEP).has_point(m):
				if selected != i:
					selected = i
					refresh()
				if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
					if shown()[i]["id"] in ["music", "sound"]:
						change( - 1 if m.x < CX + 45 else 1)
					else:
						confirm()
				return
