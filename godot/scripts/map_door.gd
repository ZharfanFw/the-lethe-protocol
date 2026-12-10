class_name MapDoor
extends Area2D

signal door_entered(target_map: String, spawn_position: Vector2)
signal door_interacted

@export var target_map: String = ""
@export var spawn_position: Vector2 = Vector2.ZERO

var player_in_zone: bool = false
var _prompt: Label

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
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
	if not player_in_zone:
		return
	if event.is_action_pressed("interact") or (event is InputEventKey and event.is_pressed() and not event.is_echo() and event.keycode == KEY_E):
		get_viewport().set_input_as_handled()
		interact()

func interact() -> void:
	if _prompt:
		_prompt.visible = false
	if not target_map.is_empty():
		door_entered.emit(target_map, spawn_position)
	else:
		AudioManager.play_sfx(AudioManager.SFX_DOOR)
		door_interacted.emit()
