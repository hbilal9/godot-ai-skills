extends Node3D
## Game orchestrator.
##
## Builds and drives the "collect the relays" arena loop entirely in code so the
## godot-* skills have a known, inspectable shape to build on. Mirrors the layout
## the skill references describe: core (input), entities (player, pickup), systems
## (camera, collision, hud, audio, debug), plus a Diagnostics autoload for QA.

const ARENA_HALF_WIDTH := 11.0
const ARENA_HALF_DEPTH := 7.0
const PLAYER_RADIUS := 0.55

@export var move_speed := 5.8
@export var dash_multiplier := 1.75
@export var acceleration := 13.0
@export var camera_lag := 0.16

var _input: InputController
var _player: Player
var _camera_rig: CameraRig
var _collision := CollisionSystem.new()
var _audio: AudioSystem
var _hud: Hud
var _debug: DebugTools
var _pickups: Array[Pickup] = []

var _frame := 0
var _score := 0
var _elapsed := 0.0
var _anim_time := 0.0
var _complete := false

func _ready() -> void:
	_build_environment()
	_build_arena()

	_player = Player.new()
	add_child(_player)

	_build_pickups()

	_camera_rig = CameraRig.new()
	add_child(_camera_rig)

	_hud = Hud.new()
	add_child(_hud)

	_audio = AudioSystem.new()
	add_child(_audio)

	_input = InputController.new()
	add_child(_input)
	_hud.bind_input(_input)
	_hud.set_target(_pickups.size())

	_debug = DebugTools.new()
	add_child(_debug)
	_debug.bind(self)

	_camera_rig.snap_to(_player.global_position)
	_publish_diagnostics()

func _process(delta: float) -> void:
	_frame += 1
	_anim_time += delta
	if not _complete:
		_elapsed += delta

	_player.tick(delta, _anim_time, _input, move_speed, dash_multiplier, acceleration, ARENA_HALF_WIDTH, ARENA_HALF_DEPTH)

	for pickup in _pickups:
		pickup.tick(delta, _anim_time)

	var collected := _collision.collect_pickups(_player.global_position, _pickups, PLAYER_RADIUS)
	for pickup in collected:
		_score += 1
		_audio.play_pickup(pickup.index)
		_hud.flash_pickup()

	if _score >= _pickups.size():
		_complete = true

	_camera_rig.follow(delta, _player.global_position, camera_lag)
	_hud.refresh(_score, _pickups.size(), _elapsed, _complete)
	_publish_diagnostics()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.082, 0.09, 0.075)
	env.fog_enabled = true
	env.fog_light_color = Color(0.082, 0.09, 0.075)
	env.fog_density = 0.02
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.18, 0.2, 0.18)
	env.ambient_light_energy = 0.6
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.945, 0.749)
	sun.light_energy = 2.6
	sun.shadow_enabled = true
	sun.position = Vector3(-5, 9, 6)
	sun.look_at_from_position(Vector3(-5, 9, 6), Vector3.ZERO, Vector3.UP)
	add_child(sun)

func _build_arena() -> void:
	var arena := Node3D.new()
	arena.name = "Arena"
	add_child(arena)

	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(ARENA_HALF_WIDTH * 2.0, ARENA_HALF_DEPTH * 2.0)
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.165, 0.173, 0.145)
	floor_material.roughness = 0.72
	floor_material.metallic = 0.02
	var floor_instance := MeshInstance3D.new()
	floor_instance.mesh = floor_mesh
	floor_instance.material_override = floor_material
	arena.add_child(floor_instance)

	var rail_material := StandardMaterial3D.new()
	rail_material.albedo_color = Color(0.851, 0.31, 0.208)
	rail_material.roughness = 0.52
	rail_material.metallic = 0.08

	var long_size := Vector3(ARENA_HALF_WIDTH * 2.0 + 1.0, 0.55, 0.42)
	var short_size := Vector3(0.42, 0.55, ARENA_HALF_DEPTH * 2.0 + 1.0)
	var rail_specs := [
		[long_size, Vector3(0, 0.28, -ARENA_HALF_DEPTH - 0.24)],
		[long_size, Vector3(0, 0.28, ARENA_HALF_DEPTH + 0.24)],
		[short_size, Vector3(-ARENA_HALF_WIDTH - 0.24, 0.28, 0)],
		[short_size, Vector3(ARENA_HALF_WIDTH + 0.24, 0.28, 0)],
	]
	for spec in rail_specs:
		var box := BoxMesh.new()
		box.size = spec[0]
		var rail := MeshInstance3D.new()
		rail.mesh = box
		rail.material_override = rail_material
		rail.position = spec[1]
		arena.add_child(rail)

	var marker_mesh := TorusMesh.new()
	marker_mesh.inner_radius = 0.68
	marker_mesh.outer_radius = 0.72
	var marker_material := StandardMaterial3D.new()
	marker_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marker_material.albedo_color = Color(0.961, 0.729, 0.286)
	var marker := MeshInstance3D.new()
	marker.mesh = marker_mesh
	marker.material_override = marker_material
	marker.position = Vector3(0, 0.018, 0)
	arena.add_child(marker)

func _build_pickups() -> void:
	var positions := [
		Vector2(-8, -4), Vector2(-3, -5), Vector2(3, -4.8), Vector2(8, -3),
		Vector2(-7.5, 3.5), Vector2(-1.5, 4.7), Vector2(4.5, 3.8), Vector2(8.2, 1.4),
	]
	for i in positions.size():
		var p: Vector2 = positions[i]
		var pickup := Pickup.new()
		pickup.setup(i, Vector3(p.x, 0.8, p.y))
		_pickups.append(pickup)
		add_child(pickup)

func _publish_diagnostics() -> void:
	Diagnostics.snapshot = {
		"frame": _frame,
		"elapsed": _elapsed,
		"score": _score,
		"target_score": _pickups.size(),
		"complete": _complete,
		"player": {
			"position": {
				"x": _player.global_position.x,
				"y": _player.global_position.y,
				"z": _player.global_position.z,
			},
			"speed": _player.velocity.length(),
		},
		"render": {
			"fps": Engine.get_frames_per_second(),
			"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			"primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
			"video_mem": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		},
		"viewport": {
			"width": get_viewport().get_visible_rect().size.x,
			"height": get_viewport().get_visible_rect().size.y,
		},
	}
