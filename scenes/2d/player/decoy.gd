extends Node2D

# What Afterimage leaves behind when a stall ends. Enemies aim at it until it fades.

const Rig = preload("res://scripts/rig.gd")
const BLAST_R = 62.0

var left = 2.5
var bang = false
var rig

func _ready():
	Signals.connect("reset", self, "queue_free")
	Signals.connect("game_over", self, "queue_free")
	if Globals.decoy and is_instance_valid(Globals.decoy):
		Globals.decoy.end()
	Globals.decoy = self
	rig = Rig.new()
	add_child(rig)
	rig.setup("hitman")
	rig.set_hat("hat_" + Records.hat, Records.HATS[Records.hat])
	rig.modulate = Color(0.6, 1.25, 1.25)
	Fx.ring(global_position, Globals.CYAN, 14, 5, 0.25)

func _process(delta):
	left -= delta
	rig.alpha = 0.55 + 0.1 * sin(left * 12.0)
	if left < 0.6 and int(left * 14.0) % 2 == 0:
		rig.alpha = 0.2
	rig.tick(delta)
	update()
	if left <= 0.0:
		end()

func end():
	if Globals.decoy == self:
		Globals.decoy = null
	if is_queued_for_deletion():
		return
	Fx.puff(global_position, Globals.CYAN, 12, 0.15)
	if bang:
		Fx.ring(global_position, Globals.GOLD, 8, BLAST_R, 0.3)
		Sfx.play_at("kill_drone", global_position, 1.1, 0.1)
		for enemy in get_tree().get_nodes_in_group("enemy"):
			if is_instance_valid(enemy) and not enemy.dead and enemy.global_position.distance_to(global_position) < BLAST_R:
				enemy.knock(global_position.direction_to(enemy.global_position))
				enemy.hp -= 20
	queue_free()

func _draw():
	draw_arc(Vector2(0, 2), 12.0, 0, TAU, 28, Color(0.24, 0.94, 0.88, 0.5), 1.0, true)
