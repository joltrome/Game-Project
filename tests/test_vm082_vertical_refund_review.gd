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


func _steps(count: int) -> void:
	for i in count:
		await physics_frame


func _key(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	root.push_input(event, true)


func _jump() -> void:
	Input.action_press("jump")
	await _steps(2)
	Input.action_release("jump")


func _run() -> void:
	var standard := SESSION.instantiate() as StandardSession
	root.add_child(standard)
	standard.start_standard_game()
	check(standard.game.conveyor.player.additional_air_jumps == 0
		and standard.game.conveyor.landed_product_count() == 0
		and standard.game.conveyor.get_node("CollectibleDirector").is_processing()
		and not standard._debug_records_disabled(), "Production still starts single, with natural coins, no fixture, and records enabled")
	standard.free()
	review = REVIEW.instantiate()
	root.add_child(review)
	var initial: Vector4
	for index in 4:
		_key(KEY_1 + index)
		var conveyor: ConveyorPrototype = review.session.game.conveyor
		var player := conveyor.player
		var director: CollectibleDirector = review.director
		var state := Vector4(player.position.x, review.stepping_can.conveyor_center_x(),
			conveyor.director_seed, director.placement_seed)
		if index == 0:
			initial = state
		check(review.condition == index and state == initial
			and player.additional_air_jumps == index % 2
			and director.is_processing() == (index < 2)
			and director.active_collectible_count() == (0 if index < 2 else 3)
			and review.session._debug_records_disabled(), "Real condition key preserves shared fixture and selects correct route and movement: %d" % index)
	var old_id: int = review.session.game.get_instance_id()
	_key(KEY_R)
	check(review.condition == 3 and review.session.game.get_instance_id() != old_id
		and review.director.score == 0, "R resets the selected condition")
	_key(KEY_3)
	await _steps(4)
	Input.action_press("move_left")
	await _steps(20)
	Input.action_release("move_left")
	check(review.director.score == 1, "Ground coin reachable without jumping")

	_key(KEY_3)
	await _steps(4)
	var player: SharedPlayerController = review.session.game.conveyor.player
	Input.action_press("move_right")
	await _steps(7)
	Input.action_release("move_right")
	await _jump()
	Input.action_press("move_right")
	await _steps(11)
	Input.action_release("move_right")
	Input.action_press("move_left")
	await _steps(10)
	Input.action_release("move_left")
	await _steps(16)
	check(review.director.score == 1, "Middle coin reachable in the approach jump")
	check(player.is_on_floor() and player.position.y < 530, "Approach jump lands on the real moving can")
	await _jump()
	await _steps(27)
	check(review.director.score == 2 and player.accepted_airborne_jump_count == 0,
		"High coin is reachable with Single Jump from moving can support")
	_key(KEY_4)
	await _steps(4)
	player = review.session.game.conveyor.player
	Input.action_press("move_right")
	await _steps(7)
	Input.action_release("move_right")
	await _jump()
	Input.action_press("move_right")
	await _steps(11)
	Input.action_release("move_right")
	Input.action_press("move_left")
	await _steps(10)
	Input.action_release("move_left")
	await _jump()
	await _steps(20)
	check(review.director.score == 2 and player.accepted_airborne_jump_count == 1,
		"Double Jump affords a direct airborne alternative to the same high coin")
	var standard_best: int = review.session.scores.best_score
	review.session._show_results(standard_best + 1, true)
	check(review.session.scores.best_score == standard_best,
		"Experiment outcome cannot set a new Standard record")
	review.free()
	await process_frame
	quit(failures)
