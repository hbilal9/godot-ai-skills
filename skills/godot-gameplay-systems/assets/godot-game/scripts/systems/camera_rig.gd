class_name CameraRig
extends Camera3D
## Follow camera. Holds a fixed offset above/behind the target and eases toward it
## with a time-constant lag so motion stays readable. Frame-rate independent.

@export var offset := Vector3(0, 9.5, 9.5)

func _ready() -> void:
	fov = 48.0
	near = 0.1
	far = 80.0

func snap_to(target: Vector3) -> void:
	global_position = target + offset
	look_at(target + Vector3(0, 0.4, 0), Vector3.UP)

func follow(delta: float, target: Vector3, lag: float) -> void:
	var desired := target + offset
	var factor := 1.0 - exp(-delta / maxf(0.001, lag))
	global_position = global_position.lerp(desired, factor)
	look_at(target + Vector3(0, 0.35, -1.2), Vector3.UP)
