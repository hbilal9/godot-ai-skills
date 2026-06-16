# Debug And Profile Checklists

Use this for blank viewports, bad framing, runtime errors, asset/audio import issues, animation/collision/input failures, mobile bugs, and performance optimization.

## Triage Order

1. Reproduce locally with the same command and scene the user ran when possible (`godot --path .`).
2. Capture stdout/stderr `SCRIPT ERROR` / `ERROR:` lines and the in-editor/remote debugger output.
3. Confirm the project is running the expected scene (`run/main_scene`) and rendering method, not a stale export or another instance.
4. Identify the owner: rendering method, scene tree, camera, main loop, asset import, audio bus, input, physics, UI/Control, content scale/export, or performance.
5. Fix the root cause in the owning script/node.
6. Retest the exact broken path.

## Blank Or Bad Viewport

Check in this order:

- A `current_scene` is set and loaded (`run/main_scene`, `get_tree().current_scene`).
- Window size is nonzero and the window is visible.
- Viewport size is nonzero and matches expected content-scale behavior (`window/stretch/*`).
- Rendering method initialized for the target (`renderer/rendering_method`: Forward+ / Mobile / Compatibility).
- The scene is processed inside exactly one active main loop (`_process`/`_physics_process` not disabled or paused).
- `Camera3D` is `current`, has correct aspect, projection, near/far, and points at visible content.
- Scene has visible objects at expected transforms and scale (`visible`, not behind the camera, not at huge/zero scale).
- Materials are visible: `albedo`, `transparency`, `cull_mode`, `depth_draw`, color settings, `shading_mode`, fog interaction.
- Lights exist when lit materials need them (`DirectionalLight3D`/`OmniLight3D`/`SpotLight3D`).
- `WorldEnvironment` background/fog is not matching object color; `Environment.tonemap_mode`/`tonemap_exposure` not crushing the image.
- Resize/content scale updates camera aspect, viewport, and stretch (`get_viewport().size_changed`).
- `CanvasLayer`/`Control` overlays are not covering the 3D viewport.
- Render `SubViewport`/`Compositor` output is displayed where one is used.

## Asset Import

Check:

- `res://` paths and casing match what `load()`/`preload()`/`PackedScene` request.
- Files exist in the project and have a matching `.import` file generated.
- Importer type/preset is correct for the file (GLTF/GLB, image, audio); reimport after changing presets.
- Missing or stale `.import` metadata, broken UID references, or "resource not found" on `res://`.
- GLTF/GLB external buffers/textures resolved; `.blend` import requires Blender configured.
- Texture import: VRAM Compressed vs Lossless, mipmaps, sRGB/linear, flags.
- Async/threaded load state (`ResourceLoader.load_threaded_*`), loading UI, error fallback, and retry behavior.
- Freeing of replaced resources/nodes (`queue_free`, dropping references so resources unload).

For generated/imported GLB assets, also check file size, `res://` path/casing, Import dock preset, Draco/Meshopt decode, scene scale, pivot/origin, AABB bounds, texture dimensions, material count, animation clip names (`AnimationPlayer`), and whether generated download URLs were saved before expiring.

## Audio Bus And Playback

Check:

- Audio streams exist at `res://` paths and imported as the expected `.ogg`/`.wav`/`.mp3`.
- On web export, playback is started from a user gesture before audio is allowed.
- Stream/import failures surface visibly instead of failing silently.
- SFX triggers are event-driven and not firing every frame.
- Ambience/music loops (`.ogg` loop flag / `AudioStreamPlayer`) stop on pause, restart, and scene teardown.
- Mute/volume state controls the correct audio **buses** (`AudioServer.set_bus_volume_db`, bus layout).
- Pause/`SceneTree.paused` and focus loss do not stack duplicate `AudioStreamPlayer` sources.
- Mobile/web unlock behavior is tested when those targets are in scope.

## Animation, Loop, And Physics

Check:

- Delta time used correctly in `_process(delta)` (render) vs `_physics_process(delta)` (fixed step), seconds units.
- Delta spikes/tab sleep handled (`Engine.physics_ticks_per_second`, `max_physics_steps_per_frame`).
- Physics runs on the fixed step, not tied to variable render delta.
- Physics engine selected and initialized (`physics/3d/physics_engine`: Godot Physics or Jolt).
- Bodies/colliders owned and freed by the right node (`CharacterBody3D`, `RigidBody3D`, `StaticBody3D`, `Area3D`, `CollisionShape3D`/`CollisionPolygon3D`).
- Physics step stable and not coupled to frame rate.
- `AnimationPlayer`/`AnimationTree` advancing and clip/state transitions firing.
- Multiple competing main loops or duplicate `_process` owners.
- State transitions that stop `_process`/`_physics_process` or restart timers.
- Collision shapes vs visual meshes (`CollisionShape3D` matches the `MeshInstance3D`).
- Collider scale, rotation, and offset match the visual expectation.
- High-speed tunneling and spawn overlap.
- `RigidBody3D.continuous_cd` enabled only for high-speed bodies that need it.
- `Area3D` sensors/triggers have connected signals (`body_entered`/`area_entered`) or explicit overlap checks.
- Kinematic moving platforms move through physics (`CharacterBody3D.move_and_slide` / animated `StaticBody3D`), not only visual transforms.
- Restart cleanup for entities, signals, timers, particles/effects, and physics bodies (`queue_free`, disconnect).
- Imported model `AnimationPlayer` exists, clips bound to the correct `Skeleton3D` root, retargeting (`SkeletonProfileHumanoid`) intentional, root motion intentional, and animations stopped/cleaned on restart.

## Input And Mobile Bugs

Check:

- InputMap actions defined; `Input`/`_input`/`_unhandled_input` reading the right events.
- Keyboard focus and `set_input_as_handled()` only where needed.
- Touch handled via `InputEventScreenTouch`/`InputEventScreenDrag` (or `emulate_touch_from_mouse`).
- On-screen controls (`TouchScreenButton` / `Control` virtual stick) capture and release correctly.
- Window stretch/content scale causing tiny controls or high GPU cost.
- Safe-area insets (`DisplayServer.get_display_safe_area()`).
- Orientation/resize after rotation updates layout and aspect.
- Desktop input still works after touch controls are added.
- UI controls emit game intents and do not directly duplicate simulation rules.

## Performance Profiling Order

Measure in the target rendering method and an export/run mode that matches user-facing conditions.

1. Establish scenario: window/viewport size, content scale, scene, gameplay state, camera view, mobile/desktop.
2. Baseline (Godot profiler + `Performance` singleton + `Engine.get_frames_per_second()`):
   - FPS/frame time (`TIME_FPS`, `TIME_PROCESS`, `TIME_PHYSICS_PROCESS`).
   - Draw calls (`RENDER_TOTAL_DRAW_CALLS_IN_FRAME`).
   - Primitives (`RENDER_TOTAL_PRIMITIVES_IN_FRAME`).
   - Object count (`OBJECT_COUNT`), node count (`OBJECT_NODE_COUNT`), orphan nodes (`OBJECT_ORPHAN_NODE_COUNT`).
   - Resources (`OBJECT_RESOURCE_COUNT`).
   - Video memory (`RENDER_VIDEO_MEM_USED`, `RENDER_TEXTURE_MEM_USED`, `RENDER_BUFFER_MEM_USED`).
   - Memory (`MEMORY_STATIC`, `MEMORY_STATIC_MAX`) and the visual profiler CPU/GPU per-pass timings.
- Export size and large assets when relevant.
   - Imported model file sizes, animation clips, and texture dimensions when generated 3D assets were added.
   - Physics body count, collider count, sensors (`Area3D`), CCD-enabled bodies, active contacts/islands, and physics step cost when physics changed.
3. Classify bottleneck:
   - CPU: simulation, allocations/GC, pathfinding, physics, `AnimationTree`, UI/Control layout, script process.
   - GPU draw: draw calls, material switches, too many unique meshes (use the visual profiler CPU/GPU per-pass split).
   - GPU fragment: overdraw, post-processing/glow/SSAO/SSIL/SDFGI, high content scale, transparent particles.
   - GPU vertex: high primitive count, dense shadows, no mesh LOD.
   - Memory: textures/VRAM, render targets/`SubViewport`, undisposed resources, orphan nodes.
   - Storage/export: large dependencies or assets, uncompressed textures.
4. Apply one optimization.
5. Re-measure the same scenario.
6. Check visual/playability regression.

## Preferred Optimizations

- `MultiMeshInstance3D`/`MultiMesh` for repeated detail.
- Shared meshes/materials/textures (one `Resource`, many users).
- Object pools for effects, projectiles, pickups, and debris.
- Occlusion culling (`OccluderInstance3D`) and frustum/distance culling.
- Mesh LOD (import-time auto LOD) and `GeometryInstance3D.visibility_range_*` for background props and repeated world kits.
- Content-scale cap or adaptive quality (render scale, `Viewport.scaling_3d_scale`, FSR).
- Cheaper shadows: fewer casters, smaller atlas, fewer directional splits, static/baked alternatives.
- Limited post-processing: trim glow/SSAO/SSIL/SDFGI/volumetric fog; weigh MSAA vs TAA vs FSR cost.
- Texture atlases, VRAM compression, reuse, and mipmaps.
- Avoid per-frame allocations and unnecessary Control layout reflows.
- Reduce physics cost with simple collision shapes, sleeping bodies, fewer dynamic bodies, collision layers/masks, pooled bodies, and narrower `Area3D` sensors before removing important gameplay.
- Free meshes, materials, textures, viewports/render targets, and audio resources (`queue_free`, drop references).
- Use `godot-3d-generator` face limits, smart-low-poly, conversion, lower texture size/quality, or simpler imported variants before deleting important hero readability.

## Diagnostics Autoload Snippet

When possible, expose a diagnostic singleton (the scaffold ships the `Diagnostics` autoload with `Diagnostics.snapshot`):

```gdscript
# autoload/diagnostics.gd
extends Node

func snapshot() -> Dictionary:
    return {
        "fps": Engine.get_frames_per_second(),
        "frame_time_ms": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
        "draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
        "primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
        "objects": Performance.get_monitor(Performance.OBJECT_COUNT),
        "nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
        "orphan_nodes": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
        "video_mem": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
    }
```

Useful monitors include `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_TOTAL_PRIMITIVES_IN_FRAME`, `RENDER_VIDEO_MEM_USED`, `RENDER_TEXTURE_MEM_USED`, `OBJECT_NODE_COUNT`, and `OBJECT_ORPHAN_NODE_COUNT`.

For physics-heavy games, add:

```gdscript
"physics": {
    "engine": ProjectSettings.get_setting("physics/3d/physics_engine"),
    "tick_rate": Engine.physics_ticks_per_second,
    "active_objects": Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS),
    "collision_pairs": Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS),
    "islands": Performance.get_monitor(Performance.PHYSICS_3D_ISLAND_COUNT),
}
```

## Bug Report Format

```text
Issue:
Reproduction:
Expected:
Actual:
Root cause:
Fix:
Verification:
Residual risk:
```

## Common Mistakes

- Guessing without reproducing.
- Profiling the editor/debug run instead of a representative export/run for the target.
- Removing visual detail before checking content scale, post, shadows/GI, MultiMesh, LOD, or culling.
- Fixing symptoms in Control layout when camera/viewport/content-scale sizing is wrong.
- Adding touch controls without testing touch cancel/release and safe areas.
- Ignoring stdout/stderr `SCRIPT ERROR` lines because the viewport appears nonblank.
- Shipping an imported model without checking scale, pivot, collision shape, animation clips/retargeting, VRAM, or mobile cost.
