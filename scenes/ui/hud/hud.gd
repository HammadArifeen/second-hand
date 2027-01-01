extends Control

const ST = preload("res://scripts/stroke_text.gd")
const GAUGE = preload("res://scenes/ui/hud/gauge.gd")
const CARD = preload("res://scenes/ui/hud/card.gd")
const PAUSE_MENU = preload("res://scenes/ui/hud/pause_menu.gd")
const PANELS = preload("res://scenes/ui/hud/panels.gd")
const LOCKER = preload("res://scenes/ui/hud/locker.gd")
const SETUP = preload("res://scenes/ui/hud/setup.gd")
const TOUCH = preload("res://scenes/ui/hud/touch.gd")
const SHOP = preload("res://scenes/ui/hud/shop.gd")
const ALMANAC = preload("res://scenes/ui/hud/almanac.gd")
const COG = preload("res://assets/gfx/p_cog.png")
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
	"ricochet": preload("res://assets/gfx/p_icon_ricochet.png"), 
	"shave": preload("res://assets/gfx/p_icon_shave.png"), 
	"borrowed": preload("res://assets/gfx/p_icon_borrowed.png"), 
	"cold": preload("res://assets/gfx/p_icon_cold.png"), 
	"second": preload("res://assets/gfx/p_icon_second.png"), 
	"pinball": preload("res://assets/gfx/p_icon_pinball.png"), 
	"slipstream": preload("res://assets/gfx/p_icon_slipstream.png"), 
	"gravity": preload("res://assets/gfx/p_icon_gravity.png"), 
	"frost": preload("res://assets/gfx/p_icon_frost.png"), 
	"spite": preload("res://assets/gfx/p_icon_spite.png"), 
	"pockets": preload("res://assets/gfx/p_icon_pockets.png"), 
	"hunter": preload("res://assets/gfx/p_icon_hunter.png"), 
	"echo": preload("res://assets/gfx/p_icon_echo.png"), 
	"perpetual": preload("res://assets/gfx/p_icon_perpetual.png"), 
	"zero": preload("res://assets/gfx/p_icon_zero.png"), 
	"decoy": preload("res://assets/gfx/p_icon_decoy.png"), 
	"last": preload("res://assets/gfx/p_icon_last.png"), 
	"chain": preload("res://assets/gfx/p_icon_chain.png"), 
	"first": preload("res://assets/gfx/p_icon_first.png"), 
	"encore": preload("res://assets/gfx/p_icon_encore.png"), 
	"interest": preload("res://assets/gfx/p_icon_interest.png"), 
	"orbit": preload("res://assets/gfx/p_icon_orbit.png"), 
	"mirage": preload("res://assets/gfx/p_icon_mirage.png"), 
	"hot": preload("res://assets/gfx/p_icon_hot.png"), 
	"crowd": preload("res://assets/gfx/p_icon_crowd.png"), 
	"cracked": preload("res://assets/gfx/p_icon_cracked.png"), 
	"blood": preload("res://assets/gfx/p_icon_blood.png"), 
	"jinx": preload("res://assets/gfx/p_icon_jinx.png"), 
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
var title_keys
var title_setup
var kills_label
var picker_hint
var setup
var contract # plate in the right column while a contract runs
var contract_text
var contract_num
var contract_bar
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
var boss_name
var hint_shown = false
var menu
var locker
var touch
var shop
var almanac
var lives_label
var cogs_num
var shown_cogs = 0
var cogs_punch = 0.0
var clock_num # what is left of Two Minutes
var clock_bar
var clock_fill
var place_label
var name_hint
var over_run
var toasts = []
var toast
var toast_name
var toast_detail
var toast_hat
var toast_t = 0.0
var toast_low = true
var keys = [] # on-screen keyboard: {"rect", "ch"}
var keyboard
const TOAST_TIME = 3.6
const BOSS_W = 170.0
const KEY_ROWS = ["1234567890", "QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"]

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
	Signals.connect("edge_spent", self, "on_edge_spent")
	Signals.connect("toast", self, "on_toast")
	Signals.connect("shop_open", self, "on_shop_open")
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
	lives_label = text(self, "LIVES", 4, MUTED, Vector2(6, 20))
	clock_num = text(self, "", 11, Globals.CREAM, Vector2(6, 33), 0, 0.16)
	var cog = Sprite.new()
	cog.texture = COG
	cog.scale = Vector2(0.15, 0.15)
	cog.position = Vector2(34, 22)
	add_child(cog)
	cogs_num = text(self, "0", 4.6, Globals.GOLD, Vector2(40, 19.7), 0, 0.17)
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
	kills_label = text(self, "KILLS", 4, MUTED, Vector2(6, 192))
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
	place_label = text(self, "LOCATION", 3.5, MUTED, Vector2(355, 222), 1)
	env_text = text(self, "", 3.4, Globals.CREAM, Vector2(355, 230), 1)
	contract = Node2D.new()
	contract.visible = false
	add_child(contract)
	bar(contract, Rect2(330, 189, 51, 25), Globals.GOLD)
	bar(contract, Rect2(331, 190, 49, 23), Globals.INK)
	contract_text = text(contract, "", 3.0, Globals.GOLD, Vector2(355, 193.5), 1)
	contract_num = text(contract, "", 3.8, Globals.CREAM, Vector2(355, 204), 1)
	contract_bar = bar(contract, Rect2(331, 211, 49, 2), Globals.GOLD)
	
	# boss health, along the top edge of the arena
	boss_bar = Node2D.new()
	boss_bar.visible = false
	add_child(boss_bar)
	bar(boss_bar, Rect2(68, 4, 248, 9), Globals.INK)
	bar(boss_bar, Rect2(144, 6, BOSS_W, 5), Color("3a3f4c"))
	boss_lag = bar(boss_bar, Rect2(144, 6, BOSS_W, 5), Globals.CREAM)
	boss_fill = bar(boss_bar, Rect2(144, 6, BOSS_W, 5), Color("a045e0"))
	boss_name = text(boss_bar, "", 4.2, Globals.GOLD, Vector2(140, 6.5), 2, 0.17)
	
	# the same place shows what is left of Two Minutes
	clock_bar = Node2D.new()
	clock_bar.visible = false
	add_child(clock_bar)
	bar(clock_bar, Rect2(68, 5, 248, 6), Globals.INK)
	clock_fill = bar(clock_bar, Rect2(69, 6, 246, 4), Globals.CYAN)
	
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
	title_prompt = text(title, "WASD OR ARROW KEYS TO BEGIN", 5.5, Globals.CREAM, Vector2(CX, 168), 1, 0.17)
	title_setup = text(title, "", 4.2, Globals.GOLD, Vector2(CX, 183), 1)
	title_name = text(title, "", 4.2, MUTED, Vector2(CX, 195), 1)
	title_keys = text(title, "", 3.6, MUTED, Vector2(CX, 207), 1)
	text(title, "MADE BY XENOTYPE  -  XENOTYPE.ITCH.IO", 3.6, MUTED, Vector2(CX, 226), 1)
	
	# game over
	over = Node2D.new()
	over.visible = false
	add_child(over)
	dim(over, 0.7)
	text(over, "TIME'S UP", 18, Globals.RED, Vector2(CX, 62), 1, 0.15)
	over_kills = text(over, "", 8, Globals.CREAM, Vector2(CX, 100), 1, 0.16)
	over_best = text(over, "", 5.5, MUTED.linear_interpolate(Globals.CREAM, 0.5), Vector2(CX, 120), 1)
	over_run = text(over, "", 4, MUTED.linear_interpolate(Globals.CREAM, 0.5), Vector2(CX, 133), 1)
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
	name_hint = text(namer, "ENTER TO SAVE  -  ESC TO SKIP", 4, MUTED, Vector2(CX, 158), 1)
	build_keyboard()
	
	# upgrade picker
	picker = Node2D.new()
	picker.visible = false
	add_child(picker)
	picker_dim = dim(picker, 0.68)
	text(picker, "PICK YOUR EDGE", 9, Globals.CREAM, Vector2(CX, 40), 1, 0.16)
	picker_hint = text(picker, "A / D TO CHOOSE  -  SPACE TO CONFIRM  -  OR PRESS 1 2 3", 3.6, MUTED, Vector2(CX, 200), 1)
	
	menu = Node2D.new()
	menu.set_script(PAUSE_MENU)
	add_child(menu)
	locker = Node2D.new()
	locker.set_script(LOCKER)
	add_child(locker)
	setup = Node2D.new()
	setup.set_script(SETUP)
	add_child(setup)
	almanac = Node2D.new()
	almanac.set_script(ALMANAC)
	add_child(almanac)
	shop = Node2D.new()
	shop.set_script(SHOP)
	add_child(shop)
	
	# unlock notices, along the bottom of the arena
	toast = Node2D.new()
	toast.visible = false
	add_child(toast)
	bar(toast, Rect2( - 72, - 11, 144, 23), Globals.GOLD)
	bar(toast, Rect2( - 71, - 10, 142, 21), Globals.INK)
	bar(toast, Rect2( - 69, - 8, 22, 17), Color("5b6785"))
	toast_hat = Sprite.new()
	toast_hat.scale = Vector2(0.26, 0.26)
	toast_hat.position = Vector2( - 58, 0)
	toast.add_child(toast_hat)
	toast_name = text(toast, "", 5, Globals.GOLD, Vector2( - 43, - 6.5), 0, 0.17)
	toast_detail = text(toast, "", 3.8, Globals.CREAM, Vector2( - 43, 3))
	
	touch = Node2D.new()
	touch.set_script(TOUCH)
	touch.hud = self
	add_child(touch)

# A keyboard for players without one.
func build_keyboard():
	keyboard = Node2D.new()
	namer.add_child(keyboard)
	for r in range(len(KEY_ROWS)):
		var row = KEY_ROWS[r]
		for i in range(len(row)):
			add_key(Rect2(CX - len(row) * 9.0 + i * 18.0, 168 + r * 17, 17, 16), row[i], row[i])
	add_key(Rect2(66, 219, 57, 16), "SKIP", "skip")
	add_key(Rect2(261, 219, 26, 16), "DEL", "del")
	add_key(Rect2(288, 219, 30, 16), "OK", "ok")

func add_key(rect, label, ch):
	bar(keyboard, rect, Color(0.12, 0.16, 0.21))
	text(keyboard, label, 5, Globals.CREAM, Vector2(rect.position.x + rect.size.x / 2, rect.position.y + 5.5), 1)
	keys.append({"rect": rect, "ch": ch})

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
	
	if tut and not covered():
		for key in ["up", "down", "left", "right"]:
			if Input.is_action_just_pressed(key):
				tut = false
		if not tut:
			start_run()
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
			title_name.text = "TAP HERE TO SET YOUR NAME" if touch.used else "PRESS N TO SET YOUR NAME"
		else:
			title_name.text = "PLAYING AS " + Board.player_name + ("  -  TAP TO CHANGE" if touch.used else "  -  N TO CHANGE")
		title_setup.text = Modes.get_def(Modes.LIST, Modes.current)["name"] + "  -  " + Modes.get_def(Modes.WATCHES, Modes.watch)["name"] + ("  -  TAP TO CHANGE" if touch.used else "  -  M TO CHANGE")
		title_prompt.text = "TAP TO BEGIN" if touch.used else "WASD OR ARROW KEYS TO BEGIN"
		title_keys.text = "OPTIONS        HATS AND RECORDS        ALMANAC" if touch.used else "ESC FOR OPTIONS  -  L FOR HATS AND RECORDS  -  B FOR THE ALMANAC"
	if naming:
		# checked every frame: the click made from a first tap arrives before the tap itself
		keyboard.visible = touch.used
		name_hint.visible = not touch.used
		name_field.text = name_text + ("_" if int(t * 3.0) % 2 == 0 else " ")
	
	var player = Globals.player
	if player and is_instance_valid(player):
		for i in range(MAX_HEARTS):
			hearts[i].visible = i < player.max_hp and Modes.current != "clock"
			hearts[i].texture = HEART if i < player.hp else HEART_EMPTY
		gauge.prog = player.get_bar_prog()
		gauge.active = player.state == player.STATES.slowdown and not player.dead
		if player.dead:
			status_text.text = ""
		elif gauge.active:
			status_text.text = "TIME STALLED"
			status_text.color = Globals.CYAN_HI
		elif player.ready_to_stall():
			status_text.text = "READY\n2ND FINGER" if touch.used else "READY\nPRESS SPACE"
			status_text.color = Globals.GOLD
		else:
			status_text.text = "WINDING"
			status_text.color = MUTED
	
	update_boss_bar(rdelta)
	update_toast(rdelta)
	update_contract()
	update_mode(rdelta)
	
	kills_num.text = "%03d" % Globals.score
	if Globals.score > shown_score:
		kills_punch = 1.0
	shown_score = Globals.score
	kills_punch = max(0.0, kills_punch - rdelta * 5.0)
	kills_num.scale = Vector2(1, 1) * (1.0 + 0.45 * kills_punch)
	kills_num.position.y = 201 - 5.0 * kills_punch
	var top = max(Modes.best(), Globals.score)
	best_text.text = "BEST %d" % top if top > 0 else ""
	kills_label.text = "BOSSES" if Modes.current == "rush" else "KILLS"
	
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
		boss_lag.rect_size.x = BOSS_W
		return
	boss_name.text = Enums.BOSS_NAMES[boss.data.boss_type].replace("THE ", "")
	var w = BOSS_W * clamp(float(boss.hp) / boss.data.max_hp, 0.0, 1.0)
	boss_fill.rect_size.x = w
	# a pale strip shows the damage just dealt, then catches up
	boss_lag.rect_size.x = max(w, boss_lag.rect_size.x - rdelta * 45.0)

func update_toast(rdelta):
	if covered():
		# wait for the menu to close
		toast.visible = false
		return
	if toast_t <= 0.0:
		toast.visible = false
		if len(toasts) > 0:
			var next = toasts.pop_front()
			toast_name.text = next[0]
			toast_detail.text = next[1]
			toast_hat.texture = load("res://assets/gfx/p_" + next[2] + ".png")
			toast_t = TOAST_TIME
			# keep clear of the player: slide in from the far side of the room
			toast_low = Globals.player_gpos.y < 128.0 or tut
			Sfx.play("unlock")
		return
	toast_t -= rdelta
	var k = clamp(min(toast_t, TOAST_TIME - toast_t) * 4.0, 0.0, 1.0)
	toast.visible = true
	toast.position = Vector2(CX, 262.0 - 37.0 * ease(k, 0.4) if toast_low else - 10.0 + 42.0 * ease(k, 0.4))

func on_toast(msg, detail, icon):
	toasts.append([msg, detail, icon])

func update_contract():
	var c = Globals.world.contracts.active if Globals.world and is_instance_valid(Globals.world) and Globals.world.contracts else null
	contract.visible = c != null
	if c == null:
		return
	contract_text.text = c["text"].replace("\n", " ")
	contract_num.text = "%d / %d" % [c["have"], c["goal"]]
	contract_bar.rect_size.x = 49.0 * clamp(c["time"] / c["limit"], 0.0, 1.0)

# Cogs, and what the timed and travelling modes add.
func update_mode(rdelta):
	var w = Globals.world
	if not w or not is_instance_valid(w):
		return
	if w.cogs > shown_cogs:
		cogs_punch = 1.0
	shown_cogs = w.cogs
	cogs_punch = max(0.0, cogs_punch - rdelta * 4.0)
	cogs_num.text = str(w.cogs)
	cogs_num.scale = Vector2(1, 1) * (1.0 + 0.3 * cogs_punch)
	var timed = Modes.current == "clock" and not tut
	lives_label.text = "TIME" if timed else "LIVES"
	clock_num.visible = timed
	clock_bar.visible = timed and not w.dead
	if timed:
		var low = w.clock <= 10.0
		clock_num.text = Records.clock(ceil(w.clock))
		clock_num.color = Globals.RED if low else Globals.CREAM
		clock_fill.color = Globals.RED if low else Globals.CYAN
		clock_fill.rect_size.x = 246.0 * clamp(w.clock / w.CLOCK_TIME, 0.0, 1.0)
	place_label.text = "STOP %d" % w.stop_n if Modes.current == "tour" and not tut else "LOCATION"

func on_shop_open(visit):
	if not tut and not Globals.player.dead:
		shop.open_shop(visit)

func start_run():
	tut = false
	Sfx.play("ui_select")
	Signals.emit_signal("reset")

# A one-use edge is gone: grey out its icon.
func on_edge_spent(_id):
	rebuild_edges()

# First stall of a player who has never scored: say what to do with it.
func on_slowdown_started():
	if not hint_shown and Globals.best == 0:
		on_announce("TOUCH THE BULLETS!")
	hint_shown = true

# True while any menu is over the game.
func covered():
	return picker_open or naming or menu.open or locker.open or setup.open or almanac.open or shop.open

func can_pause():
	return not covered() and not get_tree().paused

# Losing the window mid-run pauses instead of letting the player die unseen.
func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_FOCUS_OUT and menu and Globals.player and is_instance_valid(Globals.player):
		if not tut and not Globals.player.dead and can_pause():
			menu.show_menu(true)

func rebuild_edges(_id = null):
	for c in edges.get_children():
		c.queue_free()
	var i = 0
	# two columns with room for the level next to each icon; three tight ones once those are full
	var tight = len(Upgrades.order) > 16
	for id in Upgrades.order:
		var pos = Vector2(11 + (i % 2) * 26, 82 + (i / 2) * 13)
		if tight:
			pos = Vector2(11 + (i % 3) * 17, 82 + (i / 3) * 13)
		if len(Upgrades.order) > 24:
			pos = Vector2(9 + (i % 4) * 13, 82 + (i / 4) * 13)
		if len(Upgrades.order) > 32:
			pos = Vector2(8 + (i % 5) * 10.2, 80 + (i / 5) * 11)
		var icon = Sprite.new()
		if id == "second" and Globals.player.second_used:
			icon.modulate = Color(0.45, 0.45, 0.5, 0.7)
		icon.texture = ICONS[id]
		icon.scale = Vector2(1, 1) * (0.115 if len(Upgrades.order) > 32 else 0.14)
		icon.position = pos
		edges.add_child(icon)
		if Upgrades.level(id) > 1 and len(Upgrades.order) <= 32:
			text(edges, "X" + str(Upgrades.level(id)), 3.4, Globals.CREAM, pos + (Vector2(2, 1.5) if tight else Vector2(6, - 1.5)))
		i += 1

func on_env_changed():
	if Globals.env:
		env_text.text = Globals.env["title"]
		if Modes.current == "tour" and not tut:
			show_place()

func show_place():
	banner.text = Globals.env["title"]
	banner.color = Globals.env["accent"]
	banner_t = 2.4

func on_reset():
	over_t = - 1.0
	name_pending = false
	over.visible = false
	hazard_text.text = ""
	rebuild_edges()
	show_place()

func on_game_over():
	var new_best = Modes.submit(Globals.score)
	var ranked = Modes.current == "standard"
	last_score = Globals.score
	name_pending = false
	if not ranked:
		Board.refresh()
	elif Board.player_name != "":
		Board.submit(last_score)
	elif last_score > 0:
		name_pending = true
	else:
		Board.refresh()
	update_rank()
	over_kills.text = ("BOSSES  " if Modes.current == "rush" else "KILLS  ") + str(Globals.score)
	over_best.text = "NEW BEST!" if new_best else "BEST  " + str(Modes.best())
	if not ranked:
		over_best.text = Modes.get_def(Modes.LIST, Modes.current)["name"] + "  -  " + over_best.text
	over_best.color = Globals.GOLD if new_best else MUTED.linear_interpolate(Globals.CREAM, 0.5)
	var parts = [Records.clock(Records.run["seconds"]), "%d NEAR MISSES" % Records.run["grazes"], "BEST RETURN X%d" % Records.run["best_return"]]
	if Records.run["contracts"] > 0:
		parts.append("%d PAID" % Records.run["contracts"])
	over_run.text = PoolStringArray(parts).join("  -  ")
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
	if Modes.current != "standard":
		over_rank.text = "ONLY STANDARD RUNS GO ON THE LEADERBOARD"
		over_rank.color = MUTED.linear_interpolate(Globals.CREAM, 0.5)
		return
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

func tap_key(at):
	for k in keys:
		if not k["rect"].has_point(at):
			continue
		if k["ch"] == "ok":
			close_namer(true)
		elif k["ch"] == "skip":
			close_namer(false)
		elif k["ch"] == "del":
			name_text = name_text.substr(0, max(0, name_text.length() - 1))
			Sfx.play("ui_move")
		elif name_text.length() < Board.MAX_NAME:
			name_text += k["ch"]
			Sfx.play("ui_move")
		return

func name_input(event):
	if keyboard.visible and event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		get_tree().set_input_as_handled()
		tap_key(event.position)
		return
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
	picker_hint.text = "TAP A CARD" if touch.used else "A / D TO CHOOSE  -  SPACE TO CONFIRM  -  OR PRESS 1 2 3"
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
	if locker.open:
		locker.handle(event)
		get_tree().set_input_as_handled()
		return
	if shop.open:
		shop.handle(event)
		get_tree().set_input_as_handled()
		return
	if almanac.open:
		almanac.handle(event)
		get_tree().set_input_as_handled()
		return
	if setup.open:
		setup.handle(event)
		get_tree().set_input_as_handled()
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
	if tut and not picker_open and event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_L:
		locker.show_locker()
		return
	if tut and not picker_open and event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_M:
		setup.show_setup()
		return
	if tut and not picker_open and event is InputEventKey and event.pressed and not event.echo and event.scancode == KEY_B:
		almanac.show_almanac()
		return
	if tut and not picker_open and event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		title_tap(event.position)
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
		var m = event.position
		for i in range(len(cards)):
			var r = Rect2(cards[i].position - CARD.SIZE / 2, CARD.SIZE)
			if r.has_point(m):
				if selected != i:
					selected = i
					update_selection()
				if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
					pick(i)

# Clicks and taps on the title screen.
func title_tap(at):
	if Rect2(80, 178, 224, 11).has_point(at):
		setup.show_setup()
	elif Rect2(110, 190, 164, 11).has_point(at):
		open_namer("", false)
	elif Rect2(98, 201, 50, 14).has_point(at):
		menu.show_menu(false)
	elif Rect2(148, 201, 76, 14).has_point(at):
		locker.show_locker()
	elif Rect2(224, 201, 60, 14).has_point(at):
		almanac.show_almanac()
	else:
		start_run()
