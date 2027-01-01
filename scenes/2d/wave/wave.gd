extends Node2D

# Telegraphs where an enemy is about to arrive, then drops it in.

const TIME = 0.9

var enemy

var t = 0.0
var dead = false
var done = false
var sprite: Sprite

func _ready():
	Signals.connect("game_over", self, "on_game_over")
	sprite = Sprite.new()
	sprite.texture = preload("res://assets/gfx/reticle.png")
	sprite.material = Fx.add_material
	add_child(sprite)
	z_index = 1
	Sfx.play_at("spawn", global_position, 1.0, 0.15)

func _process(delta):
	t += delta
	var k = clamp(t / TIME, 0.0, 1.0)
	var s = lerp(0.42, 0.2, ease(k, 0.4))
	sprite.scale = Vector2(s, s)
	sprite.rotation = k * 2.5
	sprite.modulate.a = min(1.0, k * 4.0) * (0.6 + 0.4 * abs(sin(t * 18.0)))
	if k >= 1.0 and not done:
		done = true
		if not dead and enemy:
			Signals.emit_signal("spawn", enemy, global_position)
			Fx.ring(global_position, Globals.RED, 14, 4, 0.2)
			Fx.burst(global_position, Globals.RED, 6, 120)
		elif enemy:
			enemy.free()
		queue_free()

func on_game_over():
	dead = true

# Quitting mid-telegraph: the enemy is not in the tree yet, so nobody else would free it.
func _exit_tree():
	if not done and enemy and is_instance_valid(enemy):
		enemy.free()
