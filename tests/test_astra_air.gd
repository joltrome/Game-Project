extends SceneTree

const REVIEW := preload("res://scenes/experiments/astra_air_review.tscn")
const Fan := preload("res://scripts/astra/return_lift.gd")
var run: StandardSession
var b: ConveyorPrototype
var fan: Fan
var p: SharedPlayerController
var failures := 0

func _initialize() -> void:
	call_deferred("_test")

func check(ok:bool, label:String) -> void:
	print("PASS " if ok else "FAIL ",label)
	failures += int(not ok)

func steer(axis:int) -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	if axis < 0: Input.action_press("move_left")
	if axis > 0: Input.action_press("move_right")

func key(code:Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event,true)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event,true)

func setup(cycle:int, offset:int, axis:int, overload:=false, fast_belt:=false) -> void:
	steer(0)
	Input.action_release("jump")
	if overload: run.start_overload_game()
	else: run.start_standard_game()
	b = run.game.conveyor
	p = b.player
	fan = b.get_node("Return")
	# Isolate the port index, not the belt, jump, assistance or deck collision.
	run.game.background_drop_director._events_released = cycle
	if fast_belt:
		# Stress the supported upper speed in the same opening geometry;
		# deliberately do not fast-forward the threat schedule.
		b._base_conveyor_speed = b.conveyor_speed_at(40.0)
	for i in 65: await physics_frame
	p.position.x = fan.port + offset
	await process_frame
	steer(axis)
	Input.action_press("jump")

func _test() -> void:
	seed(6309)
	run = REVIEW.instantiate()
	run.auto_focus_pause_enabled = false
	root.add_child(run)
	run.show_mode_select()
	await process_frame
	check(run.air_review and run.lift_mode==StandardSession.LiftMode.ORIGINAL and run._debug_records_disabled()
		and run.scores.storage_path == "user://air_review_standard.cfg"
		and run.overload_records.storage_path == "user://air_review_overload.cfg","Isolated review, A first")
	var prefix := "/tmp/air-test-%d" % OS.get_process_id()
	run.scores.storage_path = prefix+"s"
	run.overload_records.storage_path = prefix+"o"
	var tap := []
	for refined in [false,true]:
		run.show_mode_select()
		await process_frame
		key(KEY_B if refined else KEY_A)
		check(run.lift_mode==int(refined), "Menu key changes condition")
		var counts := [0,0,0]
		var all_centres := true
		var landed_neutral := 0
		var free_coins := 0
		var centre_error := 0.0
		for cycle in 4:
			for axis in [-1,0,1]:
				for offset in [-56,-28,0,28,56]:
					await setup(cycle, offset, axis)
					for i in 14: await physics_frame
					if fan.active: counts[axis+1]+=1
					if offset==0:
						all_centres = all_centres and fan.active
						if axis==0:
							for i in 9: await physics_frame
							centre_error += absf(p.position.x-fan.port)
							for i in 32: await physics_frame
							landed_neutral += fan.boardings
							free_coins += fan.collected
		print("GRID ",refined," L/N/R ",counts," centre offset 200ms ",centre_error/4," no steering deck ",landed_neutral," pickups ",free_coins)
		if refined:
			check(all_centres and counts[0]>=12 and counts[1]>=16 and counts[2]>=12,"All four centre entries in all directions")
			check(centre_error/4<18 and landed_neutral==0 and free_coins<=4,"Bounded drift, not a tray autopilot")
		await setup(0,0,0)
		await physics_frame
		Input.action_release("jump")
		var path := []
		for i in 42:
			await physics_frame
			path.append(p.position)
		if not refined: tap = path
		else: check(path==tap and not fan.active,"Tap trajectory unchanged, including belt carry")

	var fast_entries := 0
	for cycle in 4:
		for axis in [-1,0,1]:
			await setup(cycle,0,axis,true,true)
			for i in 14: await physics_frame
			if fan.active and is_equal_approx(b.conveyor_speed_at(1.1),255.0): fast_entries+=1
	check(fast_entries==12,"All centred entries at capped belt speed, both directions and neutral")
	for cycle in 4:
		await setup(cycle,0,-1 if cycle%2==0 else 1)
		for i in 13: await physics_frame
		await process_frame
		var incoming := signf(p.velocity.x)
		steer(-int(incoming))
		var x := p.position.x
		await physics_frame
		await physics_frame
		check(incoming*p.velocity.x<0 and incoming*(p.position.x-x)<0,"Reversal takes control %d"%cycle)
		steer(fan.direction)
		Input.action_release("jump")
		for i in 40:
			if (p.position.x-fan.port)*fan.direction>120: steer(0)
			await physics_frame
		check(fan.reached and fan.boardings==1,"Directed landing %d"%cycle)
		steer(0)
		for i in 60: await physics_frame
		check(p.is_on_floor() and fan.active and fan.deadline-b.survival_time<0.60 and fan.tray.collision_layer==1,"Warning still supports rider")
		for i in 27: await physics_frame
		check(not fan.active and fan.launches==1 and fan.tray.collision_layer==0 and p.position.y>309,"Expiry drops rider")
	await setup(0,0,0)
	for i in 13: await physics_frame
	steer(1)
	for i in 42: await physics_frame
	check(not fan.reached and p.position.x>fan.port+90 and p.velocity.y>0,"Can abandon the tray")
	await setup(1,0,0)
	for i in 13: await physics_frame
	run.pause_game()
	var before := [p.position,p.velocity,b.survival_time,fan.deadline]
	for i in 4: await process_frame
	check(paused and before==[p.position,p.velocity,b.survival_time,fan.deadline],"Pause freezes assist and fuse")
	Input.action_release("jump")
	key(KEY_R)
	await process_frame
	var fresh := run.game.conveyor.get_node("Return") as Fan
	check(not paused and fresh.assisted and not fresh.rising and fresh.launches==0 and run.hud.coins.score==0,"Retry keeps B, clears flight")
	run._show_results(23,true)
	await setup(0,0,0,true)
	for i in 14: await physics_frame
	Input.action_release("jump")
	p.position.x=144
	p.velocity.x=-550
	steer(-1)
	for i in 90:
		await physics_frame
		if b.is_dead: break
	check(b.death_cause==ConveyorPrototype.DeathCause.LEFT_OUT and not fan.visible,"Active flight cannot bypass OUT")
	run._show_results(17,false)
	check(not FileAccess.file_exists(prefix+"s") and not FileAccess.file_exists(prefix+"o"),"No Standard or Overload writes")
	await setup(0,0,0)
	for i in 15: await physics_frame
	b._kill_player(ConveyorPrototype.DeathCause.RETRIEVAL_CARRIAGE)
	run.death_reaction.update_at(370)
	check(run.death_reaction.ko.texture!=StandardDeathReaction.SHEET and not fan.rising,"Remastered KO ends assistance")
	steer(0)
	Input.action_release("jump")
	run.free()
	await process_frame
	print("AIR FAILURES ",failures)
	quit(failures)
