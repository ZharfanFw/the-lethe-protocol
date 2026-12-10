extends CanvasLayer

signal dialogue_started
signal dialogue_ended
signal dialogue_finished
signal choice_selected(choice_index: int, choice_text: String)

@onready var main_container: Control = $MainContainer if has_node("MainContainer") else get_node_or_null("VBoxContainer")
@onready var text_panel: Control = get_node_or_null("MainContainer/TextPanel") if has_node("MainContainer/TextPanel") else get_node_or_null("VBoxContainer/TextPanel")
@onready var name_box: Control = get_node_or_null("MainContainer/TextPanel/NameBox") if has_node("MainContainer/TextPanel/NameBox") else get_node_or_null("VBoxContainer/TextPanel/NameBox")
@onready var speaker_name: Label = get_node_or_null("MainContainer/TextPanel/NameBox/SpeakerName") if has_node("MainContainer/TextPanel/NameBox/SpeakerName") else get_node_or_null("VBoxContainer/TextPanel/NameBox/SpeakerName")
@onready var margin_container: MarginContainer = get_node_or_null("MainContainer/TextPanel/MarginContainer") if has_node("MainContainer/TextPanel/MarginContainer") else get_node_or_null("VBoxContainer/TextPanel/MarginContainer")
@onready var dialogue_text: RichTextLabel = get_node_or_null("MainContainer/TextPanel/MarginContainer/DialogueText") if has_node("MainContainer/TextPanel/MarginContainer/DialogueText") else get_node_or_null("VBoxContainer/TextPanel/MarginContainer/DialogueText")
@onready var next_indicator: TextureRect = get_node_or_null("MainContainer/TextPanel/NextIndicator") if has_node("MainContainer/TextPanel/NextIndicator") else get_node_or_null("VBoxContainer/TextPanel/NextIndicator")
@onready var choice_container: VBoxContainer = $ChoiceContainer

# Compatibility properties for legacy scripts if accessed
var portrait_section: Control = null
var portrait_frame: Control = null
var portrait_image: Control = null

@export var typing_speed: float = 0.025

# Cyberpunk UI Color Palette
const C_BG := Color(0.02, 0.08, 0.14, 0.96)
const C_PANEL_BORDER := Color(0.0, 0.94, 1.0, 0.85)
const C_NAME_BG := Color(0.04, 0.16, 0.28, 0.98)
const C_CYAN := Color("#00f0ff")
const C_TEAL := Color("#1693b8")
const C_CARD := Color(0.08, 0.36, 0.54, 0.78)
const C_TEXT := Color("#e8fcff")
const C_DIM := Color("#88d4e8")
const C_GREEN := Color("#00ff88")


var dialogue_queue: Array[Dictionary] = []
var current_active_line: Dictionary = {}
var is_active: bool = false
var is_typing: bool = false
var waiting_for_choice: bool = false
var _active_choices: Array = []
var typing_tween: Tween
var arrow_tween: Tween
var base_container_pos: Vector2
var ui_small: bool = false
var showing_cutscene_image: bool = false
var _typing_total_chars: int = 0
var _last_blip_step: int = -1
var _cutscene_overlay: Control = null
var _cutscene_texture_rect: TextureRect = null
var _cutscene_caption_label: Label = null

func _ready() -> void:
	add_to_group("dialogue_box")
	dialogue_started.connect(func():
		var p = get_tree().get_first_node_in_group("player")
		if p and "can_move" in p:
			p.can_move = false
	)
	dialogue_ended.connect(func():
		var p = get_tree().get_first_node_in_group("player")
		if p and "can_move" in p:
			p.can_move = true
	)

	_ensure_node_references()
	_setup_layout_with_original_assets()

	if main_container:
		main_container.visible = false
	if choice_container:
		choice_container.visible = false
	if next_indicator:
		next_indicator.visible = false

	if is_inside_tree() and get_tree():
		await get_tree().process_frame

func _process(_delta: float) -> void:
	if is_typing and visible and dialogue_text and _typing_total_chars > 0:
		var shown_chars: int = int(floor(dialogue_text.visible_ratio * float(_typing_total_chars)))
		var step: int = shown_chars / 2
		if step > _last_blip_step and shown_chars > 0:
			_last_blip_step = step
			var parsed := dialogue_text.get_parsed_text()
			if not parsed.is_empty():
				var ch := parsed.substr(clampi(shown_chars - 1, 0, parsed.length() - 1), 1)
				if not ch.strip_edges().is_empty():
					AudioManager.play_sfx(AudioManager.SFX_TEXT_BLIP)

func _ensure_node_references() -> void:
	if not main_container:
		main_container = get_node_or_null("MainContainer")
		if not main_container:
			main_container = get_node_or_null("VBoxContainer")
	if not text_panel:
		text_panel = get_node_or_null("MainContainer/TextPanel")
		if not text_panel:
			text_panel = get_node_or_null("VBoxContainer/TextPanel")
	if not name_box:
		name_box = get_node_or_null("MainContainer/TextPanel/NameBox")
		if not name_box:
			name_box = get_node_or_null("VBoxContainer/TextPanel/NameBox")
	if not speaker_name:
		speaker_name = get_node_or_null("MainContainer/TextPanel/NameBox/SpeakerName")
		if not speaker_name:
			speaker_name = get_node_or_null("VBoxContainer/TextPanel/NameBox/SpeakerName")
	if not margin_container:
		margin_container = get_node_or_null("MainContainer/TextPanel/MarginContainer")
		if not margin_container:
			margin_container = get_node_or_null("VBoxContainer/TextPanel/MarginContainer")
	if not dialogue_text:
		dialogue_text = get_node_or_null("MainContainer/TextPanel/MarginContainer/DialogueText")
		if not dialogue_text:
			dialogue_text = get_node_or_null("VBoxContainer/TextPanel/MarginContainer/DialogueText")
	if not next_indicator:
		next_indicator = get_node_or_null("MainContainer/TextPanel/NextIndicator")
		if not next_indicator:
			next_indicator = get_node_or_null("VBoxContainer/TextPanel/NextIndicator")
	if not choice_container:
		choice_container = get_node_or_null("ChoiceContainer")

func _sanitize_speaker_name(raw_name: String) -> String:
	var clean := raw_name.strip_edges()
	var paren_idx := clean.find("(")
	if paren_idx > 0:
		clean = clean.substr(0, paren_idx).strip_edges()
	return clean

func _setup_layout_with_original_assets() -> void:
	_ensure_node_references()
	var vp = get_viewport()
	var vp_size: Vector2 = vp.get_visible_rect().size if vp else Vector2(640, 360)
	var is_compact: bool = vp_size.y <= 540.0
	var is_small: bool = vp_size.y < 420.0
	ui_small = is_small

	if main_container:
		main_container.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		if is_small:
			main_container.offset_left = 24
			main_container.offset_right = -24
			main_container.offset_bottom = -14
			main_container.offset_top = -84
		elif is_compact:
			main_container.offset_left = 32
			main_container.offset_right = -32
			main_container.offset_bottom = -18
			main_container.offset_top = -110
		else:
			main_container.offset_left = 48
			main_container.offset_right = -48
			main_container.offset_bottom = -24
			main_container.offset_top = -140
		base_container_pos = main_container.position

	if text_panel:
		text_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
		var sb_panel := StyleBoxFlat.new()
		sb_panel.bg_color = C_BG
		sb_panel.border_color = C_PANEL_BORDER
		sb_panel.set_border_width_all(2)
		sb_panel.set_corner_radius_all(4)
		sb_panel.shadow_color = Color(0, 0.94, 1.0, 0.12)
		sb_panel.shadow_size = 4
		text_panel.add_theme_stylebox_override("panel", sb_panel)

	if name_box:
		var name_h: float = 20.0 if is_small else (24.0 if is_compact else 28.0)
		name_box.set_anchors_preset(Control.PRESET_TOP_LEFT)
		name_box.offset_left = 12.0
		name_box.offset_top = -name_h + 2.0
		name_box.offset_bottom = 2.0
		name_box.offset_right = 132.0
		name_box.custom_minimum_size = Vector2(72.0, name_h)

		var sb_name := StyleBoxFlat.new()
		sb_name.bg_color = C_NAME_BG
		sb_name.border_color = C_CYAN
		sb_name.border_width_left = 2
		sb_name.border_width_top = 2
		sb_name.border_width_right = 2
		sb_name.border_width_bottom = 0
		sb_name.corner_radius_top_left = 4
		sb_name.corner_radius_top_right = 4
		name_box.add_theme_stylebox_override("panel", sb_name)

	if speaker_name:
		speaker_name.set_anchors_preset(Control.PRESET_FULL_RECT)
		speaker_name.offset_left = 10.0
		speaker_name.offset_right = -10.0
		speaker_name.offset_top = 1.0
		speaker_name.offset_bottom = -1.0
		speaker_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		speaker_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		speaker_name.add_theme_color_override("font_color", C_CYAN)
		speaker_name.add_theme_font_size_override("font_size", 8 if is_small else (9 if is_compact else 11))
		speaker_name.clip_text = false

	if margin_container:
		margin_container.set_anchors_preset(Control.PRESET_FULL_RECT)
		margin_container.add_theme_constant_override("margin_left", 16 if is_small else 22)
		margin_container.add_theme_constant_override("margin_top", 12 if is_small else 16)
		margin_container.add_theme_constant_override("margin_right", 34 if is_small else 42)
		margin_container.add_theme_constant_override("margin_bottom", 12 if is_small else 16)

	if dialogue_text:
		dialogue_text.bbcode_enabled = true
		dialogue_text.add_theme_color_override("default_color", C_TEXT)
		var font_sz: int = 8 if is_small else (9 if is_compact else 11)
		dialogue_text.add_theme_font_size_override("normal_font_size", font_sz)
		dialogue_text.add_theme_font_size_override("bold_font_size", font_sz)
		dialogue_text.add_theme_constant_override("line_separation", 4 if is_small else 5)
	if next_indicator:
		next_indicator.modulate = C_CYAN
		next_indicator.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		next_indicator.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		next_indicator.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		next_indicator.custom_minimum_size = Vector2(14, 14)
		next_indicator.size = Vector2(14, 14)
		next_indicator.offset_left = -26
		next_indicator.offset_top = -24
		next_indicator.offset_right = -12
		next_indicator.offset_bottom = -10
		_animate_next_arrow()

	if choice_container:
		choice_container.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		choice_container.grow_horizontal = Control.GROW_DIRECTION_BOTH
		choice_container.grow_vertical = Control.GROW_DIRECTION_BEGIN
		var bottom_y: float = -114.0 if is_small else (-146.0 if is_compact else -182.0)
		choice_container.offset_left = 0.0
		choice_container.offset_right = 0.0
		choice_container.offset_top = bottom_y
		choice_container.offset_bottom = bottom_y
		choice_container.add_theme_constant_override("separation", 6 if is_small else 8)

func _unhandled_input(event: InputEvent) -> void:
	if showing_cutscene_image:
		var is_close: bool = event.is_action_pressed("ui_accept") \
			or event.is_action_pressed("interact") \
			or (event is InputEventKey and event.is_pressed() and not event.echo and event.keycode in [KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]) \
			or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
		if is_close:
			get_viewport().set_input_as_handled()
			_hide_inline_cutscene()
			_show_next_line()
		return

	if not main_container or not main_container.visible:
		return

	if waiting_for_choice:
		if event is InputEventKey and event.is_pressed() and not event.is_echo():
			var choice_idx: int = -1
			if event.keycode == KEY_1 or event.keycode == KEY_KP_1:
				choice_idx = 0
			elif event.keycode == KEY_2 or event.keycode == KEY_KP_2:
				choice_idx = 1
			elif event.keycode == KEY_3 or event.keycode == KEY_KP_3:
				choice_idx = 2
			elif event.keycode == KEY_4 or event.keycode == KEY_KP_4:
				choice_idx = 3
			if choice_idx >= 0 and choice_idx < _active_choices.size():
				get_viewport().set_input_as_handled()
				var btn_text: String = ""
				if _active_choices[choice_idx] is Dictionary:
					btn_text = _active_choices[choice_idx].get("text", "")
				_on_choice_clicked(choice_idx, btn_text)
		return

	var is_advance: bool = false
	if event.is_action_pressed("ui_accept"):
		is_advance = true
	elif event is InputEventKey and event.is_pressed() and not event.is_echo() and (event.keycode == KEY_E or event.keycode == KEY_ENTER or event.keycode == KEY_SPACE):
		is_advance = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		is_advance = true

	if is_advance:
		get_viewport().set_input_as_handled()
		if is_typing:
			_finish_typing_immediately()
		else:
			_show_next_line()

func start_dialogue(arg1: Variant, arg2: Variant = null) -> void:
	_ensure_node_references()
	dialogue_queue.clear()

	if arg1 is String:
		var spk: String = arg1
		var arr: Array = arg2 if arg2 is Array else []
		for item in arr:
			if item is Dictionary:
				var entry: Dictionary = item.duplicate(true)
				if not entry.has("name"):
					entry["name"] = spk
				dialogue_queue.append(entry)
			else:
				dialogue_queue.append({
					"name": spk,
					"text": str(item)
				})
	elif arg1 is Array:
		for item in arg1:
			if item is Dictionary:
				dialogue_queue.append(item)
			elif item is String:
				dialogue_queue.append({
					"name": "DATA",
					"text": item
				})

	if dialogue_queue.is_empty():
		return

	is_active = true
	dialogue_started.emit()

	if main_container:
		main_container.visible = true
		main_container.modulate.a = 1.0

	_show_next_line()

func _show_next_line() -> void:
	_clear_choices()
	if next_indicator:
		next_indicator.visible = false

	if dialogue_queue.is_empty():
		current_active_line = {}
		if main_container:
			main_container.visible = false
		is_active = false
		dialogue_ended.emit()
		dialogue_finished.emit()
		return

	var current_line: Dictionary = dialogue_queue.pop_front()
	current_active_line = current_line
	var cutscene_path: String = str(current_line.get("cutscene_image", ""))
	if not cutscene_path.is_empty():
		var cap: String = str(current_line.get("caption", "[Tekan E / Enter / Klik untuk melanjutkan]"))
		_show_inline_cutscene(cutscene_path, cap)
		return
	var line_note: String = str(current_line.get("note", ""))
	if not line_note.is_empty():
		GameManager.unlock_note(line_note)

	var s_name: String = _sanitize_speaker_name(str(current_line.get("name", "UNKNOWN")))
	if speaker_name:
		speaker_name.text = s_name
		var font := speaker_name.get_theme_font("font")
		var f_size := speaker_name.get_theme_font_size("font_size")
		var text_w: float = float(s_name.length() * f_size)
		if font:
			text_w = font.get_string_size(s_name, HORIZONTAL_ALIGNMENT_CENTER, -1, f_size).x
		var pad_x: float = 24.0 if ui_small else 32.0
		var min_w: float = 72.0 if ui_small else 96.0
		var max_w: float = 320.0 if ui_small else 420.0
		var name_w: float = clampf(text_w + pad_x, min_w, max_w)
		if name_box:
			name_box.custom_minimum_size.x = name_w
			name_box.size.x = name_w
			name_box.offset_right = name_box.offset_left + name_w

	if current_line.get("effect", "") == "shake":
		_play_shake_effect()

	if dialogue_text:
		dialogue_text.text = current_line.get("text", "")
		dialogue_text.visible_ratio = 0.0
		is_typing = true

		var total_chars: int = dialogue_text.get_total_character_count()
		_typing_total_chars = total_chars
		_last_blip_step = -1
		var duration: float = max(0.1, total_chars * typing_speed)

		if typing_tween:
			typing_tween.kill()
		typing_tween = create_tween()
		typing_tween.tween_property(dialogue_text, "visible_ratio", 1.0, duration)
		typing_tween.finished.connect(func():
			_on_typing_finished(current_line)
		)

func _play_shake_effect() -> void:
	if not main_container:
		return
	var shake_tween := create_tween()
	var shake_offset := 10.0
	shake_tween.tween_property(main_container, "position:x", base_container_pos.x + shake_offset, 0.04)
	shake_tween.tween_property(main_container, "position:x", base_container_pos.x - shake_offset, 0.04)
	shake_tween.tween_property(main_container, "position:x", base_container_pos.x + (shake_offset * 0.5), 0.04)
	shake_tween.tween_property(main_container, "position:x", base_container_pos.x, 0.04)

func _finish_typing_immediately() -> void:
	_typing_total_chars = 0
	if typing_tween and typing_tween.is_valid():
		typing_tween.kill()
		typing_tween = null
	if dialogue_text:
		dialogue_text.visible_ratio = 1.0
	is_typing = false
	_on_typing_finished(current_active_line)

func _on_typing_finished(current_line: Dictionary) -> void:
	_typing_total_chars = 0
	is_typing = false
	if current_line.has("choices") and not current_line["choices"].is_empty():
		_show_choices(current_line["choices"])
	else:
		if next_indicator:
			next_indicator.visible = true

func _show_choices(choices: Array) -> void:
	_active_choices = choices.duplicate(true)
	waiting_for_choice = true
	if next_indicator:
		next_indicator.visible = false
	if not choice_container:
		return
	choice_container.visible = true

	var buttons: Array[Button] = []
	for i in range(choices.size()):
		var choice_data = choices[i]
		var c_text: String = ""
		if choice_data is Dictionary:
			c_text = choice_data.get("text", "")
		else:
			c_text = str(choice_data)

		var btn := Button.new()
		btn.text = c_text
		btn.focus_mode = Control.FOCUS_ALL
		btn.custom_minimum_size = Vector2(280, 28) if ui_small else Vector2(340, 34)

		var sb_normal := _make_choice_style(Color(0.04, 0.16, 0.28, 0.94), C_TEAL, false)
		var sb_hover := _make_choice_style(Color(0.08, 0.32, 0.50, 0.98), C_CYAN, true)
		var sb_pressed := _make_choice_style(Color(0.12, 0.44, 0.66, 1.0), C_GREEN, false)

		btn.add_theme_stylebox_override("normal", sb_normal)
		btn.add_theme_stylebox_override("hover", sb_hover)
		btn.add_theme_stylebox_override("focus", sb_hover)
		btn.add_theme_stylebox_override("pressed", sb_pressed)

		btn.add_theme_color_override("font_color", C_TEXT)
		btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
		btn.add_theme_color_override("font_focus_color", Color("#ffffff"))
		btn.add_theme_color_override("font_pressed_color", C_GREEN)
		btn.add_theme_font_size_override("font_size", 8 if ui_small else 9)

		var btn_index: int = i
		var btn_text: String = c_text
		btn.pressed.connect(func():
			_on_choice_clicked(btn_index, btn_text)
		)
		choice_container.add_child(btn)
		buttons.append(btn)

	for i in range(buttons.size()):
		if i > 0:
			buttons[i].focus_neighbor_top = buttons[i - 1].get_path()
		if i < buttons.size() - 1:
			buttons[i].focus_neighbor_bottom = buttons[i + 1].get_path()

	if not buttons.is_empty():
		buttons[0].grab_focus()

func _on_choice_clicked(index: int, text: String) -> void:
	AudioManager.play_ui_click()
	waiting_for_choice = false
	var chosen_data: Variant = _active_choices[index] if index >= 0 and index < _active_choices.size() else null
	_active_choices.clear()
	_clear_choices()
	if chosen_data is Dictionary:
		var mem_delta: int = int(chosen_data.get("memory", 0))
		var sus_delta: int = int(chosen_data.get("suspicion", 0))
		var flag_name: String = str(chosen_data.get("flag", ""))
		var flag_list: Variant = chosen_data.get("flags", [])
		var ev_id: String = str(chosen_data.get("evidence", ""))
		var note_id: String = str(chosen_data.get("note", ""))
		if mem_delta != 0:
			GameManager.add_memory(mem_delta)
		if sus_delta != 0:
			GameManager.add_suspicion(sus_delta)
		if not flag_name.is_empty():
			GameManager.set_flag(flag_name, true)
		if flag_list is Array:
			for f in flag_list:
				var fs: String = str(f)
				if not fs.is_empty():
					GameManager.set_flag(fs, true)
		if not ev_id.is_empty():
			GameManager.add_evidence(ev_id)
		if not note_id.is_empty():
			GameManager.unlock_note(note_id)
		var follow_lines: Variant = chosen_data.get("next", [])
		if follow_lines is Array and not follow_lines.is_empty():
			for j in range(follow_lines.size() - 1, -1, -1):
				var item: Variant = follow_lines[j]
				if item is Dictionary:
					dialogue_queue.push_front(item)
				elif item is String:
					dialogue_queue.push_front({"name": "Arthur Vance", "text": item})
	choice_selected.emit(index, text)
	_show_next_line()

func _make_choice_style(bg: Color, border: Color, with_glow: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	var pad_x: float = 16.0 if ui_small else 22.0
	var pad_y: float = 7.0 if ui_small else 9.0
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	if with_glow:
		sb.shadow_color = Color(0, 0.94, 1.0, 0.25)
		sb.shadow_size = 3
	return sb

func _clear_choices() -> void:
	if not choice_container:
		return
	choice_container.visible = false
	for child in choice_container.get_children():
		child.queue_free()

func _animate_next_arrow() -> void:
	if not next_indicator:
		return
	if arrow_tween:
		arrow_tween.kill()
	arrow_tween = create_tween().set_loops()
	arrow_tween.tween_property(next_indicator, "modulate:a", 0.35, 0.45)
	arrow_tween.tween_property(next_indicator, "modulate:a", 1.0, 0.45)

func _show_inline_cutscene(image_path: String, _caption_text: String) -> void:
	if _cutscene_overlay == null:
		_cutscene_overlay = Control.new()
		_cutscene_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		_cutscene_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_cutscene_overlay)
		move_child(_cutscene_overlay, 0)

		var bg := ColorRect.new()
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.color = Color(0.01, 0.015, 0.025, 1.0)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cutscene_overlay.add_child(bg)

		_cutscene_texture_rect = TextureRect.new()
		_cutscene_texture_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_cutscene_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_cutscene_texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_cutscene_texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cutscene_overlay.add_child(_cutscene_texture_rect)

	var tex := ResourceLoader.load(image_path) as Texture2D
	if _cutscene_texture_rect:
		_cutscene_texture_rect.texture = tex
	if main_container:
		main_container.visible = true
	_cutscene_overlay.visible = true
	showing_cutscene_image = true

func _hide_inline_cutscene() -> void:
	showing_cutscene_image = false
	if _cutscene_overlay:
		_cutscene_overlay.visible = false
	if main_container:
		main_container.visible = true

func _exit_tree() -> void:
	if typing_tween and typing_tween.is_valid():
		typing_tween.kill()
	typing_tween = null
	if arrow_tween and arrow_tween.is_valid():
		arrow_tween.kill()
	arrow_tween = null
	if _cutscene_texture_rect:
		_cutscene_texture_rect.texture = null
