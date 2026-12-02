extends SceneTree

const SESSION := preload("res://scenes/presentation/standard_session.tscn")
const STANDARD := [0.0, 5.0, 10.0, 15.0, 25.0, 40.0]
const OVERLOAD := [0.0, 5.0, 10.0, 20.0]
var failures := 0
var prefix := "/tmp/vm090-qa-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, title: String) -> void:
	print("PASS " if ok else "FAIL ", title)
	failures += int(not ok)


func _session(external: bool, use_default_paths := false) -> StandardSession:
	var session := SESSION.instantiate() as StandardSession
	session.external_playtest_candidate_enabled = external
	session.auto_focus_pause_enabled = false
	if not use_default_paths:
		session.score_storage_path = prefix + "-standard.cfg"
		session.overload_storage_path = prefix + "-overload.cfg"
	session.audio_settings_path = prefix + "-audio.cfg"
	# Confirm the candidate wins even if a dev fixture supplies these.
	if external:
		session.arcade_difficulty_review_enabled = true
		session.game_feel_review_enabled = true
		session.debug_intensity_review_enabled = true
		session.debug_intensity_checkpoint_seconds = 20
		session.debug_movement_review_enabled = true
		session.experimental_additional_air_jumps = 1
		session.review_takeoff = false
	root.add_child(session)
	return session


func _press(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	root.push_input(event, true)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event, true)


func _run() -> void:
	var parent := _session(false, true)
	check(parent.scores.storage_path == "user://standard_best.cfg"
		and parent.overload_records.storage_path == "user://overload_best.cfg",
		"Legacy builds still read the historical record files")
	parent.free()
	var defaults := _session(true, true)
	check(defaults.scores.storage_path == "user://vm090_standard_best.cfg"
		and defaults.overload_records.storage_path == "user://vm090_overload_best.cfg",
		"The candidate reads separate Standard and Overload namespaces")
	defaults.free()

	var session := _session(true)
	session.show_mode_select()
	for key: Key in [KEY_F6, KEY_F7, KEY_F8, KEY_F9, KEY_F10]:
		_press(key)
	check(not session.game_feel_review_enabled and not session.arcade_difficulty_review_enabled
		and not session._debug_records_disabled() and not session.touch.allow_web_touch_override
		and session._standard_record_label.text == "SURVIVE 60S   BEST",
		"Player-facing mode select ignores review keys and shows normal record UI")

	session.start_standard_game()
	var board := session.game.conveyor
	var clock := session.hud.round_controller
	check(session.current_mode == StandardSession.RunMode.STANDARD and board.overload_mode_enabled
		and Array(board.overload_curve_times) == STANDARD and not session.game.overload_mode_enabled
		and clock.fixed_round_enabled and clock.use_active_physics_clock and clock.round_time_remaining == 60.0
		and not session.hud.coins.static_teaching_coin_enabled and not session.hud.overload_mode_enabled,
		"Candidate starts founder-tested Standard B, with fixed 60 seconds and chute-based Refunds")
	check(session.game.takeoff_review_enabled and board.player.additional_air_jumps == 0
		and session.game.v2_visual_integration.debug_overlay() == null
		and session.touch.central_refund_counter.visible and session.touch.central_refund_counter.digits.text == "00",
		"Single Jump, provisional takeoff, Arcade Punch; no debug overlay")
	_press(KEY_ESCAPE)
	check(session.state == StandardSession.State.PAUSED and paused
		and not FileAccess.file_exists(session.scores.storage_path),
		"Pause does not write a partial run")
	_press(KEY_R)
	check(session.state == StandardSession.State.GAME and not paused
		and session.game.conveyor.survival_time == 0.0 and not FileAccess.file_exists(session.scores.storage_path),
		"Retry starts fresh without writing an abandoned run")
	board = session.game.conveyor
	board._pattern_cooldown_remaining = 999.0
	await _collect_two(session)
	check(session.hud.coins.score == 2 and session.touch.central_refund_counter.digits.text == "02",
		"Real pickups update Refund total exactly once and Arcade Punch agrees")
	board.survival_time = 60.0 - 1.0 / Engine.physics_ticks_per_second
	await physics_frame
	await process_frame
	await process_frame
	check(session.state == StandardSession.State.RESULTS and session.last_survived and session.last_survival_seconds == 60.0
		and session.result_headline == "CLOCKED OUT." and session.result_score.text == "02"
		and "SHIFT COMPLETE" in session.result_survival.text and session.scores.best_score == 2
		and not FileAccess.file_exists(session.overload_records.storage_path),
		"Completed shift saves two Refunds, reports the 60s outcome, and leaves Overload alone")

	session.start_overload_game()
	board = session.game.conveyor
	check(Array(board.overload_curve_times) == OVERLOAD and not session.hud.round_controller.fixed_round_enabled
		and board.survival_time == 0.0 and session.hud.overload_mode_enabled
		and board.overload_phase_at(5.0) == 2 and board.overload_phase_at(10.0) == 4
		and board.overload_phase_at(20.0) == 5 and board.overload_phase_at(120.0) == 5,
		"Candidate defaults to endless Overload C at MAX 20, not a checkpoint")
	board._pattern_cooldown_remaining = 999.0
	await _collect_two(session)
	board.survival_time = 23.25
	board._kill_player(ConveyorPrototype.DeathCause.RETRIEVAL_CARRIAGE)
	await process_frame
	await process_frame
	session._death_ready_at_msec = 0
	session._finish_death_beat()
	check(session.state == StandardSession.State.RESULTS and not session.last_survived
		and session.result_headline == "FRIED." and session._playtest_outcome_detail() == "ELECTRICAL SWEEP"
		and session.overload_records.best_score == 2825 and session.last_overload_score == 2825
		and session.scores.best_score == 2,
		"Overload death records 2325 time points + 500 Refund points without altering Standard")
	_press(KEY_R)
	check(session.state == StandardSession.State.GAME and session.game.conveyor.survival_time == 0.0
		and session.hud.coins.score == 0 and session.overload_records.best_score == 2825,
		"Retry clears only run state, preserving the saved Overload record")
	session.free()
	await process_frame

	var fresh := _session(true)
	fresh.show_mode_select()
	check(fresh._standard_record_value.text == "2" and fresh._overload_record_value.text == "2,825",
		"A fresh session reloads both independent persisted records")
	fresh.free()
	for suffix in ["-standard.cfg", "-overload.cfg", "-audio.cfg"]:
		if FileAccess.file_exists(prefix + suffix):
			DirAccess.remove_absolute(prefix + suffix)
	quit(failures)


func _collect_two(session: StandardSession) -> void:
	var board := session.game.conveyor
	var director := session.hud.coins
	var pickups: Array[ConveyorCollectible] = []
	for i in 2:
		pickups.append(director._spawn_offer_coin({"position": board.player.global_position, "band": 0},
			-900, i, 1.0, -1.0, 1.0))
	director._active_offers.append({"id": -900, "coins": pickups, "collected": 0, "expired": 0, "log_index": -1})
	for i in 6:
		await physics_frame
