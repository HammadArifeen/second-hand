extends Node

# Online leaderboard, stored in Firestore (project second-hand-board) through its REST API.
# There is an all-time board and one board per week; weeks start Monday 00:00 UTC.
# Each install keeps one entry per board, keyed by a random id. The server's rules only let a
# score go up and never allow deletes (see tools/firestore.rules).

signal changed()

const DOCS = "projects/second-hand-board/databases/(default)/documents/"
const BASE = "https://firestore.googleapis.com/v1/" + DOCS
const COMMIT = "https://firestore.googleapis.com/v1/projects/second-hand-board/databases/(default)/documents:commit"
const MAX_SCORE = 999 # the server rejects anything higher
const SAVE_PATH = "user://board.cfg"
const FETCH = 50
const WEEK = 604800
const MONDAY = 345600 # the first Monday after the Unix epoch
const NAME_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .-"
const MAX_NAME = 10

var player_name = ""
var id = ""
var sent = {} # board -> best score this install has sent there

var week = [] # [{name, score, me}] best first
var alltime = []
var week_rank = 0 # this install's place on the board, 0 = not in the fetched entries
var all_rank = 0
var status = "loading" # loading, ok, offline

var pending = 0

func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS
	load_cfg()
	refresh()

# ---------------------------------------------------------------- time
func week_key():
	if test_boards():
		return "w9998"
	return "w%d" % int((OS.get_unix_time() - MONDAY) / WEEK)

func all_key():
	return "w9997" if test_boards() else "alltime"

# debug runs can point at two throwaway boards so tests never touch the real ones
func test_boards():
	return OS.is_debug_build() and OS.get_environment("SH_BOARD_TEST") != ""

func reset_text():
	var left = WEEK - int(OS.get_unix_time() - MONDAY) % WEEK
	var d = left / 86400
	var h = (left % 86400) / 3600
	if d > 0:
		return "RESETS IN %dD %dH" % [d, h]
	return "RESETS IN %dH %dM" % [h, (left % 3600) / 60]

# ---------------------------------------------------------------- local save
func save_path():
	return "user://board_test.cfg" if test_boards() else SAVE_PATH

func load_cfg():
	var cfg = ConfigFile.new()
	cfg.load(save_path())
	id = str(cfg.get_value("player", "id", ""))
	player_name = clean_name(cfg.get_value("player", "name", ""))
	var saved = cfg.get_value("player", "sent", {})
	sent = {}
	for k in [week_key(), all_key()]:
		if typeof(saved) == TYPE_DICTIONARY and saved.has(k):
			sent[k] = int(saved[k])
	if id.length() != 16:
		var rng = RandomNumberGenerator.new()
		rng.randomize()
		id = ""
		for _i in range(16):
			id += "0123456789abcdef"[rng.randi() % 16]
		save_cfg()

func save_cfg():
	var cfg = ConfigFile.new()
	cfg.set_value("player", "id", id)
	cfg.set_value("player", "name", player_name)
	cfg.set_value("player", "sent", sent)
	cfg.save(save_path())

static func clean_name(raw):
	var out = ""
	for ch in str(raw).to_upper():
		if NAME_CHARS.find(ch) >= 0 and out.length() < MAX_NAME:
			out += ch
	return out.strip_edges()

func set_player_name(raw):
	var n = clean_name(raw)
	if n == "" or n == player_name:
		return
	player_name = n
	save_cfg()
	# put the new name on boards this install is already on (an equal score is allowed through)
	for board in sent.keys():
		send(board, sent[board])
	if pending == 0:
		refresh()

# ---------------------------------------------------------------- server
func submit(score):
	if player_name != "" and score > 0:
		for board in [week_key(), all_key()]:
			if score > sent.get(board, 0):
				send(board, score)
	if pending == 0:
		refresh()

# Writes go through commit so the server stamps its own clock into t; the rules use it to
# refuse a second write to the same entry within 30 seconds.
func send(board, score):
	score = min(int(score), MAX_SCORE)
	var body = {"writes": [{
		"update": {
			"name": DOCS + board + "/" + id,
			"fields": {
				"name": {"stringValue": player_name},
				"score": {"integerValue": str(score)},
			},
		},
		"updateTransforms": [{"fieldPath": "t", "setToServerValue": "REQUEST_TIME"}],
	}]}
	call_request(COMMIT, HTTPClient.METHOD_POST, to_json(body), ["send", board, score])

func refresh():
	call_request(BASE + week_key() + "?orderBy=score%20desc&pageSize=" + str(FETCH), HTTPClient.METHOD_GET, "", ["list", "week", 0])
	call_request(BASE + all_key() + "?orderBy=score%20desc&pageSize=" + str(FETCH), HTTPClient.METHOD_GET, "", ["list", "alltime", 0])

func call_request(url, method, body, what):
	var req = HTTPRequest.new()
	req.timeout = 12
	add_child(req)
	req.connect("request_completed", self, "on_done", [req, what])
	var headers = ["Content-Type: application/json"]
	if req.request(url, headers, true, method, body) != OK:
		req.queue_free()
		on_failed()
		return
	pending += 1

func on_failed():
	if status != "ok":
		status = "offline"
		emit_signal("changed")

func on_done(result, code, _headers, body, req, what):
	req.queue_free()
	pending -= 1
	var ok = result == HTTPRequest.RESULT_SUCCESS and code == 200
	if what[0] == "send":
		if ok:
			sent[what[1]] = max(sent.get(what[1], 0), what[2])
			save_cfg()
		if pending == 0:
			refresh()
		return
	if not ok:
		on_failed()
		return
	var parsed = JSON.parse(body.get_string_from_utf8())
	var docs = []
	if parsed.error == OK and typeof(parsed.result) == TYPE_DICTIONARY:
		docs = parsed.result.get("documents", [])
	var rows = []
	var rank = 0
	for doc in docs:
		var f = doc.get("fields", {})
		var doc_id = str(doc.get("name", "")).get_file()
		var row = {
			"name": str(f.get("name", {}).get("stringValue", "?")),
			"score": int(f.get("score", {}).get("integerValue", "0")),
			"me": doc_id == id,
		}
		rows.append(row)
		if row["me"]:
			rank = len(rows)
	if what[1] == "week":
		week = rows
		week_rank = rank
	else:
		alltime = rows
		all_rank = rank
	status = "ok"
	emit_signal("changed")

static func ordinal(n):
	var suffix = "TH"
	if n % 100 < 11 or n % 100 > 13:
		suffix = ["TH", "ST", "ND", "RD", "TH", "TH", "TH", "TH", "TH", "TH"][n % 10]
	return str(n) + suffix
