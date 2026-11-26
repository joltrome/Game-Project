extends SceneTree

const REVIEW := preload("res://scenes/tests/vm082_vertical_refund_review.tscn")
const SESSION := preload("res://scenes/presentation/standard_session.tscn")
var review
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	print("PASS " if ok else "FAIL ", message)
	if not ok:
		failures += 1

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event, true)

func run_clock_probe(index: int) -> Dictionary:
	review.select_condition(index)
	var board: ConveyorPrototype = review.session.game.conveyor
	var player := board.player
	var overlap := false
	var timings_preserved := true
	var cues: Array[float] = []
	board.telegraph_started.connect(func(_lane: int, duration: float) -> void: cues.append(duration))
	board.sweeper_entry_cue_started.connect(func(_altitude: float, duration: float) -> void: cues.append(duration))
	player.position = Vector2(640, 559.9)
	player.set_physics_process(false)
	# Instrumented identical grounded reference, not a player survival claim.
	player.collision_layer = 0
	for tick in 1900:
		await physics_frame
		if index > 0 and (board.warning_is_visible() or board.falling_product_count() > 0) \
			and (board.sweeper_cue_is_visible() or board.active_sweeper_count() > 0):
			overlap = true
		if board.is_round_complete:
			break
	if index > 0:
		for duration in cues:
			timings_preserved = timings_preserved and (is_equal_approx(duration, 0.45) or is_equal_approx(duration, 0.20))
		check(cues.size() == 18 and timings_preserved and not overlap and board.sweeper_clears_grounded_player(),
			"Authored warnings retain timings, do not overlap lethal actors, and leave the belt below the sweep")
	var flow = review.flow
	var data := {
		"clock": board.survival_time, "quiet": flow.quiet_seconds, "max": flow.longest_quiet,
		"drops": flow.drops, "sweeps": flow.sweeps, "offers": flow.offered,
	}
	print("FLOW ", index, " ", data)
	check(board.is_round_complete and absf(board.survival_time - 30.0) < 0.15, "Review completes near 30 seconds")
	return data

func connected_climb() -> void:
	review.select_condition(2)
	var player: SharedPlayerController = review.session.game.conveyor.player
	# Place the test player under the already moving can without changing the
	# encounter; actual landing, jump and coin collection still use physics.
	for i in 180:
		await physics_frame
		if is_instance_valid(review.flow.support):
			break
	var support: ConveyorProduct = review.flow.support
	check(is_instance_valid(support), "Connected can arrives through actual falling and landing")
	if not is_instance_valid(support):
		return
	player.position = Vector2(support.conveyor_center_x(), 505)
	player.velocity = Vector2.ZERO
	for i in 15:
		await physics_frame
		if player.is_on_floor() and player.position.y < 525:
			break
	check(player.is_on_floor() and player.position.y < 525, "The real falling product supports Single Jump")
	check(review.flow.reward_sent, "Landing releases the connected Refund pair once placement is clear")
	player._jump_buffer_remaining = player.jump_buffering
	for i in 35:
		await physics_frame
		if review.flow.cores_taken > 0:
			break
	check(review.flow.cores_taken == 1 and review.director.score >= 1, "Single collects the elevated route from the moving product")

func _run() -> void:
	var standard := SESSION.instantiate() as StandardSession
	root.add_child(standard)
	standard.start_standard_game()
	check(standard.game.conveyor.player.additional_air_jumps == 0
		and (standard.game.conveyor.get_node("RoundController") as FixedRoundController).round_duration == 60.0
		and standard.game.background_drop_director.is_processing()
		and not standard._debug_records_disabled(), "Production remains default Single, 60 seconds, normal D3 and records")
	standard.free()
	review = REVIEW.instantiate()
	review.encounter_review = true
	root.add_child(review)
	key(KEY_2)
	key(KEY_J)
	check(review.condition == 1 and review.session.game.conveyor.player.additional_air_jumps == 1
		and is_equal_approx(review.session.game.conveyor.player.airborne_jump_velocity_multiplier, 0.65),
		"Real keys select B and Double 65")
	key(KEY_J)
	key(KEY_3)
	check(review.condition == 2 and review.movement == 2
		and review.session.game.conveyor.player.airborne_jump_velocity_multiplier == 1.0, "C preserves Double 100")
	key(KEY_J)
	key(KEY_R)
	check(review.condition == 2 and review.movement == 0 and review.flow.offered == 0
		and review.session._debug_records_disabled(), "Retry preserves condition, clears metrics and disables records")
	var best: int = review.session.scores.best_score
	review.session._show_results(best + 1, true)
	check(review.session.scores.best_score == best, "Review results cannot set a record")
	var a := await run_clock_probe(0)
	var b := await run_clock_probe(1)
	var c := await run_clock_probe(2)
	check(b.drops == 9 and c.drops == 9 and b.sweeps == 9 and c.sweeps == 9
		and b.offers == 18 and c.offers == 18, "B/C deliver matched budgets in the common reference state")
	check(b.quiet < a.quiet, "B reduces hazard-free time compared with A in the reference state")
	await connected_climb()
	review.free()
	quit(failures)
