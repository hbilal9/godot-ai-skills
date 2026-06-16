# Godot Debug/Profile Prompt Templates

Reusable prompt templates packaged with this skill. Use only templates relevant to the current request, and adapt placeholders to the game/project context.

---

# Mobile Input Prompt

Use `godot-debug-profiler` for mobile render/input bugs, or `godot-game-ui-designer` when the main issue is touch-control/HUD layout.

Target devices:
- 

Current issue:
- 

Requirements:
- Use `InputEventScreenTouch`/`InputEventScreenDrag` (or InputMap touch actions) that do not fight window/system gestures.
- Keep HUD and controls inside safe areas (`DisplayServer.get_display_safe_area()`).
- Verify portrait and landscape if both are supported.
- Check viewport sizing, content scale/stretch (`window/stretch/*`), hit target sizes, and virtual controls (`TouchScreenButton` / `Control` stick).
- Use a mobile run/export or `inspect_godot_viewport.py --mobile` and, when available, a real device smoke test.

---

# Performance Pass Prompt

Use `godot-debug-profiler` to profile and improve this game.

Target device or budget:
- FPS/frame-time target:
- Target viewport / content scale:
- Rendering method (Forward+ / Mobile / Compatibility):
- Known bottleneck:

Measure:
- frame time (`TIME_PROCESS`, `TIME_PHYSICS_PROCESS`)
- draw calls (`RENDER_TOTAL_DRAW_CALLS_IN_FRAME`)
- primitives, object/node/orphan-node counts
- texture dimensions, formats, and VRAM (`RENDER_VIDEO_MEM_USED`, `RENDER_TEXTURE_MEM_USED`)
- shader/post-processing cost (visual profiler CPU/GPU per-pass)
- export size
- memory and resource/node freeing during state transitions

Implement only changes justified by measurements, then rerun the same checks.

---

# Scene Debug Prompt

Use `godot-debug-profiler` to diagnose this Godot issue:

Symptom:
- Blank viewport, black frame, frozen frame, bad resize/content scale, asset import failure, bad animation timing, collision issue, or mobile input problem:

Recent changes:
- 

Expected behavior:
- 

Debugging requirements:
- Reproduce locally (`godot --path .`).
- Inspect stdout/stderr `SCRIPT ERROR` / `ERROR:` lines and the in-editor/remote debugger.
- Check viewport/window size, camera `current`/aspect/near-far planes, lights, material visibility, `WorldEnvironment`, `res://` asset paths, import/reimport state, async loading, and main loop ownership.
- Make the smallest fix that addresses the root cause.
- Verify with a viewport screenshot and viewport-pixel sample (`inspect_godot_viewport.py`).
