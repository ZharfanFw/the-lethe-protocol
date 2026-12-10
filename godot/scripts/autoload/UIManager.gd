extends CanvasLayer

const CUTSCENE_PLAYER_PATH := "res://scenes/cutscenes/cutscene_player.tscn"

@onready var fade_rect: ColorRect = $FadeRect
@onready var hud_panel: Control = $HUDPanel
@onready var pause_menu: Control = get_node_or_null("PauseMenu")

var _cutscene_overlay: CanvasLayer = null
var _travel_curtain_layer: CanvasLayer = null
var _travel_curtain_rect: ColorRect = null
var _glitch_rect: ColorRect = null
var _glitch_mat: ShaderMaterial = null
var _glitch_tween: Tween = null
var _fade_tween: Tween = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if fade_rect:
		fade_rect.modulate.a = 0.0
	if hud_panel:
		hud_panel.hide()
	_setup_memory_glitch_overlay()
	if GameManager and GameManager.has_signal("memory_flashback") and not GameManager.memory_flashback.is_connected(_on_memory_flashback):
		GameManager.memory_flashback.connect(_on_memory_flashback)

func _setup_memory_glitch_overlay() -> void:
	if _glitch_rect != null:
		return
	var shader_path := "res://assets/shaders/memory_glitch.gdshader"
	if not ResourceLoader.exists(shader_path):
		return
	var shader := load(shader_path) as Shader
	if shader == null:
		return
	_glitch_mat = ShaderMaterial.new()
	_glitch_mat.shader = shader
	_glitch_mat.set_shader_parameter("glitch_strength", 0.0)
	_glitch_rect = ColorRect.new()
	_glitch_rect.name = "MemoryGlitchOverlay"
	_glitch_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glitch_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glitch_rect.material = _glitch_mat
	_glitch_rect.visible = false
	add_child(_glitch_rect)

func _on_memory_flashback(amount: int) -> void:
	var intensity := clampf(0.45 + float(amount) * 0.04, 0.5, 0.95)
	trigger_memory_glitch(intensity, 0.55)

func trigger_memory_glitch(intensity: float = 0.8, duration: float = 0.55) -> void:
	if _glitch_rect == null or _glitch_mat == null or not is_inside_tree():
		return
	if _glitch_tween and _glitch_tween.is_valid():
		_glitch_tween.kill()
	_glitch_rect.visible = true
	_glitch_mat.set_shader_parameter("glitch_strength", intensity)
	_glitch_tween = create_tween()
	_glitch_tween.tween_method(
		func(val: float) -> void:
			if _glitch_mat:
				_glitch_mat.set_shader_parameter("glitch_strength", val),
		intensity,
		0.0,
		duration
	).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_glitch_tween.tween_callback(func() -> void:
		if _glitch_rect:
			_glitch_rect.visible = false
	)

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
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(fade_rect, "modulate:a", 1.0 if fade_out else 0.0, duration)
	await _fade_tween.finished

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
	# Generic modal overlays (e.g. DialLockUI)
	if is_modal_overlay_open():
		return true
	return false

func create_keycap_prompt(parent: Node, offset: Vector2 = Vector2(-8, -36)) -> Label:
	var prompt := Label.new()
	prompt.text = "E"
	prompt.position = offset
	prompt.size = Vector2(16, 16)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 9)
	prompt.add_theme_color_override("font_color", Color("#00f0ff"))
	prompt.add_theme_color_override("font_outline_color", Color(0.01, 0.04, 0.07, 0.95))
	prompt.add_theme_constant_override("outline_size", 2)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.12, 0.22, 0.92)
	style.set_border_width_all(1)
	style.border_color = Color("#00f0ff")
	style.set_corner_radius_all(3)
	style.shadow_color = Color(0.0, 0.94, 1.0, 0.35)
	style.shadow_size = 2
	prompt.add_theme_stylebox_override("normal", style)
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt.visible = false
	if parent:
		parent.add_child(prompt)
	return prompt

func style_menu_button(btn: Button, primary: bool = false, danger: bool = false, pad_x: float = 8.0, pad_y: float = 4.0) -> void:
	var bg_col: Color
	var border_col: Color
	var hover_bg: Color
	var hover_border: Color

	if danger:
		bg_col = Color(0.24, 0.06, 0.08, 0.85)
		border_col = Color(0.9, 0.3, 0.3, 0.7)
		hover_bg = Color(0.38, 0.10, 0.12, 0.98)
		hover_border = Color(1.0, 0.45, 0.45, 1.0)
		btn.add_theme_color_override("font_color", Color("#ff9999"))
		btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	elif primary:
		bg_col = Color(0.08, 0.51, 0.64, 0.95)
		border_col = Color(0, 0.94, 1, 0.8)
		hover_bg = Color(0.10, 0.60, 0.73, 1.0)
		hover_border = Color(0, 0.94, 1, 1.0)
		btn.add_theme_color_override("font_color", Color("#ffffff"))
		btn.add_theme_color_override("font_hover_color", Color("#e0ffff"))
	else:
		bg_col = Color(0.05, 0.22, 0.35, 0.7)
		border_col = Color(0.35, 0.78, 0.88, 0.55)
		hover_bg = Color(0.07, 0.32, 0.46, 0.9)
		hover_border = Color(0, 0.94, 1, 0.9)
		btn.add_theme_color_override("font_color", Color("#d5f4fb"))
		btn.add_theme_color_override("font_hover_color", Color("#ffffff"))

	var focus_sb := StyleBoxFlat.new()
	focus_sb.bg_color = Color(0, 0, 0, 0)
	focus_sb.set_border_width_all(2)
	focus_sb.border_color = Color(0, 0.94, 1, 1)
	focus_sb.set_corner_radius_all(3)

	btn.add_theme_stylebox_override("normal", _menu_box_style(bg_col, border_col, pad_x, pad_y))
	btn.add_theme_stylebox_override("hover", _menu_box_style(hover_bg, hover_border, pad_x, pad_y))
	btn.add_theme_stylebox_override("pressed", _menu_box_style(bg_col.darkened(0.2), hover_border, pad_x, pad_y))
	btn.add_theme_stylebox_override("focus", focus_sb)

func _menu_box_style(bg: Color, border: Color, pad_x: float, pad_y: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb

func _exit_tree() -> void:
	if _glitch_tween and _glitch_tween.is_valid():
		_glitch_tween.kill()
	_glitch_tween = null
	if _glitch_rect and is_instance_valid(_glitch_rect):
		_glitch_rect.material = null
	_glitch_mat = null
	_glitch_rect = null
	_cutscene_overlay = null
	_travel_curtain_layer = null
	_travel_curtain_rect = null
