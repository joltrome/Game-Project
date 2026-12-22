extends SceneTree

const SESSION := preload("res://scenes/experiments/astra_return.tscn")
const Lift := preload("res://scripts/astra/return_lift.gd")
var failures := 0
var run: StandardSession

func _initialize() -> void:
	call_deferred("_test")

func check(ok:bool, message:String) -> void:
	print("PASS " if ok else "FAIL ",message)
	failures += int(not ok)

func _release() -> void:
	for action in ["move_left","move_right","jump"]: Input.action_release(action)

func _test() -> void:
	run = SESSION.instantiate()
	run.auto_focus_pause_enabled = false
	root.add_child(run)
	check(run.scores.storage_path=="user://return_standard.cfg" and run.overload_records.storage_path=="user://return_overload.cfg" and run.audio.settings_storage_path=="user://return_audio.cfg","No inherited saves")
	var prefix := "/tmp/astra-return-%d" % OS.get_process_id()
	run.scores.storage_path = prefix+"s"
	run.overload_records.storage_path = prefix+"o"
	run.start_standard_game()
	var b := run.game.conveyor
	var lift := b.get_node("Return") as Lift
	check(run.game.displayed_viewport_rect().size==Vector2(1152,648) and b.get_viewport().size==Vector2i(1152,648),"Outer and inner game rectangles")
	for i in 65: await physics_frame
	check(lift.armed and lift.tray.collision_layer==0 and lift.sockets.size()==3,"Open tray preview is not solid")
	b.player.position.x=lift.port+22
	Input.action_press("jump")
	await physics_frame
	Input.action_release("jump")
	var top := 560.0
	for i in 39:
		await physics_frame
		top = minf(top,b.player.position.y)
	check(lift.launches==0 and top>440 and top<465 and b.player.additional_air_jumps==0,"Tap through throat keeps Single arc")
	for cycle in 4:
		_release()
		run.start_standard_game()
		b = run.game.conveyor
		lift = b.get_node("Return")
		# Isolate each geometry with the original early pressure and real physics.
		run.game.background_drop_director._events_released=cycle
		for i in 65: await physics_frame
		var p := b.player
		p.position.x=lift.port+20
		await process_frame
		Input.action_press("jump")
		await physics_frame
		await physics_frame
		check(p.velocity.y<0,"Jump begins on first physics update")
		for i in 14:
			if lift.active: break
			await physics_frame
		check(lift.active and p.velocity.y<=-980 and lift.launches==1,"Held jump fires a single impulse at port %d"%cycle)
		Input.action_release("jump")
		var jumped := false
		var peak := p.position.y
		for i in 82:
			if lift.reached and not jumped:
				Input.action_press("jump")
				jumped=true
			else: Input.action_release("jump")
			var target := lift.port+lift.direction*(236 if jumped else 126)
			var projected := p.position.x+p.velocity.x*absf(p.velocity.x)/(2*p.air_acceleration)
			Input.action_release("move_right")
			Input.action_release("move_left")
			if projected < target-1: Input.action_press("move_right")
			if projected > target+1: Input.action_press("move_left")
			await physics_frame
			peak = minf(peak,p.position.y)
		check(lift.boardings==1 and peak<215 and p.accepted_jump_count==2,"Real support enables a new grounded jump")
		check(lift.collected>=2 and lift.collected==run.hud.coins.score and lift.collected<=3,"Real sockets score once and stay out of planner")
		_release()
		if cycle==0:
			run.pause_game()
			var time := b.survival_time
			for i in 4: await process_frame
			check(paused and b.survival_time==time and lift.active,"Pause holds the fuse")
			var ev := InputEventKey.new()
			ev.keycode=KEY_R
			ev.physical_keycode=KEY_R
			ev.pressed=true
			root.push_input(ev,true)
			ev=ev.duplicate()
			ev.pressed=false
			root.push_input(ev,true)
			await process_frame
			check(not paused and run.hud.coins.score==0 and run.game.conveyor.get_node("Return").launches==0,"R resets run, tray and score")
		else:
			for i in 55: await physics_frame
			check(not lift.active and not lift.armed and lift.tray.collision_layer==0 and lift.launches==1,"No permanent support or second boost")
	_release()
	run.start_overload_game()
	b = run.game.conveyor
	lift = b.get_node("Return")
	for i in 65: await physics_frame
	b.player.position.x=lift.port+22
	Input.action_press("jump")
	for i in 14: await physics_frame
	_release()
	b.player.position.x=144
	b.player.velocity.x=-550
	for i in 80:
		await physics_frame
		if b.is_dead: break
	check(b.death_cause==ConveyorPrototype.DeathCause.LEFT_OUT,"Extreme carry cannot fly beyond OUT")
	var tailor := preload("res://scripts/astra/technician.gd").new()
	var live := tailor.pose("fall",0).get_image().get_data()
	for shock in [false,true]:
		var cells := tailor.knockout(shock).get_image()
		check(cells.get_size()==Vector2i(560,96) and tailor.pose("fall",0).get_image().get_data()==live,
			"Building impact frames does not edit cached flight art")
	for cause in [ConveyorPrototype.DeathCause.FALLING_PRODUCT,ConveyorPrototype.DeathCause.BACKGROUND_PRODUCT,ConveyorPrototype.DeathCause.RETRIEVAL_CARRIAGE,ConveyorPrototype.DeathCause.LEFT_OUT]:
		run.start_standard_game()
		b=run.game.conveyor
		await physics_frame
		b._kill_player(cause)
		var reaction := run.death_reaction
		reaction.update_at(69)
		check(reaction.captured.visible and not reaction.ko.visible and not b.player.is_physics_processing(),"Noninteractive live-pose freeze")
		reaction.update_at(370)
		check(reaction.ko.texture!=StandardDeathReaction.SHEET and reaction.ko.visible==(cause!=ConveyorPrototype.DeathCause.LEFT_OUT) and not reaction.captured.visible,"New impact sheet or captured OUT")
	run.free()
	await process_frame
	for suffix in ["s","o"]:
		if FileAccess.file_exists(prefix+suffix): DirAccess.remove_absolute(prefix+suffix)
	print("RETURN FAILURES ",failures)
	quit(failures)
