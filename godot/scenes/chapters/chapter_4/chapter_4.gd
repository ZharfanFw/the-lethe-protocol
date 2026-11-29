class_name Chapter4Controller
extends "res://scenes/chapters/chapter_base.gd"

@onready var world: Node = $World

const QUANTUM_CONSOLE_TEX := "res://assets/sprites/props/isolated_computer_hardware_ite.png"

var _intro_triggered: bool = false
var _synthesis_hint_triggered: bool = false
var _prop_badges: Dictionary = {}
var _door_lock_light: Polygon2D
var _lightning_rect: ColorRect

func _ready() -> void:
	super._ready()
	if not GameManager.inventory_updated.is_connected(_on_inventory_updated):
		GameManager.inventory_updated.connect(_on_inventory_updated)
	_setup_office_room.call_deferred()
	_build_room_props()
	_build_lightning_overlay()
	_connect_evidence_signals()
	_refresh_prop_states()
	_trigger_infiltration_intro.call_deferred()

func _setup_office_room() -> void:
	if world == null:
		return
	var current_map: Node = world.get("current_map")
	if current_map == null:
		return
	for child in current_map.get_children():
		if child.has_signal("door_entered"):
			child.set_deferred("monitoring", false)
			child.visible = false
		elif child is Label and child.text.to_upper().contains("KANTOR"):
			child.text = "RUANG DIREKTUR GRAVES - LT. 80"

func _build_room_props() -> void:
	var ev_401 := get_node_or_null("Evidence401") as Node2D
	if ev_401:
		ev_401.z_index = 5
		_ensure_interact_reach(ev_401, 40.0)
		if ResourceLoader.exists(QUANTUM_CONSOLE_TEX):
			_attach_sprite_prop(ev_401, "EVID-401", "KONSOL KUANTUM", QUANTUM_CONSOLE_TEX, 44.0)
		else:
			_attach_prop_visual(ev_401, "EVID-401", "KONSOL KUANTUM", Vector2(40, 20), Color("#00f0ff"))

	var props_config := [
		{
			"node": "Evidence402",
			"key": "EVID-402",
			"title": "BRANKAS DATA",
			"size": Vector2(30, 20),
			"accent": Color("#fbbf24")
		},
		{
			"node": "Evidence403",
			"key": "EVID-403",
			"title": "PROYEKTOR 2068",
			"size": Vector2(30, 20),
			"accent": Color("#c084fc")
		},
		{
			"node": "Evidence404",
			"key": "EVID-404",
			"title": "SYNTH MASTER KEY",
			"size": Vector2(34, 20),
			"accent": Color("#38bdf8")
		}
	]

	for cfg in props_config:
		var target := get_node_or_null(str(cfg["node"])) as Node2D
		if target == null:
			continue
		target.z_index = 5
		_ensure_interact_reach(target, 30.0)
		_attach_prop_visual(target, str(cfg["key"]), str(cfg["title"]), cfg["size"], cfg["accent"])

	var exit_node := get_node_or_null("ExitTrigger") as Node2D
	if exit_node:
		exit_node.z_index = 5
		_ensure_interact_reach(exit_node, 30.0)
		_attach_doorway_visual(exit_node)

func _attach_sprite_prop(target: Node2D, key: String, title_text: String, tex_path: String, target_px: float) -> void:
	var tex := load(tex_path) as Texture2D
	if tex == null:
		return

	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var max_dim := maxf(float(tex.get_width()), float(tex.get_height()))
	if max_dim > 0.0:
		var s := target_px / max_dim
		sprite.scale = Vector2(s, s)
	target.add_child(sprite)

	_add_centered_labels(target, key, title_text, target_px * 0.5 + 2.0)

func _ensure_interact_reach(target: Node2D, min_radius: float) -> void:
	for child in target.get_children():
		if child is CollisionShape2D and child.shape is CircleShape2D:
			if child.shape.radius < min_radius:
				var expanded := child.shape.duplicate() as CircleShape2D
				expanded.radius = min_radius
				child.shape = expanded

func _attach_prop_visual(target: Node2D, key: String, title_text: String, prop_size: Vector2, accent: Color) -> void:
	var hw: float = prop_size.x * 0.5
	var hh: float = prop_size.y * 0.5
	var rect_pts := PackedVector2Array([
		Vector2(-hw, -hh),
		Vector2(hw, -hh),
		Vector2(hw, hh),
		Vector2(-hw, hh)
	])

	var body := Polygon2D.new()
	body.polygon = rect_pts
	body.color = Color(0.05, 0.09, 0.16, 0.95)
	target.add_child(body)

	var border := Line2D.new()
	var border_pts := rect_pts.duplicate()
	border_pts.append(Vector2(-hw, -hh))
	border.points = border_pts
	border.width = 2.0
	border.default_color = accent
	target.add_child(border)

	var screen := Polygon2D.new()
	screen.polygon = PackedVector2Array([
		Vector2(-hw + 4, -hh + 4),
		Vector2(hw - 4, -hh + 4),
		Vector2(hw - 4, -hh + 9),
		Vector2(-hw + 4, -hh + 9)
	])
	screen.color = accent
	target.add_child(screen)

	var pulse := create_tween().set_loops()
	pulse.tween_property(screen, "modulate:a", 0.3, 0.75)
	pulse.tween_property(screen, "modulate:a", 1.0, 0.75)

	_add_centered_labels(target, key, title_text, hh + 3)

func _attach_doorway_visual(target: Node2D) -> void:
	var threshold := Polygon2D.new()
	threshold.polygon = PackedVector2Array([
		Vector2(-24, -18),
		Vector2(20, -18),
		Vector2(20, 18),
		Vector2(-24, 18)
	])
	threshold.color = Color(0.11, 0.15, 0.22, 0.92)
	target.add_child(threshold)

	var frame := Polygon2D.new()
	frame.polygon = PackedVector2Array([
		Vector2(-26, -22),
		Vector2(14, -22),
		Vector2(14, 22),
		Vector2(-26, 22)
	])
	frame.color = Color(0.18, 0.23, 0.31, 1.0)
	target.add_child(frame)

	var door_panel := Polygon2D.new()
	door_panel.polygon = PackedVector2Array([
		Vector2(-23, -18),
		Vector2(10, -18),
		Vector2(10, 18),
		Vector2(-23, 18)
	])
	door_panel.color = Color(0.08, 0.11, 0.17, 1.0)
	target.add_child(door_panel)

	var outline := Line2D.new()
	outline.points = PackedVector2Array([
		Vector2(-26, -22),
		Vector2(14, -22),
		Vector2(14, 22),
		Vector2(-26, 22),
		Vector2(-26, -22)
	])
	outline.width = 2.0
	outline.default_color = Color("#34d399")
	target.add_child(outline)

	var seam := Line2D.new()
	seam.points = PackedVector2Array([
		Vector2(-23, 0),
		Vector2(10, 0)
	])
	seam.width = 1.5
	seam.default_color = Color(0.35, 0.45, 0.55, 0.9)
	target.add_child(seam)

	_door_lock_light = Polygon2D.new()
	_door_lock_light.polygon = PackedVector2Array([
		Vector2(15, -8),
		Vector2(21, -8),
		Vector2(21, 2),
		Vector2(15, 2)
	])
	_door_lock_light.color = Color("#f87171")
	target.add_child(_door_lock_light)

	_add_centered_labels(target, "EXIT", "PINTU LIFT CH. 5", 24)

func _add_centered_labels(target: Node2D, key: String, title_text: String, offset_y: float) -> void:
	var box := VBoxContainer.new()
	box.position = Vector2(-65, offset_y)
	box.size = Vector2(130, 26)
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	target.add_child(box)

	var title_lbl := Label.new()
	title_lbl.text = title_text
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 6)
	title_lbl.add_theme_color_override("font_color", Color("#e8fcff"))
	title_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	title_lbl.add_theme_constant_override("outline_size", 2)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(title_lbl)

	var status_lbl := Label.new()
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_lbl.add_theme_font_size_override("font_size", 6)
	status_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	status_lbl.add_theme_constant_override("outline_size", 2)
	status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(status_lbl)
	_prop_badges[key] = status_lbl

func _refresh_prop_states() -> void:
	var has_401 := GameManager.has_evidence("EVID-401")
	var has_402 := GameManager.has_evidence("EVID-402")
	var has_403 := GameManager.has_evidence("EVID-403")
	var has_404 := GameManager.has_evidence("EVID-404") or GameManager.has_flag("master_key_assembled")

	_set_badge("EVID-401", "[SELESAI]" if has_401 else "[1. PERIKSA]", Color("#34d399") if has_401 else Color("#00f0ff"))
	_set_badge("EVID-402", "[SELESAI]" if has_402 else ("[2. PERIKSA]" if has_401 else "[TERKUNCI]"), Color("#34d399") if has_402 else (Color("#fbbf24") if has_401 else Color("#f87171")))
	_set_badge("EVID-403", "[SELESAI]" if has_403 else ("[2. PERIKSA]" if has_401 else "[TERKUNCI]"), Color("#34d399") if has_403 else (Color("#c084fc") if has_401 else Color("#f87171")))

	var ready_404 := has_401 and has_402 and has_403
	_set_badge("EVID-404", "[SELESAI]" if has_404 else ("[3. CETAK KUNCI]" if ready_404 else "[TERKUNCI]"), Color("#34d399") if has_404 else (Color("#38bdf8") if ready_404 else Color("#f87171")))
	_set_badge("EXIT", "[4. MASUK LIFT]" if has_404 else "[BUTUH MASTER KEY]", Color("#34d399") if has_404 else Color("#f87171"))

	if _door_lock_light:
		_door_lock_light.color = Color("#34d399") if has_404 else Color("#f87171")

func _set_badge(key: String, text: String, color: Color) -> void:
	if _prop_badges.has(key):
		var lbl: Label = _prop_badges[key]
		lbl.text = text
		lbl.add_theme_color_override("font_color", color)

func _build_lightning_overlay() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)

	_lightning_rect = ColorRect.new()
	_lightning_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lightning_rect.color = Color(0.75, 0.9, 1.0, 0.0)
	_lightning_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_lightning_rect)
	_run_lightning_loop()

func _run_lightning_loop() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(7.0, 12.0)).timeout
		if not is_inside_tree() or _lightning_rect == null:
			break
		var tween := create_tween()
		tween.tween_property(_lightning_rect, "color:a", 0.16, 0.06)
		tween.tween_property(_lightning_rect, "color:a", 0.0, 0.12)
		tween.tween_property(_lightning_rect, "color:a", 0.10, 0.05)
		tween.tween_property(_lightning_rect, "color:a", 0.0, 0.25)

func _connect_evidence_signals() -> void:
	for node_name in ["Evidence401", "Evidence402", "Evidence403", "Evidence404"]:
		var ev := get_node_or_null(node_name)
		if ev and ev.has_signal("collected"):
			if not ev.collected.is_connected(_on_evidence_collected):
				ev.collected.connect(_on_evidence_collected)

func _trigger_infiltration_intro() -> void:
	if check_suspicion_ending and GameManager.suspicion_meter >= 75:
		return
	if _intro_triggered or GameManager.has_flag("ch4_intro_done"):
		return

	_intro_triggered = true
	GameManager.set_flag("ch4_intro_done", true)
	GameManager.unlock_profile("lucian")

	await get_tree().create_timer(0.4).timeout
	var entry := GameManager.get_interactable_dialogue("CH4_INFILTRATION_START", 4)
	if not entry.is_empty():
		var note_id: String = str(entry.get("note", ""))
		if not note_id.is_empty():
			GameManager.unlock_note(note_id)
		var speaker: String = str(entry.get("speaker", "Arthur Vance"))
		var lines: Array = entry.get("lines", [])
		UIManager.say(speaker, lines)

func _on_evidence_collected(evidence_id: String) -> void:
	match evidence_id:
		"EVID-401":
			GameManager.set_flag("ch4_console_breached", true)
			GameManager.unlock_profile("lucian")
		"EVID-404":
			GameManager.set_flag("master_key_assembled", true)
			GameManager.set_flag("chapter_4_completed", true)
	_refresh_prop_states()

func _on_inventory_updated() -> void:
	_refresh_prop_states()
	_check_synthesis_hint()

func _check_synthesis_hint() -> void:
	if _synthesis_hint_triggered or GameManager.has_flag("ch4_synthesis_hint_done"):
		return
	if GameManager.has_evidence("EVID-COMB-401"):
		return

	if GameManager.has_evidence("EVID-402") and GameManager.has_evidence("EVID-403"):
		_synthesis_hint_triggered = true
		GameManager.set_flag("ch4_synthesis_hint_done", true)
		await get_tree().create_timer(0.1).timeout
		var dlg := UIManager.get_dialogue_box()
		if dlg and dlg.is_active:
			await dlg.dialogue_ended
		await get_tree().create_timer(0.3).timeout
		var entry := GameManager.get_interactable_dialogue("CH4_SYNTHESIS_HINT", 4)
		if not entry.is_empty():
			var speaker: String = str(entry.get("speaker", "Arthur Vance"))
			var lines: Array = entry.get("lines", [])
			UIManager.say(speaker, lines)
