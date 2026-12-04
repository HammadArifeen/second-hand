extends Control

const ST = preload("res://scripts/stroke_text.gd")
const GAUGE = preload("res://scenes/ui/hud/gauge.gd")
const CARD = preload("res://scenes/ui/hud/card.gd")
const HEART = preload("res://assets/gfx/heart.png")
const HEART_EMPTY = preload("res://assets/gfx/heart_empty.png")
const WATCH = preload("res://assets/gfx/watch.png")
const ICONS = {
	"quick": preload("res://assets/gfx/p_icon_quick.png"), 
	"long": preload("res://assets/gfx/p_icon_long.png"), 
	"wide": preload("res://assets/gfx/p_icon_wide.png"), 
	"heavy": preload("res://assets/gfx/p_icon_heavy.png"), 
	"pierce": preload("res://assets/gfx/p_icon_pierce.png"), 
	"split": preload("res://assets/gfx/p_icon_split.png"), 
	"homing": preload("res://assets/gfx/p_icon_homing.png"), 
	"life": preload("res://assets/gfx/p_icon_life.png"), 
	"shock": preload("res://assets/gfx/p_icon_shock.png"), 
	"speed": preload("res://assets/gfx/p_icon_speed.png"), 
	"shield": preload("res://assets/gfx/p_icon_shield.png"), 
	"glass": preload("res://assets/gfx/p_icon_glass.png"), 
	"greed": preload("res://assets/gfx/p_icon_greed.png"), 
	"overclock": preload("res://assets/gfx/p_icon_overclock.png"), 
	"vampire": preload("res://assets/gfx/p_icon_vampire.png"), 
	"swarm": preload("res://assets/gfx/p_icon_swarm.png"), 
	"storm": preload("res://assets/gfx/p_icon_storm.png"), 
}

const MUTED = Color("7d8799")
const CX = 192.0
const MAX_HEARTS = 6

var tut = true
var t = 0.0

var hearts = []
var kills_num
var shown_score = 0
var kills_punch = 0.0
var best_text
var edges
var gauge
var status_text
var hazard_text
var env_text

var title
var title_prompt
var over
var over_kills
var over_best
var over_hint
var over_t = - 1.0
var banner
var banner_t = 0.0
var hazard_banner
var hazard_t = 0.0
var popups

var picker
var picker_dim
var cards = []
var choices = []
var picker_open = false
var picker_t = 0.0
var selected = 1

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	Signals.connect("game_over", self, "on_game_over")
	Signals.connect("reset", self, "on_reset")
	Signals.connect("mod_changed", self, "on_mod_changed")
	Signals.connect("env_changed", self, "on_env_changed")
	Signals.connect("returned", self, "on_returned")
	Signals.connect("announce", self, "on_announce")
	Signals.connect("popup", self, "on_popup")
	Signals.connect("upgrade_offer", self, "on_upgrade_offer")
	Signals.connect("upgrade_picked", self, "rebuild_edges")
	build()
	on_env_changed()

func text(parent, string, size, color, pos, align = 0, weight = 0.15):
	var node = ST.new()
	node.setup(string, size, color, align, weight)
	node.position = pos
	parent.add_child(node)
	return node

func dim(parent, alpha):
	var rect = ColorRect.new()
	rect.color = Color(0.02, 0.03, 0.05, alpha)
	rect.rect_size = Globals.window_size
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect

func build():
	# left column
	text(self, "LIVES", 4, MUTED, Vector2(6, 20))
	for i in range(MAX_HEARTS):
		var h = Sprite.new()
		h.texture = HEART
		h.scale = Vector2(0.24, 0.24)
		h.position = Vector2(13 + (i % 3) * 15, 37 + (i / 3) * 13)
		add_child(h)
		hearts.append(h)
	text(self, "EDGES", 4, MUTED, Vector2(6, 68))
	edges = Node2D.new()
	add_child(edges)
	text(self, "KILLS", 4, MUTED, Vector2(6, 192))
	kills_num = text(self, "000", 13, Globals.CREAM, Vector2(6, 201), 0, 0.16)
	best_text = text(self, "", 4, MUTED, Vector2(6, 226))
	
	# right column
	var watch = Sprite.new()
	watch.texture = WATCH
	watch.scale = Vector2(0.25, 0.25)
	watch.position = Vector2(355, 46)
	add_child(watch)
	gauge = Node2D.new()
	gauge.set_script(GAUGE)
	gauge.position = Vector2(355, 50)
	add_child(gauge)
	status_text = text(self, "", 4, Globals.CYAN, Vector2(355, 82), 1)
	hazard_text = text(self, "", 4, Globals.RED, Vector2(355, 104), 1)
	text(self, "LOCATION", 3.5, MUTED, Vector2(355, 222), 1)
	env_text = text(self, "", 4, Globals.CREAM, Vector2(355, 230), 1)
	
	# floating text
	popups = Node2D.new()
	add_child(popups)
	banner = text(self, "", 9, Globals.CREAM, Vector2(CX, 30), 1, 0.16)
	banner.modulate.a = 0.0
	hazard_banner = text(self, "", 6, Globals.RED, Vector2(CX, 50), 1, 0.17)
	hazard_banner.modulate.a = 0.0
	
	# title
	title = Node2D.new()
	add_child(title)
	dim(title, 0.62)
	text(title, "SECOND", 24, Globals.CREAM, Vector2(CX, 40), 1, 0.15)
	text(title, "HAND", 24, Globals.CYAN, Vector2(CX, 72), 1, 0.15)
	text(title, "DODGE IN REAL TIME.", 5, Globals.CREAM, Vector2(CX, 116), 1)
	text(title, "WHEN YOUR WATCH FILLS, TIME STALLS.", 5, Globals.CREAM, Vector2(CX, 128), 1)
	text(title, "TOUCH BULLETS TO SEND THEM BACK.", 5, Globals.CYAN, Vector2(CX, 140), 1)
	title_prompt = text(title, "WASD OR ARROW KEYS TO BEGIN", 5.5, Globals.CREAM, Vector2(CX, 172), 1, 0.17)
	text(title, "MADE BY XENOTYPE  -  XENOTYPE.ITCH.IO", 3.6, MUTED, Vector2(CX, 226), 1)
	if Globals.best > 0:
		text(title, "BEST: " + str(Globals.best), 4.5, MUTED, Vector2(CX, 196), 1)
	
	# game over
	over = Node2D.new()
	over.visible = false
	add_child(over)
	dim(over, 0.4)
	text(over, "TIME'S UP", 18, Globals.RED, Vector2(CX, 62), 1, 0.15)
	over_kills = text(over, "", 8, Globals.CREAM, Vector2(CX, 100), 1, 0.16)
	over_best = text(over, "", 5.5, MUTED, Vector2(CX, 120), 1)
	over_hint = text(over, "WALK INTO THE REWIND MARK TO GO AGAIN", 4.5, Globals.CYAN, Vector2(CX, 146), 1)
	
	# upgrade picker
	picker = Node2D.new()
	picker.visible = false
	add_child(picker)
	picker_dim = dim(picker, 0.68)
	text(picker, "PICK YOUR EDGE", 9, Globals.CREAM, Vector2(CX, 40), 1, 0.16)
	text(picker, "A / D TO CHOOSE  -  SPACE TO CONFIRM  -  OR PRESS 1 2 3", 3.6, MUTED, Vector2(CX, 200), 1)

func _process(delta):
	var rdelta = Globals.real(delta)
	t += rdelta
	
	if tut and not picker_open:
		for key in ["up", "down", "left", "right"]:
			if Input.is_action_just_pressed(key):
				tut = false
		if not tut:
			Sfx.play("ui_select")
			Signals.emit_signal("reset")
	title.visible = tut
	title_prompt.modulate.a = 0.55 + 0.45 * sin(t * 4.0)
	
	var player = Globals.player
	if player and is_instance_valid(player):
		for i in range(MAX_HEARTS):
			hearts[i].visible = i < player.max_hp
			hearts[i].texture = HEART if i < player.hp else HEART_EMPTY
		gauge.prog = player.get_bar_prog()
		gauge.active = player.state == player.STATES.slowdown and not player.dead
		if player.dead:
			status_text.text = ""
		elif gauge.active:
			status_text.text = "TIME STALLED"
			status_text.color = Globals.CYAN_HI
		else:
			status_text.text = "WINDING"
			status_text.color = MUTED
	
	kills_num.text = "%03d" % Globals.score
	if Globals.score > shown_score:
		kills_punch = 1.0
	shown_score = Globals.score
	kills_punch = max(0.0, kills_punch - rdelta * 5.0)
	kills_num.scale = Vector2(1, 1) * (1.0 + 0.45 * kills_punch)
	kills_num.position.y = 201 - 5.0 * kills_punch
	best_text.text = "BEST %d" % max(Globals.best, Globals.score) if max(Globals.best, Globals.score) > 0 else ""
	
	if banner_t > 0:
		banner_t -= rdelta
		banner.modulate.a = clamp(min(banner_t * 2.0, (2.4 - banner_t) * 4.0), 0.0, 1.0)
	if hazard_t > 0:
		hazard_t -= rdelta
		hazard_banner.modulate.a = clamp(hazard_t * 2.0, 0.0, 1.0) * (0.6 + 0.4 * abs(sin(t * 10.0)))
	
	if over_t >= 0:
		over_t += rdelta
		over.visible = over_t > 0.9
		over.modulate.a = clamp((over_t - 0.9) * 3.0, 0.0, 1.0)
		over_hint.modulate.a = (0.55 + 0.45 * sin(t * 4.0)) if over_t > 3.0 else 0.0
	
	for p in popups.get_children():
		p.position.y -= rdelta * 12.0
		p.modulate.a -= rdelta * 0.9
		if p.modulate.a <= 0:
			p.queue_free()
	
	if picker_open:
		picker_t += rdelta
		picker.modulate.a = min(1.0, picker_t * 6.0)
		for i in range(len(cards)):
			cards[i].position.y = 122 + max(0.0, 1.0 - (picker_t - i * 0.06) * 5.0) * 30.0

func rebuild_edges(_id = null):
	for c in edges.get_children():
		c.queue_free()
	var i = 0
	for id in Upgrades.order:
		var pos = Vector2(11 + (i % 2) * 26, 82 + (i / 2) * 13)
		var icon = Sprite.new()
		icon.texture = ICONS[id]
		icon.scale = Vector2(0.14, 0.14)
		icon.position = pos
		edges.add_child(icon)
		if Upgrades.level(id) > 1:
			text(edges, "X" + str(Upgrades.level(id)), 3.4, Globals.CREAM, pos + Vector2(6, - 1.5))
		i += 1

func on_env_changed():
	if Globals.env:
		env_text.text = Globals.env["title"]

func on_reset():
	over_t = - 1.0
	over.visible = false
	hazard_text.text = ""
	rebuild_edges()
	banner.text = Globals.env["title"]
	banner.color = Globals.env["accent"]
	banner_t = 2.4

func on_game_over():
	var new_best = Globals.submit_score(Globals.score)
	over_kills.text = "KILLS  " + str(Globals.score)
	over_best.text = "NEW BEST!" if new_best else "BEST  " + str(Globals.best)
	over_best.color = Globals.GOLD if new_best else MUTED
	over_t = 0.0
	close_picker()

func on_mod_changed(mod):
	if mod == Enums.MODS.none:
		hazard_text.text = ""
	else:
		var name = Enums.MOD_NAMES[mod]
		hazard_text.text = "HAZARD\n" + name.replace(" ", "\n")
		hazard_banner.text = "HAZARD: " + name
		hazard_t = 2.5

func on_announce(msg):
	hazard_banner.text = msg
	hazard_t = 2.5

func on_popup(msg, gpos, color):
	text(popups, msg, 4.5, color, Vector2(clamp(gpos.x, 110, 274), clamp(gpos.y - 18, 30, 226)), 1, 0.17)

func on_returned(count, gpos):
	if count <= 0:
		return
	var perfect = count >= 5
	if perfect:
		Sfx.play("combo")
	var label = ("PERFECT RETURN X" if perfect else "RETURN X") + str(count)
	var pos = Vector2(clamp(gpos.x, 110, 274), clamp(gpos.y - 16, 30, 226))
	text(popups, label, 5.5 if perfect else 4.5, Globals.GOLD if perfect else Globals.CYAN_HI, pos, 1, 0.17)

# ---------------------------------------------------------------- upgrade picker
func on_upgrade_offer():
	choices = Upgrades.roll(3)
	if len(choices) == 0:
		return
	for c in cards:
		c.queue_free()
	cards = []
	for i in range(len(choices)):
		var def = choices[i]
		var card = Node2D.new()
		card.set_script(CARD)
		card.position = Vector2(CX + (i - (len(choices) - 1) / 2.0) * 82, 122)
		picker.add_child(card)
		var icon = Sprite.new()
		icon.texture = ICONS[def["id"]]
		icon.scale = Vector2(0.3, 0.3)
		icon.position = Vector2(0, - 26)
		card.add_child(icon)
		text(card, str(i + 1), 4, MUTED, Vector2( - 30, - 41))
		var rare = def.get("rare", false)
		text(card, def["name"], 4.6, Globals.GOLD if rare else Globals.CREAM, Vector2(0, 0), 1, 0.17)
		text(card, def["desc"], 3.5, MUTED.linear_interpolate(Globals.CREAM, 0.5), Vector2(0, 13), 1)
		text(card, "RARE" if rare else "LEVEL %d / %d" % [Upgrades.level(def["id"]) + 1, def["max"]], 3.2, Globals.GOLD if rare else MUTED, Vector2(0, 34), 1)
		cards.append(card)
	selected = int(len(choices) / 2)
	update_selection()
	picker_open = true
	picker_t = 0.0
	picker.visible = true
	picker.modulate.a = 0.0
	Engine.time_scale = 1.0
	get_tree().paused = true
	Sfx.play("upgrade_open")

func update_selection():
	for i in range(len(cards)):
		cards[i].selected = i == selected

func close_picker():
	if picker_open:
		picker_open = false
		picker.visible = false
		get_tree().paused = false

func pick(i):
	if not picker_open or i < 0 or i >= len(choices) or picker_t < 0.35:
		return
	var id = choices[i]["id"]
	Sfx.play("ui_select")
	close_picker()
	Upgrades.add(id)

func _input(event):
	if not picker_open:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.scancode in [KEY_1, KEY_KP_1]:
			pick(0)
		elif event.scancode in [KEY_2, KEY_KP_2]:
			pick(1)
		elif event.scancode in [KEY_3, KEY_KP_3]:
			pick(2)
		elif event.scancode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			pick(selected)
		elif event.is_action("left"):
			selected = max(0, selected - 1)
			Sfx.play("ui_move")
			update_selection()
		elif event.is_action("right"):
			selected = min(len(cards) - 1, selected + 1)
			Sfx.play("ui_move")
			update_selection()
	elif event is InputEventMouseMotion or event is InputEventMouseButton:
		var m = get_global_mouse_position()
		for i in range(len(cards)):
			var r = Rect2(cards[i].position - CARD.SIZE / 2, CARD.SIZE)
			if r.has_point(m):
				if selected != i:
					selected = i
					update_selection()
				if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
					pick(i)
