extends Node2D

const Press := preload("res://scripts/astra/press.gd")
const Sound := preload("res://scripts/astra/sound.gd")
const Tailor := preload("res://scripts/astra/technician.gd")
var sound := Sound.new()
var board: ConveyorPrototype
var rack: MotionBackgroundDropDirector
var dynamo: Press
var cooling: Press
var gauge: OverloadEmergencyVisual
var gate: Press
var tech: AnimatedSprite2D
var rim: Node2D
var stage := 0
var warning := false
var muted_motion := false
var belt := 0.0
var landing_at := -1.0
var jumped_at := -1.0
var support_can := false
var hits: Array[Dictionary] = []
var pickups: Array[Dictionary] = []

func _plate(which:Press.Layer, parent:Node, depth:int) -> Press:
	var part := Press.new()
	part.layer = which
	part.z_index = depth
	parent.add_child(part)
	return part

func bind(shell:MotionExperimentShell, audio:SessionAudio) -> void:
	board = shell.conveyor
	rack = shell.background_drop_director
	z_index = 43
	process_priority = 10
	add_child(sound)
	gauge = shell.overload_emergency_visual
	gauge.hide()
	gauge.set_process(false)
	muted_motion = gauge.reduced_motion or (OS.has_feature("web") and bool(
		JavaScriptBridge.eval("window.matchMedia('(prefers-reduced-motion: reduce)').matches",true)))
	_plate(Press.Layer.RECESS,board,-30)
	cooling = _plate(Press.Layer.COOLING,board,-29)
	_plate(Press.Layer.SHELL,board,42)
	dynamo = _plate(Press.Layer.DYNAMO,board,42)
	var mouth := board.get_node("SourceRack/SourceCarriage")
	mouth.get_node("Head").hide()
	mouth.get_node("Chute").hide()
	gate = _plate(Press.Layer.GATE,mouth,2)
	tech = shell.v2_visual_integration.technician_sprite()
	shell.v2_visual_integration.native_technician_frames = true
	Tailor.new().dress(tech)
	tech.scale = Vector2.ONE
	rim = Node2D.new()
	rim.z_index = 9
	board.add_child(rim)
	rim.draw.connect(_draw_contacts)
	board.player.jump_accepted.connect(_jump)
	board.player.landed.connect(_land)
	board.conveyor_product_landed.connect(_impact)
	board.sweeper_entry_cue_started.connect(_coil)
	var director := board.get_node("CollectibleDirector") as CollectibleDirector
	director.collectible_spawned.connect(_track)
	board.player_died.connect(_stop)
	var clock := board.get_node("RoundController") as FixedRoundController
	clock.round_completed.connect(func(_score:int): _stop())
	# These extra voices are run-owned, on the same user-controlled SFX bus.
	audio.music_state_changed.connect(_on_audio_state)

func _on_audio_state(state:int,_gain:float) -> void:
	if state == SessionAudio.MusicState.PAUSE:
		sound.second_hit = INF

func _stop() -> void:
	sound.stop()
	hits.clear()
	pickups.clear()
	rim.hide()
	hide()

func _jump() -> void:
	jumped_at = board.survival_time
	landing_at = -1.0
	sound.quiet(jumped_at)

func _land() -> void:
	landing_at = board.survival_time
	support_can = false
	var player := board.player
	for i in player.get_slide_collision_count():
		var hit := player.get_slide_collision(i)
		if hit.get_normal().y < -0.8 and hit.get_collider() is AnimatableBody2D:
			support_can = true
	if support_can: sound.impact(landing_at,true)
	else: sound.quiet(landing_at)

func _impact(can:ConveyorProduct) -> void:
	hits.append({"can":can,"at":board.survival_time})
	sound.impact(board.survival_time,false)

func _coil(_y:float,_duration:float) -> void:
	sound.electric()

func _track(coin:ConveyorCollectible) -> void:
	coin.collected.connect(_pickup)

func _pickup(coin:ConveyorCollectible) -> void:
	# Replace the expanding opaque star, not the authoritative score or punch.
	coin.get_node("CollectionFeedback").hide()
	pickups.append({"p":coin.position.round(),"at":board.survival_time})
	sound.quiet(board.survival_time)

func _process(delta:float) -> void:
	if board.gameplay_is_stopped(): return
	var now := board.survival_time
	stage = board.overload_phase_at(now)
	if gauge.current_stage != stage:
		gauge.synchronize_to_time(now)
	warning = board.warning_is_visible() or board.sweeper_cue_is_visible() or rack.warning_time_remaining > 0
	var frame := floori(now*9)%8
	var held := warning or muted_motion
	if cooling.stage != stage or (not held and cooling.frame != frame):
		cooling.stage = stage
		cooling.frame = frame if not held else cooling.frame
		cooling.queue_redraw()
	if dynamo.stage != stage or dynamo.hold != held or (stage>=4 and not held and dynamo.frame!=frame):
		dynamo.stage = stage
		dynamo.frame = frame
		dynamo.hold = held
		dynamo.queue_redraw()
	if gate.hold != board.warning_is_visible():
		gate.hold = board.warning_is_visible()
		gate.queue_redraw()
	sound.advance(now,stage,warning,delta)
	belt = fposmod(belt + delta*board.conveyor_speed,128.0)
	while not hits.is_empty() and now-hits[0].at >= 0.19: hits.pop_front()
	while not pickups.is_empty() and now-pickups[0].at >= 0.23: pickups.pop_front()
	queue_redraw()
	rim.queue_redraw()

func _draw_contacts() -> void:
	if board == null or muted_motion: return
	var now := board.survival_time
	var feet := board.player.position.round()+Vector2(0,24)
	var t := now-landing_at
	if t < 0.105 and board.player.is_on_floor():
		for sign_x in [-1,1]:
			var dx := 16+floori(t*100)
			rim.draw_rect(Rect2(feet+Vector2(dx*sign_x-5,-4),Vector2(12,3)),Press.BONE if support_can else Press.STEEL)
	if now-jumped_at<0.08:
		for sign_x in [-1,1]:
			rim.draw_rect(Rect2(feet+Vector2(12*sign_x-2,3),Vector2(4,9)),Press.STEEL)
	for event in hits:
		if not is_instance_valid(event.can): continue
		var can:ConveyorProduct = event.can
		var age:float = now-event.at
		var x := roundi(can.conveyor_center_x())
		var y := int(board.floor_y)
		for direction in [-1,1]:
			for j in 3:
				var dx := (36+j*7+int(age*92))*int(direction)
				var height := roundi((1-age/0.19)*(14-j*4))
				rim.draw_rect(Rect2(x+dx,y-height,4,height),Press.BONE if j==0 else Press.STEEL)
	for event in pickups:
		var p:Vector2 = event.p
		var age:float = (now-event.at)/0.23
		for dir in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			var start:Vector2 = p+dir*(10+age*22)
			var end:Vector2 = start+dir*(1-age)*13
			rim.draw_line(start.round(),end.round(),Press.HOT if age>0.3 else Press.BONE,4)

func _draw() -> void:
	if board == null: return
	# Link belt markers to physical velocity and retain the original tread.
	for n in 8:
		var x := 160+n*128-roundi(belt)
		if x < 162 or x > 1030: continue
		for k in 3:
			draw_rect(Rect2(x+absi(1-k)*4,602+4*k,8,4),Press.BRASS)
	if muted_motion: return
	# Stationary relay jaw brackets frame the 200 ms charge, not the live arc.
	if board.sweeper_cue_is_visible():
		for d in [-1,1]:
			var y:int = 518+d*21
			draw_rect(Rect2(104,y,34,4),Press.HOT)
			draw_rect(Rect2(138,y,6,4),Press.BONE)
