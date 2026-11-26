class_name CentralRefundCounter
extends Control

enum Layout { DESKTOP, DECK, WINGS }

const INK := Color("0d1424")
const CREAM := Color("f2e7c9")
const GOLD := Color("f2ba45")
const SETTLED := 0.160

var digits: C2PixelText
var caption: C2PixelText
var layout := Layout.DESKTOP
var age := SETTLED
var _source: CollectibleDirector


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	digits = C2PixelText.new()
	add_child(digits)
	caption = C2PixelText.new()
	caption.family = "small"
	caption.glyph_scale = 1
	caption.text = "REFUNDS"
	caption.color = GOLD
	add_child(caption)
	bind_source(null)


func bind_source(source: CollectibleDirector) -> void:
	if is_instance_valid(_source) and _source.score_changed.is_connected(_on_total_changed):
		_source.score_changed.disconnect(_on_total_changed)
	_source = source
	if is_instance_valid(_source):
		_source.score_changed.connect(_on_total_changed)
	age = SETTLED
	_update_digits()
	set_process(false)


func place(at: Vector2, pixel_scale: Vector2, mode: Layout) -> void:
	position = at
	scale = pixel_scale
	layout = mode
	_update_digits()
	queue_redraw()


func _on_total_changed(_emitted_total: int) -> void:
	# Same accepted-score signal as the existing pickup SFX. Render the
	# current total, never add to a presentation-owned count.
	age = 0.0
	_update_digits()
	set_process(true)


func _process(delta: float) -> void:
	age = minf(age + delta, SETTLED)
	_update_digits()
	if age >= SETTLED:
		set_process(false)


func _update_digits() -> void:
	var desktop := layout == Layout.DESKTOP
	var rest := 6 if desktop else 3
	var step := (9 if desktop else 5) if age < 0.055 else (
		rest + 1 if age < 0.108 else (rest - 1 if age < 0.155 else rest)
	)
	digits.text = "%02d" % (maxi(0, _source.score) if is_instance_valid(_source) else 0)
	var reserved_width := 207.0 if desktop else 115.0
	while step > 1 and digits.ink_width(digits.text, step) > reserved_width:
		step -= 1
	digits.glyph_scale = step
	digits.color = GOLD if age < SETTLED else CREAM
	digits.position = Vector2(roundf(-digits.ink_width(digits.text, step) * 0.5), roundf(-4.5 * step))
	var caption_x := (-128.0 if digits.text.length() >= 3 else -106.0) if desktop else 0.0
	caption.position = Vector2(
		roundf(caption_x - caption.ink_width(caption.text, 1) * 0.5),
		-23.0 if desktop else (24.0 if layout == Layout.WINGS else 25.0)
	)
	caption.queue_redraw()
	digits.queue_redraw()


func _draw() -> void:
	if layout == Layout.DESKTOP:
		draw_rect(Rect2(-155, -42, 310, 86), INK)
	elif layout == Layout.WINGS:
		draw_rect(Rect2(-110, -24, 220, 49), INK)
