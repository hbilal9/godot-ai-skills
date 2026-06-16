class_name Player
extends Node3D
## Player avatar. Kinematic arcade movement with smoothing, dash, arena clamp, and
## a subtle motion bob — built in code so the gameplay reference has a concrete
## entity to point at. For collision-driven games, promote this to a
## CharacterBody3D with move_and_slide(); see the gameplay-systems references.

var velocity := Vector3.ZERO

func _ready() -> void:
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.961, 0.729, 0.286)
	body_material.roughness = 0.48
	body_material.metallic = 0.12

	var accent_material := StandardMaterial3D.new()
	accent_material.albedo_color = Color(0.282, 0.729, 0.655)
	accent_material.roughness = 0.32
	accent_material.metallic = 0.18
	accent_material.emission_enabled = true
	accent_material.emission = Color(0.071, 0.247, 0.224)
	accent_material.emission_energy_multiplier = 0.35

	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.38
	body_mesh.height = 1.34
	var body := MeshInstance3D.new()
	body.mesh = body_mesh
	body.material_override = body_material
	body.position = Vector3(0, 0.68, 0)
	add_child(body)

	var nose_mesh := CylinderMesh.new()
	nose_mesh.top_radius = 0.0
	nose_mesh.bottom_radius = 0.22
	nose_mesh.height = 0.5
	var nose := MeshInstance3D.new()
	nose.mesh = nose_mesh
	nose.material_override = accent_material
	nose.position = Vector3(0, 0.68, -0.58)
	nose.rotation = Vector3(PI / 2.0, 0, 0)
	add_child(nose)

func tick(delta: float, anim_time: float, input: InputController, speed: float, dash_multiplier: float, acceleration: float, half_width: float, half_depth: float) -> void:
	var move := input.read_movement()
	var dash := dash_multiplier if input.is_dash_held() else 1.0
	var target_velocity := Vector3(move.x, 0.0, move.y) * speed * dash

	var smoothing := 1.0 - exp(-acceleration * delta)
	velocity = velocity.lerp(target_velocity, smoothing)
	position += velocity * delta

	position.x = clampf(position.x, -half_width + 0.8, half_width - 0.8)
	position.z = clampf(position.z, -half_depth + 0.8, half_depth - 0.8)

	if velocity.length_squared() > 0.001:
		rotation.y = atan2(velocity.x, -velocity.z)

	position.y = 0.06 + sin(anim_time * 9.0) * min(velocity.length() / 40.0, 0.08)
