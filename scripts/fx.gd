extends Node

# One-shot visual effects, spawned into the world.

const TEX = {
	"spark": preload("res://assets/gfx/spark.png"), 
	"dot": preload("res://assets/gfx/dot.png"), 
	"shard": preload("res://assets/gfx/shard.png"), 
	"ring": preload("res://assets/gfx/ring.png"), 
	"glow": preload("res://assets/gfx/glow.png"), 
	"muzzle": preload("res://assets/gfx/muzzle.png"), 
	"blob": preload("res://assets/gfx/p_blob.png"), 
}

var add_material: CanvasItemMaterial
var fade_curve: Curve

func _ready():
	add_material = CanvasItemMaterial.new()
	add_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	fade_curve = Curve.new()
	fade_curve.add_point(Vector2(0, 1))
	fade_curve.add_point(Vector2(1, 0))

func _add(node, pos):
	if Globals.world and is_instance_valid(Globals.world):
		node.position = pos
		node.z_index = 4
		Globals.world.call_deferred("add_child", node)
		return true
	node.free()
	return false

func burst(pos, color, amount = 6, speed = 150.0, tex = "spark", life = 0.45, scale = 1.0, additive = true):
	var p = CPUParticles2D.new()
	p.texture = TEX[tex]
	p.amount = amount
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 1.0
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity = speed
	p.initial_velocity_random = 0.6
	p.damping = speed * 2.6
	p.damping_random = 0.3
	p.scale_amount = 0.25 * scale
	p.scale_amount_random = 0.4
	p.scale_amount_curve = fade_curve
	p.flag_align_y = tex == "spark"
	if tex == "shard":
		p.angle = 360.0
		p.angle_random = 1.0
		p.angular_velocity = 300.0
		p.angular_velocity_random = 1.0
	p.modulate = color
	p.emitting = true
	if additive:
		p.material = add_material
	if _add(p, pos):
		_free_later(p, life + 0.1)

func ring(pos, color, from_r, to_r, time = 0.3, additive = true):
	var s = Sprite.new()
	s.texture = TEX["ring"]
	s.modulate = color
	if additive:
		s.material = add_material
	var k = 0.25 / 29.0
	s.scale = Vector2(1, 1) * from_r * k
	var t = Tween.new()
	s.add_child(t)
	t.interpolate_property(s, "scale", Vector2(1, 1) * from_r * k, Vector2(1, 1) * to_r * k, time, Tween.TRANS_QUART, Tween.EASE_OUT)
	t.interpolate_property(s, "modulate:a", color.a, 0.0, time, Tween.TRANS_QUAD, Tween.EASE_IN)
	if _add(s, pos):
		t.call_deferred("start")
		_free_later(s, time + 0.05)

func flash(pos, color, radius = 16.0, time = 0.12, tex = "glow"):
	var s = Sprite.new()
	s.texture = TEX[tex]
	s.modulate = color
	s.material = add_material
	var k = 0.25 * radius / (16.0 if tex == "glow" else 9.5)
	s.scale = Vector2(k, k)
	s.rotation = randf() * TAU
	var t = Tween.new()
	s.add_child(t)
	t.interpolate_property(s, "modulate:a", color.a, 0.0, time, Tween.TRANS_QUAD, Tween.EASE_IN)
	t.interpolate_property(s, "scale", Vector2(k, k), Vector2(k, k) * 0.5, time, Tween.TRANS_QUAD, Tween.EASE_IN)
	if _add(s, pos):
		t.call_deferred("start")
		_free_later(s, time + 0.05)

# A mark left on the floor for the rest of the run.
func splat(pos, color, size = 1.0):
	if Globals.world and is_instance_valid(Globals.world):
		Globals.world.decals.add(pos, color, size)

# Chunky flat-colour blobs that fly out and shrink.
func chunks(pos, color, amount = 8, speed = 200.0, scale = 1.0):
	var p = CPUParticles2D.new()
	p.texture = TEX["blob"]
	p.amount = amount
	p.lifetime = 0.5
	p.one_shot = true
	p.explosiveness = 1.0
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity = speed
	p.initial_velocity_random = 0.7
	p.damping = speed * 2.4
	p.damping_random = 0.3
	p.scale_amount = 0.42 * scale
	p.scale_amount_random = 0.5
	p.scale_amount_curve = fade_curve
	p.modulate = color
	p.emitting = true
	if _add(p, pos):
		_free_later(p, 0.6)

# Hard-edged circle that pops and shrinks away.
func puff(pos, color, radius = 12.0, time = 0.12):
	var s = Sprite.new()
	s.texture = TEX["blob"]
	s.modulate = color
	var k = 0.25 * radius / 2.6
	s.scale = Vector2(k, k) * 0.6
	var t = Tween.new()
	s.add_child(t)
	t.interpolate_property(s, "scale", Vector2(k, k) * 0.6, Vector2(k, k), time * 0.35, Tween.TRANS_QUAD, Tween.EASE_OUT)
	t.interpolate_property(s, "scale", Vector2(k, k), Vector2.ZERO, time * 0.65, Tween.TRANS_QUAD, Tween.EASE_IN, time * 0.35)
	if _add(s, pos):
		t.call_deferred("start")
		_free_later(s, time + 0.05)

func _free_later(node, time):
	yield(get_tree().create_timer(time, false), "timeout")
	if is_instance_valid(node):
		node.queue_free()
