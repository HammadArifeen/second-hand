extends Node2D

# Background life for each environment. Purely decorative: nothing here touches gameplay.
# The ground layer draws just above the backdrop; the "over" layer draws above the characters
# (shadows, light beams, birds).

const SIDES = [0.0, 325.0]
const INK = Color("14121f")
const SKIN = Color("f2c29b")
const PARTY = [Color("ff5fb0"), Color("3dd6d8"), Color("ffd23f"), Color("9a6bff")]

var t = 0.0
var key = ""
var over: Node2D
var rnd = []

func _ready():
	z_as_relative = false
	z_index = - 40
	over = Node2D.new()
	over.z_as_relative = false
	over.z_index = 30
	add_child(over)
	over.connect("draw", self, "_draw_over")
	var r = RandomNumberGenerator.new()
	r.seed = 1234
	for _i in range(64):
		rnd.append(r.randf())
	Signals.connect("env_changed", self, "on_env_changed")
	on_env_changed()

func on_env_changed():
	key = Globals.env["key"] if Globals.env else ""

func _process(delta):
	t += delta
	update()
	over.update()

func _draw():
	if has_method("g_" + key):
		call("g_" + key)

func _draw_over():
	if has_method("o_" + key):
		call("o_" + key)

# ---------------------------------------------------------------- helpers
func dim(c, k = 0.42):
	return Color(c.r * k, c.g * k, c.b * (k + 0.05), c.a)

func alpha(c, a):
	return Color(c.r, c.g, c.b, a)

func loop(speed, span, offset = 0.0):
	return fposmod(t * speed + offset, span)

# A little person seen from above, bobbing. Used in the dimmed side margins.
func person(pos, body, bob_speed = 6.0, phase = 0.0, k = 0.42):
	var b = sin(t * bob_speed + phase)
	var p = pos + Vector2(0, b * 0.8)
	draw_circle(p + Vector2(0, 3.5), 5.0, dim(INK, 1.0))
	draw_circle(p + Vector2(0, 3.5), 4.2, dim(body, k))
	draw_circle(p, 3.6, dim(INK, 1.0))
	draw_circle(p, 2.9, dim(SKIN, k))

func bird(node, pos, flap):
	var w = sin(flap) * 2.2
	node.draw_line(pos, pos + Vector2( - 4, - 1.5 + w), Color(1, 1, 1, 0.9), 1.3, true)
	node.draw_line(pos, pos + Vector2(4, - 1.5 + w), Color(1, 1, 1, 0.9), 1.3, true)
	node.draw_circle(pos, 1.1, Color(1, 1, 1, 0.95))

func wedge(center, r, a0, a1, color):
	var pts = PoolVector2Array([center])
	for i in range(5):
		var a = lerp(a0, a1, i / 4.0)
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, color)

func steam(origin, phase, height = 16.0, color = Color(1, 1, 1)):
	for i in range(3):
		var p = fposmod(t * 0.55 + phase + i * 0.33, 1.0)
		var pos = origin + Vector2(sin((t + i * 2.0 + phase * 9.0) * 1.7) * 2.0, - p * height)
		draw_circle(pos, 1.4 + p * 2.4, alpha(color, 0.34 * (1.0 - p)))

# ---------------------------------------------------------------- office
func g_office():
	# desk monitors: scanline + blinking button
	for d in [Vector2(92, 58), Vector2(226, 152)]:
		var y = d.y + 5.0 + loop(5.0, 6.0, d.x)
		draw_rect(Rect2(d.x + 10, y, 12, 1.0), Color(1, 1, 1, 0.45))
		if fmod(t + d.x, 1.2) < 0.6:
			draw_circle(d + Vector2(51, 13), 1.8, Color(1, 0.85, 0.8))
	# co-workers typing in the neighbouring cubicles
	var i = 0
	for x0 in SIDES:
		for y in range(6, 250, 62):
			if fmod(t * 0.9 + rnd[i] * 7.0, 3.0) < 2.4:
				draw_rect(Rect2(x0 + 19, y + 9.5 + fmod(t * 4.0 + i, 5.0), 10, 0.8), Color(0.6, 0.95, 1.0, 0.25))
			person(Vector2(x0 + 31, y + 30), [Color("3f8fe0"), Color("e0453c"), Color("3fae62"), Color("f6efdc")][i % 4], 9.0 if i % 3 == 0 else 2.0, i * 1.7)
			i += 1
	# a sheet of paper sliding out of the printer vent now and then
	var p = loop(0.25, 1.0)
	if p < 0.3:
		draw_rect(Rect2(300, 33 + p * 30.0, 5, 6.4), Color(0.93, 0.95, 1.0, 1.0 - p * 3.0))

func o_office():
	# slow ceiling fan shadow over the rug
	var c = Vector2(192, 128)
	for k in range(3):
		var a = t * 1.6 + k * TAU / 3.0
		over.draw_line(c, c + Vector2(cos(a), sin(a)) * 46.0, Color(0, 0, 0.1, 0.09), 9.0, true)
	over.draw_circle(c, 6.0, Color(0, 0, 0.1, 0.09))

# ---------------------------------------------------------------- rooftop
func g_rooftop():
	# traffic far below
	var i = 0
	for x0 in SIDES:
		for k in range(3):
			var down = k % 2 == 0
			var y = loop(34.0 + rnd[i] * 26.0, 300.0, rnd[i + 8] * 300.0) - 20.0
			if not down:
				y = 256.0 - y
			var x = x0 + (24.0 if down else 32.0)
			var col = [Color("e0453c"), Color("f2b83a"), Color("e9edf8"), Color("3f8fe0")][i % 4]
			draw_rect(Rect2(x - 0.6, y - 0.6, 5.2, 9.2), dim(INK, 1.0))
			draw_rect(Rect2(x, y, 4, 8), dim(col, 0.5))
			draw_rect(Rect2(x, y + (7.0 if down else 0.0), 4, 1), Color(1, 0.95, 0.7, 0.8))
			i += 1
		# windows switching on and off
		for k in range(10):
			var wy = 10.0 + k * 24.0 + rnd[k + i] * 8.0
			if fmod(t * 0.3 + rnd[k + i + 20] * 9.0, 2.0) < 1.0:
				draw_rect(Rect2(x0 + (5.0 if k % 2 == 0 else 51.0), wy, 3, 3.4), Color(1, 0.92, 0.6, 0.5))
	# spinning AC fans
	for c in [Vector2(104, 64), Vector2(124, 64), Vector2(260, 178), Vector2(280, 178)]:
		draw_circle(c, 7.2, Color("7d869b"))
		for k in range(4):
			var a = t * 9.0 + k * PI / 2.0 + c.x
			draw_line(c - Vector2(cos(a), sin(a)) * 0.5, c + Vector2(cos(a), sin(a)) * 6.6, Color("dfe4ee"), 2.4, true)
		draw_circle(c, 1.8, INK)
	steam(Vector2(112, 178), 0.0, 18.0)
	steam(Vector2(108, 186), 0.4, 14.0)
	# helipad lights chasing round the ring
	for k in range(12):
		var a = k * TAU / 12.0
		var on = int(t * 6.0) % 12 == k or int(t * 6.0 + 6) % 12 == k
		draw_circle(Vector2(192, 128) + Vector2(cos(a), sin(a)) * 47.0, 1.6 if on else 1.1, Color("ff5a4a") if on else Color("7a2f2a"))

func o_rooftop():
	# drifting cloud shadows
	for k in range(3):
		var x = loop(9.0 + k * 3.0, 520.0, k * 190.0) - 70.0
		var y = 50.0 + k * 78.0
		for b in [Vector2(0, 0), Vector2(22, - 8), Vector2(40, 4), Vector2( - 20, 6)]:
			over.draw_circle(Vector2(x, y) + b, 24.0, Color(0, 0.05, 0.1, 0.05))
	# gulls
	for k in range(2):
		var x = loop(46.0 + k * 14.0, 620.0, k * 330.0) - 100.0
		var y = 70.0 + k * 90.0 + sin(t * 0.8 + k) * 14.0
		over.draw_circle(Vector2(x + 5, y + 9), 2.2, Color(0, 0, 0, 0.14))
		bird(over, Vector2(x, y), t * 9.0 + k)

# ---------------------------------------------------------------- garage
func g_garage():
	# strip lights flickering onto the floor
	var j = 0
	for c in [Vector2(192, 44), Vector2(192, 128), Vector2(192, 212)]:
		var f = 1.0
		if j == 1 and fmod(t, 4.3) < 0.5:
			f = 0.2 if int(t * 22.0) % 2 == 0 else 1.0
		draw_rect(Rect2(c.x - 30, c.y - 9, 60, 18), Color(1, 0.98, 0.8, 0.07 * f))
		draw_rect(Rect2(c.x - 22, c.y - 4, 44, 8), Color(1, 0.98, 0.8, 0.06 * f))
		j += 1
	# ceiling drip making ripples
	var p = loop(0.6, 1.0)
	draw_arc(Vector2(150, 204), 1.0 + p * 7.0, 0, TAU, 20, Color(0.8, 0.9, 1.0, 0.5 * (1.0 - p)), 0.9, true)
	var p2 = loop(0.45, 1.0, 0.5)
	draw_arc(Vector2(292, 74), 1.0 + p2 * 6.0, 0, TAU, 20, Color(0.8, 0.9, 1.0, 0.5 * (1.0 - p2)), 0.9, true)
	# pillar warning lamps
	for c in [Vector2(152, 100), Vector2(232, 100)]:
		if fmod(t + c.x * 0.01, 1.0) < 0.5:
			draw_circle(c, 2.2, Color("ff8a2a"))
			draw_circle(c, 4.4, Color(1, 0.6, 0.2, 0.25))
	# parked cars: an alarm blinking, an idling exhaust
	if fmod(t, 0.7) < 0.35:
		draw_rect(Rect2(14, 48, 3, 2), Color(1, 0.7, 0.2, 0.7))
		draw_rect(Rect2(43, 48, 3, 2), Color(1, 0.7, 0.2, 0.7))
	for k in range(3):
		var q = fposmod(t * 0.7 + k * 0.33, 1.0)
		draw_circle(Vector2(376 - q * 2.0, 160 + q * 12.0), 1.5 + q * 2.5, Color(0.8, 0.8, 0.85, 0.22 * (1.0 - q)))
	# a car cruising past in each aisle
	var y = loop(40.0, 620.0) - 60.0
	draw_rect(Rect2(1.4, y - 0.6, 5.2, 15.2), dim(INK, 1.0))
	draw_rect(Rect2(2, y, 4, 14), dim(Color("e9edf8"), 0.5))
	var y2 = 256.0 - (loop(52.0, 760.0, 300.0) - 60.0)
	draw_rect(Rect2(377.4, y2 - 0.6, 5.2, 15.2), dim(INK, 1.0))
	draw_rect(Rect2(378, y2, 4, 14), dim(Color("e0453c"), 0.5))

# ---------------------------------------------------------------- club
func g_club():
	var beat = t / 0.625
	var step = int(beat)
	var pulse = 1.0 - fposmod(beat, 1.0)
	# dance floor
	for i in range(4):
		for j in range(4):
			var c = Vector2(192 - 36 + i * 24, 144 - 36 + j * 24)
			var col = PARTY[(i + j * 3 + step) % 4] if (i + j + step) % 2 == 0 else Color("8a52b8")
			draw_rect(Rect2(c - Vector2(10.6, 10.6), Vector2(21.2, 21.2)), col)
			if (i + j + step) % 2 == 0:
				draw_rect(Rect2(c - Vector2(10.6, 10.6), Vector2(21.2, 21.2)), Color(1, 1, 1, 0.3 * pulse))
	# speakers thumping
	for c in [Vector2(108, 37.5), Vector2(276, 37.5)]:
		draw_circle(c, 6.2 + 1.2 * pulse, Color("565c6e"))
		draw_circle(c, 3.0 + 1.0 * pulse, INK)
		draw_circle(c, 1.3 + 0.6 * pulse, Color("ff4fa8"))
		draw_arc(c, 9.0 + (1.0 - pulse) * 6.0, 0, TAU, 24, Color(1, 0.4, 0.8, 0.3 * pulse), 1.0, true)
	# wall lights chasing
	for i in range(16):
		if (i + step) % 4 == 0:
			draw_rect(Rect2(68 + i * 16, 10.4, 9, 4), Color(1, 1, 1, 0.55))
	# crowd dancing at the tables
	var n = 0
	for x0 in SIDES:
		for y in [52, 128, 204]:
			for k in range(3):
				var a = k * TAU / 3.0 + n
				var hop = abs(sin(beat * PI + n + k)) * 2.0
				person(Vector2(x0 + 30, y) + Vector2(cos(a), sin(a)) * 16.0 - Vector2(0, hop), PARTY[(n + k) % 4], 0.0, 0.0, 0.5)
			n += 1

func o_club():
	# sweeping spotlights
	for k in range(3):
		var p = Vector2(192 + sin(t * (0.5 + k * 0.17) + k * 2.0) * 100.0, 128 + cos(t * (0.4 + k * 0.13) + k) * 80.0)
		var c = PARTY[k]
		over.draw_circle(p, 26.0, Color(c.r, c.g, c.b, 0.08))
		over.draw_circle(p, 17.0, Color(c.r, c.g, c.b, 0.07))

# ---------------------------------------------------------------- subway
func g_subway():
	# rats on the track
	for k in range(2):
		var cyc = loop(0.11 + k * 0.03, 1.0, k * 0.5)
		if cyc < 0.45:
			var dir = 1.0 if k == 0 else - 1.0
			var x = (cyc / 0.45) * 300.0 - 20.0
			if dir < 0:
				x = 384.0 - x - 84.0 + 40.0
			var p = Vector2(44.0 + x, 126.0 + k * 6.0 + sin(t * 20.0) * 0.5)
			draw_line(p, p - Vector2(dir * 5.0, 0), Color("6b4a4a"), 0.7, true)
			draw_circle(p, 1.9, Color("2b2f3a"))
			draw_circle(p + Vector2(dir * 1.8, 0), 1.3, Color("2b2f3a"))
	# a newspaper blowing down the tunnel
	var px = loop(26.0, 520.0) - 60.0
	draw_set_transform(Vector2(px, 142.0 + sin(t * 3.0) * 2.0), t * 2.4, Vector2(1, 1))
	draw_rect(Rect2( - 2.6, - 1.8, 5.2, 3.6), Color("d8d2c0"))
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 1))
	# station signs flicker, vending machine glows
	for i in range(4):
		if i == 1 and fmod(t, 3.1) < 0.4 and int(t * 20.0) % 2 == 0:
			draw_rect(Rect2(77.8 + i * 68, 10.7, 24.4, 3.4), Color(0, 0, 0, 0.6))
	for i in range(3):
		for j in range(2):
			if (i + j + int(t * 2.0)) % 3 == 0:
				draw_circle(Vector2(276.5 + i * 5.5, 178 + j * 6), 1.9, Color(1, 1, 1, 0.6))
	draw_rect(Rect2(184, 45.3, 24.4, 6.4), Color(1, 1, 1, 0.12 + 0.08 * sin(t * 3.0)))
	# commuters waiting and pacing on the far platforms
	var n = 0
	for x0 in SIDES:
		person(Vector2(x0 + 22, 46), Color("3f8fe0"), 1.5, n)
		person(Vector2(x0 + 38, 216), Color("e0453c"), 1.2, n + 2.0)
		var y = 170.0 + sin(t * 0.5 + n) * 14.0
		person(Vector2(x0 + 46 - n * 30, y), Color("f2b83a"), 9.0, n)
		var y2 = 76.0 + sin(t * 0.35 + n * 2.0) * 12.0
		person(Vector2(x0 + 12 + n * 30, y2), Color("3fae62"), 9.0, n + 1.0)
		n += 1

func o_subway():
	# tunnel lights strobing past, like something moving in the dark
	var p = loop(0.2, 1.0)
	if p < 0.12:
		over.draw_rect(Rect2(0, 106, 59, 44), Color(1, 0.95, 0.7, 0.2 * (1.0 - p / 0.12)))
		over.draw_rect(Rect2(325, 106, 59, 44), Color(1, 0.95, 0.7, 0.2 * (1.0 - p / 0.12)))

# ---------------------------------------------------------------- kitchen
func g_kitchen():
	# burners
	for i in range(3):
		var c = Vector2(92 + i * 18, 33)
		var f = 0.8 + 0.2 * sin(t * 17.0 + i * 2.0) + 0.1 * sin(t * 31.0 + i)
		draw_circle(c, 3.6 * f, Color("ff8a2a"))
		draw_circle(c, 2.0 * f, Color("ffe27a"))
		steam(c + Vector2(0, - 3), i * 0.3, 15.0)
	steam(Vector2(219, 110), 0.5, 13.0)
	# flies round the crates
	for k in range(3):
		var a = t * (3.0 + k) + k * 2.0
		draw_circle(Vector2(265, 186) + Vector2(cos(a) * (9.0 + k * 3.0), sin(a * 1.3) * 6.0 - 6.0), 0.7, INK)
	# hanging utensils sway
	for i in range(5):
		var x = 154.0 + i * 22.0
		draw_line(Vector2(x, 9.5), Vector2(x + sin(t * 2.0 + i) * 0.8, 12.0), Color(0, 0, 0, 0.0), 1.0)
	# order tickets flapping on the rail
	for i in range(4):
		var h = 3.0 + sin(t * 3.0 + i * 1.4) * 0.6
		draw_rect(Rect2(76 + i * 6.4, 10.6, 4.2, h), Color("fff8e0"))
	# drain gurgle
	var p = loop(0.4, 1.0)
	draw_arc(Vector2(118, 110), 1.0 + p * 4.0, 0, TAU, 16, Color(1, 1, 1, 0.3 * (1.0 - p)), 0.7, true)
	# diners eating, a waiter doing the rounds
	var n = 0
	for x0 in SIDES:
		for y in [40, 128, 216]:
			person(Vector2(x0 + 12, y), PARTY[n % 4], 5.0 if n % 2 == 0 else 1.4, n)
			person(Vector2(x0 + 48, y), PARTY[(n + 2) % 4], 1.4 if n % 2 == 0 else 5.0, n + 1.5)
			steam(Vector2(x0 + 30, y - 2), n * 0.2, 9.0)
			n += 1
		var wy = 128.0 + sin(t * 0.45 + x0) * 96.0
		person(Vector2(x0 + (6 if x0 > 0 else 53), wy), Color("f4f6fb"), 10.0, x0)

# ---------------------------------------------------------------- casino
func g_casino():
	var reel = [Color("e0453c"), Color("ffd23f"), Color("3fae62"), Color("3f8fe0")]
	# slot machines spinning and paying out
	for i in range(4):
		var sx = 159.0 + i * 22.0
		var cyc = fposmod(t * 0.4 + i * 0.27, 1.0)
		for k in range(3):
			var stopped = cyc > 0.45 + k * 0.12
			var idx = int(rnd[i * 3 + k] * 4.0 + floor(t * 0.4 + i * 0.27)) % 4 if stopped else int(t * 14.0 + k * 3 + i) % 4
			draw_circle(Vector2(sx - 4.6 + k * 4.6, 28.5), 1.6, reel[idx])
		if cyc > 0.82 and int(t * 10.0) % 2 == 0:
			draw_circle(Vector2(sx, 38.4), 2.0, Color(1, 1, 0.8))
			draw_rect(Rect2(sx - 7.7, 24.8, 15.4, 7.4), Color(1, 1, 1, 0.3))
	# roulette wheel
	var c = Vector2(111, 76)
	for k in range(12):
		var a0 = t * 2.2 + k * PI / 6.0
		wedge(c, 8.4, a0, a0 + PI / 6.0, Color("e0453c") if k % 2 == 0 else Color("2b2f3a"))
	draw_circle(c, 4.2, Color("ffd23f"))
	draw_circle(c, 1.6, INK)
	draw_circle(c + Vector2(cos( - t * 3.4), sin( - t * 3.4)) * 6.6, 1.0, Color(1, 1, 1))
	# bulbs running along the wall and round the carpet border
	for i in range(32):
		if (i + int(t * 8.0)) % 4 == 0:
			draw_circle(Vector2(68 + i * 8, 13), 1.9, Color(1, 1, 0.85))
	var per = 2.0 * (244.0 + 209.0)
	for k in range(10):
		var d = fposmod(t * 60.0 + k * per / 10.0, per)
		var p
		if d < 244.0:
			p = Vector2(70.7 + d, 24.7)
		elif d < 453.0:
			p = Vector2(313.3, 24.7 + d - 244.0)
		elif d < 697.0:
			p = Vector2(313.3 - (d - 453.0), 233.3)
		else:
			p = Vector2(70.7, 233.3 - (d - 697.0))
		draw_circle(p, 1.5, Color(1, 1, 0.85))
	# centre emblem shimmer
	draw_arc(Vector2(192, 128), 22.0, t * 0.8, t * 0.8 + 1.2, 12, Color(1, 1, 0.8, 0.5), 1.2, true)
	draw_arc(Vector2(192, 128), 22.0, t * 0.8 + PI, t * 0.8 + PI + 1.2, 12, Color(1, 1, 0.8, 0.5), 1.2, true)
	# slot hall in the margins
	var n = 0
	for x0 in SIDES:
		for y in range(8, 250, 30):
			for dx in [16, 43]:
				var on = fmod(t * 1.3 + rnd[n % 64] * 5.0, 2.0)
				if on < 0.25:
					draw_rect(Rect2(x0 + dx - 6.5, y + 2.5, 13, 7), Color(1, 1, 0.7, 0.35))
				if n % 3 == 0:
					person(Vector2(x0 + dx, y + 22), PARTY[n % 4], 7.0 if on < 0.6 else 1.0, n)
				n += 1

func o_casino():
	# chandelier glints sliding over the carpet
	for k in range(5):
		var p = Vector2(192 + cos(t * 0.3 + k * 1.26) * 90.0, 128 + sin(t * 0.3 + k * 1.26) * 80.0)
		over.draw_circle(p, 9.0, Color(1, 0.95, 0.7, 0.06))
		over.draw_circle(p, 4.0, Color(1, 0.95, 0.7, 0.07))

# ---------------------------------------------------------------- docks
func g_docks():
	# swell
	var n = 0
	for x0 in [0.0, 331.0]:
		for j in range(11):
			for i in range(2):
				var p = Vector2(x0 + 8.0 + i * 24.0 + fposmod(t * 5.0 + j * 9.0, 16.0), 12.0 + j * 23.0 + sin(t * 1.4 + j + i) * 2.0)
				if p.x < x0 + 50.0:
					draw_line(p, p + Vector2(3.5, - 1.4), Color(0.75, 0.92, 1.0, 0.3), 0.9, true)
					draw_line(p + Vector2(3.5, - 1.4), p + Vector2(7, 0), Color(0.75, 0.92, 1.0, 0.3), 0.9, true)
		n += 1
	# a tug chugging past on the left, a buoy bobbing on the right
	var by = 256.0 - (loop(11.0, 420.0) - 80.0)
	var bob = sin(t * 2.0) * 0.8
	var hull = PoolVector2Array([Vector2(18 + bob, by - 16), Vector2(27 + bob, by - 6), Vector2(27 + bob, by + 14), Vector2(9 + bob, by + 14), Vector2(9 + bob, by - 6)])
	draw_colored_polygon(hull, dim(Color("e0453c"), 0.55))
	draw_rect(Rect2(12 + bob, by - 2, 12, 10), dim(Color("f6efdc"), 0.55))
	draw_circle(Vector2(18 + bob, by + 3), 2.0, dim(INK, 1.0))
	for k in range(3):
		var q = fposmod(t * 0.6 + k * 0.33, 1.0)
		draw_circle(Vector2(18 + bob + q * 5.0, by + 3 + q * 16.0), 1.6 + q * 3.0, Color(0.85, 0.85, 0.9, 0.2 * (1.0 - q)))
	for k in range(3):
		draw_line(Vector2(12 + bob - k * 2, by + 18 + k * 7), Vector2(24 + bob + k * 2, by + 18 + k * 7), Color(0.8, 0.95, 1.0, 0.22 - k * 0.06), 1.0, true)
	var buoy = Vector2(356 + sin(t * 0.7) * 2.0, 96 + sin(t * 1.6) * 2.0)
	draw_arc(buoy, 5.0 + fposmod(t * 3.0, 6.0), 0, TAU, 20, Color(0.8, 0.95, 1.0, 0.25 * (1.0 - fposmod(t * 3.0, 6.0) / 6.0)), 0.8, true)
	draw_circle(buoy, 3.4, dim(INK, 1.0))
	draw_circle(buoy, 2.7, dim(Color("ff8a2a"), 0.6))
	if fmod(t, 1.6) < 0.25:
		draw_circle(buoy, 1.4, Color(1, 0.4, 0.3))
	# beacons on the containers and the wall
	var on = fmod(t, 1.2) < 0.4
	for p in [Vector2(88, 34), Vector2(254, 44), Vector2(100, 154), Vector2(286, 174)]:
		draw_circle(p, 1.5, Color(1, 0.35, 0.3) if on else Color(0.4, 0.12, 0.12))
		if on:
			draw_circle(p, 3.6, Color(1, 0.35, 0.3, 0.25))
	# hazard stripe crawling along the quay edge
	var off = fposmod(t * 6.0, 16.0)
	draw_rect(Rect2(64 + off, 232, 3, 8), Color(1, 1, 1, 0.0))

func o_docks():
	# crane load swinging slowly overhead (shadow only)
	var x = 192.0 + sin(t * 0.22) * 110.0
	var y = 120.0 + sin(t * 0.31 + 1.0) * 50.0
	over.draw_rect(Rect2(x - 3, - 4, 6, y + 4), Color(0, 0.03, 0.08, 0.07))
	over.draw_rect(Rect2(x - 20, y - 11, 40, 22), Color(0, 0.03, 0.08, 0.1))
	# gulls
	for k in range(3):
		var gx = loop(40.0 + k * 11.0, 640.0, k * 230.0) - 110.0
		var gy = 40.0 + k * 80.0 + sin(t * 0.7 + k * 2.0) * 18.0
		over.draw_circle(Vector2(gx + 5, gy + 9), 2.2, Color(0, 0, 0, 0.14))
		bird(over, Vector2(gx, gy), t * 9.0 + k * 1.3)

# ---------------------------------------------------------------- museum
func g_museum():
	# light sliding over the glass cases
	for x in [90.0, 250.0]:
		var k = loop(16.0, 90.0, x)
		if k < 34.0:
			draw_line(Vector2(x + 5 + k, 51), Vector2(x + 1 + k, 61), Color(1, 1, 1, 0.7), 1.6, true)
	# gems twinkling
	for i in range(6):
		var p = Vector2((101.0 if i < 3 else 261.0) + (i % 3) * 11.0, 55)
		var s = max(0.0, sin(t * 2.0 + rnd[i] * 9.0) - 0.7) * 9.0
		if s > 0.1:
			draw_line(p - Vector2(s, 0), p + Vector2(s, 0), Color(1, 1, 1, 0.9), 0.8, true)
			draw_line(p - Vector2(0, s), p + Vector2(0, s), Color(1, 1, 1, 0.9), 0.8, true)
	# a security camera on the wall, and its light
	var on = fmod(t, 1.0) < 0.5
	for x in [120.0, 262.0]:
		draw_circle(Vector2(x, 12), 2.2, INK)
		draw_circle(Vector2(x, 12), 1.3, Color("ff5a4a") if on else Color("5a1c1c"))
	# visitors wandering past the paintings
	var n = 0
	for x0 in SIDES:
		for k in range(3):
			var y = 58.0 + k * 62.0
			var x = x0 + 29.0 + sin(t * 0.35 + rnd[n] * 9.0) * 17.0
			person(Vector2(x, y + 156.0 * (1 if k == 2 else 0) * 0.3), PARTY[n % 4], 5.0, n * 2.1)
			n += 1

func o_museum():
	# the night guard's torch
	var a = t * 0.35
	var p = Vector2(192 + cos(a) * 84.0, 128 + sin(a * 2.0) * 66.0)
	over.draw_circle(p, 26.0, Color(1, 0.95, 0.7, 0.05))
	over.draw_circle(p, 17.0, Color(1, 0.95, 0.7, 0.06))

# ---------------------------------------------------------------- clock tower
func gear(pos, r, teeth, a, color, hole):
	for i in range(teeth):
		var d = Vector2.RIGHT.rotated(a + i * TAU / teeth)
		draw_line(pos + d * r * 0.7, pos + d * r * 1.28, INK, r * 0.62, true)
	draw_circle(pos, r + 1.0, INK)
	for i in range(teeth):
		var d = Vector2.RIGHT.rotated(a + i * TAU / teeth)
		draw_line(pos + d * r * 0.7, pos + d * r * 1.18, color, r * 0.4, true)
	draw_circle(pos, r, color)
	draw_circle(pos, r * 0.42, INK)
	draw_circle(pos, r * 0.3, hole)

func g_tower():
	var wood = Color("6b4326")
	for x in [103.0, 281.0]:
		# cover the painted gears, then draw them turning
		draw_rect(Rect2(x - 17, 31, 34, 26), wood)
		gear(Vector2(x - 5, 43), 8.4, 10, t * 0.8, Color("ffcf4a"), wood)
		gear(Vector2(x + 10, 48), 5.0, 8, - t * 1.3, Color("c3c7d2"), wood)
	# the big hand follows the player's own watch, the small one keeps ticking
	var p = Globals.player
	var prog = p.get_bar_prog() if p and is_instance_valid(p) else 0.0
	var c = Vector2(192, 136)
	var big = Vector2.UP.rotated(prog * TAU)
	var second = floor(t * 2.0) + min(1.0, fmod(t * 2.0, 1.0) * 6.0)
	var small = Vector2.UP.rotated(second * TAU / 60.0)
	draw_line(c + Vector2(2, 3), c + Vector2(2, 3) + big * 44.0, Color(0, 0, 0, 0.16), 5.0, true)
	draw_line(c - big * 9.0, c + big * 44.0, Color("4a3628"), 4.4, true)
	draw_line(c - small * 12.0, c + small * 48.0, Color("e0453c"), 1.6, true)
	draw_circle(c, 5.4, INK)
	draw_circle(c, 4.2, Color("ffcf4a"))
	# moonlit windows with bats going by
	for x0 in SIDES:
		var b = loop(9.0, 60.0, x0) - 15.0
		if b > 0.0 and b < 22.0:
			var q = Vector2(x0 + 18.0 + b, 116 + sin(t * 3.0) * 6.0)
			var w = sin(t * 16.0) * 2.0
			draw_line(q, q + Vector2( - 3.4, - 1.5 + w), Color("8f9bd0"), 1.3, true)
			draw_line(q, q + Vector2(3.4, - 1.5 + w), Color("8f9bd0"), 1.3, true)

func o_tower():
	# slow shadow of the bell frame, and dust in the moonlight
	var a = sin(t * 0.5) * 0.12
	over.draw_line(Vector2(192, 10), Vector2(192, 10) + Vector2.DOWN.rotated(a) * 70.0, Color(0, 0, 0.1, 0.07), 26.0, true)
	for i in range(12):
		var x = 66.0 + fposmod(rnd[i] * 250.0 + t * 3.0, 250.0)
		var y = 18.0 + fposmod(rnd[i + 12] * 220.0 + t * (4.0 + rnd[i + 24] * 5.0), 220.0)
		over.draw_circle(Vector2(x, y), 0.8, Color(0.9, 0.95, 1.0, 0.3))

# ---------------------------------------------------------------- laboratory
func g_lab():
	# bubbles rising in the specimen tanks
	for x in [105.0, 279.0]:
		for i in range(4):
			var p = fposmod(t * 0.5 + rnd[i] + x, 1.0)
			draw_circle(Vector2(x + sin(t * 2.0 + i * 2.0) * 4.0, 61.0 - p * 10.0), 0.7 + rnd[i + 4], Color(1, 1, 1, 0.6 * (1.0 - p)))
	# the time machine idling
	var c = Vector2(192, 136)
	for i in range(8):
		var d = Vector2.RIGHT.rotated(t * 0.8 + i * TAU / 8.0)
		draw_line(c + d * 12.0, c + d * 25.0, Color(0.45, 0.9, 1.0, 0.25 + 0.25 * sin(t * 3.0 + i)), 1.4, true)
	draw_arc(c, 8.0 + sin(t * 2.0) * 1.5, 0, TAU, 32, Color(0.6, 0.95, 1.0, 0.7), 1.2, true)
	var lit = int(t * 6.0) % 12
	for i in range(12):
		if i == lit or i == (lit + 6) % 12:
			draw_circle(c + Vector2.RIGHT.rotated(i * TAU / 12.0) * 32.8, 1.6, Color("6fe0f0"))
	# pulses running along the cables
	for side in [ - 1, 1]:
		var k = loop(60.0, 154.0)
		var at = Vector2(192 + side * min(k, 52.0), 136)
		if k > 52.0:
			at = Vector2(192 + side * 52.0, 136 - min(k - 52.0, 76.0))
		if k > 128.0:
			at = Vector2(192 + side * (52.0 + k - 128.0), 60)
		if k > 36.0:
			draw_circle(at, 1.5, Color(0.6, 0.97, 1.0, 0.9))
	# graphs on the computer bank
	for i in range(3):
		var from = Vector2(165.5 + i * 20.0, 30)
		for k in range(6):
			var next = Vector2(165.5 + i * 20.0 + (k + 1) * 2.1, 30 + sin(t * 5.0 + k * 1.3 + i * 2.0) * 2.4)
			draw_line(from, next, Color(0.05, 0.2, 0.25, 0.8), 0.7, true)
			from = next
	# server lights in the side rooms
	for i in range(32):
		var x0 = SIDES[i % 2]
		var on = sin(t * (2.0 + rnd[i] * 6.0) + rnd[i] * 20.0) > 0.0
		draw_circle(Vector2(x0 + 15 + rnd[i] * 6.0, 16.0 + (i / 8) * 62.0 + (i / 2 % 4) * 11.0), 0.9, Color(0.3, 0.8, 0.5, 0.8) if on else Color(0.15, 0.25, 0.3, 0.8))

func o_lab():
	over.draw_circle(Vector2(192, 136), 48.0 + sin(t * 2.0) * 3.0, Color(0.4, 0.9, 1.0, 0.035))

# ---------------------------------------------------------------- theatre
func g_theatre():
	# footlights take turns glowing
	for i in range(16):
		var k = 0.5 + 0.5 * sin(t * 3.0 - i * 0.7)
		draw_circle(Vector2(72 + i * 16, 236.6), 3.4, Color(1, 0.9, 0.55, 0.35 * k))
	# windows of the painted castle
	for x in [248.0, 282.0]:
		if fmod(t + x, 4.0) < 0.3:
			draw_rect(Rect2(x - 2, 52, 4, 6), Color("8d93b8"))
	# notes drifting off the piano
	for i in range(3):
		var p = fposmod(t * 0.3 + i * 0.33, 1.0)
		var at = Vector2(118 + i * 8.0 + sin(t * 2.0 + i) * 3.0, 42.0 - p * 18.0)
		var c = Color(0.1, 0.08, 0.14, 0.8 * (1.0 - p))
		draw_circle(at, 1.5, c)
		draw_line(at + Vector2(1.3, 0), at + Vector2(1.3, - 5), c, 0.8, true)
	# the audience, some of them clapping
	for i in range(34):
		var x0 = SIDES[i % 2]
		var seat = Vector2(x0 + 11 + (i / 2 % 3) * 19, 9.0 + (i / 6) * 29.0 + (14.5 if i / 6 > 4 else 0.0))
		if rnd[i] < 0.3:
			continue
		person(seat, PARTY[i % 4], 9.0 if rnd[i] > 0.75 else 1.5, i * 1.3, 0.38)

func o_theatre():
	# two follow spots crossing the stage
	for i in range(2):
		var a = t * 0.4 + i * PI
		var p = Vector2(192 + cos(a) * 78.0, 130 + sin(a * 1.7) * 56.0)
		over.draw_circle(p, 27.0, Color(1, 0.96, 0.75, 0.05))
		over.draw_circle(p, 20.0, Color(1, 0.96, 0.75, 0.06))

# ---------------------------------------------------------------- carnival
var ride_a = 0.0

func g_carnival():
	var c = Vector2(192, 128)
	# the turntable is painted into the backdrop; once it moves, draw it again on top
	if Globals.spin.size() > 0:
		ride_a += Globals.spin["w"] * get_process_delta_time()
	if Globals.spin.size() > 0 or abs(ride_a) > 0.001:
		draw_circle(c, 50.0, Color("c43a4e"))
		for i in range(8):
			wedge(c, 50.0, ride_a + i * TAU / 8.0, ride_a + i * TAU / 8.0 + TAU / 16.0, Color("f0d9a8"))
		draw_circle(c, 15.0, INK)
		draw_circle(c, 13.6, Color("ffcf4a"))
		draw_circle(c, 9.0, Color("c43a4e"))
	# bulbs chasing round the rim
	for i in range(24):
		if (i + int(t * 5.0)) % 3 == 0:
			draw_circle(c + Vector2.RIGHT.rotated(i * TAU / 24.0) * 52.5, 2.0, Color("ffe27a"))
	# popcorn jumping in the cart
	for i in range(4):
		var k = fposmod(t * 1.6 + rnd[i], 1.0)
		draw_circle(Vector2(271 + i * 6.0, 53.0 - 7.0 * sin(k * PI)), 1.5, Color("fff6d8"))
	# flags along the awning
	for i in range(16):
		var x = 72.0 + i * 16
		var w = sin(t * 3.0 + i) * 1.2
		draw_colored_polygon(PoolVector2Array([Vector2(x - 3, 17), Vector2(x + 3, 17), Vector2(x + w, 22.5)]), PARTY[i % 4])
	# carousel horses going by between the tents, and people looking on
	for i in range(6):
		var x0 = SIDES[i % 2]
		var y = 78.0 + (i / 2) * 84.0
		var k = loop(11.0, 74.0, i * 31.0) - 8.0
		if k > 6.0 and k < 53.0:
			draw_texture_rect(HORSES[i % 3], Rect2(x0 + k - 9, y - 9 + sin(t * 3.0 + i) * 2.5, 18, 18), false, Color(0.5, 0.5, 0.6))
		person(Vector2(x0 + 12 + rnd[i] * 34.0, y + 14.0), PARTY[i % 4], 5.0, i * 1.7, 0.4)

const HORSES = [preload("res://assets/gfx/p_horse_0.png"), preload("res://assets/gfx/p_horse_1.png"), preload("res://assets/gfx/p_horse_2.png")]

func o_carnival():
	# balloons that got away
	for i in range(3):
		var y = 250.0 - loop(13.0, 300.0, i * 100.0)
		var at = Vector2(96.0 + i * 92.0 + sin(t * 0.8 + i) * 9.0, y)
		over.draw_line(at + Vector2(0, 4), at + Vector2(sin(t * 2.0 + i), 13), Color(1, 1, 1, 0.35), 0.7)
		over.draw_circle(at, 4.4, alpha(INK, 0.45))
		over.draw_circle(at, 3.7, alpha(PARTY[i], 0.6))

# ---------------------------------------------------------------- ice rink
func g_rink():
	# glints on the ice
	for i in range(12):
		var k = fposmod(t * 0.35 + rnd[i], 1.0)
		var at = Vector2(78.0 + rnd[i + 12] * 228.0, 30.0 + rnd[i + 24] * 196.0)
		var s = 3.0 * sin(k * PI)
		if not Globals.in_cover(at, 3.0):
			draw_line(at - Vector2(s, 0), at + Vector2(s, 0), Color(1, 1, 1, 0.7), 0.8)
			draw_line(at - Vector2(0, s), at + Vector2(0, s), Color(1, 1, 1, 0.7), 0.8)
	# the resurfacer's beacon
	var on = fmod(t, 1.0) < 0.5
	draw_circle(Vector2(164, 41), 2.6, INK)
	draw_circle(Vector2(164, 41), 1.9, Color("ff9a2e") if on else Color("7a4a1a"))
	# the crowd, doing a wave
	for i in range(48):
		var x0 = SIDES[i % 2]
		var n = i / 2
		if rnd[i] < 0.25:
			continue
		var at = Vector2(x0 + 11 + (n % 3) * 19, 12.0 + (n / 3) * 32.0)
		var up = pow(max(0.0, sin(t * 1.4 - n / 3 * 0.7)), 6)
		person(at - Vector2(0, 5.0 * up), PARTY[i % 4], 1.5, i * 1.3, 0.4)

func o_rink():
	# cold breath rising off the ice
	for i in range(5):
		var x = loop(9.0, 330.0, i * 66.0) + 30.0
		over.draw_circle(Vector2(x, 60.0 + i * 36.0), 26.0, Color(1, 1, 1, 0.035))
