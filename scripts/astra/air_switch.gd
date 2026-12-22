extends BaseButton
## Recessed two-position selector, outside the mode-button focus chain.
const Press := preload("res://scripts/astra/press.gd")
var caption := ""
var selected := false:
	set(value):
		selected = value
		queue_redraw()
var label := C2PixelText.new()

func _ready() -> void:
	size = Vector2(212, 56)
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	label.family = "small"
	label.glyph_scale = 3
	label.text = caption
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	for event in [mouse_entered, mouse_exited, button_down, button_up]:
		event.connect(queue_redraw)

func _draw() -> void:
	label.queue_redraw()
	var push := 4 if is_pressed() else 0
	var face := Press.HOT if selected else Press.SLATE
	var edge := Press.BONE if is_hovered() else (Press.BRASS if selected else Press.STEEL)
	draw_rect(Rect2(5,0,202,56),Press.INK)
	draw_rect(Rect2(0,5,212,46),Press.INK)
	draw_rect(Rect2(5,5+push,202,46-push),edge)
	draw_rect(Rect2(5,8+push,202,37),face)
	for x in [10,196]:
		draw_rect(Rect2(x,20+push,6,14),Press.INK)
		draw_rect(Rect2(x,20+push,6,10),(Color("65f2ad") if selected else Press.GUN))
	label.color = Press.INK if selected else Press.BONE
	label.position = Vector2(106-floorf(label.ink_width(caption,3)*0.5),15+push)
