# Mobile Input Checklist

- Set the export orientation and a content-scale/stretch mode for multiple resolutions (`window/stretch/*`).
- Handle touch via `InputEventScreenTouch`/`InputEventScreenDrag` (or `emulate_touch_from_mouse`) only where needed.
- Use InputMap actions so desktop and touch share intents.
- Keep controls reachable with thumbs and away from safe-area edges (`DisplayServer.get_display_safe_area()`).
- Avoid tiny text or buttons below practical touch size.
- Verify portrait and landscape if both are supported.
- Check high-DPI viewport scaling and cap render scale (`Viewport.scaling_3d_scale` / FSR) if performance suffers.
- Prevent system/window gestures from stealing gameplay input.
- Test virtual joystick/button release paths (`TouchScreenButton` / `Control` stick) when the touch leaves the control.
- Verify with a mobile run/export or `inspect_godot_viewport.py --mobile` and real hardware when available.
