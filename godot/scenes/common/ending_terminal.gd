class_name EndingTerminal
extends Area2D

@export var prompt_message: String = "[E] Aktifkan Transmisi Satelit"
@export var available_endings: Array[int] = [1, 2, 3, 5]

var player_in_zone: bool = false
var _open: bool = false
var _prompt: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_prompt()

func _build_prompt() -> void:
	_prompt = Label.new()
	_prompt.text = "E"
	_prompt.position = Vector2(-8, -36)
	_prompt.size = Vector2(16, 16)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt.add_theme_font_size_override("font_size", 9)
	_prompt.add_theme_color_override("font_color", Color("#00f0ff"))
	_prompt.add_theme_color_override("font_outline_color", Color(0.01, 0.04, 0.07, 0.95))
	_prompt.add_theme_constant_override("outline_size", 2)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.12, 0.22, 0.92)
	style.set_border_width_all(1)
	style.border_color = Color("#00f0ff")
	style.set_corner_radius_all(3)
	style.shadow_color = Color(0.0, 0.94, 1.0, 0.35)
	style.shadow_size = 2
	_prompt.add_theme_stylebox_override("normal", style)
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.visible = false
	add_child(_prompt)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player_in_zone = true
	if _prompt and not _open:
		_prompt.visible = true

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player_in_zone = false
	if _prompt:
		_prompt.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if _open or not player_in_zone:
		return
	var dlg: Variant = UIManager.get_dialogue_box()
	if dlg and dlg.is_active:
		return
	if event.is_action_pressed("interact") or (event is InputEventKey and event.is_pressed() and not event.is_echo() and event.keycode == KEY_E):
		get_viewport().set_input_as_handled()
		open_terminal()

func open_terminal() -> void:
	if _open:
		return
	_open = true
	if _prompt:
		_prompt.visible = false
	_set_player_movement(false)
	await UIManager.play_fade_transition(true, 0.5)
	GameManager.resolve_automatic_ending()

func close_terminal() -> void:
	_open = false
	_set_player_movement(true)
	if player_in_zone and _prompt:
		_prompt.visible = true

func _set_player_movement(can_move: bool) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.set("can_move", can_move)
