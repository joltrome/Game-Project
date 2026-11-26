extends RefCounted

const BLOCK_START := 0.8
const BLOCK_TIME := 3.23
const BLOCKS := 9
const ROUND_TIME := 30.0
# Connected variants differ in when a safe perch becomes useful.
const DROP_AT := [0.0, 1.3, 0.0]
const SWEEP_AT := [1.22, 0.0, 1.05]

var review
var board: ConveyorPrototype
var block := -1
var drop_sent := false
var sweep_sent := false
var reward_sent := false
var support: ConveyorProduct
var drops := 0
var sweeps := 0
var offered := 0
var cores_taken := 0
var quiet_seconds := 0.0
var longest_quiet := 0.0
var _quiet_streak := 0.0
var _last_time := 0.0


func _init(host, conveyor: ConveyorPrototype) -> void:
	review = host
	board = conveyor
	var round_clock := board.get_node("RoundController") as FixedRoundController
	round_clock.round_duration = ROUND_TIME
	round_clock.round_time_remaining = ROUND_TIME
	if review.condition != 0:
		# Review instances only. Keep conveyor physics, warning timers and actor
		# lifecycles running; replace only the sources of scheduled requests.
		board._pattern_cooldown_remaining = INF
		board.clear_product_event_replacement_handler()
		review.session.game.background_drop_director.set_process(false)
		review.director.set_process(false)


func tick() -> void:
	var t := board.survival_time
	var rack: MotionBackgroundDropDirector = review.session.game.background_drop_director
	var d3_active := rack.state == MotionBackgroundDropDirector.VisualState.SELECTED
	if not (board.warning_is_visible() or board.sweeper_cue_is_visible()
		or board.falling_product_count() > 0 or board.active_sweeper_count() > 0 or d3_active):
		var elapsed := maxf(t - _last_time, 0.0)
		quiet_seconds += elapsed
		_quiet_streak += elapsed
		longest_quiet = maxf(longest_quiet, _quiet_streak)
	else:
		_quiet_streak = 0.0
	_last_time = t
	if review.condition == 0 or t < BLOCK_START or board.gameplay_is_stopped():
		return
	review.director._update_active_coin_speeds()
	var index := floori((t - BLOCK_START) / BLOCK_TIME)
	if index >= BLOCKS:
		return
	if block != index:
		block = index
		drop_sent = false
		sweep_sent = false
		reward_sent = false
		support = null
	var age := t - BLOCK_START - block * BLOCK_TIME
	var connected: bool = review.condition == 2
	var variant := block % 3
	var drop_at: float = DROP_AT[variant] if connected else 0.0
	var sweep_at: float = SWEEP_AT[variant] if connected else 1.02
	# A sweep and a falling product never overlap in these authored blocks.
	if not drop_sent and age >= drop_at and age <= 2.16 and _hazard_idle():
		if board.landed_can_is_jump_clearable():
			for offset: float in [88.0, 170.0, -88.0]:
				var target_x := clampf(board.player.position.x + offset, 450.0, 724.0)
				if board._start_next_telegraph(board.target_fall_duration_at(t), target_x):
					drop_sent = true
					break
		if drop_sent:
			drops += 1
	if not sweep_sent and age >= sweep_at and age <= 1.78 and _hazard_idle():
		if board.pattern_is_solvable(ConveyorPrototype.PatternType.SWEEPER_ONLY) \
			and _has_grounded_response():
			sweep_sent = board._start_sweeper_entry_cue()
			if sweep_sent:
				sweeps += 1
	if connected:
		if not reward_sent and is_instance_valid(support) and support.is_landed() \
			and (variant != 2 or (sweep_sent and _sweep_passed_support())):
			_offer(true)
	elif not reward_sent and age >= 0.22 and age <= 1.0:
		_offer(false)


func _hazard_idle() -> bool:
	return not board.warning_is_visible() and not board.sweeper_cue_is_visible() \
		and board.falling_product_count() == 0 and board.active_sweeper_count() == 0


func _sweep_passed_support() -> bool:
	if board.sweeper_cue_is_visible():
		return false
	for sweeper in board.active_sweepers():
		if sweeper.position.x - board.sweeper_size.x * 0.5 < support.conveyor_center_x() + 52.0:
			return false
	return true


func _has_grounded_response() -> bool:
	var player := board.player
	var down := maxf(board.floor_y - board.player_collision_size().y * 0.5 - player.position.y, 0.0)
	var velocity := player.velocity.y
	var time_to_belt := (-velocity + sqrt(velocity * velocity + 2.0 * player.gravity * down)) / player.gravity
	var left_target := player.position.x - board.player_collision_size().x - board.landed_product_size.x * 0.5
	if left_target < board.conveyor_support_left_x + board.player_collision_size().x * 0.5:
		return false
	var arrival := board.sweeper_player_region_arrival_delay(left_target)
	return arrival >= time_to_belt + 0.35


func landed(product: ConveyorProduct) -> void:
	if drop_sent and support == null:
		support = product


func _offer(connected: bool) -> void:
	var player_x := board.player.position.x
	var core_x := support.conveyor_center_x() if connected else clampf(player_x - 100.0, 335.0, 724.0)
	if core_x < board.control_band_left + 32.0 or core_x > board.control_band_right - 12.0:
		return
	var core := Vector2(core_x, 388.0 if connected else 480.0)
	if review.director.player_spawn_rejection_reason_for_test(core) != "" \
		or (board.warning_is_visible() and absf(board.current_warning_x() - core.x) < 56.0):
		return
	# Belt-level alternative: use a side clear of the current products.
	for offset: float in [-78.0, 78.0, -145.0, 145.0]:
		var low := Vector2(player_x + offset, 552.0)
		if not _low_is_clear(low) or low.distance_to(core) < 44.0:
			continue
		review.director._refresh_active_offers()
		var coins: Array[ConveyorCollectible] = review._spawn_offer(
			[low, core], -1 - block, 2.0
		)
		coins[1].collected.connect(_core_collected)
		reward_sent = true
		offered += 2
		return


func _low_is_clear(point: Vector2) -> bool:
	if point.x < board.control_band_left + 12.0 or point.x > board.control_band_right - 12.0 \
		or review.director.player_spawn_rejection_reason_for_test(point) != "":
		return false
	if board.warning_is_visible() and absf(board.current_warning_x() - point.x) < 56.0:
		return false
	for product in board.active_landed_products():
		if absf(product.conveyor_center_x() - point.x) < 56.0:
			return false
	return true


func _core_collected(_coin: ConveyorCollectible) -> void:
	cores_taken += 1
