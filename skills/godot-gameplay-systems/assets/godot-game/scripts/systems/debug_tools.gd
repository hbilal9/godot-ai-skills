class_name DebugTools
extends CanvasLayer
## Live tuning overlay. Hidden unless launched with `-- --debug` or toggled with F3.
## Binds sliders to the Game's exported tuning so feel can be dialed in at runtime —
## the GDScript counterpart to the original lil-gui panel.

var _game: Node
var _panel: PanelContainer
var _fps: Label

func _ready() -> void:
	layer = 10
	_build_panel()
	visible = OS.get_cmdline_user_args().has("--debug")

func bind(game: Node) -> void:
	_game = game
	_sync_sliders()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F3:
		visible = not visible

func _process(_delta: float) -> void:
	if visible:
		_fps.text = "FPS %d" % Engine.get_frames_per_second()

func _build_panel() -> void:
	_panel = PanelContainer.new()
	_panel.position = Vector2(16, 96)
	add_child(_panel)
	var box := VBoxContainer.new()
	_panel.add_child(box)

	_fps = Label.new()
	_fps.text = "FPS"
	box.add_child(_fps)

	box.add_child(_make_slider("move_speed", 2.0, 14.0, 0.1))
	box.add_child(_make_slider("dash_multiplier", 1.0, 3.0, 0.05))
	box.add_child(_make_slider("acceleration", 4.0, 22.0, 0.1))
	box.add_child(_make_slider("camera_lag", 0.02, 0.8, 0.01))

var _sliders: Dictionary = {}

func _make_slider(property: String, min_value: float, max_value: float, step: float) -> Control:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = property
	label.custom_minimum_size = Vector2(130, 0)
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = step
	slider.custom_minimum_size = Vector2(140, 0)
	slider.value_changed.connect(func(value): if _game: _game.set(property, value))
	row.add_child(slider)
	_sliders[property] = slider
	return row

func _sync_sliders() -> void:
	if not _game:
		return
	for property in _sliders:
		_sliders[property].value = _game.get(property)
