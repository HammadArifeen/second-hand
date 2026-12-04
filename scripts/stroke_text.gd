extends Node2D

# Draws text with the game's own stroke font. Glyphs are pre-rendered into a sheet by
# tools/gen_font.py (4 x 6 unit grid per glyph, 16 px per unit, 1 unit of padding).

const ATLAS = preload("res://assets/gfx/font.png")
const CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,:!?-+/%'><*"
const COLS = 8
const CELL = Vector2(96, 144)
const PX = 16.0
const PAD = 1.0

const ADVANCE = 5.7
const NARROW = {"I": 4.0, "1": 4.2, ".": 3.0, ",": 3.0, ":": 3.0, "!": 3.0, "'": 3.0, " ": 3.6}

var text = "" setget set_text
var size = 8.0 setget set_size
var color = Color(1, 1, 1) setget set_color
var align = 0
var weight = 0.15
var shadow = true
var line_gap = 1.5

func setup(p_text, p_size, p_color = Color(1, 1, 1), p_align = 0, p_weight = 0.15):
	text = str(p_text).to_upper()
	size = p_size
	color = p_color
	align = p_align
	weight = p_weight
	update()
	return self

func set_text(new):
	new = str(new).to_upper()
	if new != text:
		text = new
		update()

func set_size(new):
	size = new
	update()

func set_color(new):
	color = new
	update()

func line_width(line):
	var w = 0.0
	for ch in line:
		w += NARROW.get(ch, ADVANCE)
	return max(0.0, w - 1.7) * size / 6.0

func _draw():
	var lines = text.split("\n")
	var y = 0.0
	for line in lines:
		var w = line_width(line)
		var x = 0.0
		if align == 1:
			x = - w / 2.0
		elif align == 2:
			x = - w
		if shadow:
			draw_line_text(line, Vector2(x + size * 0.07, y + size * 0.1), Color(0, 0, 0, 0.55 * color.a))
		draw_line_text(line, Vector2(x, y), color)
		y += size * line_gap

func draw_line_text(line, origin, col):
	var s = size / 6.0
	var x = origin.x
	for ch in line:
		var adv = NARROW.get(ch, ADVANCE)
		var off = (adv - ADVANCE) * 0.5
		var idx = CHARS.find(ch)
		if idx >= 0:
			var src = Rect2(Vector2(idx % COLS, idx / COLS) * CELL, CELL)
			var dst = Rect2(Vector2(x + (off - PAD) * s, origin.y - PAD * s), CELL / PX * s)
			draw_texture_rect_region(ATLAS, dst, src, col)
		x += adv * s
