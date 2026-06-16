class_name Hud
extends CanvasLayer
## Game HUD. Top-left status cluster (relays + time + objective) and an on-screen
## stick + dash button that appear on touch / small screens. Driven by game state,
## not duplicated rules. Built in code; in a real project author this as a .tscn
## with Control containers and theme resources.

const ACCENT := Color(0.961, 0.729, 0.286)
const ACCENT_ALT := Color(0.282, 0.729, 0.655)
const TOUCH_BREAKPOINT := 760

var _score_value: Label
var _timer_value: Label
var _status_line: Label
var _touch_root: Control
var _stick: Control
var _knob: Panel
var _input: InputController

var _stick_dragging := false
var _stick_vector := Vector2.ZERO

func _ready() -> void:
	_build_status()
	_build_touch_controls()
	get_viewport().size_changed.connect(_update_touch_visibility)
	_update_touch_visibility()

func bind_input(input: InputController) -> void:
	_input = input

func set_target(target: int) -> void:
	_score_value.text = "0/%d" % target

func refresh(score: int, target: int, elapsed: float, complete: bool) -> void:
	_score_value.text = "%d/%d" % [score, target]
	var minutes := int(elapsed) / 60
	var seconds := int(elapsed) % 60
	_timer_value.text = "%02d:%02d" % [minutes, seconds]
	_status_line.text = "Relay grid online" if complete else "Collect relays"

func flash_pickup() -> void:
	var tween := create_tween()
	tween.tween_property(_status_line, "modulate", ACCENT_ALT, 0.11)
	tween.tween_property(_status_line, "modulate", Color.WHITE, 0.11)

func _build_status() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.position = Vector2(16, 16)
	add_child(row)

	row.add_child(_make_metric("Relays", func(label): _score_value = label))
	row.add_child(_make_metric("Time", func(label): _timer_value = label))

	_status_line = Label.new()
	_status_line.text = "Collect relays"
	_status_line.add_theme_color_override("font_color", Color(0.965, 0.945, 0.875))
	var status_panel := _panel(Color(0.067, 0.075, 0.071, 0.6))
	status_panel.add_child(_status_line)
	_status_line.position = Vector2(11, 9)
	row.add_child(status_panel)

func _make_metric(caption: String, assign: Callable) -> Control:
	var panel := _panel(Color(0.067, 0.075, 0.071, 0.72))
	panel.custom_minimum_size = Vector2(96, 56)
	var box := VBoxContainer.new()
	box.position = Vector2(10, 8)
	panel.add_child(box)

	var caption_label := Label.new()
	caption_label.text = caption.to_upper()
	caption_label.add_theme_font_size_override("font_size", 11)
	caption_label.add_theme_color_override("font_color", Color(0.965, 0.945, 0.875, 0.68))
	box.add_child(caption_label)

	var value_label := Label.new()
	value_label.text = "0"
	value_label.add_theme_font_size_override("font_size", 18)
	value_label.add_theme_color_override("font_color", Color(0.965, 0.945, 0.875))
	box.add_child(value_label)
	assign.call(value_label)
	return panel

func _panel(bg: Color) -> Panel:
	var panel := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = Color(0.965, 0.945, 0.875, 0.24)
	style.set_border_width_all(1)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = Vector2(120, 56)
	return panel

func _build_touch_controls() -> void:
	_touch_root = Control.new()
	_touch_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_touch_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_touch_root)

	_stick = Control.new()
	_stick.custom_minimum_size = Vector2(120, 120)
	_stick.size = Vector2(120, 120)
	_stick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_stick.position = Vector2(28, -148)
	var stick_bg := Panel.new()
	stick_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var stick_style := StyleBoxFlat.new()
	stick_style.bg_color = Color(0.067, 0.075, 0.071, 0.52)
	stick_style.set_corner_radius_all(60)
	stick_style.border_color = Color(0.965, 0.945, 0.875, 0.28)
	stick_style.set_border_width_all(1)
	stick_bg.add_theme_stylebox_override("panel", stick_style)
	stick_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stick.add_child(stick_bg)

	_knob = Panel.new()
	_knob.size = Vector2(50, 50)
	_knob.position = Vector2(35, 35)
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = ACCENT
	knob_style.set_corner_radius_all(25)
	_knob.add_theme_stylebox_override("panel", knob_style)
	_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stick.add_child(_knob)
	_stick.gui_input.connect(_on_stick_input)
	_touch_root.add_child(_stick)

	var dash := Button.new()
	dash.text = "DASH"
	dash.custom_minimum_size = Vector2(90, 90)
	dash.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	dash.position = Vector2(-118, -138)
	dash.button_down.connect(func(): if _input: _input.set_dash_touch(true))
	dash.button_up.connect(func(): if _input: _input.set_dash_touch(false))
	_touch_root.add_child(dash)

func _on_stick_input(event: InputEvent) -> void:
	var center := _stick.size * 0.5
	var radius := _stick.size.x * 0.42
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		_stick_dragging = event.pressed
		if not event.pressed:
			_reset_stick()
			return
		_apply_stick(event.position - center, radius)
	elif (event is InputEventScreenDrag or event is InputEventMouseMotion) and _stick_dragging:
		_apply_stick(event.position - center, radius)

func _apply_stick(offset: Vector2, radius: float) -> void:
	_stick_vector = offset / radius
	if _stick_vector.length_squared() > 1.0:
		_stick_vector = _stick_vector.normalized()
	_knob.position = (_stick.size - _knob.size) * 0.5 + _stick_vector * 38.0
	if _input:
		_input.set_touch_vector(_stick_vector)

func _reset_stick() -> void:
	_stick_dragging = false
	_stick_vector = Vector2.ZERO
	_knob.position = (_stick.size - _knob.size) * 0.5
	if _input:
		_input.set_touch_vector(Vector2.ZERO)

func _update_touch_visibility() -> void:
	var show_touch := DisplayServer.is_touchscreen_available() or get_viewport().get_visible_rect().size.x < TOUCH_BREAKPOINT
	if _touch_root:
		_touch_root.visible = show_touch
