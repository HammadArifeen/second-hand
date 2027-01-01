extends Node2D

# Animated cartoon character built from parts: hops, squashes, leans, looks around, recoils.
# The owner sets aim / moving / lean_x / stall / flash / alpha / size and calls tick(dt) every frame.

const FLASH_SHADER = preload("res://scripts/flash_shader.tres")
const G = "res://assets/gfx/p_%s.png"
const S = Vector2(0.25, 0.25)
const K = 1.3

const DEFS = {
	"hitman": {"body": "body_hitman", "h": 12.5, "w": 11.0, "eyes": "eyes", "eyes_y": - 2.7, "hat": "hat_fedora", "hat_y": - 8.0, "hand": "hand", "item": "watch"},
	"guard": {"body": "body_guard", "h": 12.5, "w": 11.0, "eyes": "shades", "eyes_y": - 2.7, "hat": "hat_hair", "hat_y": - 7.0, "hand": "hand", "item": "pistol", "reach": 7.5},
	"shotgunner": {"body": "body_shotgunner", "h": 14.0, "w": 13.5, "eyes": "visor", "eyes_y": - 3.0, "hat": "hat_helmet", "hat_y": - 8.4, "hand": "glove", "item": "shotgun", "reach": 8.5, "grip2": 5.0},
	"sniper": {"body": "body_sniper", "h": 14.0, "w": 10.0, "eyes": "scope", "eyes_y": - 3.0, "hat": "hat_beret", "hat_y": - 8.6, "hand": "glove", "item": "rifle", "reach": 7.5, "grip2": 6.0},
	"drone": {"h": 12.0, "w": 13.0},
	"shield": {"body": "body_shield", "h": 14.0, "w": 13.5, "eyes": "eyes_angry", "eyes_y": - 3.0, "hat": "hat_riot", "hat_y": - 8.4, "hand": "glove", "item": "shield", "reach": 8.0},
	"bomber": {"body": "body_bomber", "h": 13.0, "w": 13.0, "eyes": "eyes_goggles", "eyes_y": - 2.8, "hat": "hat_bomber", "hat_y": - 7.8, "hand": "glove", "item": "launcher", "reach": 8.0, "grip2": 5.0},
	"runner": {"body": "body_runner", "h": 12.5, "w": 9.6, "eyes": "eyes_angry", "eyes_y": - 2.7, "hat": "hat_headband", "hat_y": - 7.6, "hand": "hand", "item": "baton", "reach": 6.5},
	"medic": {"body": "body_medic", "h": 12.5, "w": 11.0, "eyes": "eyes", "eyes_y": - 3.2, "hat": "hat_medic", "hat_y": - 7.4, "hand": "hand", "item": "healgun", "reach": 7.5},
	"boss": {"body": "body_boss", "h": 15.5, "w": 16.0, "eyes": "eyes_boss", "eyes_y": - 3.4, "hat": "hat_tophat", "hat_y": - 10.0, "hand": "glove", "item": "tommy", "reach": 10.0, "grip2": 6.0},
	"thief": {"body": "body_thief", "h": 12.0, "w": 10.4, "eyes": "eyes_mask", "eyes_y": - 2.5, "hat": "hat_beanie", "hat_y": - 6.8, "hand": "glove", "item": "sack", "reach": 6.0},
	"magician": {"body": "body_magician", "h": 13.4, "w": 10.6, "eyes": "eyes_sly", "eyes_y": - 2.8, "hat": "hat_wizard", "hat_y": - 9.2, "hand": "hand", "item": "wand", "reach": 5.5},
	"boss_clock": {"body": "body_clock", "h": 15.5, "w": 15.0, "eyes": "eyes_loupe", "eyes_y": - 3.4, "hat": "hat_gear", "hat_y": - 10.0, "hand": "hand", "item": "staff", "reach": 8.0},
	"boss_demo": {"body": "body_demo", "h": 15.0, "w": 16.6, "eyes": "eyes_goggles", "eyes_y": - 3.2, "hat": "hat_hard", "hat_y": - 8.6, "hand": "glove", "item": "launcher", "reach": 10.0, "grip2": 5.0},
	"boss_warden": {"body": "body_warden", "h": 16.0, "w": 16.8, "eyes": "eyes_stern", "eyes_y": - 3.4, "hat": "hat_warden", "hat_y": - 9.4, "hand": "glove", "item": "shield", "reach": 11.0},
	"agent": {"body": "body_agent", "h": 13.0, "w": 11.0, "eyes": "shades", "eyes_y": - 2.8, "hat": "hat_bowler", "hat_y": - 7.8, "hand": "hand", "item": "pistol", "reach": 7.5},
	"engineer": {"body": "body_engineer", "h": 12.5, "w": 12.0, "eyes": "eyes_goggles", "eyes_y": - 2.7, "hat": "hat_cap", "hat_y": - 7.0, "hand": "glove", "item": "wrench", "reach": 5.5},
	"sentry": {"body": "body_sentry", "h": 13.0, "w": 11.0, "eyes": "blank", "eyes_y": 0.0, "hat": "blank", "hat_y": 0.0, "hand": "blank", "item": "nub", "reach": 6.5},
	"boss_dealer": {"body": "body_dealer", "h": 15.5, "w": 14.6, "eyes": "eyes_sly", "eyes_y": - 3.4, "hat": "hat_visor", "hat_y": - 9.6, "hand": "hand", "item": "cards", "reach": 8.0},
	"boss_double": {"body": "body_double", "h": 12.5, "w": 11.0, "eyes": "eyes_red", "eyes_y": - 2.7, "hat": "hat_double", "hat_y": - 8.0, "hand": "hand", "item": "pistol", "reach": 7.5},
	"juggler": {"body": "body_juggler", "h": 12.8, "w": 10.8, "eyes": "eyes", "eyes_y": - 2.7, "hat": "hat_jester", "hat_y": - 7.0, "hand": "hand", "item": "pin", "reach": 4.5},
	"captain": {"body": "body_captain", "h": 13.2, "w": 12.0, "eyes": "eyes_stern", "eyes_y": - 2.9, "hat": "hat_admiral", "hat_y": - 7.8, "hand": "glove", "item": "megaphone", "reach": 5.0},
	"doll": {"body": "body_doll", "h": 14.0, "w": 13.0, "eyes": "eyes_doll", "eyes_y": - 2.9, "hat": "blank", "hat_y": 0.0, "hand": "blank", "item": "blank", "reach": 3.0},
	"boss_conductor": {"body": "body_conductor", "h": 16.0, "w": 14.0, "eyes": "eyes_grand", "eyes_y": - 3.4, "hat": "hat_maestro", "hat_y": - 8.4, "hand": "glove", "item": "baton_c", "reach": 7.0},
	"boss_astronomer": {"body": "body_astronomer", "h": 15.5, "w": 15.0, "eyes": "eyes", "eyes_y": - 3.4, "hat": "hat_planet", "hat_y": - 9.6, "hand": "hand", "item": "telescope", "reach": 7.0, "grip2": 6.0},
	"broker": {"body": "body_broker", "h": 13.0, "w": 13.0, "eyes": "eyes_sly", "eyes_y": - 2.9, "hat": "hat_broker", "hat_y": - 8.8, "hand": "hand", "item": "blank", "reach": 6.0},
}

var kind = ""
var def
var fly = false

var aim = Vector2.DOWN
var moving = false
var lean_x = 0.0
var stall = false
var flash = 0.0
var alpha = 1.0
var size = 1.0

var shadow: Sprite
var pivot: Node2D
var holder: Node2D
var body: Sprite
var eyes: Sprite
var hat: Sprite
var item: Sprite
var hand_a: Sprite
var hand_b: Sprite
var props = []
var mat: ShaderMaterial
var tex_eyes
var tex_blink

var t = 0.0
var phase = 0.0
var hop_amt = 0.0
var sq = 0.0
var sq_v = 0.0
var kick = 0.0
var blink_in = 2.0
var blink = 0.0
var hat_lag = 0.0
var lean = 0.0
var raise = 0.0
var hat_y = 0.0
var face = 1.0
var aim_s = Vector2.DOWN
var holder_front = true
var ks = K

func spr(name, parent, pos = Vector2.ZERO):
	var s = Sprite.new()
	s.texture = load(G % name)
	s.scale = S
	s.position = pos
	s.material = mat
	parent.add_child(s)
	return s

func setup(k, extra = 1.0):
	kind = k
	def = DEFS[k]
	ks = K * extra
	scale = Vector2(ks, ks)
	fly = k == "drone"
	t = randf() * 10.0
	blink_in = rand_range(0.5, 3.5)
	mat = ShaderMaterial.new()
	mat.shader = FLASH_SHADER
	shadow = spr("shadow", self)
	shadow.material = null
	shadow.z_as_relative = false
	shadow.z_index = 0
	pivot = Node2D.new()
	add_child(pivot)
	holder = Node2D.new()
	add_child(holder)
	if fly:
		body = spr("drone", pivot)
		for sx in [ - 1, 1]:
			props.append(spr("prop", pivot, Vector2(sx * 9.5, - 6.2)))
		item = spr("nub", holder)
	else:
		var h = def["h"]
		body = spr(def["body"], pivot, Vector2(0, - h / 2))
		eyes = spr(def["eyes"], pivot)
		hat = spr(def["hat"], pivot)
		hat_y = def["hat_y"]
		tex_eyes = eyes.texture
		tex_blink = load(G % "blink")
		hand_b = spr(def["hand"], holder)
		if kind == "hitman":
			hand_a = spr(def["hand"], holder)
			item = spr(def["item"], holder)
		else:
			item = spr(def["item"], holder)
			hand_a = spr(def["hand"], holder)
	tick(0.0)

func add_crown():
	var c = spr("hat_crown", pivot)
	if fly:
		c.position = Vector2(0, - 9.5)
	else:
		pivot.remove_child(c)
		hat.add_child(c)
		c.scale = Vector2(1, 1)
		c.position = Vector2(0, - 22)

# Swaps the hat (the player's unlocked ones). y is where the hat sits above the body.
func set_hat(texture, y):
	if hat:
		hat.texture = load(G % texture)
		hat_y = y

func shoot():
	kick = 1.0
	sq = - 0.16
	sq_v = 0.0

func hit():
	sq = 0.3
	sq_v = 0.0
	blink = 0.3

func pop(amount = 0.35):
	sq = amount
	sq_v = 0.0

# Where the gun barrel ends, relative to the rig.
func muzzle(dir, extra = 0.0):
	if fly:
		return (Vector2(0, - 2) + dir * (10.5 + extra)) * ks
	return (Vector2(0, 2) + dir * (def.get("reach", 7.5) + extra)) * ks

func tick(dt):
	dt = min(dt, 0.05)
	t += dt
	aim_s = aim_s.linear_interpolate(aim, min(1.0, dt * 14.0))
	var a = aim_s.normalized() if aim_s.length() > 0.01 else Vector2.DOWN
	if abs(a.x) > 0.15:
		face = sign(a.x)
	hop_amt = move_toward(hop_amt, 1.0 if moving else 0.0, dt * 8.0)
	if hop_amt > 0.0:
		phase += dt * 13.0
	var hop = abs(sin(phase)) * hop_amt
	sq_v += ( - sq * 240.0 - sq_v * 13.0) * dt
	sq += sq_v * dt
	kick = max(0.0, kick - dt * 7.0)
	lean = lerp(lean, lean_x * 0.2, min(1.0, dt * 10.0))
	mat.set_shader_param("flash", flash)
	modulate.a = alpha
	holder.scale = Vector2(size, size)

	if fly:
		var bob = Vector2(0, - 3.0 + sin(t * 5.0) * 1.3)
		pivot.position = bob
		pivot.rotation = lean * 1.4 + sin(t * 3.0) * 0.06
		pivot.scale = Vector2(1.0 - sq, 1.0 + sq) * size
		for i in range(len(props)):
			props[i].scale = Vector2(0.25 * (0.5 + 0.5 * abs(sin(t * 38.0 + i * 1.3))), 0.25)
		item.position = bob + Vector2(0, 1) + a * (7.0 - kick * 2.5)
		item.rotation = a.angle()
		shadow.position = Vector2(0, 9)
		shadow.scale = S * 0.8 * size
		set_front(a.y > - 0.35)
		return

	var h = def["h"]
	var w = def["w"]
	var breathe = sin(t * 3.2) * 0.025
	var land = (1.0 - abs(sin(phase))) * hop_amt
	var sy = 1.0 + sq + hop * 0.1 - land * 0.08 + breathe
	var sx = 1.0 - sq - hop * 0.07 + land * 0.08 - breathe
	pivot.scale = Vector2(sx, sy) * size
	pivot.position = Vector2(0, h / 2 - hop * 2.6)
	pivot.rotation = lean
	hat_lag = lerp(hat_lag, hop, min(1.0, dt * 16.0))
	hat.position = Vector2(0, - h / 2 + hat_y + (hat_lag - hop) * 2.2 - max(sq, 0.0) * 4.0)
	hat.rotation = - lean * 0.9 + (hat_lag - hop) * 0.12
	eyes.position = Vector2(a.x * 1.2, - h / 2 + def["eyes_y"] + a.y * 0.7)
	if def["eyes"] == "eyes":
		blink_in -= dt
		if blink_in <= 0.0:
			blink = 0.11
			blink_in = rand_range(1.4, 4.0)
		blink = max(0.0, blink - dt)
		eyes.texture = tex_blink if blink > 0.0 else tex_eyes
	shadow.position = Vector2(0, h / 2 - 0.5)
	shadow.scale = S * (w / 11.0) * (1.0 - hop * 0.22) * size

	var swing = sin(phase) * 2.0 * hop_amt
	var bounce = hop * 1.3
	if kind == "hitman":
		raise = move_toward(raise, 1.0 if stall else 0.0, dt * 9.0)
		var e = ease(raise, - 2.0)
		var rest = Vector2(face * (w / 2 + 1.6), 2.4 - swing * 0.6 - bounce)
		var up = Vector2(face * 6.0, - h / 2 - 7.0 + sin(t * 9.0) * 0.7)
		hand_a.position = rest.linear_interpolate(up + Vector2(0, 3.6), e)
		item.position = (rest + Vector2(face * 0.6, 3.0)).linear_interpolate(up, e)
		item.scale = S * (1.0 + 0.5 * e)
		item.rotation = sin(t * 4.0) * 0.18 * (1.0 - e) + sin(t * 14.0) * 0.12 * e
		hand_b.position = Vector2( - face * (w / 2 + 1.6), 2.4 + swing * 0.6 - bounce)
		return

	var left = a.x < 0.0
	var origin = Vector2(0, 2.0 - bounce)
	item.position = origin + a * (def["reach"] - kick * 3.5)
	item.rotation = a.angle() + (kick * 0.4 if left else - kick * 0.4)
	item.flip_v = left
	hand_a.position = item.position
	if def.has("grip2"):
		hand_b.position = item.position + a * def["grip2"]
	else:
		hand_b.position = Vector2(( - 1.0 if not left else 1.0) * (w / 2 + 1.4), 2.6 + swing * 0.6 - bounce)
	set_front(a.y > - 0.35)

func set_front(front):
	if front == holder_front:
		return
	holder_front = front
	move_child(holder, 2 if front else 1)
