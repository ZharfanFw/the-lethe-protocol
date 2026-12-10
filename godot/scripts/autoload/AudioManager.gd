extends Node

const BGM_MAIN_MENU := "res://assets/audio/bgm/bgm_main_menu.ogg"
const BGM_CHAPTER1_2 := "res://assets/audio/bgm/bgm_chapter1_2.ogg"
const BGM_INVESTIGATION := "res://assets/audio/bgm/bgm_investigation.ogg"
const BGM_TENSION := "res://assets/audio/bgm/bgm_tension.ogg"
const BGM_ENDING := "res://assets/audio/bgm/bgm_ending.ogg"

const SFX_UI_CLICK := "res://assets/audio/sfx/sfx_ui_click.ogg"
const SFX_EVIDENCE_GET := "res://assets/audio/sfx/sfx_evidence_get.ogg"
const SFX_NOTEBOOK_OPEN := "res://assets/audio/sfx/sfx_notebook_open.ogg"
const SFX_NOTEBOOK_CLOSE := "res://assets/audio/sfx/sfx_notebook_close.ogg"
const SFX_COMBINER_OPEN := "res://assets/audio/sfx/sfx_combiner_open.ogg"
const SFX_COMBINER_CLOSE := "res://assets/audio/sfx/sfx_combiner_close.ogg"
const SFX_COMBINE_SUCCESS := "res://assets/audio/sfx/sfx_combine_success.ogg"
const SFX_COMBINE_FAIL := "res://assets/audio/sfx/sfx_combine_fail.ogg"
const SFX_DOOR := "res://assets/audio/sfx/sfx_door.ogg"
const SFX_SCAN := "res://assets/audio/sfx/sfx_scan.ogg"
const SFX_TEXT_BLIP := "res://assets/audio/sfx/sfx_text_blip.ogg"
const SFX_WALK := "res://assets/audio/sfx/sfx_walk.ogg"

const SFX_POOL_SIZE := 4

var _bgm_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _current_bgm_path: String = ""
var _stream_cache: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "BGM"
	add_child(_bgm_player)

	for _i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_sfx_players.append(player)

func _load_stream(path: String) -> AudioStream:
	if path.is_empty():
		return null
	if _stream_cache.has(path):
		return _stream_cache[path] as AudioStream
	if not ResourceLoader.exists(path):
		return null
	var stream := load(path) as AudioStream
	if stream:
		_stream_cache[path] = stream
	return stream

func play_bgm(path: String) -> void:
	if path.is_empty() or path == _current_bgm_path:
		return
	var stream := _load_stream(path)
	if stream:
		if stream is AudioStreamOggVorbis:
			stream.loop = true
		_current_bgm_path = path
		_bgm_player.stream = stream
		if DisplayServer.get_name() != "headless":
			_bgm_player.play()

func stop_bgm() -> void:
	_current_bgm_path = ""
	_bgm_player.stop()

func play_sfx(path: String) -> void:
	if _sfx_players.is_empty():
		return
	var stream := _load_stream(path)
	if stream:
		var player := _sfx_players[_sfx_cursor]
		_sfx_cursor = (_sfx_cursor + 1) % _sfx_players.size()
		player.stream = stream
		if DisplayServer.get_name() != "headless":
			player.play()

func play_ui_click() -> void:
	play_sfx(SFX_UI_CLICK)

func _exit_tree() -> void:
	stop_bgm()
	if _bgm_player:
		_bgm_player.stream = null
	for p in _sfx_players:
		if p:
			p.stop()
			p.stream = null
	_stream_cache.clear()
