extends SceneTree

const SCENE := preload("res://scenes/experiments/astra_remaster.tscn")
const Machine := preload("res://scripts/astra/machine.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok:bool, description:String) -> void:
	print("PASS " if ok else "FAIL ", description)
	failures += int(not ok)

func key(code:Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	root.push_input(ev,true)
	ev = ev.duplicate()
	ev.pressed = false
	root.push_input(ev,true)

func _run() -> void:
	var run := SCENE.instantiate() as StandardSession
	run.auto_focus_pause_enabled = false
	root.add_child(run)
	check(run.scores.storage_path=="user://astra_standard.cfg" and
		run.overload_records.storage_path=="user://astra_overload.cfg" and
		run.audio.settings_storage_path=="user://astra_audio.cfg","Separate run records and volume preferences")
	# Never write to the user's actual review saves.
	var prefix := "/tmp/astra-test-%d-" % OS.get_process_id()
	run.scores.storage_path = prefix+"s"
	run.overload_records.storage_path = prefix+"o"
	run.start_standard_game()
	var board := run.game.conveyor
	var press := board.get_node("Astra") as Machine
	check(board.get_viewport().size==Vector2i(1152,648) and run.game._viewport_frame.size==Vector2(1152,648),
		"Logical playfield and internal render target both remain 1152x648")
	var clear := true
	var frames := press.tech.sprite_frames
	for state in [&"idle",&"run",&"land"]:
		for index in frames.get_frame_count(state):
			var ink := frames.get_frame_texture(state,index).get_image().get_used_rect()
			clear = clear and board.floor_y-60+ink.position.y > board.sweeper_collision_band().y
	check(clear,"Every grounded pose clears overhead electricity on the belt")
	check(board.player.additional_air_jumps == 0 and board.overload_phase_at(40)==5 and
		run.hud.round_controller.round_time_remaining==60,"Single jump and fixed escalating shift")
	for i in 20:
		if board.player.is_on_floor(): break
		await physics_frame
	await process_frame
	await process_frame
	check(press.tech.scale == Vector2.ONE and press.tech.position.y == -60
		and press.tech.global_position.y + 60 <= board.floor_y + 0.5,
		"Rendered stance at native scale keeps boots above the belt after the animation update")
	Input.action_press("move_right")
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	Input.action_release("jump")
	Input.action_release("move_right")
	check(board.player.velocity.y<0 and press.jumped_at>0 and board.player.accepted_jump_count==1,
		"Accepted takeoff triggers one response")
	var coins := run.hud.coins
	var pair:Array[ConveyorCollectible]=[]
	for i in 2:
		pair.append(coins._spawn_offer_coin({"position":board.player.position,"band":0},-998,i,1.0,-1.0,1.0))
	coins._active_offers.append({"id":-998,"coins":pair,"collected":0,"expired":0,"log_index":-1})
	for i in 5: await physics_frame
	check(coins.score==2 and press.pickups.size()==2 and run.touch.central_refund_counter.digits.text=="02",
		"Two real contacts produce two receipts and one authoritative total")
	key(KEY_ESCAPE)
	var t := board.survival_time
	var offset := press.belt
	await process_frame
	await process_frame
	check(paused and t==board.survival_time and offset==press.belt,"Pause freezes belt and active clock")
	key(KEY_R)
	board = run.game.conveyor
	press = board.get_node("Astra")
	check(not paused and press.stage==0 and press.pickups.is_empty() and run.hud.coins.score==0,"Fresh Retry")
	board.survival_time = 40.01
	await process_frame
	await process_frame
	check(press.stage==5 and press.dynamo.stage==5 and run.game.overload_visual_stage_name()=="MAX",
		"Standard MAX applies to physical housing and telemetry together")
	press.sound.advance(40.5,5,true,0.02)
	check(press.sound.motor.volume_db <= -25 and press.sound.motor.bus==&"SFX","Warning attenuates the motor")
	board.survival_time = 60.0
	await physics_frame
	await process_frame
	await process_frame
	check(run.last_survived and run.state==StandardSession.State.RESULTS and press.sound.silenced,
		"Clocked out stops machinery")
	run.start_overload_game()
	board = run.game.conveyor
	press = board.get_node("Astra")
	check(Array(board.overload_curve_times)==[0.0,5.0,10.0,20.0] and
		not run.hud.round_controller.fixed_round_enabled,"Original accelerated endless curve")
	board.survival_time = 20.01
	await process_frame
	await process_frame
	check(press.stage==5 and press.dynamo.stage==5,"Overload enters MAX at 20")
	board._kill_player(ConveyorPrototype.DeathCause.RETRIEVAL_CARRIAGE)
	await process_frame
	await process_frame
	check(run.state==StandardSession.State.DEATH_BEAT and press.sound.silenced and not press.sound.relay.playing,
		"Confirmed death stops all run-owned layers")
	run.free()
	await process_frame
	await process_frame
	for suffix in ["s","o"]:
		if FileAccess.file_exists(prefix+suffix): DirAccess.remove_absolute(prefix+suffix)
	quit(failures)
