extends SceneTree

const SESSION := preload("res://scenes/presentation/standard_session.tscn")
var errors := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	print("PASS " if ok else "FAIL ", message)
	errors += int(not ok)

func pickup(session: StandardSession, count: int) -> void:
	var board := session.game.conveyor
	var director := session.hud.coins
	var pickups: Array[ConveyorCollectible] = []
	for i in count:
		pickups.append(director._spawn_offer_coin({"position": board.player.global_position, "band": 0},
			-400, i, 1.0, -1.0, 1.0))
	director._active_offers.append({"id": -400, "coins": pickups, "collected": 0, "expired": 0, "log_index": -1})
	for i in 6:
		await physics_frame

func capture(name: String) -> void:
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var result := root.get_texture().get_image().save_png("res://builds/validation-central-refund/" + name + ".png")
		check(result == OK, "Saved actual native " + name)

func _run() -> void:
	var session := SESSION.instantiate() as StandardSession
	root.add_child(session)
	session.start_overload_game()
	await physics_frame
	await pickup(session, 1)
	await process_frame
	await process_frame
	check(session.hud.coins.score == 1 and session.hud.refund_text.text == "1", "Legacy desktop Overload advances after real Area2D pickup")
	session.touch.touch_available = true
	session._layout()
	await pickup(session, 2)
	await process_frame
	await process_frame
	check(session.hud.coins.score == 3 and session.touch._overload_host_labels[5].text == "3"
		and session.touch._overload_host_labels[5].is_visible_in_tree(), "Legacy mobile Overload also advances after real pickups")
	session.central_refund_review_enabled = true
	session.touch.touch_available = false
	session.start_standard_game()
	var counter := session.touch.central_refund_counter
	check(counter.digits.text == "00" and counter.digits.glyph_scale == 6
		and counter.position.is_equal_approx(Vector2(576,42)), "Standard starts at centered 54 px rest")
	var source := session.hud.coins
	# Load a test-only boundary value, then use actual overlapping Areas for
	# the pickups; the test does not emit the score signal itself.
	source.score = 8
	var observed: Array[String] = []
	var punch_samples: Array[int] = []
	source.score_changed.connect(func(_value: int) -> void:
		observed.append(counter.digits.text)
		punch_samples.append(counter.digits.glyph_scale))
	await pickup(session, 2)
	check(observed == ["09", "10"] and punch_samples == [9, 9],
		"Same-frame real pickups show immediate totals and each restarts at 81 px")
	source.score = 98
	await pickup(session, 2)
	check(observed.slice(2) == ["99", "100"] and punch_samples.slice(2) == [9, 9],
		"Three digits preserve exact peak and the true total")
	counter._on_total_changed(source.score)
	counter.set_process(false)
	check(counter.digits.position.x < 0 and counter.caption.position.x + counter.caption.ink_width("REFUNDS", 1)
		<= counter.digits.position.x, "Three-digit peak fits the plate without hitting the caption")
	await capture("standard-three-digit-peak")
	counter._process(0.055)
	check(counter.digits.glyph_scale == 7, "55 ms step = 63 px")
	counter._process(0.0531)
	check(counter.digits.glyph_scale == 5, "108 ms recoil = 45 px")
	counter._process(0.047)
	check(counter.digits.glyph_scale == 6 and counter.digits.color == CentralRefundCounter.GOLD, "155 ms settles at 54 px while still gold")
	counter._process(0.005)
	check(counter.digits.glyph_scale == 6 and counter.digits.color == CentralRefundCounter.CREAM, "160 ms restores cream")

	counter._on_total_changed(source.score)
	session.pause_game()
	var frozen_age := counter.age
	await process_frame
	await process_frame
	check(session.state == StandardSession.State.PAUSED and not counter.visible
		and counter.age == frozen_age and counter.digits.text == "100", "Pause hides HUD and freezes the punch in place")
	session.resume_game()
	check(counter.visible and counter.digits.text == "100", "Resume retains the true run total")
	session.start_overload_game()
	check(counter.digits.text == "00" and counter.digits.glyph_scale == 6, "Mode change/Retry clears digits and animation")
	await pickup(session, 3)
	var expected := OverloadScore.format_score(OverloadScore.calculate(
		session.game.conveyor.survival_time, session.hud.coins.score))
	session.hud.refresh()
	check(counter.digits.text == "03" and session.hud.score_text.text == expected
		and not session.hud.refund_text.visible and not session.hud.refund_label.visible,
		"Overload central Refunds and combined Score agree; legacy readout hidden")
	session.touch.touch_available = true
	for viewport in [Vector2(640,360), Vector2(844,390)]:
		session.touch.configure_viewport(viewport, Rect2(Vector2.ZERO, viewport), viewport, 1.0)
		session.touch.place_central_refunds(Rect2(Vector2.ZERO, viewport), true)
		var next_total := session.hud.coins.score + 1
		await pickup(session, 1)
		check(counter.digits.text == "%02d" % next_total and session.hud.coins.score == next_total,
			"Real Overload pickup updates central Refunds at " + str(viewport))
		counter._on_total_changed(session.hud.coins.score)
		check(counter.digits.glyph_scale == 5 and counter.digits.text == "%02d" % next_total
			and not session.touch._overload_host_labels[5].visible,
			"Mobile peak is 45 CSS px and old Refund label stays hidden at " + str(viewport))
	session.free()
	quit(errors)
