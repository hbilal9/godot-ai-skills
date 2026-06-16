# Godot Game UI Prompt Templates

Reusable prompt templates packaged with this skill. Use only templates relevant to the current request, and adapt placeholders to the game/project context.

---

# Premium HUD/UI Pass Prompt

Use `godot-game-ui-designer` to make this Godot game's HUD and in-game UI feel premium, readable, and genre-specific.

Context to gather:
- Current viewport screenshots at desktop and mobile sizes.
- Game genre, core verb, target mood, and player decisions the HUD must support.
- Current HUD/menu scenes and scripts (`CanvasLayer` + `Control` tree), game state sources, InputMap actions, and touch controls.

Design goals:
- Keep the playable game as the first screen.
- Make survival/status/objective information readable during motion.
- Use stable dimensions (Container nodes, `custom_minimum_size`, fixed-width numbers) for counters, buttons, meters, and labels.
- Use icons (`TextureRect`/`TextureButton`) where they reduce clutter, with labels where meaning is ambiguous.
- Match the game's world materials, color, typography, and feedback language via `Theme` / `StyleBox` resources.

Constraints:
- Do not add marketing-page hero sections or explanatory feature copy.
- Do not nest panels inside panels for decoration.
- Do not let UI cover critical gameplay at desktop or mobile sizes.
- Avoid text overflow, clipped controls, layout shift, and generic dashboard styling.

Verification:
- Run the project locally (`godot --path .`).
- Capture desktop and mobile viewport screenshots (`inspect_godot_viewport.py --project . --out artifacts/qa [--mobile]`).
- Check stdout/stderr for `SCRIPT ERROR` / `ERROR:` lines.
- Verify text fit, no overlap, no clipped controls, and at least one UI state change from real input.

---

# Responsive Game Menu Pass Prompt

Use `godot-game-ui-designer` to design or improve this Godot game's pause, start, settings, win, lose, or restart menus.

Menu states needed:
- 

Target devices/orientations:
- 

Requirements:
- Menus must feel like part of the game, not a website overlay.
- Modal menus may pause or dim gameplay (`get_tree().paused = true`, menu node `process_mode = PROCESS_MODE_WHEN_PAUSED`), but should not look like marketing cards.
- Buttons need clear hover, pressed, focus, disabled, and touch states via per-state theme `StyleBox`, plus `focus_mode` and `focus_neighbor_*` for keyboard/gamepad traversal.
- Settings must use appropriate controls: `CheckButton` toggles, `HSlider` sliders, segmented buttons, icon buttons, and `OptionButton` menus.
- Layout must respect safe-area insets (`DisplayServer.get_display_safe_area()`) and remain usable on mobile.

Implementation notes:
- Prefer authored `.tscn` scenes with Container layout and theme resources over drawing UI in `_draw` or in 3D unless diegetic placement is required.
- Keep UI state driven by the game state model / `Diagnostics`, connected via signals.
- Keep dimensions stable so labels and counters do not shift layout.

Verification:
- Test every menu state.
- Capture desktop and mobile viewport screenshots.
- Check keyboard/gamepad and touch paths when both are supported.
- Confirm no text overflow, overlap, clipping, or unreachable controls.
