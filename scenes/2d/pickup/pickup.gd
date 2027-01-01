extends Area2D

var dead = false
export (bool) var restart
var kind = "heart"
const KIND_TEX = {
	"wind": preload("res://assets/gfx/p_pk_wind.png"), 
	"rush": preload("res://assets/gfx/p_pk_rush.png"), 
	"magnet": preload("res://assets/gfx/p_pk_magnet.png"), 
	"recall": preload("res://assets/gfx/p_pk_recall.png"), 
	"armor": preload("res://assets/gfx/p_pk_armor.png"), 
	"freeze": preload("res://assets/gfx/p_pk_freeze.png"), 
	"double": preload("res://assets/gfx/p_pk_double.png"), 
	"purse": preload("res://assets/gfx/p_pk_purse.png"), 
}

var t = 0.0
var out = 0.0
var icon: Sprite
var glow: Sprite

func _ready():
	Signals.connect("game_over", self, "die")
	if restart:
		Signals.connect("reset", self, "die")
	var color = Globals.CYAN if restart else Globals.CREAM
	glow = Sprite.new()
	glow.texture = preload("res://assets/gfx/glow.png")
	glow.material = Fx.add_material
	glow.modulate = color
	add_child(glow)
	icon = Sprite.new()
	icon.texture = preload("res://assets/gfx/rewind.png") if restart else preload("res://assets/gfx/heart.png")
	if KIND_TEX.has(kind) and not restart:
		icon.texture = KIND_TEX[kind]
	add_child(icon)
	Fx.ring(global_position, color, 20, 6, 0.25)
	Fx.burst(global_position, color, 6, 110)
	if restart:
		Sfx.play("pickup_spawn", 0.8)
	else:
		Sfx.play("pickup_spawn")
		$DeathTimer.start()
	scale = Vector2(0.01, 0.01)

func _process(delta):
	var rdelta = Globals.real(delta)
	t += rdelta
	if dead:
		out += rdelta * 5.0
		scale = Vector2(1, 1) * max(0.01, 1.0 - out)
		if out >= 1.0:
			queue_free()
		return
	scale = Vector2(1, 1) * max(0.01, ease(min(1.0, t * 5.0), 0.3))
	var pulse = 0.5 + 0.5 * sin(t * 5.0)
	var base = 0.3 if restart else 0.25
	icon.scale = Vector2(1, 1) * base * (1.0 + 0.08 * pulse)
	icon.position.y = sin(t * 3.0) * 1.2
	glow.scale = Vector2(1, 1) * (0.26 + 0.08 * pulse)
	glow.modulate.a = 0.35 + 0.2 * pulse
	if not restart and not $DeathTimer.is_stopped() and $DeathTimer.time_left < 1.5:
		icon.modulate.a = 0.4 if int(t * 10.0) % 2 == 0 else 1.0

func die():
	if not dead:
		dead = true
		Fx.burst(global_position, Globals.CYAN if restart else Globals.CREAM, 6, 110)

func _on_Pickup_area_entered(area):
	if not dead:
		if restart:
			Signals.emit_signal("reset")
		elif kind != "heart":
			area.give(kind)
			Sfx.play("pickup", 1.25)
			Fx.ring(global_position, Globals.CREAM, 6, 30, 0.3)
		else:
			if area.hp >= area.max_hp:
				# nothing to heal: it winds the watch instead of going to waste
				area.time = min(area.time + area.max_time * 0.35, area.max_time)
				Signals.emit_signal("popup", "WOUND UP", global_position, Globals.CYAN_HI)
			area.hp += 1
			Sfx.play("pickup")
			Fx.ring(global_position, Globals.CREAM, 6, 26, 0.3)
		die()

func _on_DeathTimer_timeout():
	die()
