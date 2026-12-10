class_name ExitTrigger
extends Area2D

signal transition_requested(target_chapter: int)

@export var target_next_chapter: int = 2
@export var required_flags: Array[String] = []
@export var prompt_message: String = "[E] Lanjut ke chapter berikutnya"
@export var skip_cutscene: bool = false
@export var cutscene_id: String = ""
@export var travel_speaker: String = "Arthur Vance"
@export var travel_lines: Array[String] = []

var player_in_zone: bool = false
var transitioning: bool = false
var _prompt: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_prompt()

func _build_prompt() -> void:
	_prompt = UIManager.create_keycap_prompt(self)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player_in_zone = true
	if _prompt:
		_prompt.visible = true

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player_in_zone = false
	if _prompt:
		_prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_zone or transitioning:
		return
	if event.is_action_pressed("interact") or (event is InputEventKey and event.is_pressed() and not event.is_echo() and event.keycode == KEY_E):
		get_viewport().set_input_as_handled()
		try_transition()

func try_transition() -> void:
	if transitioning:
		return
	var missing: Array[String] = []
	for flag in required_flags:
		if not GameManager.has_flag(flag):
			missing.append(flag)
	if not missing.is_empty():
		var needs_combine := false
		var missing_other := false
		for flag in missing:
			if flag.ends_with("_combined"):
				needs_combine = true
			else:
				missing_other = true
		if needs_combine and not missing_other:
			UIManager.say("Arthur Vance", ["Aku belum bisa keluar dari area ini. Masih ada penemuan kunci yang perlu kugabungkan di Analisis Sintesis [C]."])
		else:
			UIManager.say("Arthur Vance", ["Saya belum bisa meninggalkan area ini. Masih ada petunjuk kunci yang harus diselesaikan."])
		return

	transitioning = true
	AudioManager.play_sfx(AudioManager.SFX_DOOR)
	if _prompt:
		_prompt.visible = false
	var player_node := get_tree().get_first_node_in_group("player")
	if player_node:
		player_node.set("can_move", false)
	GameManager.set_flag("chapter_%d_completed" % (target_next_chapter - 1), true)
	transition_requested.emit(target_next_chapter)
	await UIManager.set_travel_blackout(true, 0.12)
	if not travel_lines.is_empty():
		await UIManager.say_over_black(travel_speaker, travel_lines)
	await UIManager.play_fade_transition(true, 0.25)
	GameManager.advance_to_chapter(target_next_chapter, true, skip_cutscene, cutscene_id)
