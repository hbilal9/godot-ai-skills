# Responsive UI Fit Checklist

- Desktop, laptop, narrow, and mobile viewport sizes have been checked (and both orientations on mobile).
- Project content scale is configured (`window/stretch/mode = canvas_items`, `window/stretch/aspect = expand`) so UI scales with the window.
- Safe-area padding is applied for mobile edges and notches when controls sit near edges (`DisplayServer.get_display_safe_area()`).
- No text clips, overflows, overlaps, or becomes unreadably small (set `Label.autowrap_mode` / `clip_text` / `text_overrun_behavior` deliberately).
- Long labels wrap or compress intentionally without breaking button height.
- Controls keep stable hit targets and do not shift during score/time/state changes.
- Layout uses anchors + Container nodes (`HBox`/`VBox`/`Margin`/`Center`/`AspectRatio`/`Grid`) instead of hardcoded pixel positions where practical.
- Menu content remains reachable without hidden offscreen controls.
- Touch controls are large enough, separated enough, and do not steal input from the play surface (`mouse_filter` set correctly).
- Viewport resizing does not desynchronize HUD placement from gameplay framing (handle `get_viewport().size_changed`).
- Screenshots or `inspect_godot_viewport.py` artifacts prove fit at the tested sizes.
