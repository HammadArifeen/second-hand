extends Node2D

# Touch controls. The first finger down is a stick that starts wherever it lands; a second finger
# lets time go early. Menus need nothing here: Godot turns taps into mouse clicks.

const REACH = 22.0
const DEAD = 0.18
const PAUSE_AT = Vector2(355, 176)
const PAUSE_R = 11.0

var hud
var used = false
var stick = - 1
var origin = Vector2.ZERO
var knob = Vector2.ZERO
var held = {"left": 0.0, "right": 0.0, "up": 0.0, "down": 0.0}

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	used = OS.has_touchscreen_ui_hint()

func blocked():
	return hud.tut or hud.covered() or get_tree().paused

func _process(_delta):
	if stick != - 1 and blocked():
		let_go()
	visible = used and not blocked()
	update()

func _input(event):
	if event is InputEventScreenTouch:
		used = true
		if not event.pressed:
			if event.index == stick:
				let_go()
		elif not blocked():
			if event.position.distance_to(PAUSE_AT) < PAUSE_R + 7.0:
				hud.menu.show_menu(not Globals.player.dead)
			elif stick == - 1:
				stick = event.index
				origin = event.position
				knob = event.position
			elif Globals.player.state == Globals.player.STATES.slowdown and not Globals.player.dead:
				Globals.player.release = true
	elif event is InputEventScreenDrag and event.index == stick:
		knob = event.position
		# the stick trails behind a finger that goes too far, so turning back is instant
		var over = knob - origin
		if over.length() > REACH:
			origin = knob - over.normalized() * REACH
		var v = (knob - origin) / REACH
		if v.length() < DEAD:
			v = Vector2.ZERO
		push("left", - v.x)
		push("right", v.x)
		push("up", - v.y)
		push("down", v.y)

func push(action, amount):
	amount = clamp(amount, 0.0, 1.0)
	if amount == held[action]:
		return
	held[action] = amount
	if amount > 0.0:
		Input.action_press(action, amount)
	else:
		Input.action_release(action)

func let_go():
	stick = - 1
	for action in held:
		push(action, 0.0)

func _draw():
	draw_circle(PAUSE_AT, PAUSE_R, Color(0.03, 0.04, 0.065, 0.75))
	draw_arc(PAUSE_AT, PAUSE_R, 0, TAU, 32, Color(1, 1, 1, 0.35), 1.0, true)
	for x in [ - 3.0, 3.0]:
		draw_rect(Rect2(PAUSE_AT.x + x - 1.2, PAUSE_AT.y - 4.5, 2.4, 9), Globals.CREAM)
	if stick == - 1:
		return
	draw_circle(origin, REACH, Color(1, 1, 1, 0.08))
	draw_arc(origin, REACH, 0, TAU, 40, Color(1, 1, 1, 0.35), 1.0, true)
	draw_circle(origin + (knob - origin).limit_length(REACH), 9.0, Color(0.24, 0.94, 0.88, 0.5))
