extends Node2D

const SIZE = Vector2(70, 92)

var selected = false setget set_selected
var glow = 0.0

func set_selected(new):
	selected = new
	update()

func _process(delta):
	glow = move_toward(glow, 1.0 if selected else 0.0, Globals.real(delta) * 8.0)
	var s = 1.0 + 0.07 * glow
	scale = Vector2(s, s)
	update()

func _draw():
	var r = Rect2( - SIZE / 2, SIZE)
	draw_rect(Rect2(r.position + Vector2(2, 3), r.size), Color(0, 0, 0, 0.5))
	draw_rect(r, Color(0.055, 0.07, 0.10, 0.97))
	draw_rect(Rect2(r.position, Vector2(r.size.x, 38)), Color(0.08, 0.11, 0.15, 0.97))
	var border = Color(0.3, 0.36, 0.45).linear_interpolate(Globals.CYAN, glow)
	if glow > 0.01:
		draw_rect(r.grow(1.5), Color(Globals.CYAN.r, Globals.CYAN.g, Globals.CYAN.b, 0.25 * glow), false, 3.0)
	draw_rect(r, border, false, 1.0)
	draw_line(Vector2(r.position.x + 6, r.position.y + 38), Vector2(r.end.x - 6, r.position.y + 38), Color(border.r, border.g, border.b, 0.5), 0.5)
