class_name ChapterController
extends Node2D

@export var chapter_number: int = 1
@export var check_suspicion_ending: bool = false

func _ready() -> void:
	GameManager.current_chapter = chapter_number
	if check_suspicion_ending and GameManager.suspicion_meter >= 75:
		_trigger_capture_ending.call_deferred()
		return
	var bgm_path: String = AudioManager.BGM_INVESTIGATION
	if chapter_number >= 4:
		bgm_path = AudioManager.BGM_TENSION
	elif chapter_number in [1, 2]:
		bgm_path = AudioManager.BGM_CHAPTER1_2
	AudioManager.play_bgm(bgm_path)
	UIManager.show_hud(true)
	UIManager.fade_in(0.5)

func _trigger_capture_ending() -> void:
	GameManager.set_flag("chapter_4_completed", true)
	GameManager.resolve_ending(4)

func _reparent_children_to_map(source_group: Node2D, map_node: Node) -> void:
	if not source_group or not is_instance_valid(source_group) or not map_node:
		return
	for child in source_group.get_children():
		child.reparent(map_node, false)
		if child is Node2D:
			child.visible = true

func _ensure_interact_reach(target: Node2D, min_radius: float) -> void:
	for child in target.get_children():
		if child is CollisionShape2D and child.shape is CircleShape2D:
			if child.shape.radius < min_radius:
				var expanded := child.shape.duplicate() as CircleShape2D
				expanded.radius = min_radius
				child.shape = expanded
