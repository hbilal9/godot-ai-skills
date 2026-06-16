class_name CollisionSystem
extends RefCounted
## Distance-based collection for simple arcade triggers. Deterministic and
## allocation-light. For rigid bodies, ramps, sensors, or high-speed contacts use
## Godot's physics (Area3D / *Body3D, Jolt) — see physics-engine-selection.md.

func collect_pickups(player_position: Vector3, pickups: Array[Pickup], player_radius: float) -> Array[Pickup]:
	var collected: Array[Pickup] = []
	for pickup in pickups:
		if not pickup.active:
			continue
		var delta := player_position - pickup.position
		delta.y = 0.0
		var radius := player_radius + pickup.radius
		if delta.length_squared() <= radius * radius:
			pickup.collect()
			collected.append(pickup)
	return collected
