extends Node2D
## One return trip per restock. A jump held through the throat catches air;
## a tap never changes the belt arc. Only the review scene opts into assistance.
const Lip := preload("res://scripts/astra/press.gd")
const PORTS := [584,400,532,448]
const THROAT := 474.0
const HALF_WIDTH := 58.0
const DECK := 332
const SPAN := 172
const RIDE := 2.10
const BOOST := -1020.0
# At 60 Hz the controller applies gravity before motion. Match B's 208.33 px
# rise in 18 steps: height = 18*1428/60 - (18*19/2)*4633/3600.
const PISTON_BOOST := -1428.0
const RISE_GRAVITY := 4633.0
const FALL_GRAVITY := 3000.0
const DECK_CENTRE_Y := DECK - 24.0
const MINT := Color("7bf6bd")
const JADE := Color("268f80")
const TEAL := Color("14565d")
var board: ConveyorPrototype
var rack: MotionBackgroundDropDirector
var director: CollectibleDirector
var tray: StaticBody2D
var window := -1
var port := 0
var direction := 1
var armed := false
var active := false
var deadline := 0.0
var previous_y := 0.0
var next_open := 1.0
var launches := 0
var boardings := 0
var collected := 0
var sockets: Array[ConveyorCollectible] = []
var reached := false
var in_flight := false
var open_duration := 0.0

# Review-only: accept torso overlap instead of just the centre point.
const Vent := preload("res://scripts/astra/vent.gd")
const HALF_BODY := 16.0
const GUIDE_TIME := 0.18
const GUIDE_SPEED := 110.0
const ASCENT_BRAKE := 2100.0
var cooling := false
var assisted := false
var pneumatic := false
var piston_flight := false
var rising := false
var guiding := false
var retract_end := 0.0
var grille: Node2D

func bind(shell: MotionExperimentShell) -> void:
	board = shell.conveyor
	rack = shell.background_drop_director
	director = board.get_node("CollectibleDirector")
	previous_y = board.player.position.y
	if cooling:
		grille = Vent.new()
		add_child(grille)
	if assisted:
		# Run just before the controller so a reversal affects this very step.
		get_tree().physics_frame.connect(_prepare_flight_step)
	# In front of the rack, behind warnings, pickups and moving hazards.
	z_index = 1
	tray = StaticBody2D.new()
	tray.collision_layer = 0
	tray.collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.one_way_collision = true
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(SPAN,10)
	tray.add_child(shape)
	add_child(tray)
	board.player_died.connect(_stop)
	board.get_node("RoundController").round_completed.connect(func(_n): _stop())
	rack.visual_cycle_reset.connect(func(_id,_time): next_open = board.survival_time+0.28)
	board.player.landed.connect(_landed)

func _prepare_flight_step() -> void:
	if not is_inside_tree() or not can_process(): return
	_guide_ascent()
	if not piston_flight or board.gameplay_is_stopped(): return
	# Add just the difference before normal gravity. Never change controller
	# settings, and never apply it on a subsequent jump from the tray.
	var p := board.player
	var dt := get_physics_process_delta_time()
	# Change over on the first downward step, not halfway through a frame.
	var gravity := RISE_GRAVITY if p.velocity.y + RISE_GRAVITY * dt < 0 else FALL_GRAVITY
	p.velocity.y += (gravity - p.gravity) * dt

func _guide_ascent() -> void:
	if not rising or not can_process() or not is_inside_tree(): return
	var p := board.player
	if not active or board.gameplay_is_stopped() or p.velocity.y >= 0 or p.is_on_floor():
		rising = false
		return
	var axis := Input.get_axis("move_left", "move_right")
	if not is_zero_approx(axis):
		guiding = false
		if p.velocity.x * axis < 0: p.velocity.x = 0
		# Leave acceleration and speed to the normal air controller.
	elif guiding:
		var age := RIDE - (deadline - board.survival_time)
		if age >= GUIDE_TIME or not Input.is_action_pressed("jump"):
			guiding = false
			p.velocity.x = 0
		else:
			p.velocity.x = clampf((port-p.position.x)*5.0, -GUIDE_SPEED, GUIDE_SPEED)
	else:
		p.velocity.x = move_toward(p.velocity.x, 0, ASCENT_BRAKE * get_physics_process_delta_time())

func _landed() -> void:
	piston_flight = false
	if board.player.position.y > THROAT: in_flight = false
	if active and not reached and absf(board.player.position.y+24-DECK)<1:
		reached = true
		boardings += 1

func _stop() -> void:
	piston_flight = false
	rising = false
	set_physics_process(false)
	tray.set_deferred("collision_layer",0)
	for coin in sockets:
		if is_instance_valid(coin): coin.hide()
	armed = false
	active = false
	hide()

func _open(now:float, cycle:int) -> void:
	window = cycle
	port = PORTS[cycle%PORTS.size()]
	direction = -1 if cycle%2==0 else 1
	tray.position = Vector2(port+direction*132,DECK+5)
	armed = true
	reached = false
	# Keep the last possible return clear of the next rack release, even
	# allowing a last-frame coyote jump off the disappearing tray.
	deadline = minf(now+4.4,rack.next_reservation_time-2.30)
	open_duration = deadline-now
	sockets.clear()
	for offset in [Vector2(22,328),Vector2(123,294),Vector2(238,196)]:
		var at := Vector2(port+direction*offset.x,offset.y)
		var coin := director.spawn_return_refund(at,deadline-now,sockets.size())
		coin.collected.connect(func(_c): collected += 1)
		sockets.append(coin)

func _physics_process(_delta: float) -> void:
	if board.gameplay_is_stopped(): return
	var p := board.player
	var now := board.survival_time
	var cycle := rack.released_event_count()
	# A missed/declined deck ends the special arc at the same height as a
	# landing. Preserve vertical velocity but use normal gravity below it.
	if piston_flight and p.velocity.y >= 0 and p.position.y >= DECK_CENTRE_Y:
		piston_flight = false
	# A full leftward takeoff can otherwise overshoot the finite OUT sensor
	# in midair. Keep only a launched rider inside the cabinet until descent.
	if in_flight and p.position.x < 132:
		p.position.x = 132
		p.velocity.x = maxf(0,p.velocity.x)
	if not active and not armed and cycle != window and now>=next_open and (
		rack.state == MotionBackgroundDropDirector.VisualState.STORED
		and not rack.reservation_pending and rack.next_reservation_time-now>3.25):
		_open(now,cycle)
	if (armed or active) and now>=deadline:
		piston_flight = false
		if cooling and active: retract_end = now + 0.15
		tray.collision_layer = 0
		armed = false
		active = false
		queue_redraw()
	if armed and previous_y>THROAT and p.position.y<=THROAT and p.velocity.y<0 and (
		absf(p.position.x-port) <= (Vent.HALF_GRILLE + HALF_BODY if assisted else HALF_WIDTH)
		and Input.is_action_pressed("jump")):
		piston_flight = pneumatic
		p.velocity.y = PISTON_BOOST if pneumatic else BOOST
		armed = false
		active = true
		launches += 1
		in_flight = true
		tray.collision_layer = 1
		deadline = now+RIDE
		if assisted:
			rising = true
			guiding = is_zero_approx(Input.get_axis("move_left", "move_right"))
			_guide_ascent()
		for coin in sockets:
			if is_instance_valid(coin) and not coin.is_resolved():
				coin.time_remaining = RIDE
	if armed or active: queue_redraw()
	if cooling and (armed or active or retract_end > 0):
		grille.queue_redraw()
		if now >= retract_end: retract_end = 0
	previous_y = p.position.y

func _box(x:int,y:int,w:int,h:int,color:Color) -> void:
	draw_rect(Rect2(x,y,w,h),color)

func _draw() -> void:
	if not armed and not active: return
	var now := board.survival_time
	var fraction := clampf((deadline-now)/(RIDE if active else open_duration),0,1)
	var edge := Lip.BRASS if deadline-now<0.60 else MINT
	var x := int(tray.position.x)-SPAN/2
	# A shallow cutaway into the storage bay; the rack is never selected
	# during this window. Existing live warning columns render over it.
	var left := mini(port-73,port+direction*238-38)
	var width := 349
	_box(left,156,width,210,Color("081420c9"))
	_box(left,151,width,9,Lip.INK)
	_box(left,153,width,3,Lip.STEEL)
	for side in [left,left+width-6]:
		_box(side,156,6,210,Lip.SLATE)
		_box(side,156,6,22,JADE)
		_box(side,344,6,22,JADE)
		for n in 7: _box(side,184+22*n,6,5,Lip.INK)
		_box(side,158,6,4,MINT)
	for coin in sockets:
		if not is_instance_valid(coin) or coin.is_resolved(): continue
		var spot := Vector2i(coin.position)
		_box(spot.x-20,spot.y-16,40,32,Lip.INK)
		_box(spot.x-16,spot.y-20,32,40,Lip.INK)
		for d in [-1,1]:
			_box(spot.x-12,spot.y+20*d-1,24,3,JADE)
			_box(spot.x+20*d-1,spot.y-10,3,20,JADE)
	if cooling: return
	# One-way service tray: dashed guide before launch, bright steel when solid.
	_box(x-3,DECK-2,SPAN+6,22,Lip.INK)
	_box(x,DECK,SPAN,16,TEAL)
	if active:
		_box(x,DECK,SPAN,5,MINT)
		for i in 9: _box(x+6+i*19,DECK+7,11,6,Lip.STEEL)
	else:
		for i in 11: _box(x+2+i*15,DECK,10,3,JADE)
		for i in 5:
			for k in 3:
				_box(x+23+i*32+direction*(1-absi(k-1))*4,DECK+4+k*3,5,3,MINT)
	_box(x,DECK+16,roundi(SPAN*fraction),4,edge)
	# Open grille and upward arrows stop above the lethal sweep's travel.
	if armed:
		for side in [-1,1]:
			var jaw:int = port+side*57
			_box(jaw-9,THROAT-21,18,37,Lip.INK)
			_box(jaw-6,THROAT-18,12,29,TEAL)
			_box(jaw-6,THROAT-18,12,5,edge)
			_box(jaw-3,THROAT+2,6,5,Lip.STEEL)
		for side in [-1,1]:
			var line:int = port+side*55
			for j in 5:
				_box(line,438-j*19-int(now*42)%19,3,11,JADE)
		for i in 3:
			var y := 450-i*31-int(now*32)%31
			for k in 5:
				_box(port-3-4*k,y+4*k,6,5,MINT if i==0 else JADE)
				_box(port-3+4*k,y+4*k,6,5,MINT if i==0 else JADE)
	elif deadline-now>RIDE-0.32:
		for i in 7: _box(port-48+i*16,roundi(458-(RIDE-deadline+now)*360),4,29,MINT)
