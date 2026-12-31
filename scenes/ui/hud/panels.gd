extends Node2D

# Dark plates behind the side columns so the readouts stay legible over the moving scenery.

const PLATE = Color(0.03, 0.04, 0.065, 0.6)
const EDGE = Color(1, 1, 1, 0.07)
const PLATES = [Rect2(2, 14, 53, 48), Rect2(2, 62, 53, 124), Rect2(2, 186, 53, 52), Rect2(329, 14, 53, 126), Rect2(329, 216, 53, 22)]

func _draw():
	for r in PLATES:
		draw_rect(r.grow( - 1), PLATE)
		draw_line(r.position + Vector2(1, 1), Vector2(r.end.x - 1, r.position.y + 1), EDGE, 0.7)
