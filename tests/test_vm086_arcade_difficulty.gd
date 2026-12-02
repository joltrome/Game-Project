extends SceneTree

const SESSION := preload("res://scenes/presentation/standard_session.tscn")
const CURRENT := [0.0, 10.0, 20.0, 30.0, 45.0, 60.0]
const COMPRESSED := [0.0, 5.0, 10.0, 15.0, 25.0, 40.0]
const SAMPLE_TIMES := [0.0, 5.0, 10.0, 15.0, 20.0, 25.0, 40.0, 59.0]
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, title: String) -> void:
	print("PASS " if ok else "FAIL ", title)
	failures += int(not ok)


func _press_key(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	root.push_input(event, true)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event, true)


func _session(review: bool) -> StandardSession:
	var session := SESSION.instantiate() as StandardSession
	session.arcade_difficulty_review_enabled = review
	session.auto_focus_pause_enabled = false
	var path := "/tmp/vm086-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	session.score_storage_path = path + "-standard.cfg"
	session.overload_storage_path = path + "-overload.cfg"
	session.audio_settings_path = path + "-audio.cfg"
	root.add_child(session)
	return session


func _run() -> void:
	var normal := _session(false)
	normal.show_mode_select()
	_press_key(KEY_F8)
	_press_key(KEY_F6)
	normal.start_standard_game()
	check(not normal.game.conveyor.overload_mode_enabled and not normal._debug_records_disabled(),
		"Production Standard remains the control, with records")
	normal.start_overload_game()
	check(Array(normal.game.conveyor.overload_curve_times) == CURRENT and not normal._debug_records_disabled(),
		"Production Overload still uses the original schedule and records")
	var snapshots: Array[Dictionary] = []
	for t: float in CURRENT:
		snapshots.append(_snapshot(normal.game.conveyor, t))
	var warnings := _warnings(normal.game)
	normal.free()

	var session := _session(true)
	session.show_mode_select()
	_press_key(KEY_F8)
	_press_key(KEY_F6)
	check(session.review_arcade_standard and session._overload_condition() == "B",
		"Mode Select real input selects Standard B independently of Overload B")
	_press_key(KEY_F6)
	check(session._overload_condition() == "C" and "20S" in session._review_condition_label.text,
		"F6 selects accelerated C at the primary 20-second MAX onset")
	_press_key(KEY_F6)
	check(session._overload_condition() == "A", "F6 wraps back to Overload A")
	_press_key(KEY_F6)
	_press_key(KEY_F6)
	_press_key(KEY_F7)
	session.start_overload_game()
	for onset: int in [15, 20, 30]:
		session.review_overload_max_time = onset
		session.start_overload_game()
		var board := session.game.conveyor
		var cue := session.game.overload_emergency_visual
		check(Array(board.overload_curve_times) == [0.0, 5.0, 10.0, float(onset)]
			and _snapshot(board, 5.0) == snapshots[2] and _snapshot(board, 10.0) == snapshots[4]
			and _snapshot(board, onset) == snapshots[5] and _snapshot(board, 123.0) == snapshots[5]
			and cue.stage_at(4.99) == 0 and cue.stage_at(5.0) == 2
			and cue.stage_at(9.99) == 2 and cue.stage_at(10.0) == 4
			and cue.stage_at(onset - 0.01) == 4 and cue.stage_at(onset) == 5
			and _warnings(session.game) == warnings, "C %ds matches pressure rows 0/2/4/5 and warnings" % onset)
		check(is_equal_approx(board.sweeper_speed_at(2.5), board.sweeper_speed * 1.25)
			and is_equal_approx(board.sweeper_speed_at(7.5), board.sweeper_speed * 1.45),
			"C %ds interpolates directly between retained rows without a speed jump" % onset)
	var board := session.game.conveyor
	board.initial_warning_delay = 999
	board._pattern_cooldown_remaining = 999
	_make_stationary(board)
	board.survival_time = 4.9
	var product := board.force_drop_for_test(2)
	for i in 12:
		await physics_frame
	check(board.overload_phase_at(board.survival_time) == 2 and is_instance_valid(product)
		and product in board.active_falling_products(), "Crossing a skipped phase preserves an active falling hazard")
	session.last_survival_seconds = 31.0
	session._show_results(4, false)
	check(session.last_overload_score == 4100 and not FileAccess.file_exists(session.overload_storage_path),
		"Accelerated results use the unchanged Overload formula and write no record")
	session.start_standard_game()
	var round_clock := session.hud.round_controller
	check(session.game.conveyor.overload_mode_enabled and not session.game.overload_mode_enabled
		and Array(session.game.conveyor.overload_curve_times) == COMPRESSED
		and round_clock.fixed_round_enabled and round_clock.use_active_physics_clock
		and session.game.overload_emergency_visual.stage_at(40) == 5
		and session.hud.standard_review_condition == "B" and session.touch.central_refund_counter.digits.text == "00"
		and not session.game.takeoff_review_enabled, "Standard B runs shared pressure with fixed round, B HUD and unchanged takeoff toggle")
	for i in COMPRESSED.size():
		check(_snapshot(session.game.conveyor, COMPRESSED[i]) == snapshots[i],
			"Standard B preserves complete pressure row %d" % i)
	check(_warnings(session.game) == warnings, "Standard B keeps all three warnings")
	_press_key(KEY_ESCAPE)
	var paused_at := round_clock.round_time_remaining
	for i in 4:
		await process_frame
	check(session.state == StandardSession.State.PAUSED and round_clock.round_time_remaining == paused_at,
		"Real Pause freezes the 60-second board clock")
	_press_key(KEY_ESCAPE)
	_press_key(KEY_R)
	check(session.state == StandardSession.State.GAME and session.game.standard_arcade_review
		and session.game.conveyor.survival_time == 0 and session.hud.round_controller.round_time_remaining == 60.0,
		"Resume and Retry restart Standard B with a full countdown and fresh board")
	session.free()
	await process_frame

	for name in ["SA", "SB", "OA", "OB", "OC"]:
		var result := await _probe(name)
		print("VM086_DELIVERY ", name, " ", JSON.stringify(result))
		check(int(result.commits) > 0 and int(result.sweeps) > 0 and int(result.rack) > 0
			and int(result.coins) > 0 and bool(result.within_caps),
			"%s delivers natural hazards and Refunds within concurrency limits" % name)
		if name in ["SB", "OB", "OC"]:
			var expected_stages := [0, 2, 4, 5] if name == "OC" else [0, 1, 2, 3, 4, 5]
			check(result.cues == expected_stages, "%s presents only the expected ordered emergency stages" % name)
	quit(failures)


func _warnings(game: MotionExperimentShell) -> Array:
	return [game.conveyor.telegraph_duration, game.conveyor.sweeper_entry_cue_duration,
		game.background_drop_director.warning_duration]


func _snapshot(board: ConveyorPrototype, t: float) -> Dictionary:
	var snapshot := board.overload_intensity_snapshot(t)
	snapshot.erase("run_time")
	snapshot.erase("intensity_progress")
	return snapshot


func _make_stationary(board: ConveyorPrototype) -> void:
	board.left_failure_enabled = false
	board.player.collision_layer = 0
	board.player.set_physics_process(false)
	board.player.position = Vector2(640, 420)


func _probe(name: String) -> Dictionary:
	var session := _session(true)
	session.review_arcade_standard = name == "SB"
	session.review_compressed_overload = name == "OB"
	session.review_accelerated_overload = name == "OC"
	if name.begins_with("O"):
		session.start_overload_game()
	else:
		session.start_standard_game()
	var game := session.game
	var board := game.conveyor
	var clock := session.hud.round_controller
	var d3 := game.background_drop_director
	_make_stationary(board)
	var completed := []
	clock.round_completed.connect(func(score: int) -> void: completed.append([board.survival_time, score]))
	var result := {"commits": 0, "sweeps": 0, "ordinary": 0, "rack": 0, "coins": 0,
		"quiet": 0.0, "gap": 0.0, "peak": 0, "overlap": 0.0, "within_caps": true, "belt": [],
		"opening_overlap": 0.0, "opening_commits": 0, "first_pressure": -1.0, "cues": [],
		"rejects": {}, "rack_rejects": {}}
	for t: float in SAMPLE_TIMES:
		result.belt.append(snappedf(board.conveyor_speed_at(t), 0.01))
	var gap := 0.0
	var cap_dt := 1.0 / Engine.physics_ticks_per_second
	var prior := board.survival_time
	var coins := session.hud.coins
	var callbacks := [0]
	coins.collectible_spawned.connect(func(_coin: ConveyorCollectible) -> void: callbacks[0] += 1)
	for frame in range(ceil(60.0 / cap_dt) + 2):
		await physics_frame
		if board.survival_time <= prior:
			if clock.is_complete():
				break
			continue
		if board.survival_time > 60.00001:
			break
		prior = board.survival_time
		var active := board.falling_product_count() + board.active_sweeper_count() \
			+ int(board.warning_is_visible()) + int(board.sweeper_cue_is_visible()) \
			+ int(d3.state == MotionBackgroundDropDirector.VisualState.SELECTED)
		result.peak = maxi(result.peak, active)
		if active >= 2:
			result.overlap += cap_dt
			if board.survival_time < 20.00001:
				result.opening_overlap += cap_dt
		if active > 0 and result.first_pressure < 0.0:
			result.first_pressure = board.survival_time
		if is_instance_valid(game.overload_emergency_visual):
			var stage := int(game.overload_emergency_visual.current_stage)
			if result.cues.is_empty() or result.cues[-1] != stage:
				result.cues.append(stage)
		gap = gap + cap_dt if active == 0 else 0.0
		result.quiet += cap_dt if active == 0 else 0.0
		result.gap = maxf(result.gap, gap)
		result.within_caps = result.within_caps \
			and board.active_sweeper_count() <= board.maximum_active_sweepers_at(board.survival_time) \
			and board.falling_product_count() <= board.maximum_concurrent_falling_cans_at(board.survival_time)
		if clock.is_complete():
			break
	if name == "SB":
		await process_frame
		check(completed == [[60.0, 0]] and session.last_survived and session.last_score == 0
			and session.result_headline == "CLOCKED OUT." and clock.completion_count == 1
			and not FileAccess.file_exists(session.score_storage_path),
			"Natural Standard B completes exactly at 60.0 active seconds with normal score/outcome and no record")
	result.coins = callbacks[0]
	for entry in board.encounter_log():
		if entry.time > 60.00001:
			continue
		match entry.event:
			"pattern_commit":
				result.commits += 1
				if entry.time < 20.00001:
					result.opening_commits += 1
			"sweeper_spawn": result.sweeps += 1
			"can_spawn": result.ordinary += 1
			"pattern_rejected":
				result.rejects[entry.reason] = result.rejects.get(entry.reason, 0) + 1
	for entry in d3.event_log():
		if entry.event == "release":
			result.rack += 1
	result.rack_rejects = d3.rejection_counts_by_reason()
	session.free()
	await process_frame
	return result
