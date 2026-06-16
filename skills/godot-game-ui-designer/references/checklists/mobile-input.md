# Mobile Input Checklist

- Configure project content scale and a handheld orientation (`window/handheld/orientation`) for the target.
- Set `mouse_filter` so only the interactive control region captures input; decorative overlays use `MOUSE_FILTER_IGNORE`.
- Handle `InputEventScreenTouch` / `InputEventScreenDrag`, or use `TouchScreenButton` / a `Control` virtual stick (see the scaffold HUD).
- Keep controls reachable with thumbs and away from safe-area edges (`DisplayServer.get_display_safe_area()`).
- Avoid tiny text or buttons below practical touch size (roughly 44 dp after content scale).
- Verify portrait and landscape if both are supported.
- Check high-DPI / content scale factor and confirm UI does not blur or overflow; cap render scale if performance suffers.
- Prevent gestures from stealing gameplay input; route touch through the same InputMap actions as keyboard/gamepad.
- Test virtual joystick/button release paths when the pointer leaves the control or the app backgrounds (`NOTIFICATION_APPLICATION_FOCUS_OUT`, `size_changed`).
- Verify with `inspect_godot_viewport.py --mobile` emulation and on real hardware when available.
