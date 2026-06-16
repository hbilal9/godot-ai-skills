# Scene Debugging Checklist

- Reproduce the issue locally before editing (`godot --path .`).
- Read the first `SCRIPT ERROR` / `ERROR:` line in stdout/stderr and the in-editor/remote debugger before changing code.
- Confirm the main loop runs once and continues (`_process`/`_physics_process` not disabled or paused).
- Confirm a `current_scene` is set and the expected `Camera3D` is `current`.
- Check viewport size, window size, and content scale/stretch (`window/stretch/*`, device behavior).
- Check camera position, target, aspect, projection, near plane, and far plane.
- Check the scene contains visible objects in front of the camera (`visible`, transform, scale).
- Check lights, material `cull_mode`, `transparency`, `depth_draw`, `shading_mode`, and `WorldEnvironment`/tonemap.
- Check `res://` paths, `.import` metadata, reimport state, async load ordering, and missing-resource errors.
- Check `_process` vs `_physics_process` delta units and fixed-step physics ordering.
- Check collision layers/masks/shape scale if gameplay appears broken.
- Verify the fix with a viewport screenshot, viewport-pixel sample, and interaction.
