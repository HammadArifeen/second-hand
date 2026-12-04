extends Node2D

# The cyan charge arc and hand drawn over the pocket watch.

var prog = 0.0
var active = false
var t = 0.0

func _process(delta):
	t += Globals.real(delta)
	update()

func _draw():
	var c = Globals.CYAN
	if active:
		c = Globals.CYAN.linear_interpolate(Color(1, 1, 1), 0.35 + 0.35 * sin(t * 14.0))
	var start = - PI / 2
	var end = start + TAU * clamp(prog, 0.0, 1.0)
	if prog > 0.005:
		draw_arc(Vector2.ZERO, 9.6, start, end, 48, Color(c.r, c.g, c.b, 0.3), 4.6, true)
		draw_arc(Vector2.ZERO, 9.6, start, end, 48, c, 2.6, true)
	var tip = Vector2(cos(end), sin(end)) * 8.6
	draw_line(Vector2.ZERO, tip, Globals.CREAM, 1.0, true)
	draw_circle(tip, 0.5, Globals.CREAM)
	draw_circle(Vector2.ZERO, 1.5, Globals.GOLD)
	draw_circle(Vector2.ZERO, 0.7, Globals.INK)
