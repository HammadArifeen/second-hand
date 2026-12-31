extends Camera2D

var shake = 0.0
var power = 1.1
var decay = 0.09

func _ready() -> void :
	pause_mode = Node.PAUSE_MODE_PROCESS
	Signals.connect("shake", self, "_on_shake")

func _process(delta: float) -> void :
	offset = Vector2(shake * power, 0).rotated(randf() * 2 * PI) if Settings.shake else Vector2.ZERO
	shake = max(0.0, shake - Globals.real(delta) / decay)

func _on_shake(amount):
	shake = max(shake, amount)
