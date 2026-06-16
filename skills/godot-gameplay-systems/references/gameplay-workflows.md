# Gameplay Workflows

Use this reference for first playable slices, architecture, mechanics, entities, controls, camera, physics, audio hooks, and game-feel iteration.

## First Playable Slice

The first slice must be playable, not just rendered.

1. Inspect project: `project.godot`, autoloads, input map, main scene, current `Node3D` tree, `WorldEnvironment`, imported assets, and any QA tooling.
2. Define the loop in one sentence: verb, objective, pressure, reward, fail/retry.
3. Implement only the mechanics needed for that loop:
   - root `Node3D` scene and `WorldEnvironment`
   - `Camera3D` and window/viewport handling
   - `_process`/`_physics_process` update path
   - input intents from InputMap actions
   - player entity
   - one obstacle/enemy or challenge
   - one reward/progress path
   - collision/trigger checks (`Area3D` or custom overlap)
   - score/status state
   - fail/retry state
   - minimal HUD state (`CanvasLayer` + `Control`)
   - one audio/VFX feedback hook
4. Add diagnostics when possible:
   - a `Diagnostics` autoload singleton (`Diagnostics.snapshot`)
   - `Performance` singleton metrics (draw calls, primitives, video memory) and `Engine.get_frames_per_second()`
   - game state snapshot
   - input state
   - active entity counts
5. Verify import/parse, a windowed run, `SCRIPT ERROR`/`ERROR:` lines, viewport screenshot, nonblank viewport, and one real input path.

Reject a slice that cannot be controlled or restarted.

## Architecture Boundaries

Prefer simple scenes and scripts once the prototype grows beyond one script:

- `main` scene: scene-tree bootstrap, app lifecycle, autoload wiring.
- `core`: input controller, loop helpers, resize/viewport handling, diagnostics.
- `game`: orchestration, state transitions, update order, scoring/objectives.
- `entities`: player, enemies, pickups, projectiles, obstacles (each a `PackedScene`).
- `systems`: camera rig, collision/physics, spawning, animation, audio, UI bridge, debug.
- `assets`: material libraries, procedural textures (`NoiseTexture2D`/`GradientTexture`), mesh/scene factories, loaders.
- `tools`: QA capture harness, visual/interaction/mobile/performance smoke checks.

Keep update order explicit:

```text
input -> fixed physics (_physics_process) if any -> gameplay systems -> animation/VFX -> camera -> UI bridge -> render (_process)
```

Use `_physics_process(delta)` for simulation and `_process(delta)` for render-rate work. Do not invent abstractions (extra autoloads, manager nodes) before the mechanics need them. Do extract duplicated entity, input, collision, and asset logic once multiple features share it.

## Imported Generated 3D Assets And Animation

When gameplay uses `godot-3d-generator` GLB/GLTF/FBX assets:

- Drop `.glb`/`.gltf`/`.blend`/`.fbx` into the project and configure them in the Import dock; load with `load("res://...")` or instance a `PackedScene`.
- Keep imported model loading in the asset layer, not inside entity `_process`/`_physics_process` loops.
- Wrap imported scenes in game entities with explicit scale, bounds, a separate `CollisionShape3D` proxy, and state hooks.
- Use `AnimationPlayer` (and `AnimationTree` for blending) for rigged/animated scenes; drive `Skeleton3D` bones and use animation retargeting (`SkeletonProfileHumanoid`, retarget options) when the rig differs.
- Map gameplay states to clips/animations: idle, walk/run, jump, attack/slash/shoot, hurt, fall, turn.
- Decide whether root motion is used. For arcade games, prefer in-place animation and move the entity in code (`CharacterBody3D`).
- Keep simple collision proxies independent from the detailed imported mesh.
- Add fallback placeholders or loading states if an asset fails to load.
- Report file size, animation names, approximate triangles, and texture count after import.

## Input And Intent

- Convert keyboard, pointer, touch, and gamepad into game intents via InputMap actions and the `Input` singleton.
- Keep input collection separate from simulation; read held actions in `_physics_process`, handle discrete events in `_unhandled_input`/`_input`.
- Support both desktop and mobile when the user asks for a game unless explicitly desktop-only; add `TouchScreenButton` or a `Control` virtual stick for touch.
- Handle touch release/cancel and window focus-loss so controls do not stick.
- Keep window stretch/content-scale settings (`window/stretch/*`) intentional and scoped.
- Preserve focus and restart controls after fail/pause (`get_tree().paused`, UI focus).

## Camera And Controls

Tune controls and camera together.

- Movement: acceleration, deceleration, friction, turn rate, max speed, jump/gravity/boost.
- Camera (`Camera3D`): follow lag, look-ahead, FOV, height, distance, shake, collision/framing.
- Readability: next decision visible, player centered enough, threats not hidden by the HUD `CanvasLayer`.
- Feedback: hit pause, camera impulse, FOV kick, meter pulse, audio pitch, VFX socket (`GPUParticles3D`).
- Accessibility: avoid excessive shake, strobe, and uncontrollable motion.

Use `@export` vars plus a debug overlay for live constants when repeated tuning is likely, but gate debug UI from release.

## Collision And Physics

Choose the lightest reliable approach:

- Simple custom collision: arcade triggers, lanes, runners, pickups, bullets, simple arenas (distance/overlap tests, or `Area3D` signals).
- Godot Physics / Jolt: robust choice for serious game physics: balls, pinball, mini-golf, pool/snooker, moving platforms, sensors, rigid bodies, slopes/ramps, high-speed collisions, many contacts. Select the engine in `project.godot` (`physics/3d/physics_engine`).

When physics is in scope, also load `references/physics-engine-selection.md` before choosing an engine.

Rules:

- Keep collision shapes simple (`CollisionShape3D` with primitive/compound shapes) and visible in debug mode (Debug > Visible Collision Shapes, or a runtime overlay).
- Do not use detailed visual meshes for collision.
- Simulate in `_physics_process` at the fixed `Engine.physics_ticks_per_second` step; clamp or accept Godot's fixed timestep rather than mixing render delta.
- Reconcile physics transforms and visual transforms in one place (the body node owns its visual children).
- Test high-speed movement against tunneling (`continuous_cd` on `RigidBody3D`) and camera loss.
- Report engine choice, bodies used, tick rate, shape count, CCD use, sensors (`Area3D`), and risky shapes.
- For `RigidBody3D`, set mass/damping explicitly, enable `continuous_cd` only for fast bodies, use primitive/compound shapes, and free bodies (`queue_free()`) on restart.

## Gameplay Implementation Loop

For each mechanic:

1. Add state/data.
2. Add simulation/update (`_physics_process` for physics-bound work).
3. Add visual representation (mesh/scene node).
4. Add feedback: UI, audio, VFX, camera, animation.
5. Add diagnostics.
6. Verify with real input and one failing edge case.

Examples:

- Pickup: spawn data, `Area3D`/overlap trigger, score/meter state, collect VFX/audio (`GPUParticles3D` + `AudioStreamPlayer`), HUD pulse, respawn/cleanup (`queue_free()`).
- Hazard: telegraph, movement/update, collision proxy, damage/fail state, hit feedback, restart.
- Combo: timer/state (`Timer` node or accumulator), reward multiplier, UI badge, audio ramp, reset rules.
- Weapon/action: cooldown, projectile/hit, impact feedback, ammo/charge UI, target readability.

## Game Feel Pass

Run several short loops and tune one axis at a time:

- Movement speed and acceleration.
- Camera distance, follow, and look-ahead.
- Reaction windows and obstacle spacing.
- Jump/boost/attack cooldowns.
- Pickup magnetism and reward timing.
- Hit feedback and restart speed.
- Difficulty ramp and pacing.

Record meaningful `@export` constants changed. If the game feels worse after a pass, revert or reduce the last tuning change instead of layering compensating changes.

## Audio Hooks

Use `AudioStreamPlayer`/`AudioStreamPlayer3D` and `AudioServer` buses, or project audio utilities:

- UI click/pause/retry.
- Pickup/score.
- Damage/fail.
- Boost/speed.
- Combo/milestone.
- Ambient loop (`.ogg`) or procedural drone (`AudioStreamGenerator`) when appropriate.

Audio should reflect state, not play random decoration. Respect mute (a muted bus) and reduced-motion/accessibility settings when present.

## Diagnostics

Expose via the `Diagnostics` autoload and `Performance` singleton:

- FPS/frame time (`Engine.get_frames_per_second()`, `Performance.TIME_PROCESS`).
- Render metrics (`RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_TOTAL_PRIMITIVES_IN_FRAME`, `RENDER_VIDEO_MEM_USED`).
- Current state.
- Player position/velocity.
- Entity counts.
- Active collisions/hits.
- Input intents.
- Tunable constants when using the debug overlay.

Diagnostics should be easy to disable or gate for release.

## Verification

Minimum evidence after meaningful gameplay work:

- Import/parse check: `godot --headless --import` then `--quit-after N` to surface runtime errors.
- Local windowed run (`godot --path .`).
- `SCRIPT ERROR` / `ERROR:` line check from stdout/stderr.
- Nonblank viewport pixel check.
- Desktop screenshot.
- Mobile screenshot when in scope.
- Main input path tested.
- Objective progression tested.
- Fail/retry tested when relevant.

## Common Failures

- Static scene instead of game.
- Multiple loops fighting (work split incorrectly between `_process` and `_physics_process`).
- Camera clips, points away, or hides the next decision.
- Mechanic cannot be triggered from a real InputMap action.
- HUD/audio/VFX do not reflect state changes.
- Faster movement breaks collision or camera framing.
- Restart leaves stale nodes, timers, signals, or effects.
- Mobile input works visually but does not emit game intents.
- Imported scene loads but has wrong scale, pivot, orientation, root motion, or no collision proxy.
