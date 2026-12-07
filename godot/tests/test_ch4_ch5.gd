extends Node

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	print("--- TEST CH4 & CH5 FULL FLOW START ---")
	var dummy := Node.new()
	get_tree().root.add_child(dummy)
	get_tree().current_scene = dummy
	await get_tree().process_frame

	# 1. Test determine_automatic_ending() across all 5 branches
	GameManager.reset_to_new_game(3)
	GameManager.memory_meter = 80
	GameManager.suspicion_meter = 80
	assert(GameManager.determine_automatic_ending() == 4, "Suspicion >= 75 must route to Ending 4!")
	GameManager.memory_meter = 30
	GameManager.suspicion_meter = 20
	assert(GameManager.determine_automatic_ending() == 5, "Memory < 50 must route to Ending 5!")
	GameManager.memory_meter = 75
	GameManager.suspicion_meter = 30
	assert(GameManager.determine_automatic_ending() == 2, "Memory >= 70 & Suspicion < 40 must route to Ending 2!")
	GameManager.memory_meter = 75
	GameManager.suspicion_meter = 55
	assert(GameManager.determine_automatic_ending() == 1, "Memory >= 70 & Suspicion >= 40 must route to Ending 1!")
	GameManager.memory_meter = 55
	GameManager.suspicion_meter = 20
	assert(GameManager.determine_automatic_ending() == 3, "Default balanced state must route to Ending 3!")

	# 2. Load Chapter 4 and verify Evidence401 -> 402 -> 403 -> 404 -> ExitTrigger -> Ch5
	GameManager.reset_to_new_game(3)
	GameManager.memory_meter = 80
	GameManager.suspicion_meter = 20
	var err := get_tree().change_scene_to_file("res://scenes/chapters/chapter_4/chapter_4.tscn")
	assert(err == OK, "Failed to load chapter_4.tscn!")
	await get_tree().create_timer(0.6).timeout

	var ch4: Node = get_tree().current_scene
	assert(ch4 != null and ch4.name == "Chapter4", "Current scene must be Chapter4!")
	assert(str(ch4.world.current_map_id) == "ch4_office_top", "Chapter 4 must start on ch4_office_top!")
	await _advance_dialogue(UIManager.get_dialogue_box())

	for ev_name in ["Evidence401", "Evidence402", "Evidence403", "Evidence404"]:
		var ev: Node = ch4.get_node_or_null(ev_name)
		assert(ev != null, ev_name + " must exist in Chapter4!")
		ev.set("player_in_zone", true)
		ev.interact()
		await _advance_dialogue(UIManager.get_dialogue_box())
		await get_tree().create_timer(0.45).timeout
		await _advance_dialogue(UIManager.get_dialogue_box())

	assert(GameManager.has_flag("ch4_console_breached"), "ch4_console_breached must be set after EVID-401!")
	assert(GameManager.has_flag("master_key_assembled"), "master_key_assembled must be set after EVID-404!")

	var exit_ch4: Node = ch4.get_node_or_null("ExitTrigger")
	assert(exit_ch4 != null, "Chapter 4 ExitTrigger must exist!")

	# Verify exit is blocked before combining EVID-402 + EVID-403 -> EVID-COMB-401
	exit_ch4.try_transition()
	await get_tree().create_timer(0.15).timeout
	assert(get_tree().current_scene == ch4, "Chapter 4 exit must be blocked until evidence is combined!")
	await _advance_dialogue(UIManager.get_dialogue_box())

	# Simulate combining EVID-402 + EVID-403 into EVID-COMB-401 via ItemCombiner/GameManager
	GameManager.replace_combined_evidence("EVID-402", "EVID-403", "EVID-COMB-401")
	assert(GameManager.has_flag("ch4_evidence_combined"), "ch4_evidence_combined must be set after combining EVID-402 + EVID-403!")

	exit_ch4.try_transition()
	await get_tree().create_timer(0.7).timeout

	var cs5: Node = get_tree().current_scene
	assert(cs5 != null and cs5.scene_file_path == GameManager.CUTSCENE_SCENE_PATH, "Ch4 exit must play Ch5 intro cutscene!")
	cs5._finish_cutscene()
	await get_tree().create_timer(0.9).timeout

	# 3. Verify Chapter 5 MorningBriefing -> EndingTerminal -> automatic Ending 2 cutscene & screen
	var ch5: Node = get_tree().current_scene
	assert(ch5 != null and ch5.scene_file_path == "res://scenes/chapters/chapter_5/chapter_5.tscn", "Must transition into Chapter5!")
	assert(str(ch5.world.current_map_id) == "indoor", "Chapter 5 must start on indoor!")
	await get_tree().create_timer(0.55).timeout
	var ch5_dlg: Node = UIManager.get_dialogue_box()
	assert(ch5_dlg != null and ch5_dlg.is_active, "Chapter 5 morning intro dialogue (ENDINGS) must start!")
	await _advance_dialogue(ch5_dlg)

	var briefing: Node = ch5.get_node_or_null("MorningBriefing")
	assert(briefing != null, "MorningBriefing must exist in Chapter5!")
	briefing.set("player_in_zone", true)
	briefing.interact()
	await _advance_dialogue(UIManager.get_dialogue_box())
	assert(GameManager.has_flag("ch5_briefing_done"), "ch5_briefing_done must be set after talking to Prescott!")

	var terminal: Node = ch5.get_node_or_null("EndingTerminal")
	assert(terminal != null, "EndingTerminal must exist in Chapter5!")
	terminal.open_terminal()
	await get_tree().create_timer(0.8).timeout

	var end_cs: Node = get_tree().current_scene
	assert(end_cs != null and end_cs.scene_file_path == GameManager.CUTSCENE_SCENE_PATH, "EndingTerminal must launch ending cutscene!")
	assert(str(end_cs.get("_active_id")) == "ending_2", "EndingTerminal must route to ending_2 for mem=80, sus=20!")
	end_cs._finish_cutscene()
	await get_tree().create_timer(0.9).timeout

	var end_screen: Node = get_tree().current_scene
	assert(end_screen != null and end_screen.scene_file_path == "res://scenes/endings/ending_2.tscn", "Cutscene must finish on ending_2.tscn!")

	SaveManager.delete_save(3)
	print("--- TEST CH4 & CH5 FULL FLOW PASS ---")
	get_tree().quit()

func _advance_dialogue(dlg: Node) -> void:
	while dlg and dlg.is_active:
		if dlg.waiting_for_choice:
			dlg._on_choice_clicked(0, "")
		elif dlg.is_typing:
			dlg._finish_typing_immediately()
		else:
			dlg._show_next_line()
		await get_tree().create_timer(0.05).timeout
	await get_tree().create_timer(0.15).timeout
