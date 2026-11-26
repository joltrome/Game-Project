extends SceneTree

const REVIEW := preload("res://scenes/tests/vm082_vertical_refund_review.tscn")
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

func steps(count: int) -> void:
	for i in count:
		await physics_frame

func climb(player: SharedPlayerController) -> void:
	await steps(4)
	Input.action_press("move_right")
	await steps(12)
	Input.action_release("move_right")
	player._jump_buffer_remaining = player.jump_buffering
	await steps(2)
	Input.action_press("move_right")
	await steps(11)
	Input.action_release("move_right")
	Input.action_press("move_left")
	await steps(10)
	Input.action_release("move_left")
	await steps(16)

func _run() -> void:
	review = REVIEW.instantiate()
	review.recurring_review = true
	root.add_child(review)
	for i in 6:
		key(KEY_1 + i)
		var player: SharedPlayerController = review.session.game.conveyor.player
		check(review.condition == i
			and player.additional_air_jumps == int(i % 3 != 0)
			and is_equal_approx(player.airborne_jump_velocity_multiplier, 0.65 if i % 3 == 2 else 1.0)
			and review.director.is_processing() == (i < 3)
			and review.offered_waves == (0 if i < 3 else 1)
			and review.session._debug_records_disabled(), "Condition %d via real key resets configuration" % i)

	key(KEY_4)
	var conveyor: ConveyorPrototype = review.session.game.conveyor
	conveyor._pattern_cooldown_remaining = INF
	review.session.game.background_drop_director.set_process(false)
	await steps(4)
	Input.action_press("move_left")
	await steps(20)
	Input.action_release("move_left")
	check(review.director.score == 1 and review.cleared_waves == 1, "Walkable LOW yields exactly one Refund and clear")
	var player := conveyor.player

	# Seek the actual wave gates while keeping the reachability fixture clear
	# of unrelated hazards; the live review never moves the player this way.
	for i in range(1, 6):
		for coin in review.director.active_collectibles():
			coin._resolve(false)
		for can in conveyor.active_landed_products():
			can._clear()
		player.position.x = 616
		conveyor.survival_time = i * review.WAVE_INTERVAL
		review._try_wave(conveyor)
		check(review.offered_waves == i + 1 and review.wave_kind == review.WAVE_KINDS[i],
			"Authored opportunity appears at %.1fs" % conveyor.survival_time)
		if i == 5:
			var points: Array = review.director.active_collectibles()
			check(points.size() == 4 and points[3].position.y == 302 and points[2].position.y == 388,
				"HIGH offers a Single-compatible climb and a separate terrain-dependent bonus")

	if "--capture-high" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://builds/validation-vm0821/high-fixture.png")
	await climb(player)
	check(player.is_on_floor() and player.position.y < 530 and review.can_landings > 0,
		"Later wave has real moving-can support and records a landing")
	player._jump_buffer_remaining = player.jump_buffering
	await steps(28)
	check(review.director.score == 3, "Later HIGH approach and standard high pickup reachable with Single")
	var best: int = review.session.scores.best_score
	review.session._show_results(best + 1, true)
	check(review.session.scores.best_score == best, "Review cannot write a best record")
	key(KEY_R)
	check(review.offered_waves == 1 and review.can_landings == 0 and review.director.score == 0,
		"R resets schedule and metrics")
	key(KEY_5)
	conveyor = review.session.game.conveyor
	conveyor._pattern_cooldown_remaining = INF
	review.session.game.background_drop_director.set_process(false)
	for coin in review.director.active_collectibles():
		coin._resolve(false)
	review.stepping_can._clear()
	player = conveyor.player
	player.position.x = 616
	conveyor.survival_time = 9.4
	review.wave_index = 2
	review._try_wave(conveyor)
	await climb(player)
	player._jump_buffer_remaining = player.jump_buffering
	await steps(19)
	player._jump_buffer_remaining = player.jump_buffering
	await steps(13)
	check(review.director.score == 3 and player.accepted_airborne_jump_count == 1,
		"Double 100 can take the optional bonus after a real can landing")
	review.free()
	quit(failures)
