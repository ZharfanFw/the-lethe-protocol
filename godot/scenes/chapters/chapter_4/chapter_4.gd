class_name Chapter4Controller
extends "res://scenes/chapters/chapter_base.gd"

@onready var world: Node = $World

const QUANTUM_CONSOLE_TEX := "res://assets/sprites/props/isolated_computer_hardware_ite.png"

var _intro_triggered: bool = false
var _synthesis_hint_triggered: bool = false
var _lightning_rect: ColorRect

func _ready() -> void:
	super._ready()
	if not GameManager.inventory_updated.is_connected(_on_inventory_updated):
		GameManager.inventory_updated.connect(_on_inventory_updated)
	_setup_office_room.call_deferred()
	_build_room_props()
	_build_lightning_overlay()
	_connect_evidence_signals()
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
		_attach_sprite_prop(ev_401, "KONSOL KUANTUM", "res://assets/items/EVID-401.png", 22.0)

	var props_config := [
		{
			"node": "Evidence402",
			"title": "BRANKAS DATA",
			"tex": "res://assets/items/EVID-402.png",
			"px": 22.0
		},
		{
			"node": "Evidence403",
			"title": "PROYEKTOR 2068",
			"tex": "res://assets/items/EVID-403.png",
			"px": 22.0
		}
	]

	for cfg in props_config:
		var target := get_node_or_null(str(cfg["node"])) as Node2D
		if target == null:
			continue
		target.z_index = 5
		_ensure_interact_reach(target, 30.0)
		_attach_sprite_prop(target, str(cfg["title"]), str(cfg["tex"]), float(cfg["px"]))

	var ev_404 := get_node_or_null("Evidence404") as Node2D
	if ev_404:
		ev_404.z_index = 5
		_ensure_interact_reach(ev_404, 30.0)

	var exit_node := get_node_or_null("ExitTrigger") as Node2D
	if exit_node:
		exit_node.z_index = 5
		_ensure_interact_reach(exit_node, 30.0)

func _attach_sprite_prop(target: Node2D, _title_text: String, tex_path: String, target_px: float) -> void:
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

func _ensure_interact_reach(target: Node2D, min_radius: float) -> void:
	for child in target.get_children():
		if child is CollisionShape2D and child.shape is CircleShape2D:
			if child.shape.radius < min_radius:
				var expanded := child.shape.duplicate() as CircleShape2D
				expanded.radius = min_radius
				child.shape = expanded

func _attach_prop_visual(target: Node2D, _title_text: String, prop_size: Vector2, accent: Color) -> void:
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

func _build_lightning_overlay() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 0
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
		if UIManager.is_paused() or UIManager._is_any_overlay_open():
			_lightning_rect.color.a = 0.0
			continue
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

func _on_inventory_updated() -> void:
	if GameManager.has_evidence("EVID-COMB-401"):
		GameManager.set_flag("ch4_evidence_combined", true)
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
