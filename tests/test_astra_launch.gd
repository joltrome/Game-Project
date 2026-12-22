extends "res://tests/test_astra_air.gd"

# Hold a real jump from the belt. Only the port index and starting X are
# fixtures. Sample after physics, before giving the next frame's input.
func flight(cycle:int, offset:int, pattern:String) -> Dictionary:
	await setup(cycle,offset,0)
	var takeoff := -1
	var frame := 0
	var start := Vector2.ZERO
	var peak := INF
	var apex := -1
	var near_peak := 0
	var release_x := 0.0
	var stopped := -1
	var points := PackedVector2Array()
	var rail := -1
	var deck := -1
	for i in 85:
		await process_frame
		if takeoff<0 and p.velocity.y<0: takeoff=i
		if not fan.active: continue
		if frame==0: start=p.position
		points.append(p.position)
		if p.velocity.y>=0:
			if p.position.y>=308 and deck<0: deck=frame
			if p.position.y>=486 and rail<0: rail=frame
		if p.position.y<peak:
			peak=p.position.y
			apex=frame
		if pattern=="tray": steer(fan.direction)
		if pattern=="exit": steer(-fan.direction)
		if pattern=="brake":
			if frame==0: steer(fan.direction)
			if frame==7:
				release_x=p.position.x
				steer(0)
			if frame>=7 and stopped<0 and is_zero_approx(p.velocity.x): stopped=frame-7
		if p.is_on_floor() or b.is_dead:
			for point in points:
				if point.y<=peak+10: near_peak+=1
			return {"apex":apex,"height":start.y-peak,"hover":near_peak,"flight":frame,
				"air":i-takeoff+1,"rail":rail,"deck":deck,"dx":p.position.x-start.x,"landing":fan.reached,
				"stopped":stopped,"coast":absf(p.position.x-release_x) if stopped>=0 else 0.0,
				"points":points}
		frame+=1
	return {}

func _test() -> void:
	seed(6309)
	run=REVIEW.instantiate()
	run.auto_focus_pause_enabled=false
	root.add_child(run)
	var tap := []
	var first := {}
	for mode in [1,2]:
		run.show_mode_select()
		await process_frame
		key(KEY_B if mode==1 else KEY_C)
		check(run.lift_mode==mode and run._debug_records_disabled(),"Selected condition %d; records off" % mode)
		var trials := {}
		for pattern in ["tray","neutral","exit","brake"]:
			var data := await flight(0,32,pattern)
			var points:PackedVector2Array = data.points
			if pattern=="tray":
				print("PATH ",mode," ",points)
			data.erase("points")
			print("PROFILE ",mode," ",pattern," ",data)
			trials[pattern] = data
			check(not fan.piston_flight and p.gravity==2400.0,"First landing leaves ordinary gravity")
		var arc:Dictionary = trials.tray
		check(arc.landing and not trials.neutral.landing and not trials.exit.landing,"Manual landing, neutral miss and exit")
		if mode==1:
			first=trials
		else:
			check(arc.apex==18 and first.tray.apex==25 and absf(arc.height-first.tray.height)<0.1,"28% faster to same peak")
			check(arc.hover<first.tray.hover and arc.flight==29 and first.tray.flight==37,"Less apex dwell; 29 steps for steering")
			check(trials.brake.stopped==first.brake.stopped and absf(trials.brake.coast-first.brake.coast)<0.1,"Same early braking")
		await setup(0,0,0)
		await physics_frame
		Input.action_release("jump")
		var path := []
		for i in 40:
			await physics_frame
			path.append(p.position)
		if mode==1: tap=path
		else: check(path==tap and not fan.active,"Ordinary tap matches B on every step")
		var catches:=0
		var boardings:=0
		var pickups:=0
		for cycle in 4:
			for offset in [-56,-28,0,28,56]:
				await setup(cycle,offset,0)
				for i in 58: await physics_frame
				catches+=fan.launches
				boardings+=fan.boardings
				pickups+=fan.collected
		print("NO_STEER ",mode," catches/landings/coins ",[catches,boardings,pickups])
		check(catches==16 and boardings<4 and pickups<=catches,"No repeated boost or full route without steering")
	await _ports()
	await _reset_checks()
	steer(0)
	Input.action_release("jump")
	run.free()
	await process_frame
	print("PISTON FAILURES ",failures)
	quit(failures)

func _ports() -> void:
	var capped := 0
	for cycle in 4:
		for axis in [-1,0,1]:
			await setup(cycle,0,axis,true,true)
			for i in 15:
				await process_frame
				if fan.active: break
			steer(fan.direction)
			for i in 35:
				await process_frame
				if p.is_on_floor(): break
			if fan.launches==1 and fan.reached: capped+=1
		# Cross at vent centre. From there, horizontal input, not auto-aim,
		# must get us to the second socket and a normal jump to the third.
		var arc := await flight(cycle,32,"tray")
		check(arc.landing and not fan.piston_flight and fan.collected==2,"Manual tray and first two Refunds %d"%cycle)
		Input.action_release("jump")
		await process_frame
		Input.action_press("jump")
		await process_frame
		check(p.velocity.y==p.jump_velocity and not fan.piston_flight,"Ordinary grounded takeoff from tray")
		Input.action_release("jump")
		for i in 23:
			await process_frame
			if (p.position.x-fan.port)*fan.direction>=222: steer(-fan.direction)
		check(fan.collected==3 and p.accepted_jump_count==2,"High Refund from real tray jump %d"%cycle)
		steer(0)
		for i in 83: await physics_frame
		check(fan.launches==1 and not fan.active and not fan.piston_flight and fan.tray.collision_layer==0,"No permanent deck or chained boost")
	check(capped==12,"All four ports with left/neutral/right entry at capped speed")

func _reset_checks() -> void:
	await setup(0,0,0)
	for i in 14: await physics_frame
	var before := [p.position,p.velocity]
	run.pause_game()
	for i in 3: await process_frame
	check(fan.piston_flight and before==[p.position,p.velocity],"Pause freezes vertical impulse")
	Input.action_release("jump")
	key(KEY_R)
	await process_frame
	fan=run.game.conveyor.get_node("Return")
	check(not paused and fan.pneumatic and not fan.piston_flight and not fan.active,"Retry keeps C and clears arc")
	await setup(0,0,0)
	for i in 14: await physics_frame
	b._kill_player(ConveyorPrototype.DeathCause.FALLING_PRODUCT)
	check(not fan.piston_flight and not fan.active and p.gravity==2400.0,"Death ends arc")
	await setup(0,0,0,true)
	for i in 14: await physics_frame
	steer(-1)
	p.position.x=144
	p.velocity.x=-550
	for i in 90:
		await physics_frame
		if b.is_dead: break
	check(b.death_cause==ConveyorPrototype.DeathCause.LEFT_OUT,"C does not skip OUT")
	await setup(0,32,0)
	for i in 14: await physics_frame
	for i in 44:
		await process_frame
		if p.velocity.y>0 and p.position.y>309: break
	var vy:=p.velocity.y
	await process_frame
	check(not fan.piston_flight and absf(p.velocity.y-vy-40.0)<0.1,"Missed tray restores normal gravity before belt")
