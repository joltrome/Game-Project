extends Control

const SESSION := preload("res://scenes/presentation/standard_session.tscn")
const PRODUCT := preload("res://scenes/hazards/conveyor_product.tscn")
const FLOW := preload("res://scripts/experiments/vm083_encounter_flow.gd")
const CONDITION_NAMES := ["A  NATURAL / SINGLE", "B  NATURAL / DOUBLE",
	"C  AUTHORED / SINGLE", "D  AUTHORED / DOUBLE"]
const CAN_X := 728.0
const ROUTE_LIFETIME := 3.2
const ROUTE_POINTS := [Vector2(568, 552), Vector2(665, 480), Vector2(CAN_X, 388)]
const MOVEMENT_NAMES := ["SINGLE", "DOUBLE 100", "DOUBLE 65"]
# Each wave has a low exit option. Every high wave has a can-assisted Single
# target (y388); the bonus at y302 exceeds the belt Double 100 pickup envelope.
const WAVE_KINDS := ["LOW", "MEDIUM", "HIGH", "LOW", "MEDIUM", "HIGH"]
const WAVE_INTERVAL := 4.7
const WAVE_LIFETIME := 3.5

@export var recurring_review := false
@export var encounter_review := false

var condition := 0
var session: StandardSession
var director: CollectibleDirector
var stepping_can: ConveyorProduct
var _configured_run: MotionExperimentShell
var _label: C2PixelText
var wave_index := 0
var wave_kind := ""
var offered_waves := 0
var cleared_waves := 0
var can_landings := 0
var _wave_coins: Array[ConveyorCollectible] = []
var _wave_pickups := 0
var movement := 0
var flow


func _ready() -> void:
	encounter_review = encounter_review or OS.has_feature("vm083_review")
	recurring_review = recurring_review or OS.has_feature("vm0821_review")
	process_mode = Node.PROCESS_MODE_ALWAYS
	session = SESSION.instantiate() as StandardSession
	session.debug_movement_review_enabled = true
	add_child(session)
	select_condition(0)


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if encounter_review and event.keycode == KEY_J:
		get_viewport().set_input_as_handled()
		movement = (movement + 1) % 3
		select_condition(condition)
	elif event.keycode >= KEY_1 and event.keycode <= (KEY_3 if encounter_review else (KEY_6 if recurring_review else KEY_4)):
		get_viewport().set_input_as_handled()
		select_condition(event.keycode - KEY_1)
	elif event.is_action_pressed("restart"):
		get_viewport().set_input_as_handled()
		select_condition(condition)


func select_condition(index: int) -> void:
	condition = clampi(index, 0, 2 if encounter_review else (5 if recurring_review else 3))
	session._release_gameplay_actions()
	session.experimental_additional_air_jumps = int(condition % 3 != 0) if recurring_review else condition % 2
	session.experimental_airborne_jump_multiplier = 0.65 if recurring_review and condition % 3 == 2 else 1.0
	if encounter_review:
		session.experimental_additional_air_jumps = int(movement != 0)
		session.experimental_airborne_jump_multiplier = 0.65 if movement == 1 else 1.0
	session.start_standard_game()
	_install_fixture()


func _install_fixture() -> void:
	_configured_run = session.game
	var conveyor := session.game.conveyor
	director = conveyor.get_node("CollectibleDirector") as CollectibleDirector
	wave_index = 0
	wave_kind = ""
	offered_waves = 0
	cleared_waves = 0
	can_landings = 0
	_wave_pickups = 0
	_wave_coins.clear()
	# Same opening support and scheduler seeds in all conditions.
	_spawn_support(CAN_X)
	if encounter_review:
		flow = FLOW.new(self, conveyor)
		conveyor.conveyor_product_landed.connect(flow.landed)
	elif recurring_review:
		conveyor.player.landed.connect(_count_can_landing)
		if condition >= 3:
			director.set_process(false)
			_try_wave(conveyor)
	elif condition >= 2:
		director.set_process(false)
		_spawn_offer(ROUTE_POINTS, -1, ROUTE_LIFETIME)
	session._debug_intensity_label.hide()
	_label = session._add_pixel_label(
		session._ui, "", Vector2(62, 632), "small", 1, StandardSession.CREAM
	)
	_update_label()


func _spawn_support(at_x: float) -> void:
	var conveyor := session.game.conveyor
	stepping_can = PRODUCT.instantiate() as ConveyorProduct
	stepping_can.position = Vector2(at_x, conveyor.floor_y - conveyor.landed_product_size.y * 0.5)
	stepping_can.configure_conveyor(
		0.0, conveyor.floor_y, conveyor.landed_lifetime, conveyor.despawn_warning_duration,
		conveyor.product_size, conveyor.landed_product_size, conveyor.conveyor_speed,
		conveyor.offscreen_cleanup_x, conveyor.effective_product_falling_collision_size()
	)
	stepping_can.landed.connect(conveyor._on_product_landed)
	stepping_can.cleared.connect(conveyor._on_product_cleared)
	conveyor.get_node("Hazards").add_child(stepping_can)
	stepping_can._land()


func _spawn_offer(points: Array, id: int, lifetime: float) -> Array[ConveyorCollectible]:
	var coins: Array[ConveyorCollectible] = []
	for point: Vector2 in points:
		coins.append(director._spawn_offer_coin(
			{"position": point, "band": 0 if point.y > 520 else 1},
			id, coins.size(), lifetime, -1.0, lifetime
		))
	director._active_offers.append({
		"id": id, "coins": coins, "collected": 0, "expired": 0, "log_index": -1,
	})
	return coins


func _try_wave(conveyor: ConveyorPrototype) -> void:
	if wave_index >= WAVE_KINDS.size() or conveyor.survival_time < wave_index * WAVE_INTERVAL:
		return
	if conveyor.survival_time > wave_index * WAVE_INTERVAL + 0.8:
		wave_index += 1
		return
	var player_x := conveyor.player.position.x
	var kind: String = WAVE_KINDS[wave_index]
	for side: float in [1.0, -1.0]:
		var is_opening := wave_index == 0
		var at_x := CAN_X if is_opening else player_x + side * 112.0
		var low_x := player_x - side * 72.0
		if low_x < conveyor.control_band_left + 12.0 or low_x > conveyor.control_band_right - 12.0:
			low_x = player_x + side * 55.0
		var points := [Vector2(low_x, 552)]
		if kind != "LOW":
			points.append(Vector2(at_x - side * 63.0, 480))
		if kind == "HIGH":
			points.append(Vector2(at_x, 388))
			points.append(Vector2(at_x, 302))
		var needs_can := not is_opening and kind != "LOW"
		if not _wave_is_clear(conveyor, at_x, points, needs_can):
			continue
		if needs_can:
			_spawn_support(at_x)
		director._refresh_active_offers()
		_wave_coins = _spawn_offer(points, -1 - wave_index, WAVE_LIFETIME)
		_wave_pickups = 0
		# The y302 bonus is optional, including when counting route completion.
		var core_count := _wave_coins.size() - int(kind == "HIGH")
		for i in core_count:
			_wave_coins[i].collected.connect(_count_wave_pickup.bind(core_count))
		wave_kind = kind
		wave_index += 1
		offered_waves += 1
		return


func _wave_is_clear(conveyor: ConveyorPrototype, at_x: float, points: Array, needs_can: bool) -> bool:
	if at_x < conveyor.control_band_left + 40.0 or at_x > conveyor.control_band_right - 32.0:
		return false
	for point: Vector2 in points:
		if point.x < conveyor.control_band_left + 12.0 or point.x > conveyor.control_band_right - 12.0:
			return false
		if director.player_spawn_rejection_reason_for_test(point) != "":
			return false
	if needs_can and absf(at_x - conveyor.player.position.x) < 64.0:
		return false
	var blocked: Array[float] = []
	for product in conveyor.active_landed_products():
		if wave_index != 0 or product != stepping_can:
			blocked.append(product.conveyor_center_x())
	for product in conveyor.active_falling_products():
		blocked.append(product.position.x)
	if conveyor.warning_is_visible():
		blocked.append(conveyor.current_warning_x())
	for x in blocked:
		if needs_can and absf(x - at_x) < 80.0:
			return false
		for point: Vector2 in points:
			if absf(x - point.x) < 50.0:
				return false
	return true


func _count_wave_pickup(_coin: ConveyorCollectible, core_count: int) -> void:
	_wave_pickups += 1
	if _wave_pickups == core_count:
		cleared_waves += 1


func _count_can_landing() -> void:
	var player := session.game.conveyor.player
	for index in player.get_slide_collision_count():
		var hit := player.get_slide_collision(index)
		var support := hit.get_collider() as Node
		if support != null and support.get_parent() is ConveyorProduct and hit.get_normal().y < -0.9:
			can_landings += 1
			return


func _process(_delta: float) -> void:
	if session == null:
		return
	if encounter_review and session.state == StandardSession.State.RESULTS and not is_instance_valid(_label):
		_label = session._add_pixel_label(session._ui, "", Vector2(62, 632), "small", 1, StandardSession.CREAM)
		_update_label()
	if session.state != StandardSession.State.GAME or get_tree().paused:
		return
	# Also cover the existing UI's Retry button.
	if session.game != _configured_run:
		_install_fixture()
	if encounter_review:
		flow.tick()
	else:
		if recurring_review and condition >= 3:
			_try_wave(session.game.conveyor)
		if condition >= (3 if recurring_review else 2):
			director._update_active_coin_speeds()
	_update_label()


func _update_label() -> void:
	if not is_instance_valid(_label):
		return
	var conveyor := session.game.conveyor
	var line: String
	if encounter_review:
		var summary := "T %.1f  REF %d  QUIET %.1f / MAX %.1f" % [
			conveyor.survival_time, director.score, flow.quiet_seconds, flow.longest_quiet,
		]
		if condition != 0:
			summary += "  DROP %d SWEEP %d  ROUTES %d/%d" % [
				flow.drops, flow.sweeps, flow.cores_taken, flow.offered / 2,
			]
		line = "1-3 SELECT J JUMP MODE R RETRY RECORDS OFF   %s / %s   %s" % [
			["A CURRENT", "B FASTER", "C CONNECTED"][condition],
			["SINGLE", "DOUBLE 65", "DOUBLE 100"][movement], summary,
		]
	elif recurring_review:
		line = "1-6 SELECT  R RETRY  RECORDS OFF   %s / %s   REFUNDS %d  TIME %.1f  AIR %d  CAN %d  ROUTES %d/%d" % [
			"NATURAL" if condition < 3 else ("AUTHORED " + wave_kind),
			MOVEMENT_NAMES[condition % 3], director.score, conveyor.survival_time,
			conveyor.player.accepted_airborne_jump_count, can_landings, cleared_waves, offered_waves,
		]
	else:
		line = "%s   1-4 SELECT   R RETRY   RECORDS OFF    REFUNDS %d   AIR JUMPS %d   TIME %.1f" % [
			CONDITION_NAMES[condition], director.score, conveyor.player.accepted_airborne_jump_count,
			conveyor.survival_time,
		]
	if _label.text != line:
		_label.text = line
		_label.queue_redraw()
