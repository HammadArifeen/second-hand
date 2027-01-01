extends Node2D

# Everyone met so far: what they do, and how many have been beaten.

const ST = preload("res://scripts/stroke_text.gd")
const Rig = preload("res://scripts/rig.gd")
const MUTED = Color("7d8799")
const SOFT = Color("cfcabf")
const CX = 192.0
const COLS = 8
const CELL = Vector2(41, 41)
const TOP = Vector2(48.5, 52) # middle of the first square
const CLOSE = Rect2(330, 8, 46, 16)

# "kind" for everyone in the ordinary crowd, "boss" for the bosses.
const LIST = [
	{"kind": 0, "rig": "guard", "name": "GUARD", "desc": "WALKS, AIMS, SHOOTS. THE FIRST BULLET TELLS YOU WHERE THE REST GO."}, 
	{"kind": 1, "rig": "shotgunner", "name": "SHOTGUNNER", "desc": "A WIDE SPREAD AT SHORT RANGE. STAND BACK AND LET IT OPEN UP."}, 
	{"kind": 2, "rig": "sniper", "name": "SNIPER", "desc": "THE RED LINE SHOWS THE SHOT. STEP OFF IT WHEN IT TURNS SOLID."}, 
	{"kind": 3, "rig": "drone", "name": "DRONE", "desc": "FLIES OVER COVER AND SPRAYS AS IT TURNS."}, 
	{"kind": 4, "rig": "shield", "name": "SHIELD", "desc": "THE SHIELD STOPS ANYTHING FROM THE FRONT. SEND BULLETS ROUND THE SIDE."}, 
	{"kind": 5, "rig": "bomber", "name": "BOMBER", "desc": "BOMBS BURST WHERE THEY LAND. RETURNED ONES HIT TWICE AS HARD."}, 
	{"kind": 6, "rig": "runner", "name": "RUNNER", "desc": "NO GUN. CHARGES STRAIGHT AT YOU: TOUCH HIM DURING A STALL."}, 
	{"kind": 7, "rig": "medic", "name": "MEDIC", "desc": "HEALS THE OTHERS. WORTH BEATING FIRST."}, 
	{"kind": 9, "rig": "thief", "name": "THIEF", "desc": "MAKES OFF WITH THE TIME ON YOUR WATCH. CATCH HIM TO GET IT BACK."}, 
	{"kind": 10, "rig": "magician", "name": "MAGICIAN", "desc": "HIS SHOTS CURVE, AND HE IS NEVER WHERE HE WAS."}, 
	{"kind": 11, "rig": "agent", "name": "TIME AGENT", "desc": "STALLS DO NOT HOLD HIM. KEEP MOVING WHILE EVERYONE ELSE STANDS STILL."}, 
	{"kind": 12, "rig": "engineer", "name": "ENGINEER", "desc": "BUILDS SENTRIES. THEY SWITCH OFF WHEN HE GOES DOWN."}, 
	{"kind": 14, "rig": "juggler", "name": "JUGGLER", "desc": "HIS PINS FLY OUT, STOP, AND COME BACK TO HIS HAND. DO NOT STAND BETWEEN."}, 
	{"kind": 15, "rig": "captain", "name": "CAPTAIN", "desc": "ANYONE IN EARSHOT FIRES FASTER. TAKE HIM OUT OF THE CROWD."}, 
	{"kind": 16, "rig": "doll", "name": "NESTING DOLL", "desc": "OPEN ONE AND A SMALLER, QUICKER ONE CLIMBS OUT. THE LAST ONE COUNTS."}, 
	{"boss": 0, "rig": "boss", "name": "THE BOSS", "desc": "RINGS, SPIRALS AND FANS. THERE IS ALWAYS A GAP."}, 
	{"boss": 1, "rig": "boss_clock", "name": "THE CLOCKMAKER", "desc": "HIS BULLETS HANG IN THE AIR, THEN ALL REMEMBER YOU AT ONCE."}, 
	{"boss": 2, "rig": "boss_demo", "name": "THE DEMOLITIONIST", "desc": "BOMBS, AND BOMBS INSIDE THE BOMBS. SEND THEM BACK."}, 
	{"boss": 3, "rig": "boss_warden", "name": "THE WARDEN", "desc": "HIS SHIELD FACES YOU. COME AT HIM FROM BEHIND."}, 
	{"boss": 4, "rig": "boss_dealer", "name": "THE DEALER", "desc": "WATCH THE CARDS, NOT THE HANDS."}, 
	{"boss": 5, "rig": "boss_double", "name": "THE DOUBLE", "desc": "MOVES AS YOU MOVE, MIRRORED. WHERE YOU GO, HE GOES."}, 
	{"boss": 6, "rig": "boss_conductor", "name": "THE CONDUCTOR", "desc": "EVERYTHING COMES ON THE BEAT. LISTEN, THEN STEP."}, 
	{"boss": 7, "rig": "boss_astronomer", "name": "THE ASTRONOMER", "desc": "PLANETS CIRCLE BEFORE THEY FLY. WHEN THE SKY PULLS, WALK AWAY FROM IT."}, 
]

var open = false
var in_run = false
var selected = 0
var opened_at = 0
var t = 0.0
var rigs = []
var title
var detail
var count
var total

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	visible = false
	text("ALMANAC", 10, Globals.CREAM, Vector2(CX, 14), 1)
	text("CLOSE", 4.6, MUTED, CLOSE.position + Vector2(23, 6), 1)
	total = text("", 4, MUTED, Vector2(12, 14))
	title = text("", 7, Globals.GOLD, Vector2(CX, 172), 1)
	detail = text("", 4.3, SOFT, Vector2(CX, 188), 1)
	count = text("", 4, MUTED, Vector2(CX, 208), 1)
	text("ARROWS OR WASD TO LOOK  -  ESC TO CLOSE", 3.6, MUTED, Vector2(CX, 232), 1)

func text(string, size, color, pos, align = 0):
	var node = ST.new()
	node.setup(string, size, color, align, 0.16)
	node.position = pos
	add_child(node)
	return node

func cell(i):
	return TOP + Vector2(i % COLS, i / COLS) * CELL

func beaten(e):
	return Records.get_stat("boss_" + str(e["boss"])) if e.has("boss") else Records.beaten(e["kind"])

# The figures are only needed once someone looks.
func build():
	for i in range(len(LIST)):
		var e = LIST[i]
		var r = Rig.new()
		add_child(r)
		r.setup(e["rig"], 0.84 if e.has("boss") else 0.92)
		r.position = cell(i) + Vector2(0, 3.0 if e["rig"] == "drone" else 8.0)
		r.holder.visible = false
		r.shadow.visible = false
		rigs.append(r)

func show_almanac(running = false):
	if open:
		return
	if len(rigs) == 0:
		build()
	open = true
	in_run = running
	visible = true
	opened_at = OS.get_ticks_msec()
	get_tree().paused = true
	Sfx.play("ui_select", 0.8)
	refresh()

func hide_almanac():
	if not open:
		return
	open = false
	visible = false
	get_tree().paused = false
	Sfx.play("ui_move")
	if in_run:
		get_parent().menu.show_menu(true)

func refresh():
	var met = 0
	for i in range(len(LIST)):
		var have = beaten(LIST[i]) > 0
		met += 1 if have else 0
		rigs[i].modulate = Color(1, 1, 1) if have else Color(0.07, 0.09, 0.13)
	total.text = "%d / %d MET" % [met, len(LIST)]
	var e = LIST[selected]
	var n = beaten(e)
	title.text = e["name"] if n > 0 else "? ? ?"
	title.color = Globals.GOLD if n > 0 else MUTED
	detail.text = e["desc"] if n > 0 else "BEAT ONE TO FILL IN THIS PAGE"
	count.text = "BEATEN  %d" % n if n > 0 else ""
	update()

func select(i):
	i = int(clamp(i, 0, len(LIST) - 1))
	if i != selected:
		selected = i
		Sfx.play("ui_move")
		refresh()

func _process(delta):
	if not open:
		return
	var rdelta = Globals.real(delta)
	t += rdelta
	var r = rigs[selected]
	r.aim = Vector2(sin(t * 0.9), 0.5)
	r.tick(rdelta)
	if Input.is_action_just_pressed("left"):
		select(selected - 1)
	elif Input.is_action_just_pressed("right"):
		select(selected + 1)
	elif Input.is_action_just_pressed("up"):
		select(selected - COLS)
	elif Input.is_action_just_pressed("down"):
		select(selected + COLS)

# Called by the HUD for every event while this is open.
func handle(event):
	if event.is_action_pressed("pause") or (event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_B):
		if OS.get_ticks_msec() - opened_at >= 150:
			hide_almanac()
	elif event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		if CLOSE.has_point(event.position):
			hide_almanac()
			return
		for i in range(len(LIST)):
			if Rect2(cell(i) - CELL / 2, CELL).has_point(event.position):
				select(i)

func _draw():
	draw_rect(Rect2(Vector2.ZERO, Globals.window_size), Color(0.035, 0.045, 0.07, 0.97))
	draw_rect(CLOSE, Color(0.1, 0.13, 0.18))
	for i in range(len(LIST)):
		var r = Rect2(cell(i) - CELL / 2 + Vector2(1.5, 1.5), CELL - Vector2(3, 3))
		var have = beaten(LIST[i]) > 0
		draw_rect(r, (Color(0.2, 0.15, 0.27) if LIST[i].has("boss") else Color(0.16, 0.21, 0.28)) if have else Color(0.065, 0.085, 0.12))
		if i == selected:
			draw_rect(r.grow(1.0), Globals.CYAN, false, 1.4)
