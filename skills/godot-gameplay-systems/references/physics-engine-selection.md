# Physics Engine Selection

Use this reference before adding or changing physics, collision-heavy gameplay, vehicle movement, ball sports, pinball, mini-golf, rigid-body puzzles, destructible props, character controllers, sensors, or high-speed collision.

## Current Recommendation

Default to this ladder:

1. Custom collision: arcade triggers, pickups, lanes, bullets, simple overlap tests, deterministic rails, or games where authored feel matters more than simulation. Implement with distance/overlap checks or `Area3D` signals.
2. Godot Physics (built-in): default robust physics choice for serious Godot games that need rigid bodies, collision shapes, sensors, many contacts, fast objects, balls, vehicles, ramps, slopes, moving platforms, or reliable desktop/mobile behavior. Selected by default in `project.godot` (`physics/3d/physics_engine`).
3. Jolt: switch to Jolt (`physics/3d/physics_engine = "Jolt Physics"`) for advanced rigid-body projects — large stacks, many contacts, demanding stability, and heavy simulation — where its solver strengths matter; expect to retune masses, damping, and contact settings.
4. `CharacterBody3D`: kinematic character/vehicle movement that should feel authored rather than fully simulated — pair `move_and_slide()` with your own velocity logic on top of either physics engine.
5. Area3D-only sensors: when you need triggers/overlaps but no rigid-body response (pickups, goals, holes, portals, checkpoints, damage zones), use `Area3D` without any dynamic bodies.
6. 2D physics (`RigidBody2D`/`CharacterBody2D`/`Area2D`): 2D only; use for 2D gameplay, not 3D arenas.

For most new premium Godot games with real physics, the built-in Godot Physics engine is the default; reach for Jolt only when simulation load or stability demands it.

## Why Godot Physics Is The Default

Rendering and physics are separate concerns. Physics runs in `_physics_process` at a fixed timestep (`Engine.physics_ticks_per_second`, default 60), and visual nodes follow their body transforms because each body node owns its visual children.

Godot Physics is the engine's built-in 3D solver. It supports rigid bodies (`RigidBody3D`), static bodies (`StaticBody3D`), kinematic characters (`CharacterBody3D`), area sensors (`Area3D`), collision events/signals, forces/impulses, damping, locking axes/rotations, sleeping, and continuous collision detection (`continuous_cd`) for fast bodies. It is a good default because it is integrated, well-typed against the node API, and strong enough for games with meaningful simulation. Jolt is a drop-in alternative engine for heavier rigid-body work.

## Choose By Game Type

Use custom collision:

- Endless runners, lane dodgers, simple shooters, pickups, checkpoint gates, scripted hazards.
- Transform-driven racers where car feel is custom and barriers are simple.
- Starship dogfights with sphere/box/projectile overlap.

Use Godot Physics / rigid bodies:

- Mini golf, pool/snooker, pinball, marble racers, physics puzzles, rolling balls.
- Platformers, moving platforms, ramps, slopes, character controllers.
- Dynamic debris, rigid-body stacks, crates, destructible props.
- High-speed bullets/balls that need CCD (`continuous_cd`).
- Trigger/sensor-heavy games needing collision signals (`Area3D`).
- Vehicle-like games where wheel simulation is not required but collisions and ramps matter.

Use Jolt:

- Advanced rigid-body experiments — large stacks, many simultaneous contacts, demanding stability — where Jolt's solver is explicitly desired and the team can retune simulation parameters.

Use `CharacterBody3D`:

- Player/enemy characters and arcade vehicles where authored movement and `move_and_slide()` collision response beat raw rigid-body simulation.

Avoid detailed visual mesh collision:

- Use primitive `CollisionShape3D` shapes, compound shapes (multiple shapes per body), convex hulls, simplified trimesh shapes only for fixed level geometry, and explicit `Area3D` sensor volumes.
- Imported generated GLB/GLTF scenes should get separate collision proxies, not their detailed render mesh.

## Godot Physics Setup Pattern

Select the engine in `project.godot` (Project Settings > Physics > 3D):

```ini
[physics]

3d/physics_engine="DEFAULT"   ; or "Jolt Physics"
common/physics_ticks_per_second=60
```

Physics runs on the fixed step automatically — implement simulation in `_physics_process`:

```gdscript
func _physics_process(delta: float) -> void:
    # delta is the fixed step (1 / physics_ticks_per_second)
    pass
```

Create a rigid body in a scene (`.tscn`) or in code:

```gdscript
var body := RigidBody3D.new()
body.mass = 1.0
body.linear_damp = 0.25
body.angular_damp = 0.5
body.position = Vector3(0, 2, 0)

var shape := CollisionShape3D.new()
var ball := SphereShape3D.new()
ball.radius = 0.5
shape.shape = ball
body.add_child(shape)

var material := PhysicsMaterial.new()
material.bounce = 0.6
material.friction = 0.4
body.physics_material_override = material

add_child(body)
```

Visual children follow the body automatically — add the `MeshInstance3D` as a child of the body; no manual transform sync is needed.

For high-speed objects, enable continuous collision detection:

```gdscript
body.continuous_cd = true
```

For sensors/triggers, use `Area3D` and connect its signals:

```gdscript
var sensor := Area3D.new()
var col := CollisionShape3D.new()
var s := SphereShape3D.new()
s.radius = 1.0
col.shape = s
sensor.add_child(col)
sensor.body_entered.connect(_on_body_entered)
sensor.area_entered.connect(_on_area_entered)
add_child(sensor)
```

For kinematic characters, use `CharacterBody3D` with `move_and_slide()`:

```gdscript
extends CharacterBody3D

@export var speed := 6.0
@export var gravity := 20.0

func _physics_process(delta: float) -> void:
    velocity.y -= gravity * delta
    velocity.x = Input.get_axis("move_left", "move_right") * speed
    move_and_slide()
```

## Architecture Rules

- Put physics ownership in a `systems/collision_system.gd`, a physics manager node, or the body scenes themselves.
- Do not create physics bodies inside render-only code paths.
- Keep body references in entities and free them (`queue_free()`) on restart.
- Update order: input intents -> fixed physics (`_physics_process`) -> game state/collisions -> VFX/camera/UI -> render (`_process`).
- Keep a debug overlay or Godot's Visible Collision Shapes mode for shapes, body counts, contact pairs, and velocity.
- Use kinematic `AnimatableBody3D`/`CharacterBody3D` for moving platforms and scripted obstacles.
- Use `Area3D` for pickups, goals, holes, portals, checkpoints, triggers, and damage zones.
- Use `continuous_cd` only for fast bodies because it costs extra.
- Use sleeping and body removal/`queue_free()` to avoid stale simulation state.

## Tuning Rules

- Tune in units that map cleanly to scene scale (meters, kilograms).
- Rely on the fixed `_physics_process` timestep; raise `physics_ticks_per_second` only when fast bodies need it.
- Tune friction, bounce (`PhysicsMaterial`), damping, mass, gravity scale (`RigidBody3D.gravity_scale`), and collision layers/masks explicitly.
- For balls, mini-golf, pool, and pinball: tune rolling friction/damping, restitution/bounce, cushion/boundary bounce, hole capture (`Area3D`), and a max velocity clamp.
- For arcade vehicles: do not rely on raw rigid-body simulation alone; combine `CharacterBody3D`/kinematic control logic with collision response.
- For character controllers: prefer capsule shapes (`CapsuleShape3D`), locked rotations (`axis_lock_*` on `RigidBody3D`, or `CharacterBody3D`), and kinematic movement unless ragdoll behavior is required.

## Verification Requirements

For physics work, verify:

- Import/parse check (`godot --headless --import`, then `--quit-after N`).
- Windowed run with `SCRIPT ERROR`/`ERROR:` line check.
- Real input changes body state.
- Collision/trigger (`Area3D`) path works.
- Restart frees or resets physics bodies.
- High-speed movement does not tunnel.
- Mobile/low-FPS frame spikes do not break simulation (fixed timestep holds).
- Physics diagnostics: engine used (Godot Physics or Jolt), body count, shape count, tick rate, CCD bodies, sensors, collision layers/masks, and risky shapes.

## Common Failures

- Mixing render delta into physics math instead of using the fixed `_physics_process` step causes nondeterministic feel.
- Visual node and physics body drift because transforms are set in multiple places instead of letting the body own its visual children.
- Bodies persist after restart (missing `queue_free()`).
- Detailed imported meshes used as collision make it slow or wrong.
- Fast balls/projectiles tunnel because `continuous_cd` is off.
- `Area3D` sensors have no connected signals or wrong collision masks.
- Kinematic platforms move visually but do not push bodies (use `AnimatableBody3D`/`CharacterBody3D`, not a plain `Node3D`).
- Debug code exposes physics internals or secrets in release.

## Source Basis

- Godot docs: physics runs in `_physics_process` at a fixed timestep (`physics_ticks_per_second`); body nodes own their visual children, so transforms synchronize automatically.
- Godot docs: `RigidBody3D` supports forces/impulses, damping, axis locks, sleeping, `PhysicsMaterial`, and `continuous_cd`; `Area3D` provides sensor overlap signals; `CharacterBody3D` provides `move_and_slide()` kinematic movement.
- Godot docs: the physics engine is selectable in Project Settings (`physics/3d/physics_engine`) — built-in Godot Physics by default, with Jolt as an integrated alternative for heavier rigid-body simulation.
