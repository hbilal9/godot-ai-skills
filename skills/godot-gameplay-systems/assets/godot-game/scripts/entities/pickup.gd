class_name Pickup
extends Node3D
## Collectible relay. Spins, bobs, and reports a collection radius. Collection is
## resolved by CollisionSystem (distance-based) for deterministic arcade feel; swap
## to an Area3D with body_entered when you want physics-driven triggers.

var index := 0
var radius := 0.62
var active := true

var _core: MeshInstance3D

func setup(pickup_index: int, world_position: Vector3) -> void:
	index = pickup_index
	position = world_position

func _ready() -> void:
	var core_material := StandardMaterial3D.new()
	core_material.albedo_color = Color(0.282, 0.729, 0.655)
	core_material.roughness = 0.28
	core_material.metallic = 0.1
	core_material.emission_enabled = true
	core_material.emission = Color(0.059, 0.322, 0.286)
	core_material.emission_energy_multiplier = 0.8

	var ring_material := StandardMaterial3D.new()
	ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_material.albedo_color = Color(0.965, 0.945, 0.875)

	var core_mesh := SphereMesh.new()
	core_mesh.radius = 0.42
	core_mesh.height = 0.84
	core_mesh.radial_segments = 12
	core_mesh.rings = 6
	_core = MeshInstance3D.new()
	_core.mesh = core_mesh
	add_child(_core)
	_core.material_override = core_material

	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.55
	ring_mesh.outer_radius = 0.61
	var ring := MeshInstance3D.new()
	ring.mesh = ring_mesh
	ring.material_override = ring_material
	add_child(ring)

func tick(delta: float, anim_time: float) -> void:
	if not active:
		return
	rotation.y += delta * 1.8
	_core.rotation.x -= delta * 1.2
	position.y = 0.78 + sin(anim_time * 2.6 + float(index)) * 0.16

func collect() -> void:
	active = false
	visible = false
