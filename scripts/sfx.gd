extends Node

const NAMES = ["combo", "cover_hit", "death", "hazard", "hit_enemy", "hurt", "kill_drone", "kill_guard", 
	"pickup", "pickup_spawn", "return", "rewind", "shot_drone", "shot_pistol", "shot_shotgun", "shot_sniper", 
	"slow_end", "slow_start", "sniper_charge", "spawn", "tag", "tick", "ui_move", "ui_select", "upgrade_open", 
	"graze", "heartbeat", "block", "boss_intro", 
	"blink", "steal", "recall", "unlock", "laser", "bell", "bounce", 
	"build", "deal", "smash", "contract", "paid", "freeze", 
	"coin", "shop", "note", "cuckoo", "whirl", "pop"]

# Per-sound mix trim in dB, balanced from the measured loudness of each file.
const TRIM = {"hazard": - 8.0, "kill_guard": - 5.0, "hurt": - 3.0, "hit_enemy": - 7.0, "shot_pistol": - 9.0, 
	"shot_shotgun": - 8.0, "shot_drone": - 10.0, "shot_sniper": - 5.0, "sniper_charge": - 12.0, "kill_drone": - 5.0, 
	"return": 4.0, "slow_end": 4.0, "slow_start": - 2.0, "tag": - 3.0, "cover_hit": - 4.0, "spawn": - 8.0, 
	"death": - 2.0, "combo": - 4.0, "pickup": - 4.0, "pickup_spawn": - 8.0, "rewind": - 6.0, "upgrade_open": - 3.0, 
	"ui_select": 0.0, "ui_move": 0.0, "tick": - 2.0, 
	"graze": - 9.0, "heartbeat": - 5.0, "block": - 7.0, "boss_intro": - 3.0, 
	"blink": - 8.0, "steal": - 5.0, "recall": - 3.0, "unlock": - 4.0, "laser": - 8.0, "bell": - 7.0, "bounce": - 10.0, 
	"build": - 6.0, "deal": - 8.0, "smash": - 5.0, "contract": - 5.0, "paid": - 4.0, "freeze": - 5.0, 
	"coin": - 6.0, "shop": - 3.0, "note": - 9.0, "cuckoo": - 7.0, "whirl": - 7.0, "pop": - 5.0}

const POOL_SIZE = 16
const MUSIC_DB = - 9.0
const SILENT = - 60.0
const AMB_DB = - 7.0 # room tone; the files are already quiet

# Extra music layers, the same length as the main loop and always playing in step with it.
const LAYERS = {
	"drive": "res://assets/music/music_drive.ogg", 
	"boss": "res://assets/music/music_boss.ogg", 
}
const SPREAD = 0.55 # how far positioned sounds move to the sides, 0..1
const PAN_DB = 5.0 # a positioned sound in the middle is 6 dB quieter per ear than a plain one

var streams = {}
var pool = []
var pool_2d = []
var next = 0
var next_2d = 0
var last_played = {}
var music: AudioStreamPlayer
var layers = {}
var layer_vol = {}
var duck = 0.0
var room: AudioStreamPlayer # room tone of the current location
var room_key = ""
var room_vol = 0.0
var lowpass: AudioEffectLowPassFilter
var slow = false
var slow_amount = 0.0
var music_bus = 0
var sfx_bus = 0

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	AudioServer.add_bus()
	music_bus = AudioServer.bus_count - 1
	AudioServer.set_bus_name(music_bus, "Music")
	AudioServer.set_bus_send(music_bus, "Master")
	AudioServer.add_bus()
	sfx_bus = AudioServer.bus_count - 1
	AudioServer.set_bus_name(sfx_bus, "Sfx")
	AudioServer.set_bus_send(sfx_bus, "Master")
	lowpass = AudioEffectLowPassFilter.new()
	lowpass.cutoff_hz = 20000
	AudioServer.add_bus_effect(music_bus, lowpass)
	for n in NAMES:
		streams[n] = load("res://assets/sfx/" + n + ".wav")
	for _i in range(POOL_SIZE):
		var p = AudioStreamPlayer.new()
		p.bus = "Sfx"
		add_child(p)
		pool.append(p)
		var q = AudioStreamPlayer2D.new()
		q.bus = "Sfx"
		q.max_distance = 4000
		add_child(q)
		pool_2d.append(q)
	music = AudioStreamPlayer.new()
	music.stream = load("res://assets/music/music_loop.ogg")
	music.bus = "Music"
	music.volume_db = MUSIC_DB
	add_child(music)
	for n in LAYERS:
		var p = AudioStreamPlayer.new()
		p.stream = load(LAYERS[n])
		p.bus = "Music"
		p.volume_db = SILENT
		add_child(p)
		layers[n] = p
		layer_vol[n] = 0.0
	# start them inside one audio lock so they begin on the same mix step and never drift apart
	AudioServer.lock()
	music.play()
	for n in layers:
		layers[n].play()
	AudioServer.unlock()
	room = AudioStreamPlayer.new()
	room.bus = "Sfx"
	room.volume_db = SILENT
	add_child(room)
	Settings.connect("changed", self, "apply_volumes")
	apply_volumes()
	Signals.connect("slowdown_started", self, "set_slow", [true])
	Signals.connect("slowdown_over", self, "set_slow", [false])
	Signals.connect("game_over", self, "set_slow", [false])

func apply_volumes():
	set_bus(music_bus, Settings.music)
	set_bus(sfx_bus, Settings.sound)

func set_bus(bus, value):
	AudioServer.set_bus_mute(bus, value <= 0)
	AudioServer.set_bus_volume_db(bus, linear2db(max(0.001, pow(float(value) / Settings.MAX_VOL, 1.5))))

func set_slow(on):
	slow = on

func _process(delta):
	var target = 1.0 if slow else 0.0
	slow_amount = move_toward(slow_amount, target, Globals.real(delta) * 4.0)
	var world = Globals.world
	var playing = world and is_instance_valid(world) and not world.dead
	var rdelta = Globals.real(delta)
	
	# the drums build with the kill count, and the boss brings its own layer
	var want = {"drive": 0.0, "boss": 0.0}
	if playing:
		want["boss"] = 1.0 if world.boss_alive else 0.0
		want["drive"] = clamp((Globals.heat() - 5) / 25.0, 0.0, 1.0)
	# between runs, and while a menu is open, the music steps back
	var quiet = get_tree().paused or (world and is_instance_valid(world) and world.dead and not world.first_run)
	duck = move_toward(duck, 1.0 if quiet else 0.0, rdelta * 2.0)
	
	var pitch = lerp(1.0, 0.62, slow_amount)
	music.pitch_scale = pitch
	music.volume_db = MUSIC_DB - 5.0 * duck
	for n in layers:
		layer_vol[n] = move_toward(layer_vol[n], want[n], rdelta * 0.7)
		layers[n].pitch_scale = pitch
		layers[n].volume_db = max(SILENT, MUSIC_DB - 5.0 * duck + linear2db(max(0.0001, layer_vol[n])))
	room_tone(rdelta, pitch)
	lowpass.cutoff_hz = lerp(20000.0, 700.0, pow(max(slow_amount, duck * 0.12), 0.35))

# Fades out the old location's room tone before starting the new one's.
func room_tone(rdelta, pitch):
	var want = Globals.env["key"] if Globals.env else ""
	room_vol = move_toward(room_vol, 1.0 if want == room_key else 0.0, rdelta * 1.8)
	if want != room_key and room_vol <= 0.0:
		room_key = want
		room.stream = load("res://assets/music/amb_" + want + ".ogg")
		room.play(Globals.rng.randf_range(0.0, 8.0))
	room.pitch_scale = pitch
	room.volume_db = max(SILENT, AMB_DB - 5.0 * duck + linear2db(max(0.0001, room_vol)))

# gap: minimum milliseconds between two plays of the same sound.
func play(name, pitch = 1.0, jitter = 0.0, db = 0.0, gap = 30):
	if can_play(name, gap):
		start(pool[next], name, pitch, jitter, db)
		next = (next + 1) % POOL_SIZE

# The same, heard from where it happens on screen.
func play_at(name, gpos, pitch = 1.0, jitter = 0.0, db = 0.0, gap = 30):
	if can_play(name, gap):
		var p = pool_2d[next_2d]
		var mid = Globals.window_size / 2
		p.global_position = mid + (gpos - mid) * SPREAD
		start(p, name, pitch, jitter, db + PAN_DB)
		next_2d = (next_2d + 1) % POOL_SIZE

func can_play(name, gap):
	if not streams.has(name):
		return false
	var now = OS.get_ticks_msec()
	if now - last_played.get(name, - 1000) < gap:
		return false
	last_played[name] = now
	return true

func start(p, name, pitch, jitter, db):
	p.stream = streams[name]
	p.pitch_scale = max(0.1, pitch + Globals.rng.randf_range( - jitter, jitter))
	p.volume_db = TRIM.get(name, 0.0) + db
	p.play()
