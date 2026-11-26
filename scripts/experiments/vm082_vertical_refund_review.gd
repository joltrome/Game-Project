extends Control

const SESSION := preload("res://scenes/presentation/standard_session.tscn")
const PRODUCT := preload("res://scenes/hazards/conveyor_product.tscn")
const CONDITION_NAMES := ["A  NATURAL / SINGLE", "B  NATURAL / DOUBLE",
	"C  AUTHORED / SINGLE", "D  AUTHORED / DOUBLE"]
const CAN_X := 728.0
const ROUTE_LIFETIME := 3.2
const ROUTE_POINTS := [Vector2(568, 552), Vector2(665, 480), Vector2(CAN_X, 388)]

var condition := 0
var session: StandardSession
var director: CollectibleDirector
var stepping_can: ConveyorProduct
var _configured_run: MotionExperimentShell
var _label: C2PixelText


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	session = SESSION.instantiate() as StandardSession
	session.debug_movement_review_enabled = true
	add_child(session)
	select_condition(0)


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode >= KEY_1 and event.keycode <= KEY_4:
		get_viewport().set_input_as_handled()
		select_condition(event.keycode - KEY_1)
	elif event.is_action_pressed("restart"):
		get_viewport().set_input_as_handled()
		select_condition(condition)


func select_condition(index: int) -> void:
	condition = clampi(index, 0, 3)
	session._release_gameplay_actions()
	session.experimental_additional_air_jumps = condition % 2
	session.start_standard_game()
	_install_fixture()


func _install_fixture() -> void:
	_configured_run = session.game
	var conveyor := session.game.conveyor
	director = conveyor.get_node("CollectibleDirector") as CollectibleDirector
	# Same existing moving support, horizon and scheduler seeds in all four runs.
	stepping_can = PRODUCT.instantiate() as ConveyorProduct
	stepping_can.position = Vector2(CAN_X, conveyor.floor_y - conveyor.landed_product_size.y * 0.5)
	stepping_can.configure_conveyor(
		0.0, conveyor.floor_y, conveyor.landed_lifetime, conveyor.despawn_warning_duration,
		conveyor.product_size, conveyor.landed_product_size, conveyor.conveyor_speed,
		conveyor.offscreen_cleanup_x, conveyor.effective_product_falling_collision_size()
	)
	stepping_can.landed.connect(conveyor._on_product_landed)
	stepping_can.cleared.connect(conveyor._on_product_cleared)
	conveyor.get_node("Hazards").add_child(stepping_can)
	stepping_can._land()
	if condition >= 2:
		director.set_process(false)
		var coins: Array[ConveyorCollectible] = []
		for point: Vector2 in ROUTE_POINTS:
			coins.append(director._spawn_offer_coin(
				{"position": point, "band": 0 if point.y > 520 else 1},
				-1, coins.size(), ROUTE_LIFETIME, -1.0, ROUTE_LIFETIME
			))
		director._active_offers.append({
			"id": -1, "coins": coins, "collected": 0, "expired": 0, "log_index": -1,
		})
	# Replace the generic debug line only in this scene.
	session._debug_intensity_label.hide()
	_label = session._add_pixel_label(
		session._ui, "", Vector2(62, 632), "small", 1, StandardSession.CREAM
	)
	_update_label()


func _process(_delta: float) -> void:
	if session == null or session.state != StandardSession.State.GAME:
		return
	# Also cover the existing UI's Retry button.
	if session.game != _configured_run:
		_install_fixture()
	if condition >= 2:
		director._update_active_coin_speeds()
	_update_label()


func _update_label() -> void:
	if not is_instance_valid(_label):
		return
	var conveyor := session.game.conveyor
	var line := "%s   1-4 SELECT   R RETRY   RECORDS OFF    REFUNDS %d   AIR JUMPS %d   TIME %.1f" % [
		CONDITION_NAMES[condition], director.score, conveyor.player.accepted_airborne_jump_count,
		conveyor.survival_time,
	]
	if _label.text != line:
		_label.text = line
		_label.queue_redraw()
