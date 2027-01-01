extends Node2D

# One recurring event per environment. Each is announced and telegraphed before it bites.

const TEX_TRAIN = preload("res://assets/gfx/p_train.png")
const TEX_CAR = preload("res://assets/gfx/p_car.png")
const TEX_FLAME = preload("res://assets/gfx/p_flame.png")
const TEX_CRATE = preload("res://assets/gfx/p_crate.png")
const TEX_WARN = preload("res://assets/gfx/p_warn.png")
const TEX_GUST = preload("res://assets/gfx/p_gust.png")
const TEX_DROP = preload("res://assets/gfx/p_drop.png")
const TEX_LAMP = preload("res://assets/gfx/p_lamp.png")
const TEX_PENDULUM = preload("res://assets/gfx/p_pendulum.png")

const NAMES = {
	"office": "SPRINKLERS",
	"rooftop": "CROSSWIND",
	"garage": "CAR COMING THROUGH",
	"club": "LIGHTS OUT",
	"subway": "TRAIN INCOMING",
	"kitchen": "GREASE FIRE",
	"casino": "JACKPOT",
	"docks": "CRATE DROP",
	"museum": "ALARM TRIPPED",
	"tower": "THE PENDULUM",
	"lab": "TIME LEAK",
	"theatre": "FALLING LIGHTS",
	"carnival": "ROUND AND ROUND",
	"rink": "FRESH ICE",
}

const DARK_SHADER = """
shader_type canvas_item;
uniform vec2 center = vec2(128.0, 112.0);
uniform float amount = 0.0;
void fragment() {
	float d = distance(UV * vec2(256.0, 224.0), center);
	COLOR = vec4(0.02, 0.01, 0.06, smoothstep(34.0, 64.0, d) * amount * 0.94);
}
"""

var timer = 14.0
var active = ""
var t = 0.0
var sprite: Sprite
var dark: ColorRect
var hit_list = []
var spots = []
var wind_dir = 1.0
var landed = false
var beams = [] # museum: [vertical, coordinate]
var volley = - 1
const VOLLEY_TIME = 1.9 # warning plus beam
const BEAM_ON = 1.3
const PIVOT = Vector2(192, - 70)
const ROD = 206.0
const SWING_START = 1.5
const SWING_TIME = 7.4
const PAD = Vector2(192, 136) # the lab's time machine
const LEAK_R = 66.0
const LEAK_TIME = 8.0
var lamps = [] # theatre: [position, time it lands, landed]
const LAMP_FALL = 1.2
const LAMP_R = 16.0
const RIDE = Vector2(192, 128) # the carousel's turntable
const RIDE_R = 55.0
const RIDE_TIME = 9.0
const ICE_TIME = 8.0

func _ready():
	name = "Hazards"
	z_index = 3
	Signals.connect("reset", self, "clear")
	Signals.connect("game_over", self, "clear")
	sprite = Sprite.new()
	sprite.scale = Vector2(0.25, 0.25)
	sprite.visible = false
	add_child(sprite)
	var top = Node2D.new()
	top.z_as_relative = false
	top.z_index = 25
	add_child(top)
	dark = ColorRect.new()
	dark.rect_position = Globals.world_rect.position
	dark.rect_size = Globals.world_size
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh = Shader.new()
	sh.code = DARK_SHADER
	var mat = ShaderMaterial.new()
	mat.shader = sh
	dark.material = mat
	dark.visible = false
	top.add_child(dark)

func clear():
	active = ""
	timer = 14.0
	t = 0.0
	sprite.visible = false
	dark.visible = false
	Globals.wind = Vector2.ZERO
	Globals.slow_factor = 1.0
	Globals.leak = {}
	Globals.spin = {}
	Globals.ice = false
	lamps = []
	spots = []
	beams = []
	volley = - 1
	update()

func finish():
	clear()
	timer = Globals.rng.randf_range(15.0, 22.0) * (0.5 if Modes.is_on("season") else 1.0) * (0.5 if Upgrades.level("jinx") > 0 else 1.0)

func _process(delta):
	if not Globals.world or Globals.world.dead:
		return
	if active == "":
		timer -= delta
		if timer <= 0.0 and Globals.heat() >= 3 and Globals.env:
			start()
	else:
		t += delta
		call("run_" + active, delta)
	update()

func start():
	active = Globals.env["key"]
	t = 0.0
	hit_list = []
	landed = false
	Sfx.play("hazard")
	Signals.emit_signal("announce", NAMES[active])
	if active == "rooftop":
		wind_dir = 1.0 if Globals.rng.randf() < 0.5 else - 1.0
	elif active == "carnival":
		wind_dir = 1.0 if Globals.rng.randf() < 0.5 else - 1.0
	elif active == "kitchen":
		spots = []
		for _i in range(40):
			var p = Globals.get_random_world_pos(Vector2(20, 20))
			var ok = p.distance_to(Globals.player_gpos) > 34.0
			for s in spots:
				if s.distance_to(p) < 40.0:
					ok = false
			if ok:
				spots.append(p)
			if len(spots) >= 4:
				break
	elif active == "docks":
		spots = [Globals.player_gpos]
	elif active == "casino":
		Signals.emit_signal("drop", Globals.get_random_world_pos(Vector2(30, 30)), "random")
		Signals.emit_signal("drop", Globals.get_random_world_pos(Vector2(30, 30)), "heart")

# ---------------------------------------------------------------- shared damage
func strike(inside: FuncRef, dmg):
	var p = Globals.player
	if p and is_instance_valid(p) and not p.dead and inside.call_func(p.global_position):
		p.melee_hit()
	for e in get_tree().get_nodes_in_group("enemy"):
		if is_instance_valid(e) and not e.dead and not hit_list.has(e) and inside.call_func(e.global_position):
			hit_list.append(e)
			e.knock(Vector2.RIGHT.rotated(randf() * TAU), 1.0)
			e.hp -= dmg
	for n in Globals.world.get_children():
		if n.has_method("hurts_player") and not n.dead and inside.call_func(n.global_position):
			n.die()

var zone = Rect2()
var zone_c = Vector2.ZERO
var zone_r = 0.0

func in_zone(p):
	return zone.has_point(p)

func in_circle(p):
	return p.distance_to(zone_c) < zone_r

func in_spots(p):
	for s in spots:
		if p.distance_to(s) < 12.0:
			return true
	return false

# ---------------------------------------------------------------- subway: train
func run_subway(_delta):
	if t < 1.7:
		return
	var x = - 180.0 + (t - 1.7) * 430.0
	sprite.texture = TEX_TRAIN
	sprite.rotation = 0
	sprite.position = Vector2(x, 128)
	sprite.visible = true
	if int(t * 20.0) % 3 == 0:
		Signals.emit_signal("shake", 1.0)
	zone = Rect2(x - 150, 108, 300, 40).clip(Globals.world_rect)
	strike(funcref(self, "in_zone"), 40.0)
	if x > 570.0:
		finish()

# ---------------------------------------------------------------- garage: car
func run_garage(_delta):
	if t < 1.5:
		return
	var y = - 50.0 + (t - 1.5) * 330.0
	sprite.texture = TEX_CAR
	sprite.rotation = PI / 2
	sprite.position = Vector2(192, y)
	sprite.visible = true
	zone = Rect2(179, y - 29, 26, 58).clip(Globals.world_rect)
	strike(funcref(self, "in_zone"), 40.0)
	if y > 310.0:
		finish()

# ---------------------------------------------------------------- rooftop: wind
func run_rooftop(_delta):
	var k = clamp(min(t, 6.0 - t) * 2.0, 0.0, 1.0)
	Globals.wind = Vector2(wind_dir * 42.0 * k, 0)
	if t > 6.0:
		finish()

# ---------------------------------------------------------------- office: sprinklers
func run_office(_delta):
	Globals.slow_factor = 0.6 if t > 0.6 and t < 6.0 else 1.0
	if t > 6.4:
		finish()

# ---------------------------------------------------------------- club: blackout
func run_club(_delta):
	dark.visible = true
	var k = clamp(min(t, 5.0 - t) * 3.0, 0.0, 1.0)
	dark.material.set_shader_param("amount", k)
	dark.material.set_shader_param("center", Globals.player_gpos - Globals.world_rect.position)
	if t > 5.0:
		finish()

# ---------------------------------------------------------------- kitchen: fire
func run_kitchen(_delta):
	if t > 1.3 and t < 5.5:
		if not landed:
			landed = true
			Sfx.play("shot_shotgun", 0.7, 0.1)
			for s in spots:
				Fx.puff(s, Globals.ORANGE, 14, 0.15)
		strike(funcref(self, "in_spots"), 20.0)
	if t > 5.8:
		finish()

# ---------------------------------------------------------------- casino: jackpot
func run_casino(_delta):
	if t > 2.0:
		finish()

# ---------------------------------------------------------------- docks: crate
func run_docks(_delta):
	if t >= 1.5 and not landed:
		landed = true
		zone_c = spots[0]
		zone_r = 17.0
		strike(funcref(self, "in_circle"), 40.0)
		Sfx.play_at("kill_drone", zone_c, 0.7, 0.1)
		Signals.emit_signal("shake", 3.5)
		Fx.puff(zone_c, Color(1, 1, 1), 24, 0.16)
		Fx.chunks(zone_c, Color("c98a4e"), 12, 240, 1.3)
		Fx.ring(zone_c, Color(1, 1, 1), 10, 40, 0.3, false)
		sprite.texture = TEX_CRATE
		sprite.rotation = 0
		sprite.position = zone_c
		sprite.visible = true
	if t > 2.1:
		finish()

# ---------------------------------------------------------------- museum: laser alarm
# Three volleys. Each lays three beams, one of them through where the player was standing.
func run_museum(_delta):
	var n = int(t / VOLLEY_TIME)
	if n >= 3:
		finish()
		return
	if n != volley:
		volley = n
		landed = false
		hit_list = []
		beams = []
		var p = Globals.player_gpos
		var r = Globals.world_rect.grow( - 14.0)
		for i in range(3):
			var vertical = (i + n) % 2 == 0
			var at = p.x if vertical else p.y
			if i > 0:
				at = Globals.rng.randf_range(r.position.x, r.end.x) if vertical else Globals.rng.randf_range(r.position.y, r.end.y)
			beams.append([vertical, at])
		Sfx.play("tick", 1.5, 0.0, 6.0)
	if fmod(t, VOLLEY_TIME) > BEAM_ON:
		if not landed:
			landed = true
			Sfx.play("laser", 1.0, 0.05)
			Signals.emit_signal("shake", 1.5)
		strike(funcref(self, "in_beams"), 20.0)

func in_beams(p):
	for b in beams:
		if abs((p.x if b[0] else p.y) - b[1]) < 5.0:
			return true
	return false

# ---------------------------------------------------------------- tower: pendulum
func bob_at(time):
	var a = 0.95 * cos((time - SWING_START) * PI / 1.85)
	return PIVOT + Vector2(sin(a), cos(a)) * ROD

func run_tower(_delta):
	if t < SWING_START:
		return
	var at = bob_at(t)
	# a fresh swing can hit the same enemy again
	var swing = int((t - SWING_START) / 1.85)
	if swing != volley:
		volley = swing
		hit_list = []
		Sfx.play_at("bell", Vector2(192, 60), 0.8, 0.02)
	sprite.texture = TEX_PENDULUM
	sprite.rotation = (PIVOT - at).angle() + PI / 2
	sprite.position = at
	sprite.visible = true
	zone_c = at
	zone_r = 18.0
	strike(funcref(self, "in_circle"), 30.0)
	if t > SWING_START + SWING_TIME:
		finish()

# ---------------------------------------------------------------- lab: time leak
# Hurts nobody, but everything around the machine wades through slow time for a while.
func leak_r():
	return LEAK_R * ease(clamp(min(t - 1.0, LEAK_TIME - t) * 1.6, 0.0, 1.0), 0.4)

func run_lab(_delta):
	if t > LEAK_TIME:
		finish()
		return
	if t > 1.0:
		if not landed:
			landed = true
			Sfx.play_at("freeze", PAD, 0.6)
			Fx.ring(PAD, Color("6fe0f0"), 10, LEAK_R, 0.5)
		Globals.leak = {"c": PAD, "r": leak_r(), "k": 0.35}

# ---------------------------------------------------------------- theatre: stage lights
# Five lamps come down one after another, each where the player was standing.
func run_theatre(_delta):
	if len(lamps) < 5 and t > 0.5 + len(lamps) * 0.75:
		lamps.append([Globals.player_gpos, t + LAMP_FALL, false])
	var busy = len(lamps) < 5
	for lamp in lamps:
		if t < lamp[1]:
			busy = true
		elif not lamp[2]:
			lamp[2] = true
			hit_list = []
			zone_c = lamp[0]
			zone_r = LAMP_R
			strike(funcref(self, "in_circle"), 30.0)
			Sfx.play_at("smash", zone_c, 1.0, 0.1)
			Signals.emit_signal("shake", 2.0)
			Fx.puff(zone_c, Color("fff1b8"), 20, 0.15)
			Fx.chunks(zone_c, Color("565c6e"), 7, 200, 1.0)
			Fx.chunks(zone_c, Color("ffe27a"), 6, 230, 0.8)
	if not busy:
		finish()

# ---------------------------------------------------------------- carnival: the carousel
# The turntable carries whoever stands on it, and bends the bullets that cross it.
func run_carnival(_delta):
	if t > RIDE_TIME:
		finish()
		return
	var k = clamp(min(t - 1.0, RIDE_TIME - t) * 0.9, 0.0, 1.0)
	if k > 0.0:
		Globals.spin = {"c": RIDE, "r": RIDE_R, "w": 1.5 * wind_dir * k}

# ---------------------------------------------------------------- rink: fresh ice
func run_rink(_delta):
	Globals.ice = t > 1.0 and t < ICE_TIME
	if t > ICE_TIME:
		finish()

# ---------------------------------------------------------------- telegraphs
func warn(pos, blink = true):
	if blink and int(t * 8.0) % 2 == 0:
		return
	draw_texture_rect(TEX_WARN, Rect2(pos - Vector2(8, 8), Vector2(16, 16)), false)

func _draw():
	if active == "subway":
		if t < 1.7:
			draw_rect(Rect2(64, 108, 256, 40), Color(1, 0.25, 0.2, 0.12 + 0.12 * abs(sin(t * 10.0))))
			for x in [84, 192, 300]:
				warn(Vector2(x, 128))
	elif active == "garage":
		if t < 1.5:
			draw_rect(Rect2(179, 16, 26, 224), Color(1, 0.25, 0.2, 0.12 + 0.12 * abs(sin(t * 10.0))))
			for y in [40, 128, 216]:
				warn(Vector2(192, y))
	elif active == "rooftop":
		var k = clamp(min(t, 6.0 - t) * 2.0, 0.0, 1.0)
		for i in range(14):
			var x = fposmod(i * 71.0 + t * 260.0 * wind_dir, 300.0) + 42.0
			var y = 26.0 + fposmod(i * 47.0, 208.0)
			draw_texture_rect(TEX_GUST, Rect2(x - 24, y - 5, 48, 10), false, Color(1, 1, 1, 0.55 * k))
	elif active == "office":
		var k = clamp(min(t, 6.4 - t) * 2.0, 0.0, 1.0)
		draw_rect(Globals.world_rect, Color(0.5, 0.8, 1.0, 0.1 * k))
		for i in range(46):
			var x = 66.0 + fposmod(i * 53.7, 252.0)
			var y = 16.0 + fposmod(i * 37.1 + t * 150.0, 224.0)
			draw_texture_rect(TEX_DROP, Rect2(x, y, 5, 5), false, Color(1, 1, 1, 0.75 * k))
	elif active == "kitchen":
		for i in range(len(spots)):
			var s = spots[i]
			if t < 1.3:
				draw_arc(s, 12.0, 0, TAU, 24, Color(1, 0.4, 0.2, 0.8), 1.4, true)
				warn(s)
			elif t < 5.5:
				var f = 1.0 + 0.15 * sin(t * 18.0 + i * 2.0)
				draw_circle(s + Vector2(0, 4), 10.0, Color(1, 0.5, 0.15, 0.3))
				for o in [Vector2( - 6, 2), Vector2(6, 2), Vector2(0, - 3)]:
					var sz = Vector2(13, 16) * f
					draw_texture_rect(TEX_FLAME, Rect2(s + o - Vector2(sz.x / 2, sz.y - 6), sz), false)
	elif active == "museum":
		var r = Globals.world_rect
		var on = fmod(t, VOLLEY_TIME) > BEAM_ON
		var k = fmod(t, VOLLEY_TIME) / BEAM_ON
		draw_rect(r, Color(1, 0.1, 0.1, 0.05 + 0.05 * sin(t * 9.0)))
		for b in beams:
			var from = Vector2(b[1], r.position.y) if b[0] else Vector2(r.position.x, b[1])
			var to = Vector2(b[1], r.end.y) if b[0] else Vector2(r.end.x, b[1])
			if on:
				draw_line(from, to, Color(1, 0.2, 0.2, 0.35), 11.0)
				draw_line(from, to, Color(1, 0.35, 0.3), 5.0)
				draw_line(from, to, Color(1, 0.95, 0.9), 2.0)
			else:
				draw_line(from, to, Color(1, 0.25, 0.2, 0.25 + 0.45 * k), 1.0 + 0.6 * k)
				warn(from.linear_interpolate(to, 0.04))
				warn(from.linear_interpolate(to, 0.96))
	elif active == "tower":
		for i in range(27): # the arc it will follow
			var a = lerp( - 0.62, 0.62, i / 26.0)
			var p = PIVOT + Vector2(sin(a), cos(a)) * ROD
			if Globals.world_rect.has_point(p):
				draw_circle(p, 1.6, Color(1, 0.3, 0.2, 0.5 + 0.4 * sin(t * 9.0 - i * 0.5)))
		if t < SWING_START:
			for a in [ - 0.55, 0.0, 0.55]:
				warn(PIVOT + Vector2(sin(a), cos(a)) * ROD)
		else:
			var at = bob_at(t)
			draw_line(PIVOT, at, Color("14121f"), 5.0)
			draw_line(PIVOT, at, Color("e0a92e"), 2.8)
			draw_circle(at + Vector2(5, 9), 18.0, Color(0, 0, 0, 0.22))
	elif active == "lab":
		if t < 1.0:
			draw_arc(PAD, LEAK_R, 0, TAU, 60, Color(0.45, 0.9, 1.0, 0.4 + 0.4 * abs(sin(t * 10.0))), 1.4, true)
			warn(PAD + Vector2(0, - LEAK_R + 4))
		else:
			var r = leak_r()
			draw_circle(PAD, r, Color(0.3, 0.75, 0.95, 0.2))
			for i in range(4): # ripples rolling inward
				var k = 1.0 - fposmod(t * 0.35 + i * 0.25, 1.0)
				draw_arc(PAD, r * k, 0, TAU, 60, Color(0.6, 0.95, 1.0, 0.5 * k), 1.2, true)
			draw_arc(PAD, r, 0, TAU, 72, Color(0.7, 0.97, 1.0, 0.85), 1.6, true)
	elif active == "theatre":
		for lamp in lamps:
			if t >= lamp[1]:
				continue
			var k = 1.0 - (lamp[1] - t) / LAMP_FALL
			draw_circle(lamp[0], LAMP_R, Color(1, 0.95, 0.6, 0.12 + 0.2 * k))
			draw_arc(lamp[0], LAMP_R, 0, TAU, 32, Color(1, 0.3, 0.2, 0.9), 1.4, true)
			if k > 0.55:
				var fall = (k - 0.55) / 0.45
				var size = Vector2(30, 30) * lerp(1.5, 1.0, fall)
				draw_texture_rect(TEX_LAMP, Rect2(lamp[0] + Vector2(0, - 90.0 * (1.0 - fall * fall)) - size / 2, size), false, Color(1, 1, 1, min(1.0, fall * 4.0)))
	elif active == "carnival":
		if t < 1.0:
			draw_arc(RIDE, RIDE_R, 0, TAU, 60, Color(1, 0.85, 0.3, 0.4 + 0.5 * abs(sin(t * 10.0))), 2.0, true)
		for i in range(6): # arrows showing which way it turns
			var a = i * TAU / 6.0 + t * 1.5 * wind_dir
			var tip = RIDE + Vector2.RIGHT.rotated(a + 0.16 * wind_dir) * (RIDE_R + 5.0)
			for s in [ - 3.5, 3.5]:
				draw_line(RIDE + Vector2.RIGHT.rotated(a) * (RIDE_R + 5.0 + s), tip, Color(1, 0.95, 0.7, 0.85), 1.8, true)
	elif active == "rink":
		var k = clamp(min(t, ICE_TIME - t) * 1.5, 0.0, 1.0)
		draw_rect(Globals.world_rect, Color(0.75, 0.95, 1.0, 0.22 * k))
		for i in range(9): # a shine sweeping over the wet ice
			var x = fposmod(i * 34.0 + t * 46.0, 306.0) + 38.0
			var a = Vector2(x + 12, 16)
			var b = Vector2(x - 12, 240)
			if x > 78.0 and x < 306.0:
				draw_line(a, b, Color(1, 1, 1, 0.16 * k), 3.0 if i % 2 == 0 else 1.2, true)
	elif active == "docks":
		if t < 1.5:
			var s = spots[0]
			var k = t / 1.5
			draw_circle(s, 6.0 + 11.0 * k, Color(0, 0, 0, 0.18 + 0.3 * k))
			draw_arc(s, 17.0, 0, TAU, 28, Color(1, 0.3, 0.2, 0.9), 1.4, true)
			warn(s + Vector2(0, - 22))
