extends Node

# Player options, kept apart from the score file. Volumes run 0..10.

signal changed()

const PATH = "user://settings.cfg"
const MAX_VOL = 10

var music = MAX_VOL
var sound = MAX_VOL
var shake = true

func _ready():
	var cfg = ConfigFile.new()
	if cfg.load(PATH) == OK:
		music = int(clamp(cfg.get_value("audio", "music", MAX_VOL), 0, MAX_VOL))
		sound = int(clamp(cfg.get_value("audio", "sound", MAX_VOL), 0, MAX_VOL))
		shake = bool(cfg.get_value("video", "shake", true))

func save():
	var cfg = ConfigFile.new()
	cfg.set_value("audio", "music", music)
	cfg.set_value("audio", "sound", sound)
	cfg.set_value("video", "shake", shake)
	cfg.save(PATH)
	emit_signal("changed")
