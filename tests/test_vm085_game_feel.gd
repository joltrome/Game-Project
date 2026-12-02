extends SceneTree

const SESSION := preload("res://scenes/presentation/standard_session.tscn")
const A := [0.0, 10.0, 20.0, 30.0, 45.0, 60.0]
const B := [0.0, 5.0, 10.0, 15.0, 25.0, 40.0]
const DT := 1.0 / 120.0
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(condition: bool, description: String) -> void:
	print("PASS " if condition else "FAIL ", description)
	failures += int(not condition)


func _new_session(review: bool) -> StandardSession:
	var session := SESSION.instantiate() as StandardSession
	session.game_feel_review_enabled = review
	session.auto_focus_pause_enabled = false
	var temp_prefix := "/tmp/vm085-qa-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	session.score_storage_path = temp_prefix + "-standard.cfg"
	session.overload_storage_path = temp_prefix + "-overload.cfg"
	session.audio_settings_path = temp_prefix + "-audio.cfg"
	root.add_child(session)
	return session


func _press_key(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	root.push_input(event, true)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event, true)


func _run() -> void:
	var production := _new_session(false)
	production.show_mode_select()
	_press_key(KEY_F6)
	production.start_overload_game()
	check(Array(production.game.conveyor.overload_curve_times) == A
		and not production.game.takeoff_review_enabled
		and not production._debug_records_disabled(),
		"Production ignores review input, preserves Overload, and retains records")
	var stock := production.game.conveyor
	var current: Array[Dictionary] = []
	for t in A:
		current.append(stock.overload_intensity_snapshot(t))
	var stock_speed := [stock.conveyor_speed_at(60), stock.sweeper_speed_at(60), stock.fall_speed_at(60)]
	var stock_warn := [stock.sweeper_entry_cue_duration, production.game.background_drop_director.warning_duration,
		stock.telegraph_duration]
	production.free()
	var session := _new_session(true)
	session.show_mode_select()
	_press_key(KEY_F6)
	_press_key(KEY_F7)
	check(session.review_compressed_overload and not session.review_takeoff,
		"Real Mode Select keys choose the comparison condition and pose")
	_press_key(KEY_F7)
	session.start_overload_game()
	var board := session.game.conveyor
	var emergency := session.game.overload_emergency_visual
	for i in B.size():
		var snapshot := board.overload_intensity_snapshot(B[i])
		for field in ["run_time", "intensity_progress"]:
			snapshot.erase(field)
			current[i].erase(field)
		check(snapshot == current[i] and emergency.stage_at(B[i]) == i
			and (i == 0 or emergency.stage_at(B[i] - 0.001) == i - 1),
			"Phase %d at %.0fs advances all matching gates, ramps and emergency stage" % [i, B[i]])
	check([board.conveyor_speed_at(90), board.sweeper_speed_at(90), board.fall_speed_at(90)] == stock_speed
		and [board.sweeper_entry_cue_duration, session.game.background_drop_director.warning_duration,
			board.telegraph_duration] == stock_warn, "MAX intensity and all warning durations are identical")
	session.last_survival_seconds = 90.0
	session._show_results(100, false)
	check(not session.overload_records.has_best_score and not FileAccess.file_exists(session.overload_storage_path),
		"Compressed result does not write an Overload record")
	session.start_standard_game()
	check(Array(session.game.conveyor.overload_curve_times) == A
		and not session.game.conveyor.overload_mode_enabled and session.central_refund_review_enabled,
		"Compressed selection leaves Standard unchanged with Arcade Punch enabled")
	var standard_with := await _first_jump(session, true, 1)
	check(await _test_air_tuck(session), "Second accepted impulse uses tuck; rejected third tap does not retrigger")
	var standard_without := await _first_jump(session, false, 1)
	check(standard_with == standard_without, "Enabled and disabled jump trajectories and collision match frame for frame")
	session.review_takeoff = true
	session.experimental_additional_air_jumps = 0
	session.start_standard_game()
	var retry_visual := session.game.v2_visual_integration
	while not session.game.conveyor.player.is_on_floor():
		await physics_frame
	Input.action_press("jump")
	await physics_frame
	await process_frame
	Input.action_release("jump")
	var age_on_pause := retry_visual._takeoff_age
	session.pause_game()
	for i in 4:
		await process_frame
	check(retry_visual._takeoff_pose == &"takeoff_compress"
		and retry_visual._takeoff_age == age_on_pause, "Pause freezes an active takeoff")
	session.resume_game()
	check(retry_visual._takeoff_pose == &"takeoff_compress", "Resume retains the paused pose until its interval ends")
	_press_key(KEY_R)
	check(session.game.v2_visual_integration._takeoff_pose == &""
		and session.game.v2_visual_integration != retry_visual
		and session.game.v2_visual_integration.technician_sprite().animation == &"idle"
		and session.game.conveyor.player.additional_air_jumps == 0,
		"Real Retry clears a live pose and restores default Single idle")
	session.free()

	var a_delivery := await _delivery(false)
	var b_delivery := await _delivery(true)
	print("VM085_DELIVERY A ", JSON.stringify(a_delivery))
	print("VM085_DELIVERY B ", JSON.stringify(b_delivery))
	check(a_delivery.commits > 0 and b_delivery.commits > 0 and a_delivery.sweeps > 0 and b_delivery.sweeps > 0
		and a_delivery.d3 > 0 and b_delivery.d3 > 0, "Both natural schedules deliver accepted patterns, sweeps and D3 releases")
	quit(failures)


func _first_jump(session: StandardSession, takeoff: bool, extra: int) -> Array:
	session.review_takeoff = takeoff
	session.experimental_additional_air_jumps = extra
	session.start_standard_game()
	var board := session.game.conveyor
	var board_visual := session.game.v2_visual_integration
	var player := board.player
	var sprite := board_visual.technician_sprite()
	while not player.is_on_floor():
		await physics_frame
	var prior := player.position.y
	var frame := Engine.get_physics_frames()
	var accepted := []
	player.jump_accepted.connect(func() -> void:
		accepted.append([Engine.get_physics_frames(), player.position.y, player.velocity.y, sprite.animation]))
	Input.action_press("jump")
	await physics_frame
	await process_frame
	Input.action_release("jump")
	if accepted.size() != 1 or accepted[0][1] >= prior or accepted[0][2] != -700.0:
		print("JUMP TRACE ", frame, " ", prior, " ", accepted)
	check(accepted.size() == 1 and accepted[0][0] >= frame and accepted[0][0] <= frame + 1
		and accepted[0][1] < prior and accepted[0][2] == -700.0
		and (not takeoff or accepted[0][3] == &"takeoff_compress"), "Input moves the real body before the accepted-frame pose (enabled=%s)" % takeoff)
	var trace: Array = [board.player_collision_size()]
	var saw_extension := false
	for i in 9:
		trace.append([player.position, player.velocity])
		if sprite.animation == &"takeoff_extend":
			saw_extension = sprite.scale == Vector2.ONE and sprite.position.y == -64.0
		await physics_frame
	if takeoff:
		var compressed := sprite.sprite_frames.get_frame_texture(&"takeoff_compress", 0).get_image()
		var extended := sprite.sprite_frames.get_frame_texture(&"takeoff_extend", 0).get_image()
		check(compressed.get_size() == Vector2i(50,54) and saw_extension
			and compressed.get_region(Rect2i(0,0,50,32)).get_data() == extended.get_region(Rect2i(0,0,50,32)).get_data(),
			"54→64 pose uses a pinned sole and pixel-identical rigid upper region")
	return trace


func _test_air_tuck(session: StandardSession) -> bool:
	var board := session.game.conveyor
	var player := board.player
	var visual := session.game.v2_visual_integration
	var sprite := visual.technician_sprite()
	var airborne := []
	player.airborne_jump_accepted.connect(func() -> void:
		airborne.append([sprite.animation, sprite.position.y, player.velocity.y]))
	Input.action_press("jump")
	await physics_frame
	await process_frame
	Input.action_release("jump")
	var started := airborne == [[&"takeoff_tuck", -50.0, -700.0]]
	await physics_frame
	Input.action_press("jump")
	await physics_frame
	Input.action_release("jump")
	var rejected := player.accepted_airborne_jump_count == 1 and visual._takeoff_age > 0.0
	for i in 8:
		await physics_frame
	if not (started and rejected and sprite.animation == &"jump" and sprite.position.y == -60.0):
		print("TUCK TRACE ", airborne, " ", rejected, " ", sprite.animation, " ", sprite.position)
	return started and rejected and sprite.animation == &"jump" and sprite.position.y == -60.0


func _delivery(compressed: bool) -> Dictionary:
	var session := _new_session(true)
	session.review_compressed_overload = compressed
	session.start_overload_game()
	var conveyor := session.game.conveyor
	var director := session.game.background_drop_director
	var coins := session.hud.coins
	conveyor.left_failure_enabled = false
	conveyor.player.collision_layer = 0
	conveyor.player.set_physics_process(false)
	conveyor.player.position = Vector2(640, 420)
	conveyor.set_physics_process(false)
	coins.set_process(false)
	director.set_process(false)
	var result := {"commits": 0, "sweeps": 0, "ordinary": 0, "d3": 0, "max_hazards": 0,
		"multi_hazard_seconds": 0.0, "quiet_seconds": 0.0, "longest_gap": 0.0, "rejects": {}}
	var gap := 0.0
	while conveyor.survival_time < 40.0 - 0.0001:
		conveyor._physics_process(DT)
		coins._process(DT)
		director._process(DT)
		for product in conveyor.active_falling_products():
			product._physics_process(DT)
		for product in conveyor.active_landed_products():
			var support := product.get_node_or_null("LandedBody") as AnimatableBody2D
			if support != null:
				support.sync_to_physics = false
			product._physics_process(DT)
		for sweeper in conveyor.active_sweepers():
			if is_instance_valid(sweeper):
				sweeper._physics_process(DT)
		var live := conveyor.active_sweeper_count() + conveyor.falling_product_count() \
			+ int(conveyor.warning_is_visible()) + int(conveyor.sweeper_cue_is_visible()) \
			+ int(director.state == MotionBackgroundDropDirector.VisualState.SELECTED)
		result.max_hazards = maxi(result.max_hazards, live)
		result.multi_hazard_seconds += DT if live >= 2 else 0.0
		gap = gap + DT if live == 0 else 0.0
		result.quiet_seconds += DT if live == 0 else 0.0
		result.longest_gap = maxf(result.longest_gap, gap)
	for entry in conveyor.encounter_log():
		match entry.event:
			"pattern_commit": result.commits += 1
			"sweeper_spawn": result.sweeps += 1
			"can_warning": result.ordinary += 1
			"pattern_rejected":
				result.rejects[entry.reason] = result.rejects.get(entry.reason, 0) + 1
	for entry in director.event_log():
		if entry.event == "release":
			result.d3 += 1
	session.free()
	await process_frame
	return result
