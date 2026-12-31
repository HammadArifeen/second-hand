extends Control

const ST = preload("res://scripts/stroke_text.gd")
const GAUGE = preload("res://scenes/ui/hud/gauge.gd")
const CARD = preload("res://scenes/ui/hud/card.gd")
const PAUSE_MENU = preload("res://scenes/ui/hud/pause_menu.gd")
const PANELS = preload("res://scenes/ui/hud/panels.gd")
const HEART = preload("res://assets/gfx/heart.png")
const HEART_EMPTY = preload("res://assets/gfx/heart_empty.png")
const WATCH = preload("res://assets/gfx/watch.png")
const MEDALS = [
	preload("res://assets/gfx/p_medal_1.png"), 
	preload("res://assets/gfx/p_medal_2.png"), 
	preload("res://assets/gfx/p_medal_3.png"), 
]
const PAGE_TIME = 7.0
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
var title_logo
var title_board
var title_name
var title_boards
var over_boards
var over_rank
var last_score = 0
var name_pending = false

var namer
var naming = false
var name_text = ""
var name_field
var name_reason
var name_after_submit = false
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

var boss_bar
var boss_fill
var boss_lag
var hint_shown = false
var menu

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
	Signals.connect("slowdown_started", self, "on_slowdown_started")
	Board.connect("changed", self, "on_board_changed")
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
	var panels = Node2D.new()
	panels.set_script(PANELS)
	add_child(panels)
	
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
	
	# boss health, along the top edge of the arena
	boss_bar = Node2D.new()
	boss_bar.visible = false
	add_child(boss_bar)
	bar(boss_bar, Rect2(86, 4, 179, 9), Globals.INK)
	bar(boss_bar, Rect2(121, 6, 142, 5), Color("3a3f4c"))
	boss_lag = bar(boss_bar, Rect2(121, 6, 142, 5), Globals.CREAM)
	boss_fill = bar(boss_bar, Rect2(121, 6, 142, 5), Color("a045e0"))
	text(boss_bar, "BOSS", 4.5, Globals.GOLD, Vector2(100, 6.4), 1, 0.17)
	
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
	title_logo = Node2D.new()
	title.add_child(title_logo)
	text(title_logo, "SECOND", 24, Globals.CREAM, Vector2(CX, 40), 1, 0.15)
	text(title_logo, "HAND", 24, Globals.CYAN, Vector2(CX, 72), 1, 0.15)
	text(title_logo, "DODGE IN REAL TIME.", 5, Globals.CREAM, Vector2(CX, 116), 1)
	text(title_logo, "WHEN YOUR WATCH FILLS, TIME STALLS.", 5, Globals.CREAM, Vector2(CX, 128), 1)
	text(title_logo, "TOUCH BULLETS TO SEND THEM BACK.", 5, Globals.CYAN, Vector2(CX, 140), 1)
	text(title_logo, "NEAR MISSES WIND IT FASTER.  SPACE LETS GO EARLY.", 3.8, MUTED.linear_interpolate(Globals.CREAM, 0.4), Vector2(CX, 153), 1)
	title_board = Node2D.new()
	title.add_child(title_board)
	text(title_board, "LEADERBOARD", 10, Globals.CREAM, Vector2(CX, 24), 1, 0.16)
	title_boards = boards(title_board, 50, 8, 12.0)
	title_prompt = text(title, "WASD OR ARROW KEYS TO BEGIN", 5.5, Globals.CREAM, Vector2(CX, 172), 1, 0.17)
	title_name = text(title, "", 4.2, MUTED, Vector2(CX, 194), 1)
	text(title, "ESC FOR OPTIONS", 3.6, MUTED, Vector2(CX, 206), 1)
	text(title, "MADE BY XENOTYPE  -  XENOTYPE.ITCH.IO", 3.6, MUTED, Vector2(CX, 226), 1)
	
	# game over
	over = Node2D.new()
	over.visible = false
	add_child(over)
	dim(over, 0.58)
	text(over, "TIME'S UP", 18, Globals.RED, Vector2(CX, 62), 1, 0.15)
	over_kills = text(over, "", 8, Globals.CREAM, Vector2(CX, 100), 1, 0.16)
	over_best = text(over, "", 5.5, MUTED, Vector2(CX, 120), 1)
	over_hint = text(over, "WALK INTO THE REWIND MARK TO GO AGAIN", 4.5, Globals.CYAN, Vector2(CX, 146), 1)
	over_rank = text(over, "", 4.5, Globals.GOLD, Vector2(CX, 160), 1, 0.17)
	over_boards = boards(over, 172, 5, 10.5, true)
	
	# name entry
	namer = Node2D.new()
	namer.visible = false
	add_child(namer)
	dim(namer, 0.8)
	name_reason = text(namer, "", 4.5, Globals.GOLD, Vector2(CX, 70), 1, 0.17)
	text(namer, "YOUR NAME FOR THE LEADERBOARD", 6.5, Globals.CREAM, Vector2(CX, 86), 1, 0.16)
	name_field = text(namer, "", 11, Globals.CYAN, Vector2(CX, 116), 1, 0.16)
	text(namer, "TYPE UP TO 10 LETTERS OR NUMBERS", 4, MUTED, Vector2(CX, 146), 1)
	text(namer, "ENTER TO SAVE  -  ESC TO SKIP", 4, MUTED, Vector2(CX, 158), 1)
	
	# upgrade picker
	picker = Node2D.new()
	picker.visible = false
	add_child(picker)
	picker_dim = dim(picker, 0.68)
	text(picker, "PICK YOUR EDGE", 9, Globals.CREAM, Vector2(CX, 40), 1, 0.16)
	text(picker, "A / D TO CHOOSE  -  SPACE TO CONFIRM  -  OR PRESS 1 2 3", 3.6, MUTED, Vector2(CX, 200), 1)
	
	menu = Node2D.new()
	menu.set_script(PAUSE_MENU)
	add_child(menu)

func bar(parent, rect, color):
	var r = ColorRect.new()
	r.rect_position = rect.position
	r.rect_size = rect.size
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

func _process(delta):
	var rdelta = Globals.real(delta)
	t += rdelta
	
	if tut and not picker_open and not naming and not menu.open:
		for key in ["up", "down", "left", "right"]:
			if Input.is_action_just_pressed(key):
				tut = false
		if not tut:
			Sfx.play("ui_select")
			Signals.emit_signal("reset")
	title.visible = tut
	title_prompt.modulate.a = 0.55 + 0.45 * sin(t * 4.0)
	if tut:
		# attract mode: the logo and the leaderboard take turns
		var phase = fmod(t, PAGE_TIME * 2.0)
		var on_board = phase >= PAGE_TIME
		var local = fmod(phase, PAGE_TIME)
		var fade = clamp(min(local, PAGE_TIME - local) * 3.0, 0.0, 1.0)
		title_logo.visible = not on_board
		title_board.visible = on_board
		var page = title_board if on_board else title_logo
		page.modulate.a = fade
		title_boards["reset"].text = Board.reset_text()
		if Board.player_name == "":
			title_name.text = "PRESS N TO SET YOUR NAME"
		else:
			title_name.text = "PLAYING AS " + Board.player_name + "  -  N TO CHANGE"
	if naming:
		name_field.text = name_text + ("_" if int(t * 3.0) % 2 == 0 else " ")
	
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
	
	update_boss_bar(rdelta)
	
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
		over_hint.modulate.a = (0.55 + 0.45 * sin(t * 4.0)) if over_t > 2.4 else 0.0
		over_boards["reset"].text = Board.reset_text()
		if name_pending and over_t > 1.3 and not naming:
			name_pending = false
			open_namer("MAKE THE BOARD WITH %d KILLS" % last_score, true)
	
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
		if Input.is_action_just_pressed("left"):
			move_selection( - 1)
		elif Input.is_action_just_pressed("right"):
			move_selection(1)

func update_boss_bar(rdelta):
	var boss = Globals.world.boss if Globals.world and is_instance_valid(Globals.world) else null
	var on = boss != null and is_instance_valid(boss) and boss.is_inside_tree() and not boss.dead
	boss_bar.visible = on and not tut
	if not on:
		boss_lag.rect_size.x = 142.0
		return
	var w = 142.0 * clamp(float(boss.hp) / boss.data.max_hp, 0.0, 1.0)
	boss_fill.rect_size.x = w
	# a pale strip shows the damage just dealt, then catches up
	boss_lag.rect_size.x = max(w, boss_lag.rect_size.x - rdelta * 45.0)

# First stall of a player who has never scored: say what to do with it.
func on_slowdown_started():
	if not hint_shown and Globals.best == 0:
		on_announce("TOUCH THE BULLETS!")
	hint_shown = true

func can_pause():
	return not picker_open and not naming and not menu.open and not get_tree().paused

# Losing the window mid-run pauses instead of letting the player die unseen.
func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_FOCUS_OUT and menu and Globals.player and is_instance_valid(Globals.player):
		if not tut and not Globals.player.dead and can_pause():
			menu.show_menu(true)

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
	name_pending = false
	over.visible = false
	hazard_text.text = ""
	rebuild_edges()
	banner.text = Globals.env["title"]
	banner.color = Globals.env["accent"]
	banner_t = 2.4

func on_game_over():
	var new_best = Globals.submit_score(Globals.score)
	last_score = Globals.score
	name_pending = false
	if Board.player_name != "":
		Board.submit(last_score)
	elif last_score > 0:
		name_pending = true
	else:
		Board.refresh()
	update_rank()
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

# ---------------------------------------------------------------- leaderboard
# Two columns, THIS WEEK and ALL TIME, with medals for the top three.
func boards(parent, top, rows, step, compact = false):
	var out = {"week": [], "alltime": [], "rows": rows}
	var size = 4.0 if compact else 4.6
	for col in range(2):
		var cx = CX + (col * 2 - 1) * 62
		var key = "week" if col == 0 else "alltime"
		text(parent, "THIS WEEK" if col == 0 else "ALL TIME", 5 if not compact else 4.4, Globals.CYAN if col == 0 else Globals.GOLD, Vector2(cx, top), 1, 0.17)
		if col == 0:
			out["reset"] = text(parent, "", 3.2, MUTED, Vector2(cx, top + (9 if not compact else 7.5)), 1)
		else:
			text(parent, "BEST EVER", 3.2, MUTED, Vector2(cx, top + (9 if not compact else 7.5)), 1)
		for i in range(rows):
			var y = top + (21 if not compact else 17) + i * step
			var row = {}
			if i < 3:
				var m = Sprite.new()
				m.texture = MEDALS[i]
				m.scale = Vector2(1, 1) * (0.15 if not compact else 0.125)
				m.position = Vector2(cx - 52, y + size * 0.3)
				parent.add_child(m)
				row["medal"] = m
			else:
				row["rank"] = text(parent, str(i + 1), size, MUTED, Vector2(cx - 52, y), 1)
			row["name"] = text(parent, "", size, Globals.CREAM, Vector2(cx - 44, y))
			row["score"] = text(parent, "", size, Globals.CREAM, Vector2(cx + 56, y), 2)
			out[key].append(row)
		out[key + "_note"] = text(parent, "", 3.6, MUTED, Vector2(cx, top + (21 if not compact else 17) + step), 1)
	fill_boards(out)
	return out

func fill_boards(b):
	for key in ["week", "alltime"]:
		var list = Board.week if key == "week" else Board.alltime
		var rows = b[key]
		for i in range(len(rows)):
			var row = rows[i]
			var has = i < len(list)
			if row.has("medal"):
				row["medal"].visible = has
			if row.has("rank"):
				row["rank"].visible = has
			row["name"].text = list[i]["name"] if has else ""
			row["score"].text = str(list[i]["score"]) if has else ""
			var me = has and list[i]["me"]
			var color = Globals.CYAN if me else Globals.CREAM
			if has and i == 0 and not me:
				color = Globals.GOLD
			row["name"].color = color
			row["score"].color = color
		var note = ""
		if len(list) == 0:
			if Board.status == "loading":
				note = "LOADING..."
			elif Board.status == "offline":
				note = "CAN'T REACH\nTHE BOARD"
			else:
				note = "NO SCORES YET.\nBE THE FIRST!"
		b[key + "_note"].text = note

func on_board_changed():
	fill_boards(title_boards)
	fill_boards(over_boards)
	update_rank()

func update_rank():
	if Board.player_name == "":
		over_rank.text = "SET A NAME TO JOIN THE BOARD" if last_score > 0 else ""
		return
	var parts = []
	if Board.week_rank > 0:
		parts.append(Board.ordinal(Board.week_rank) + " THIS WEEK")
	if Board.all_rank > 0:
		parts.append(Board.ordinal(Board.all_rank) + " ALL TIME")
	over_rank.text = PoolStringArray(parts).join("  -  ")
	over_rank.color = Globals.GOLD if Board.week_rank in [1, 2, 3] or Board.all_rank in [1, 2, 3] else Globals.CYAN_HI

# ---------------------------------------------------------------- name entry
func open_namer(reason, submit_after):
	naming = true
	name_after_submit = submit_after
	name_text = Board.player_name
	name_reason.text = reason
	namer.visible = true
	Engine.time_scale = 1.0
	get_tree().paused = true
	Sfx.play("upgrade_open")

func close_namer(save):
	if not naming:
		return
	naming = false
	namer.visible = false
	get_tree().paused = false
	if save and Board.clean_name(name_text) != "":
		Sfx.play("ui_select")
		Board.set_player_name(name_text)
		if name_after_submit:
			Board.submit(last_score)
	update_rank()

func name_input(event):
	if not (event is InputEventKey and event.pressed):
		return
	get_tree().set_input_as_handled()
	if event.echo and event.scancode != KEY_BACKSPACE:
		return
	if event.scancode in [KEY_ENTER, KEY_KP_ENTER]:
		close_namer(true)
	elif event.scancode == KEY_ESCAPE:
		close_namer(false)
	elif event.scancode == KEY_BACKSPACE:
		if name_text.length() > 0:
			name_text = name_text.substr(0, name_text.length() - 1)
			Sfx.play("ui_move")
	elif event.unicode > 0 and name_text.length() < Board.MAX_NAME:
		var ch = Board.clean_name(char(event.unicode))
		if event.unicode == 32 and name_text.length() > 0:
			ch = " "
		if ch != "":
			name_text += ch
			Sfx.play("ui_move")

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

func move_selection(step):
	selected = int(clamp(selected + step, 0, len(cards) - 1))
	Sfx.play("ui_move")
	update_selection()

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
	if naming:
		name_input(event)
		return
	if menu.open:
		menu.handle(event)
		get_tree().set_input_as_handled()
		return
	if event.is_action_pressed("pause") and can_pause():
		menu.show_menu(not tut and not Globals.player.dead)
		get_tree().set_input_as_handled()
		return
	if tut and not picker_open and event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_N:
		open_namer("", false)
		return
	if not picker_open:
		return
	if event is InputEventJoypadButton and event.is_action_pressed("release"):
		pick(selected)
		get_tree().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.scancode in [KEY_1, KEY_KP_1]:
			pick(0)
		elif event.scancode in [KEY_2, KEY_KP_2]:
			pick(1)
		elif event.scancode in [KEY_3, KEY_KP_3]:
			pick(2)
		elif event.scancode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			pick(selected)
		get_tree().set_input_as_handled() # so SPACE here does not also end a stall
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
