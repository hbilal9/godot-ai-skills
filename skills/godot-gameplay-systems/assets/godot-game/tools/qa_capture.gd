extends Node
## QA capture harness (autoload).
##
## Dormant during normal play. Activates only when the project is launched with
## `-- --qa`, e.g.:
##   godot --path . -- --qa --out /abs/artifacts/qa --warmup 60
##   godot --path . -- --qa --mobile --out /abs/artifacts/qa
##
## It warms up the scene, captures the viewport to PNG, runs a nonblank-pixel
## analysis, prints a delimited JSON report, and exits with code 0 (pass) or 1
## (blank/low-variance). inspect_godot_viewport.py wraps this and adds error scraping.

var _enabled := false
var _mobile := false
var _out_dir := "user://qa"
var _warmup := 60
var _frame := 0
var _captured := false

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.has("--qa"):
		set_process(false)
		return
	_enabled = true
	_mobile = args.has("--mobile")
	_out_dir = _arg_value(args, "--out", _out_dir)
	_warmup = int(_arg_value(args, "--warmup", str(_warmup)))
	var size := Vector2i(390, 844) if _mobile else Vector2i(1280, 720)
	DisplayServer.window_set_size(size)
	# Watchdog: never hang. A pure --headless run uses a dummy renderer where
	# frame_post_draw never fires, so force-exit with a clear reason instead.
	get_tree().create_timer(20.0).timeout.connect(_on_watchdog)

func _process(_delta: float) -> void:
	if not _enabled:
		return
	_frame += 1
	if _frame < _warmup:
		return
	_enabled = false
	set_process(false)
	_run_capture()

func _on_watchdog() -> void:
	if _captured:
		return
	_captured = true
	var report := {"ok": false, "reason": "watchdog-timeout", "mode": "mobile" if _mobile else "desktop"}
	print("__QA_REPORT__" + JSON.stringify(report) + "__END_QA_REPORT__")
	get_tree().quit(2)

func _run_capture() -> void:
	await RenderingServer.frame_post_draw
	if _captured:
		return
	_captured = true
	var image := get_viewport().get_texture().get_image()
	var mode := "mobile" if _mobile else "desktop"

	var dir_global := _out_dir
	if _out_dir.begins_with("res://") or _out_dir.begins_with("user://"):
		dir_global = ProjectSettings.globalize_path(_out_dir)
	DirAccess.make_dir_recursive_absolute(dir_global)
	var png_path := dir_global.path_join(mode + ".png")
	var save_error := image.save_png(png_path)

	var analysis := _analyze(image)
	var report := {
		"mode": mode,
		"screenshot_path": png_path,
		"saved": save_error == OK,
		"drawing_buffer": {"width": image.get_width(), "height": image.get_height()},
		"ok": analysis["ok"],
		"reason": analysis["reason"],
		"variance": analysis["variance"],
		"color_buckets": analysis["color_buckets"],
		"opaque_pixels": analysis["opaque_pixels"],
		"diagnostics": Diagnostics.snapshot,
	}
	print("__QA_REPORT__" + JSON.stringify(report) + "__END_QA_REPORT__")
	get_tree().quit(0 if analysis["ok"] else 1)

func _analyze(image: Image) -> Dictionary:
	var width := image.get_width()
	var height := image.get_height()
	if width < 32 or height < 32:
		return {"ok": false, "reason": "viewport-too-small", "variance": 0, "color_buckets": 0, "opaque_pixels": 0}

	var total := width * height
	var stride := maxi(1, int(float(total) / 4096.0))
	var min_channel := 255
	var max_channel := 0
	var opaque := 0
	var buckets := {}
	var i := 0
	while i < total:
		var x := i % width
		var y := i / width
		var c := image.get_pixel(x, y)
		var r := int(c.r * 255.0)
		var g := int(c.g * 255.0)
		var b := int(c.b * 255.0)
		var a := int(c.a * 255.0)
		min_channel = mini(min_channel, mini(r, mini(g, b)))
		max_channel = maxi(max_channel, maxi(r, maxi(g, b)))
		if a > 0:
			opaque += 1
		buckets["%d,%d,%d,%d" % [r >> 4, g >> 4, b >> 4, a >> 6]] = true
		i += stride

	var variance := max_channel - min_channel
	var bucket_count := buckets.size()
	var ok := opaque > 256 and (variance > 8 or bucket_count > 3)
	return {
		"ok": ok,
		"reason": "nonblank" if ok else "low-variance",
		"variance": variance,
		"color_buckets": bucket_count,
		"opaque_pixels": opaque,
	}

func _arg_value(args: PackedStringArray, key: String, fallback: String) -> String:
	var idx := args.find(key)
	if idx != -1 and idx + 1 < args.size():
		return args[idx + 1]
	return fallback
