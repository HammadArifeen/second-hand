extends Node2D

# The pawnbroker, who turns up after every boss. Sells edges, a life and one free bargain with a catch.

const ST = preload("res://scripts/stroke_text.gd")
const Rig = preload("res://scripts/rig.gd")
const MUTED = Color("7d8799")
const SOFT = Color("bdb9b0")
const BARGAIN = Color("ff5a78")
const CX = 192.0
const SIZE = Vector2(70, 92)
const CARD_Y = 128.0
const STEP = 78.0
const HEART = preload("res://assets/gfx/heart.png")
const COG = preload("res://assets/gfx/p_cog.png")
const BUTTONS = [Rect2(110, 192, 84, 17), Rect2(200, 192, 74, 17)]
const RESTOCK = 4
const LINES = ["FELL OFF THE BACK OF A SECOND.", "NO REFUNDS. NO REWINDS.", "TIME IS MONEY. I TAKE COGS.", "MIND THE RED ONES, FRIEND.", "I NEVER ASK WHERE YOU GOT THEM."]

var open = false
var visit = 1
var stock = [] # {"kind", "def", "price", "sold"}
var cards = []
var selected = 0
var t = 0.0
var rig
var line
var purse
var purse_shake = 0.0
var hint
var labels = []
var shelf_node

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	visible = false
	rig = Rig.new()
	add_child(rig)
	rig.setup("broker", 1.9)
	rig.position = Vector2(88, 58)
	text(self, "THE PAWNBROKER", 8, Globals.CREAM, Vector2(112, 26), 0, 0.16)
	line = text(self, "", 4.2, SOFT, Vector2(112, 42))
	var c = Sprite.new()
	c.texture = COG
	c.scale = Vector2(0.27, 0.27)
	c.position = Vector2(119, 60)
	add_child(c)
	purse = text(self, "", 6.5, Globals.GOLD, Vector2(129, 56), 0, 0.17)
	for i in range(2):
		labels.append(text(self, "", 4.6, Globals.CREAM, BUTTONS[i].position + Vector2(BUTTONS[i].size.x / 2, 6), 1, 0.17))
	hint = text(self, "", 3.6, MUTED, Vector2(CX, 220), 1)

func text(parent, string, size, color, pos, align = 0, weight = 0.15):
	var node = ST.new()
	node.setup(string, size, color, align, weight)
	node.position = pos
	parent.add_child(node)
	return node

func open_shop(n):
	if open:
		return
	open = true
	visible = true
	visit = n
	t = 0.0
	line.text = LINES[(n - 1) % len(LINES)]
	fill()
	selected = 0
	hint.text = "TAP WHAT YOU WANT" if get_parent().touch.used else "ARROWS OR WASD TO LOOK  -  SPACE TO BUY  -  ESC TO LEAVE"
	Engine.time_scale = 1.0
	get_tree().paused = true
	Sfx.play("shop")
	refresh()

func close_shop():
	if not open:
		return
	open = false
	visible = false
	get_tree().paused = false
	Sfx.play("ui_move")

# Prices creep up with every visit.
func fill():
	stock = []
	var taken = []
	var wants = ["edge", "rare", "life", "curse"]
	var p = Globals.player
	if p.max_hp <= 1:
		wants[2] = "edge"
	for kind in wants:
		if kind == "life":
			stock.append({"kind": kind, "def": {"id": "", "name": "PATCH-UP", "desc": "ONE LIFE BACK,\nNO QUESTIONS ASKED"}, "price": 14 + 4 * (visit - 1), "sold": false})
			continue
		var def = Upgrades.shelf(kind, taken)
		if def == null:
			continue
		taken.append(def["id"])
		stock.append({"kind": kind, "def": def, "price": {"edge": 12 + 2 * (visit - 1), "rare": 24 + 4 * (visit - 1), "curse": 0}[kind], "sold": false})
	build()

func build():
	if shelf_node:
		shelf_node.queue_free()
	shelf_node = Node2D.new()
	add_child(shelf_node)
	cards = []
	for i in range(len(stock)):
		var s = stock[i]
		var card = Node2D.new()
		card.position = card_pos(i)
		shelf_node.add_child(card)
		var icon = Sprite.new()
		icon.texture = HEART if s["kind"] == "life" else get_parent().ICONS[s["def"]["id"]]
		icon.scale = Vector2(0.42, 0.42) if s["kind"] == "life" else Vector2(0.3, 0.3)
		icon.position = Vector2(0, - 26)
		card.add_child(icon)
		var color = {"rare": Globals.GOLD, "curse": BARGAIN}.get(s["kind"], Globals.CREAM)
		text(card, s["def"]["name"], 4.3, color, Vector2(0, - 2), 1, 0.17)
		text(card, s["def"]["desc"], 3.3, SOFT, Vector2(0, 8), 1)
		cards.append({"node": card, "price": text(card, "", 4.6, Globals.GOLD, Vector2(0, 36.5), 1, 0.17)})

func card_pos(i):
	return Vector2(CX + (i - (len(stock) - 1) / 2.0) * STEP, CARD_Y)

func card_rect(i):
	return Rect2(card_pos(i) - SIZE / 2, SIZE)

func can_buy(s):
	if s["sold"] or s["price"] > Globals.world.cogs:
		return false
	return s["kind"] != "life" or Globals.player.hp < Globals.player.max_hp

func refresh():
	var cogs = Globals.world.cogs
	purse.text = str(cogs)
	for i in range(len(stock)):
		var s = stock[i]
		var price = cards[i]["price"]
		if s["sold"]:
			price.text = "SOLD"
		elif s["kind"] == "life" and Globals.player.hp >= Globals.player.max_hp:
			price.text = "NOT NEEDED"
		elif s["price"] == 0:
			price.text = "ON THE HOUSE"
		else:
			price.text = "%d COGS" % s["price"]
		price.color = (BARGAIN if s["price"] == 0 else Globals.GOLD) if can_buy(s) else MUTED
		cards[i]["node"].modulate = Color(0.5, 0.5, 0.55) if s["sold"] else Color(1, 1, 1)
	labels[0].text = "RESTOCK: %d COGS" % RESTOCK
	labels[0].color = Globals.CREAM if cogs >= RESTOCK else MUTED
	labels[1].text = "BACK TO WORK"
	update()

# Places 0 to 3 are the goods, then restock and leave.
func select(i):
	i = int(clamp(i, 0, len(stock) + 1))
	if i != selected:
		selected = i
		Sfx.play("ui_move")
		update()

func confirm():
	if t < 0.35:
		return
	if selected == len(stock) + 1:
		close_shop()
	elif selected == len(stock):
		if Globals.world.spend(RESTOCK):
			Sfx.play("deal")
			fill()
			selected = len(stock)
			refresh()
		else:
			refuse()
	else:
		buy(selected)

func refuse():
	purse_shake = 1.0
	Sfx.play("cover_hit")

func buy(i):
	var s = stock[i]
	if not can_buy(s):
		refuse()
		return
	Globals.world.spend(s["price"])
	s["sold"] = true
	if s["kind"] == "life":
		Globals.player.hp += 1
	else:
		Upgrades.add(s["def"]["id"])
	Records.add("bought")
	Sfx.play("coin" if s["price"] > 0 else "deal")
	rig.pop(0.35)
	refresh()

func _process(delta):
	if not open:
		return
	var rdelta = Globals.real(delta)
	t += rdelta
	modulate.a = min(1.0, t * 6.0)
	purse_shake = max(0.0, purse_shake - rdelta * 3.0)
	purse.position.x = 129 + sin(t * 60.0) * 2.0 * purse_shake
	purse.color = Globals.GOLD.linear_interpolate(Globals.RED, purse_shake)
	rig.aim = Vector2(0.6 + 0.4 * sin(t * 0.8), 1.0)
	rig.tick(rdelta)
	for i in range(len(cards)):
		cards[i]["node"].scale = Vector2(1, 1) * (1.05 if i == selected else 1.0)
	if Input.is_action_just_pressed("left"):
		select(selected - 1)
	elif Input.is_action_just_pressed("right"):
		select(selected + 1)
	elif Input.is_action_just_pressed("down") and selected < len(stock):
		select(len(stock) + (0 if selected < len(stock) / 2 else 1))
	elif Input.is_action_just_pressed("up") and selected >= len(stock):
		select(0 if selected == len(stock) else len(stock) - 1)
	update()

# Called by the HUD for every event while the shop is open.
func handle(event):
	if event.is_action_pressed("pause"):
		if t > 0.35:
			close_shop()
	elif event.is_action_pressed("release") or (event is InputEventKey and event.pressed and not event.echo and event.scancode in [KEY_ENTER, KEY_KP_ENTER]):
		confirm()
	elif event is InputEventMouse:
		for i in range(len(stock) + 2):
			var r = card_rect(i) if i < len(stock) else BUTTONS[i - len(stock)]
			if r.has_point(event.position):
				select(i)
				if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
					confirm()
				return

func _draw():
	draw_rect(Rect2(Vector2.ZERO, Globals.window_size), Color(0.03, 0.035, 0.06, 0.9))
	# counter light
	draw_rect(Rect2(66, 74, 252, 1), Color(1, 0.82, 0.3, 0.35))
	draw_circle(Vector2(88, 50), 21, Color(0.14, 0.1, 0.22))
	for i in range(len(stock)):
		var r = card_rect(i)
		if i == selected:
			r = Rect2(card_pos(i) - SIZE * 0.525, SIZE * 1.05)
		var s = stock[i]
		var tint = {"rare": Globals.GOLD, "curse": BARGAIN}.get(s["kind"], Color(0.3, 0.36, 0.45))
		draw_rect(Rect2(r.position + Vector2(2, 3), r.size), Color(0, 0, 0, 0.5))
		draw_rect(r, Color(0.13, 0.05, 0.085) if s["kind"] == "curse" else Color(0.055, 0.07, 0.10))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 38)), Color(0.2, 0.07, 0.12) if s["kind"] == "curse" else Color(0.08, 0.11, 0.15))
		draw_rect(r, Globals.CYAN if i == selected else tint, false, 1.6 if i == selected else 0.8)
	for i in range(2):
		draw_rect(BUTTONS[i], Color(0.12, 0.16, 0.21))
		if selected == len(stock) + i:
			draw_rect(BUTTONS[i].grow(1.0), Globals.CYAN, false, 1.4)
