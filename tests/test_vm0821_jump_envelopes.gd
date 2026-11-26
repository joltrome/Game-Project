extends SceneTree

const REVIEW := preload("res://scenes/tests/vm082_vertical_refund_review.tscn")
var review
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func steps(n: int) -> void:
	for i in n:
		await physics_frame

func jump(player: SharedPlayerController) -> void:
	player._jump_buffer_remaining = player.jump_buffering
	await steps(2)

func fixture(on_can: bool, x: float, strength: float) -> SharedPlayerController:
	review.select_condition(0)
	var conveyor: ConveyorPrototype = review.session.game.conveyor
	review.session.game.background_drop_director.set_process(false)
	conveyor._pattern_cooldown_remaining = INF
	review.director.set_process(false)
	var player := conveyor.player
	player.configure_airborne_jump_experiment(int(strength > 0), strength)
	if on_can:
		if x < 700:
			review.stepping_can._clear()
			review._spawn_support(x)
		player.position = Vector2(review.stepping_can.conveyor_center_x(), 505)
	else:
		player.position = Vector2(x, 554)
	await steps(8)
	if not player.is_on_floor() or (on_can and player.position.y > 520.0):
		push_error("Invalid envelope takeoff support: %s" % player.position)
		failures += 1
	return player

func floor_contact(player: SharedPlayerController, name: String) -> bool:
	for i in player.get_slide_collision_count():
		var hit := player.get_slide_collision(i)
		var node := hit.get_collider() as Node
		if node != null and node.name == name and hit.get_normal().y < -0.9:
			return true
	return false

func trace(strength: float, on_can: bool, direction: String) -> Vector3:
	var player := await fixture(on_can, 420 if direction == "move_right" else 650, strength)
	var start := player.position
	if direction != "":
		Input.action_press(direction)
	await jump(player)
	var apex := player.position.y
	var used := false
	for i in 120:
		if strength > 0 and not used and player.velocity.y >= 0:
			used = true
			await jump(player)
		apex = minf(apex, player.position.y)
		if player.velocity.y >= 0 and player.position.y >= start.y - 0.1 and (strength == 0 or used):
			break
		await physics_frame
	if direction != "":
		Input.action_release(direction)
	return Vector3(start.y, apex, player.position.x - start.x)

func perch(strength: float, on_can: bool) -> int:
	var player := await fixture(on_can, 757, strength)
	Input.action_press("move_right")
	if on_can:
		await steps(8)
	await jump(player)
	var used := false
	var frames := 0
	for i in 180:
		if strength > 0 and not used and player.velocity.y >= 0:
			used = true
			await jump(player)
		if floor_contact(player, "RightWall"):
			frames += 1
		if player.position.x > 760.01:
			failures += 1
		await physics_frame
	Input.action_release("move_right")
	return frames

func _run() -> void:
	review = REVIEW.instantiate()
	root.add_child(review)
	for on_can in [false, true]:
		for strength in [0.0, 1.0, 0.65]:
			var vertical := await trace(strength, on_can, "")
			var left := await trace(strength, on_can, "move_left")
			var right := await trace(strength, on_can, "move_right")
			print("ENVELOPE can=%s strength=%.2f start=%.2f apex=%.2f left=%.2f right=%.2f" % [
				on_can, strength, vertical.x, vertical.y, left.z, right.z])
			var frames := await perch(strength, on_can)
			print("PERCH can=%s strength=%.2f wall_floor_frames=%d" % [on_can, strength, frames])
			if frames > 0:
				failures += 1
	review.free()
	quit(failures)
