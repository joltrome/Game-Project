extends SceneTree

# Deterministic action policy. Only the explicit "soak" isolates the player.
const SESSION := preload("res://scenes/presentation/standard_session.tscn")
var run: StandardSession
var tick := 0
var trace := PackedStringArray()
var last_frame := 0
var costs: Array[int] = []
var args := OS.get_cmdline_user_args()
var limit := 1800

func _initialize() -> void:
	call_deferred("_begin")

func _begin() -> void:
	seed(6309)
	run = SESSION.instantiate()
	run.external_playtest_candidate_enabled = true
	run.auto_focus_pause_enabled = false
	if "after" in args:
		run.set("astra_enabled", true)
	var prefix := "/tmp/astra-%d-" % OS.get_process_id()
	run.score_storage_path = prefix + "s.cfg"
	run.overload_storage_path = prefix + "o.cfg"
	run.audio_settings_path = prefix + "a.cfg"
	root.add_child(run)
	if "standard" in args:
		run.start_standard_game()
	else:
		run.start_overload_game()
	if "movie" in args:
		# Offline Movie Maker runs faster than wall time. Keep the original
		# 200 ms game timer, but don't wait on a second, real-time clock.
		run.audio._music_ready_at_msec = 0
	if "soak" in args:
		limit = 3600
		var board := run.game.conveyor
		board.player.set_physics_process(false)
		board.player.collision_layer = 0
		board.left_failure_enabled = false
		board.player.position = Vector2(640,420)
	physics_frame.connect(_step)
	process_frame.connect(_sample)

func _sample() -> void:
	var now := Time.get_ticks_usec()
	if last_frame and run.state == StandardSession.State.GAME and run.game.conveyor.survival_time >= 20:
		costs.append(now - last_frame)
	last_frame = now

func _step() -> void:
	tick += 1
	if run.state != StandardSession.State.GAME or tick >= limit:
		print("TRACE ", tick, " ", "|".join(trace).sha256_text(), " score ", run.hud.coins.score, " cause ", run.game.conveyor.death_cause)
		if not costs.is_empty():
			costs.sort()
			var slow := []
			for n in [16667,33333,50000]:
				slow.append(costs.filter(func(v): return v > n).size())
			print("MAX intervals (us) n/p95/p99/worst/slow: ", [costs.size(),costs[int(costs.size()*0.95)],costs[int(costs.size()*0.99)],costs.back(),slow])
		print("PACING ", run._frame_pacing.summary())
		physics_frame.disconnect(_step)
		process_frame.disconnect(_sample)
		if "movie" in args:
			await create_timer(2.0).timeout
		run.queue_free()
		await process_frame
		await process_frame
		quit()
		return
	var b := run.game.conveyor
	if "movie" in args and tick==1:
		run.hud.coins.score_changed.connect(func(total:int): print("RECEIPT ",total," ",tick))
	var x := b.player.position.x
	var row := [b.survival_time,b.player.position,b.player.velocity,run.hud.coins.score,b.overload_phase_at(b.survival_time),b.warning_is_visible(),b.sweeper_cue_is_visible()]
	for obj in b.get_node("Hazards").get_children():
		row.append(obj.position)
	trace.append(str(row))
	if "soak" in args: return
	var target := float(args[1]) if args.size() > 1 and args[1].is_valid_float() else 740.0
	for can in b.active_falling_products():
		if absf(can.position.x - x) < 85.0:
			target = can.position.x - 96
	Input.action_release("jump")
	if tick in [58,164,259]:
		Input.action_press("jump")
	for can in b.active_landed_products():
		var safe := true
		for sweep in b.active_sweepers():
			var arrival := (x - sweep.position.x) / sweep.travel_speed
			if arrival > -0.09 and arrival < 0.74:
				safe = false
		if safe and can.conveyor_center_x() - x > 20 and can.conveyor_center_x() - x < 80 and b.player.is_on_floor():
			target = 780
			Input.action_press("jump")
	if not b.player.is_on_floor() and b.survival_time > 5:
		target = 770
	if x < target:
		Input.action_press("move_right")
	else:
		Input.action_release("move_right")
