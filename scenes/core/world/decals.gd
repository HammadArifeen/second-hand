extends Node2D

# Splats and scorch marks left on the floor. Redrawn only when one is added.

const MAX = 48

var marks = []

func _ready():
	z_as_relative = false
	z_index = - 39 # just above the ambient floor animations
	Signals.connect("reset", self, "clear")

func clear():
	marks = []
	update()

func add(pos, color, size = 1.0):
	var blobs = [[Vector2.ZERO, 5.0 * size]]
	for _i in range(6):
		var far = rand_range(4.0, 12.0) * size
		blobs.append([Vector2(far, 0).rotated(randf() * TAU), rand_range(0.8, 2.8) * size * (1.3 - far / (14.0 * size))])
	marks.append({"pos": pos + Vector2(0, 6), "color": Color(color.r * 0.55, color.g * 0.55, color.b * 0.6, 0.34), "blobs": blobs})
	if len(marks) > MAX:
		marks.pop_front()
	update()

func _draw():
	for m in marks:
		for b in m["blobs"]:
			# flattened a little, to sit on the floor
			draw_set_transform(m["pos"] + b[0] * Vector2(1.0, 0.7), 0.0, Vector2(1.0, 0.7))
			draw_circle(Vector2.ZERO, max(0.5, b[1]), m["color"])
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1, 1))
