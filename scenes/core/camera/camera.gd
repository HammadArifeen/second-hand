extends Camera2D

var shake = 0
var power = 2.3
var decay = 0.12

func _ready() -> void :
	Signals.connect("shake", self, "_on_shake")

func _process(delta: float) -> void :
	offset = Vector2(shake * power, 0).rotated(randf() * 2 * PI)
	shake = max(0, shake - delta / decay / Engine.time_scale)

func _on_shake(amount):
	shake = max(shake, amount)
