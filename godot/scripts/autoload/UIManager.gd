extends CanvasLayer

const CUTSCENE_PLAYER_PATH := "res://scenes/cutscenes/cutscene_player.tscn"

@onready var fade_rect: ColorRect = $FadeRect
@onready var hud_panel: Control = $HUDPanel
@onready var pause_menu: Control = get_node_or_null("PauseMenu")

var _cutscene_overlay: CanvasLayer = null
var _travel_curtain_layer: CanvasLayer = null
var _travel_curtain_rect: ColorRect = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if fade_rect:
		fade_rect.modulate.a = 0.0
	if hud_panel:
		hud_panel.hide()

func show_hud(_show: bool) -> void:
	if hud_panel:
		hud_panel.hide()

func get_dialogue_box() -> CanvasLayer:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	var matches := scene.find_children("DialogueBox", "CanvasLayer", true, false)
	if matches.is_empty():
		return null
	return matches[0] as CanvasLayer

func say(speaker: String, lines: Array) -> bool:
	var box := get_dialogue_box()
	if box == null or not box.has_method("start_dialogue"):
		push_warning("DialogueBox tidak ditemukan di scene aktif.")
		return false
	box.start_dialogue(speaker, lines)
	return true

func play_fade_transition(fade_out: bool, duration: float = 0.5) -> void:
	if fade_rect == null:
		return
	var tween := create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0 if fade_out else 0.0, duration)
	await tween.finished

func fade_in(duration: float = 0.5) -> void:
	if fade_rect == null:
		set_travel_blackout(false)
		return
	fade_rect.modulate.a = 1.0
	set_travel_blackout(false)
	await play_fade_transition(false, duration)

func reset_fade() -> void:
	if fade_rect:
		fade_rect.modulate.a = 0.0
	set_travel_blackout(false)

func _ensure_travel_curtain() -> void:
	if _travel_curtain_layer and is_instance_valid(_travel_curtain_layer):
		return
	_travel_curtain_layer = CanvasLayer.new()
	_travel_curtain_layer.name = "TravelCurtain"
	_travel_curtain_layer.layer = 50
	_travel_curtain_layer.visible = false
	_travel_curtain_rect = ColorRect.new()
	_travel_curtain_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_travel_curtain_rect.color = Color(0, 0, 0, 1)
	_travel_curtain_rect.modulate.a = 0.0
	_travel_curtain_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_travel_curtain_layer.add_child(_travel_curtain_rect)
	add_child(_travel_curtain_layer)

func set_travel_blackout(active: bool, fade_duration: float = 0.0) -> void:
	if active:
		_ensure_travel_curtain()
		_travel_curtain_layer.visible = true
		if fade_duration > 0.0:
			var tween := create_tween()
			tween.tween_property(_travel_curtain_rect, "modulate:a", 1.0, fade_duration)
			await tween.finished
		else:
			_travel_curtain_rect.modulate.a = 1.0
	else:
		if _travel_curtain_layer == null or not is_instance_valid(_travel_curtain_layer):
			return
		if fade_duration > 0.0 and _travel_curtain_layer.visible:
			var tween := create_tween()
			tween.tween_property(_travel_curtain_rect, "modulate:a", 0.0, fade_duration)
			await tween.finished
		if is_instance_valid(_travel_curtain_rect):
			_travel_curtain_rect.modulate.a = 0.0
		if is_instance_valid(_travel_curtain_layer):
			_travel_curtain_layer.visible = false

func say_over_black(speaker: String, lines: Array) -> void:
	await set_travel_blackout(true, 0.12)
	var box := get_dialogue_box()
	if box == null or not box.has_method("start_dialogue"):
		return
	var prev_layer: int = box.layer
	box.layer = 60
	box.start_dialogue(speaker, lines)
	if box.get("is_active") == true:
		await box.dialogue_ended
	if is_instance_valid(box):
		box.layer = prev_layer

func is_cutscene_overlay_active() -> bool:
	return _cutscene_overlay != null and is_instance_valid(_cutscene_overlay)

func is_modal_overlay_open() -> bool:
	var tree := get_tree()
	if tree == null:
		return false
	for m in tree.get_nodes_in_group("modal_overlay"):
		if m.get("_open") == true:
			return true
	return false

func play_overlay_cutscene(cutscene_id_arg: String) -> void:
	if is_cutscene_overlay_active():
		return
	var packed: PackedScene = load(CUTSCENE_PLAYER_PATH)
	if packed == null:
		push_error("Cutscene scene not found: " + CUTSCENE_PLAYER_PATH)
		return
	var parent_node: Node = get_tree().current_scene
	if parent_node == null:
		parent_node = get_tree().root

	await play_fade_transition(true, 0.35)
	var overlay := CanvasLayer.new()
	overlay.name = "CutsceneOverlay"
	overlay.layer = 80
	var cutscene: Control = packed.instantiate() as Control
	cutscene.set("cutscene_id", cutscene_id_arg)
	cutscene.set("overlay_mode", true)
	overlay.add_child(cutscene)
	_cutscene_overlay = overlay
	parent_node.add_child(overlay)

	await play_fade_transition(false, 0.35)
	if is_instance_valid(cutscene):
		await cutscene.cutscene_finished

	await play_fade_transition(true, 0.35)
	if is_instance_valid(overlay):
		overlay.queue_free()
	if _cutscene_overlay == overlay:
		_cutscene_overlay = null
	await play_fade_transition(false, 0.35)

func toggle_mind_vault() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var vault := scene.get_node_or_null("MindVaultUI")
	if vault == null:
		return
	if vault.visible and vault.has_method("hide_vault"):
		vault.hide_vault()
	elif vault.has_method("show_and_refresh"):
		vault.show_and_refresh()
	else:
		vault.visible = not vault.visible

func open_pause_menu() -> void:
	if pause_menu and not pause_menu.visible:
		pause_menu.open_pause_menu()

func close_pause_menu() -> void:
	if pause_menu and pause_menu.visible:
		pause_menu.resume_game()

func is_paused() -> bool:
	return pause_menu != null and pause_menu.visible

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.is_pressed() and not event.is_echo() and event.keycode == KEY_P):
		_handle_pause_key()

func _handle_pause_key() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return

	var scene_name := scene.name.to_lower()
	# Jangan memunculkan pause menu jika sedang di Main Menu atau Save Select
	if scene_name.contains("mainmenu") or scene_name.contains("main_menu") or scene_name.contains("saveselect") or scene_name.contains("save_select"):
		return

	if pause_menu:
		if pause_menu.visible:
			pause_menu.resume_game()
			get_viewport().set_input_as_handled()
		else:
			# Cek apakah ada overlay modal aktif (Notebook, Item Combiner, DialogueBox, atau Puzzle)
			if _is_any_overlay_open():
				return
			pause_menu.open_pause_menu()
			get_viewport().set_input_as_handled()

func _is_any_overlay_open() -> bool:
	if is_cutscene_overlay_active():
		return true
	var scene := get_tree().current_scene
	if scene == null:
		return false
	# Dialogue box
	for b in scene.find_children("DialogueBox", "CanvasLayer", true, false):
		if b.get("is_active") == true:
			return true
	# Notebook
	for n in scene.find_children("DetectiveNotebook", "CanvasLayer", true, false):
		if n.visible:
			return true
	# Combiner
	for c in scene.find_children("ItemCombiner", "CanvasLayer", true, false):
		if c.visible:
			return true
	# Ending terminal
	for t in scene.find_children("EndingTerminal", "Area2D", true, false):
		if t.get("_open") == true:
			return true
	# Affine puzzle
	for a in scene.find_children("AffinePuzzle", "Area2D", true, false):
		if a.get("_open") == true:
			return true
	# Generic modal overlays (e.g. DialLockUI)
	if is_modal_overlay_open():
		return true
	return false
