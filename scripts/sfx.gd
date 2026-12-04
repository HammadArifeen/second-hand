extends Node

const NAMES = ["combo", "cover_hit", "death", "hazard", "hit_enemy", "hurt", "kill_drone", "kill_guard", 
	"pickup", "pickup_spawn", "return", "rewind", "shot_drone", "shot_pistol", "shot_shotgun", "shot_sniper", 
	"slow_end", "slow_start", "sniper_charge", "spawn", "tag", "tick", "ui_move", "ui_select", "upgrade_open"]

# Per-sound mix trim in dB, balanced from the measured loudness of each file.
const TRIM = {"hazard": - 8.0, "kill_guard": - 5.0, "hurt": - 3.0, "hit_enemy": - 7.0, "shot_pistol": - 9.0, 
	"shot_shotgun": - 8.0, "shot_drone": - 10.0, "shot_sniper": - 5.0, "sniper_charge": - 12.0, "kill_drone": - 5.0, 
	"return": 4.0, "slow_end": 4.0, "slow_start": - 2.0, "tag": - 3.0, "cover_hit": - 4.0, "spawn": - 8.0, 
	"death": - 2.0, "combo": - 4.0, "pickup": - 4.0, "pickup_spawn": - 8.0, "rewind": - 6.0, "upgrade_open": - 3.0, 
	"ui_select": 0.0, "ui_move": 0.0, "tick": - 2.0}

const POOL_SIZE = 16
const MUSIC_DB = - 9.0

var streams = {}
var pool = []
var next = 0
var last_played = {}
var music: AudioStreamPlayer
var lowpass: AudioEffectLowPassFilter
var slow = false
var slow_amount = 0.0
var music_bus = 0

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	AudioServer.add_bus()
	music_bus = AudioServer.bus_count - 1
	AudioServer.set_bus_name(music_bus, "Music")
	AudioServer.set_bus_send(music_bus, "Master")
	lowpass = AudioEffectLowPassFilter.new()
	lowpass.cutoff_hz = 20000
	AudioServer.add_bus_effect(music_bus, lowpass)
	for n in NAMES:
		streams[n] = load("res://assets/sfx/" + n + ".wav")
	for _i in range(POOL_SIZE):
		var p = AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	music = AudioStreamPlayer.new()
	music.stream = load("res://assets/music/music_loop.ogg")
	music.bus = "Music"
	music.volume_db = MUSIC_DB
	add_child(music)
	music.play()
	Signals.connect("slowdown_started", self, "set_slow", [true])
	Signals.connect("slowdown_over", self, "set_slow", [false])
	Signals.connect("game_over", self, "set_slow", [false])

func set_slow(on):
	slow = on

func _process(delta):
	var target = 1.0 if slow else 0.0
	slow_amount = move_toward(slow_amount, target, Globals.real(delta) * 4.0)
	music.pitch_scale = lerp(1.0, 0.62, slow_amount)
	lowpass.cutoff_hz = lerp(20000.0, 700.0, pow(slow_amount, 0.35))

# gap: minimum milliseconds between two plays of the same sound.
func play(name, pitch = 1.0, jitter = 0.0, db = 0.0, gap = 30):
	if not streams.has(name):
		return
	var now = OS.get_ticks_msec()
	if now - last_played.get(name, - 1000) < gap:
		return
	last_played[name] = now
	var p = pool[next]
	next = (next + 1) % POOL_SIZE
	p.stream = streams[name]
	p.pitch_scale = max(0.1, pitch + Globals.rng.randf_range( - jitter, jitter))
	p.volume_db = TRIM.get(name, 0.0) + db
	p.play()
