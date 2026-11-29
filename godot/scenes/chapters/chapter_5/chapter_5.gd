class_name Chapter5Controller
extends "res://scenes/chapters/chapter_base.gd"

@onready var world: Node = $World

var _intro_triggered: bool = false
var _prop_badges: Dictionary = {}

var _prescott_node: Node2D
var _prescott_sprite: AnimatedSprite2D
var _prescott_dir: String = "down"
var _patrol_target_x: float = 245.0
var _patrol_wait_timer: float = 0.0

func _ready() -> void:
	super._ready()
	if not GameManager.ending_reached.is_connected(_on_ending_reached):
		GameManager.ending_reached.connect(_on_ending_reached)
	_setup_morning_room.call_deferred()
	_build_dawn_overlay()
	_build_room_props.call_deferred()
	_connect_dialogue_updates.call_deferred()
	_refresh_prop_states.call_deferred()
	_trigger_morning_intro.call_deferred()

func _physics_process(delta: float) -> void:
	_update_prescott_movement(delta)

func _setup_morning_room() -> void:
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
			child.text = "RUANG KENDALI WHITEHALL - 07:00"

func _build_dawn_overlay() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 4
	add_child(layer)

	var dawn_tint := ColorRect.new()
	dawn_tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	dawn_tint.color = Color(1.0, 0.82, 0.52, 0.07)
	dawn_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(dawn_tint)

func _build_room_props() -> void:
	var briefing := get_node_or_null("MorningBriefing") as Node2D
	if briefing:
		_prescott_node = briefing
		briefing.z_index = 5
		_ensure_interact_reach(briefing, 38.0)
		_attach_prescott_animated_sprite(briefing)

	var terminal := get_node_or_null("EndingTerminal") as Node2D
	if terminal:
		terminal.z_index = 5
		_ensure_interact_reach(terminal, 34.0)
		_attach_terminal_prop(terminal, "TERMINAL", "TERMINAL SATELIT", Color("#00f0ff"))

	_refresh_prop_states()

func _attach_prescott_animated_sprite(target: Node2D) -> void:
	var target_visible_height: float = _get_arthur_visible_height()
	var base_textures: Dictionary = _load_prescott_base_textures()
	var walk_frames: SpriteFrames = _build_prescott_walk_frames(base_textures)

	var anim_sprite := AnimatedSprite2D.new()
	anim_sprite.sprite_frames = walk_frames
	# Gunakan LINEAR agar resolusi asli PNG Prescott dirender halus & tajam seperti Arthur
	anim_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	var ref_tex: Texture2D = base_textures.get("down", null)
	if ref_tex != null:
		var used: Rect2i = _get_used_pixel_rect(ref_tex)
		var raw_visible_h: float = maxf(float(used.size.y), 1.0)
		var s: float = target_visible_height / raw_visible_h
		anim_sprite.scale = Vector2(s, s)
		var tex_center: Vector2 = Vector2(ref_tex.get_width(), ref_tex.get_height()) * 0.5
		var body_center: Vector2 = Vector2(used.position) + Vector2(used.size) * 0.5
		anim_sprite.offset = tex_center - body_center

	target.add_child(anim_sprite)
	_prescott_sprite = anim_sprite
	_play_prescott_anim("down", false)

	_add_centered_labels(target, "PRESCOTT", "DETECTIVE PRESCOTT", target_visible_height * 0.5 + 3.0)

func _load_prescott_base_textures() -> Dictionary:
	var result: Dictionary = {}
	var frames_path: String = _find_file_in_res("prescott_sprite_frames.tres")
	var tres_frames: SpriteFrames = load(frames_path) as SpriteFrames if not frames_path.is_empty() else null

	var dir_map: Dictionary = {
		"down": ["walk_down", "idle_down", "depan", "down", "front", "default"],
		"up": ["walk_up", "idle_up", "belakang", "up", "back"],
		"left": ["walk_left", "idle_left", "kiri", "left"],
		"right": ["walk_right", "idle_right", "kanan", "right"]
	}

	for dir_key: String in dir_map.keys():
		if tres_frames != null:
			var anim_candidates: Array = dir_map[dir_key]
			for anim_name: String in anim_candidates:
				if tres_frames.has_animation(anim_name) and tres_frames.get_frame_count(anim_name) > 0:
					result[dir_key] = tres_frames.get_frame_texture(anim_name, 0)
					if tres_frames.get_frame_count(anim_name) > 1:
						result[dir_key + "_native_frames"] = tres_frames
						result[dir_key + "_native_anim"] = anim_name
					break

	var file_map: Dictionary = {
		"down": "depan.png",
		"up": "belakang.png",
		"left": "kiri.png",
		"right": "kanan.png"
	}
	for dir_key: String in file_map.keys():
		if not result.has(dir_key):
			var p: String = _find_file_in_res(str(file_map[dir_key]))
			if not p.is_empty():
				result[dir_key] = load(p) as Texture2D

	return result

func _build_prescott_walk_frames(base_textures: Dictionary) -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")

	var directions: Array[String] = ["down", "up", "left", "right"]
	for dir_key: String in directions:
		var idle_name: String = "idle_" + dir_key
		var walk_name: String = "walk_" + dir_key
		sf.add_animation(idle_name)
		sf.set_animation_loop(idle_name, true)
		sf.set_animation_speed(idle_name, 4.0)

		sf.add_animation(walk_name)
		sf.set_animation_loop(walk_name, true)
		sf.set_animation_speed(walk_name, 7.5)

		if base_textures.has(dir_key + "_native_frames"):
			var native_sf: SpriteFrames = base_textures[dir_key + "_native_frames"]
			var native_anim: String = str(base_textures[dir_key + "_native_anim"])
			sf.add_frame(idle_name, native_sf.get_frame_texture(native_anim, 0))
			for i: int in range(native_sf.get_frame_count(native_anim)):
				sf.add_frame(walk_name, native_sf.get_frame_texture(native_anim, i))
			continue

		var base_tex: Texture2D = base_textures.get(dir_key, base_textures.get("down", null))
		if base_tex == null:
			continue

		sf.add_frame(idle_name, base_tex)

		# Buat animasi langkah langsung pada resolusi HD aslinya agar tetap tajam
		var is_side: bool = (dir_key == "left" or dir_key == "right")
		var step_a: Texture2D = _synthesize_hd_step(base_tex, -1, is_side)
		var step_b: Texture2D = _synthesize_hd_step(base_tex, 1, is_side)
		sf.add_frame(walk_name, step_a)
		sf.add_frame(walk_name, base_tex)
		sf.add_frame(walk_name, step_b)
		sf.add_frame(walk_name, base_tex)

	return sf

func _synthesize_hd_step(base_tex: Texture2D, step_sign: int, is_side: bool) -> Texture2D:
	var base_img: Image = base_tex.get_image()
	if base_img == null or base_img.is_empty():
		return base_tex

	base_img.convert(Image.FORMAT_RGBA8)
	var w: int = base_img.get_width()
	var h: int = base_img.get_height()
	var used: Rect2i = base_img.get_used_rect()
	if used.size.x <= 4 or used.size.y <= 8:
		return base_tex

	var out_img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var leg_start_y: int = used.position.y + int(float(used.size.y) * 0.74)
	var mid_x: int = used.position.x + int(float(used.size.x) * 0.5)
	var step_px: int = maxi(int(round(float(used.size.y) * 0.032)), 2)
	var bob_px: int = maxi(int(round(float(used.size.y) * 0.016)), 1)

	for y: int in range(h):
		for x: int in range(w):
			var sx: int = x
			var sy: int = y

			if y < leg_start_y:
				sy = y - bob_px
			else:
				var is_left_half: bool = (x < mid_x)
				if is_side:
					if is_left_half:
						sx = x - step_sign * step_px
						if step_sign > 0:
							sy = y + step_px
					else:
						sx = x + step_sign * step_px
						if step_sign < 0:
							sy = y + step_px
				else:
					if is_left_half and step_sign < 0:
						sy = y + step_px
					elif not is_left_half and step_sign > 0:
						sy = y + step_px

			if sx >= 0 and sx < w and sy >= 0 and sy < h:
				var col: Color = base_img.get_pixel(sx, sy)
				if col.a > 0.0:
					out_img.set_pixel(x, y, col)

	return ImageTexture.create_from_image(out_img)

func _get_used_pixel_rect(tex: Texture2D) -> Rect2i:
	var img: Image = tex.get_image()
	if img != null and not img.is_empty():
		var r: Rect2i = img.get_used_rect()
		if r.size.x > 0 and r.size.y > 0:
			return r
	return Rect2i(0, 0, tex.get_width(), tex.get_height())

func _get_arthur_visible_height() -> float:
	var player: Node2D = _find_player_node()
	if player:
		var sprites: Array = []
		_collect_visual_sprites(player, sprites)
		for sp: Variant in sprites:
			if sp is AnimatedSprite2D:
				var anim_sp := sp as AnimatedSprite2D
				if anim_sp.sprite_frames != null:
					var anims: PackedStringArray = anim_sp.sprite_frames.get_animation_names()
					if anims.size() > 0 and anim_sp.sprite_frames.get_frame_count(anims[0]) > 0:
						var tex: Texture2D = anim_sp.sprite_frames.get_frame_texture(anims[0], 0)
						if tex != null:
							var used: Rect2i = _get_used_pixel_rect(tex)
							var h: float = float(used.size.y) * absf(anim_sp.global_scale.y)
							if h > 20.0:
								return maxf(h, 59.0)
			elif sp is Sprite2D:
				var static_sp := sp as Sprite2D
				if static_sp.texture != null:
					var used: Rect2i = _get_used_pixel_rect(static_sp.texture)
					var raw_h: float = float(used.size.y) / float(maxi(static_sp.vframes, 1))
					var h: float = raw_h * absf(static_sp.global_scale.y)
					if h > 20.0:
						return maxf(h, 59.0)
	return 59.0

func _collect_visual_sprites(node: Node, out_list: Array) -> void:
	for child in node.get_children():
		if child is AnimatedSprite2D or child is Sprite2D:
			out_list.append(child)
		_collect_visual_sprites(child, out_list)

func _find_player_node() -> Node2D:
	var grouped := get_tree().get_first_node_in_group("player") as Node2D
	if grouped:
		return grouped
	if world:
		var p := world.find_child("Player", true, false) as Node2D
		if p:
			return p
		return _find_first_character_body(world)
	return null

func _find_first_character_body(node: Node) -> Node2D:
	for child in node.get_children():
		if child is CharacterBody2D:
			return child as Node2D
		var found: Node2D = _find_first_character_body(child)
		if found:
			return found
	return null

func _find_file_in_res(target_filename: String, dir_path: String = "res://") -> String:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return ""
	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	while not file_name.is_empty():
		if not file_name.begins_with("."):
			var full_path: String = dir_path.path_join(file_name)
			if dir.current_is_dir():
				var found: String = _find_file_in_res(target_filename, full_path)
				if not found.is_empty():
					dir.list_dir_end()
					return found
			elif file_name == target_filename:
				dir.list_dir_end()
				return full_path
		file_name = dir.get_next()
	dir.list_dir_end()
	return ""

func _update_prescott_movement(delta: float) -> void:
	if _prescott_node == null:
		return

	var dlg: Variant = UIManager.get_dialogue_box()
	var player: Node2D = _find_player_node()

	if dlg and dlg.is_active:
		if player:
			_face_towards(player.global_position)
		_play_prescott_anim(_prescott_dir, false)
		return

	if player and _prescott_node.global_position.distance_to(player.global_position) <= 46.0:
		_face_towards(player.global_position)
		_play_prescott_anim(_prescott_dir, false)
		return

	if GameManager.has_flag("ch5_briefing_done"):
		var guard_post := Vector2(138.0, 212.0)
		var to_post: Vector2 = guard_post - _prescott_node.position
		if to_post.length() > 2.0:
			var step: Vector2 = to_post.normalized() * 34.0 * delta
			if step.length() > to_post.length():
				_prescott_node.position = guard_post
			else:
				_prescott_node.position += step
			_update_dir_from_vector(to_post)
			_play_prescott_anim(_prescott_dir, true)
		else:
			_prescott_dir = "down"
			_play_prescott_anim("down", false)
		return

	if _patrol_wait_timer > 0.0:
		_patrol_wait_timer -= delta
		_prescott_dir = "down"
		_play_prescott_anim("down", false)
		return

	var dx: float = _patrol_target_x - _prescott_node.position.x
	if absf(dx) <= 1.5:
		_prescott_node.position.x = _patrol_target_x
		_patrol_target_x = 185.0 if is_equal_approx(_patrol_target_x, 245.0) else 245.0
		_patrol_wait_timer = 1.6
		_prescott_dir = "down"
		_play_prescott_anim("down", false)
	else:
		var dir_x: float = signf(dx)
		_prescott_node.position.x += dir_x * 28.0 * delta
		_prescott_dir = "right" if dir_x > 0.0 else "left"
		_play_prescott_anim(_prescott_dir, true)

func _face_towards(target_global_pos: Vector2) -> void:
	var diff: Vector2 = target_global_pos - _prescott_node.global_position
	_update_dir_from_vector(diff)

func _update_dir_from_vector(vec: Vector2) -> void:
	if absf(vec.x) > absf(vec.y):
		_prescott_dir = "right" if vec.x >= 0.0 else "left"
	else:
		_prescott_dir = "down" if vec.y >= 0.0 else "up"

func _play_prescott_anim(dir: String, is_moving: bool) -> void:
	if _prescott_sprite == null or _prescott_sprite.sprite_frames == null:
		return

	var anim_name: String = ("walk_" if is_moving else "idle_") + dir
	if not _prescott_sprite.sprite_frames.has_animation(anim_name):
		return

	if _prescott_sprite.animation != anim_name:
		_prescott_sprite.play(anim_name)
	elif not _prescott_sprite.is_playing():
		_prescott_sprite.play(anim_name)

func _ensure_interact_reach(target: Node2D, min_radius: float) -> void:
	for child in target.get_children():
		if child is CollisionShape2D and child.shape is CircleShape2D:
			if child.shape.radius < min_radius:
				var expanded := child.shape.duplicate() as CircleShape2D
				expanded.radius = min_radius
				child.shape = expanded

func _attach_terminal_prop(target: Node2D, key: String, title_text: String, accent: Color) -> void:
	var hw: float = 22.0
	var hh: float = 11.0
	var rect_pts := PackedVector2Array([
		Vector2(-hw, -hh),
		Vector2(hw, -hh),
		Vector2(hw, hh),
		Vector2(-hw, hh)
	])

	var body := Polygon2D.new()
	body.polygon = rect_pts
	body.color = Color(0.05, 0.09, 0.16, 0.96)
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
		Vector2(hw - 4, -hh + 10),
		Vector2(-hw + 4, -hh + 10)
	])
	screen.color = accent
	target.add_child(screen)

	var pulse := create_tween().set_loops()
	pulse.tween_property(screen, "modulate:a", 0.35, 0.7)
	pulse.tween_property(screen, "modulate:a", 1.0, 0.7)

	_add_centered_labels(target, key, title_text, hh + 3.0)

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

func _connect_dialogue_updates() -> void:
	var dlg: Variant = UIManager.get_dialogue_box()
	if dlg and not dlg.dialogue_ended.is_connected(_refresh_prop_states):
		dlg.dialogue_ended.connect(_refresh_prop_states)

func _refresh_prop_states() -> void:
	var talked := GameManager.has_flag("ch5_briefing_done")
	_set_badge("PRESCOTT", "[SELESAI]" if talked else "[1. BICARA]", Color("#34d399") if talked else Color("#fbbf24"))
	_set_badge("TERMINAL", "[2. PILIH ENDING]" if talked else "[TERMINAL AKTIF]", Color("#34d399") if talked else Color("#00f0ff"))

func _set_badge(key: String, text: String, color: Color) -> void:
	if _prop_badges.has(key):
		var lbl: Label = _prop_badges[key]
		lbl.text = text
		lbl.add_theme_color_override("font_color", color)

func _trigger_morning_intro() -> void:
	if _intro_triggered or GameManager.has_flag("ch5_intro_done"):
		return
	_intro_triggered = true
	GameManager.set_flag("ch5_intro_done", true)
	GameManager.unlock_profile("prescott")

	await get_tree().create_timer(0.4).timeout
	var entry: Dictionary = GameManager.get_interactable_dialogue("ENDINGS", 5)
	if not entry.is_empty():
		var speaker: String = str(entry.get("speaker", "Arthur Vance"))
		var lines: Array = entry.get("lines", [])
		UIManager.say(speaker, lines)

func _on_ending_reached(_ending_id: int) -> void:
	GameManager.set_flag("chapter_5_completed", true)
