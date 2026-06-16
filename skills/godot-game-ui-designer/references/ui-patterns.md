# Game UI Patterns

Use this when designing HUDs, menus, overlays, pause/fail/win states, touch controls, typography, responsive layout, and UI/world cohesion.

In Godot, game UI is a tree of `Control` nodes parented under a `CanvasLayer` so it renders on top of the 3D viewport and is unaffected by the game camera. Layout comes from anchors plus Container nodes (`HBoxContainer`, `VBoxContainer`, `MarginContainer`, `CenterContainer`, `AspectRatioContainer`, `GridContainer`, `PanelContainer`), and look comes from `Theme` / `StyleBox` resources rather than CSS. The scaffold HUD at `assets/godot-game/scripts/systems/hud.gd` is the concrete reference: a `CanvasLayer` with a top-left status cluster and an on-screen stick + dash button that appear on touch / small viewports, all driven by game state.

## UI Principles

- Build the game interface, not a web dashboard.
- Prioritize gameplay hierarchy: survival/status, objective/progress, immediate feedback, then flavor.
- Use meters (`ProgressBar`, `TextureProgressBar`), icons (`TextureRect`), reticles, badges, alert strips, cooldown rings (radial `TextureProgressBar`), inventory slots, minimaps (`SubViewport`), diegetic labels (`Label3D` / `Sprite3D`), and compact clusters before generic stat cards.
- Keep UI outside the play path and away from threats, pickups, the player, and the next decision.
- UI should reinforce the world art direction through `StyleBox` material cues, color roles, icon shapes, and motion language.
- Do not use visible text to explain obvious controls when an icon, affordance, or direct interaction can do the job.

## Required States

Inventory states before designing:

- Gameplay HUD.
- Pause/resume (`get_tree().paused` + a `Control.process_mode` of `PROCESS_MODE_WHEN_PAUSED` on the menu).
- Settings or audio/accessibility controls when useful.
- Fail/retry.
- Win/milestone/level complete when relevant.
- Loading/empty/error when async assets exist (`ResourceLoader.load_threaded_request`).
- Mobile/touch controls when target includes mobile.
- Debug/tuning UI gated separately from player UI.

Premium games should not have only one HUD state.

## HUD Composition

Use intentional zones, placed with anchor presets so they hold across viewport sizes:

- Top or top-left (`PRESET_TOP_LEFT`): objective, wave, distance, timer, route/progress.
- Top or top-right (`PRESET_TOP_RIGHT`): score, currency, combo, inventory, pause.
- Bottom left/right (`PRESET_BOTTOM_LEFT` / `PRESET_BOTTOM_RIGHT`): touch movement/action controls when needed.
- Center top or near player (`PRESET_CENTER_TOP`): short event banners, combo, warnings.
- Near-world labels: diegetic prompts via `Label3D`/`Sprite3D`, target markers, offscreen indicators projected with `Camera3D.unproject_position`.

Rules:

- Use fixed-width numeric containers for score, timer, ammo, speed, health, and best values: a `Label` with `custom_minimum_size`, a monospace font, or `HORIZONTAL_ALIGNMENT_RIGHT` inside a fixed panel so digit count does not move siblings.
- Use icons plus short labels for unfamiliar resources.
- Use meter fills (`ProgressBar` / `TextureProgressBar`) for quantities the player must read quickly.
- Use alert colors consistently: danger, reward, shield, boost, objective, disabled — defined once as `Theme` color roles.
- Animate state changes briefly via `Tween` or `AnimationPlayer`: count-up, meter fill, pulse, slide/fade, snap, ring cooldown.
- Do not stack multiple large banners over the play path.

## Menus And Overlays

Pause/fail/win overlays should support quick action:

- Primary action first: resume, retry, continue, next.
- Secondary actions: settings, quit, restart, level select.
- Avoid marketing-page hero layouts inside a game.
- Keep menu panels stable and readable across desktop/mobile using `CenterContainer` + `PanelContainer` + `VBoxContainer`.
- Use icon `Button`/`TextureButton` for pause, sound, restart, fullscreen, settings when familiar.
- Provide focus/hover/pressed/disabled states via theme `StyleBox` per state (`normal`, `hover`, `pressed`, `disabled`, `focus`) and set `focus_mode`/`focus_neighbor_*` so gamepad and keyboard can traverse the menu.
- Gate debug panels behind a dev flag (`OS.is_debug_build()`, a `--debug` arg, or `Diagnostics`), not in the player tree.

## Touch Controls

When mobile is in scope:

- Handle `InputEventScreenTouch` and `InputEventScreenDrag`, or use `TouchScreenButton` for action buttons and a `Control`-based virtual stick (as in the scaffold HUD).
- Ensure controls emit the same game intents as keyboard/gamepad — route through the same `InputController` / InputMap actions, do not branch the simulation.
- Handle touch release/cancel paths: `pressed`/`released` on the touch event, focus loss, `NOTIFICATION_APPLICATION_FOCUS_OUT`, and `get_viewport().size_changed` so a dragged stick resets when the finger leaves or the app backgrounds.
- Use safe-area insets from `DisplayServer.get_display_safe_area()`.
- Avoid controls overlapping HUD warnings or the play path.
- Keep touch targets at least roughly 44 dp where practical (scale by content scale factor).
- Separate adjacent controls enough to prevent accidental presses.
- Set `mouse_filter` correctly: `MOUSE_FILTER_IGNORE` on decorative overlays so they do not eat input, `MOUSE_FILTER_STOP` only on the actual interactive control region.

## Responsive Constraints

- Define stable dimensions with `custom_minimum_size`, Container nodes, anchor presets, fixed icon slots (`TextureRect` with `expand_mode`), and fixed-width numbers — the Godot equivalent of CSS variables / `clamp` / grid tracks.
- Configure project content scale once (`window/stretch/mode = canvas_items`, `window/stretch/aspect = expand`) so the whole UI scales with the window instead of scaling text per viewport width.
- Do not size fonts purely from viewport width; rely on content scale plus theme font sizes.
- Check desktop, laptop, tablet/narrow, and phone viewport sizes (and both orientations on mobile).
- Test longest likely values: high score, long labels, multi-digit timers, localized-ish text if relevant.
- No clipped text, overlapping controls, unreadably small labels, or layout shift from changing values.
- Menus must remain reachable without offscreen controls — keep them inside `MarginContainer` with safe-area-aware margins.

## Visual Style

- Match the genre: arcade racers need speed/status readability; fighters need health/round/impact hierarchy; exploration games need inventory/objective clarity.
- Prefer restrained panels with meaningful geometry, borders, ticks, glow accents, and material cues via `StyleBoxFlat` (border width, corner radius, shadow, expand margins) over nested cards.
- Use a limited status palette plus neutral surfaces, defined as `Theme` color roles.
- Avoid one-note purple/blue gradient UI unless it is strongly justified by the game world.
- Connect UI motifs to world decals, faction marks, vehicle panels, pickups, or hazards.

## 2D Asset Generation

Use `godot-image-generator` for 2D interface assets when hand-built `StyleBox`/icon-font work is not enough:

- Faction logos, team crests, title marks.
- Pickup, ability, weapon, inventory, achievement, and objective icons.
- Hazard signs, decals, lane glyphs, cockpit labels, item badges.
- Menu/loading/background plates, illustrated map panels, world-style UI textures.
- GUI material references: glass panels, metal frames, holographic strips, paper/parchment, tactical screens. Import as textures and apply via `TextureRect`, `NinePatchRect`, or a `StyleBoxTexture`.

Use `godot-3d-generator` only when the UI needs a 3D object: rotating character preview, vehicle garage, weapon inspect model, trophy, diorama, or diegetic 3D menu prop — rendered through a `SubViewport` + `SubViewportContainer` or placed as world geometry.

## State Wiring

- UI reads game state from a single source of truth — the game orchestrator, a state node, or the `Diagnostics` autoload (`Diagnostics.snapshot`).
- UI events dispatch game intents via signals or InputMap actions; they should not mutate unrelated simulation internals directly.
- UI should update on pause, restart, `get_viewport().size_changed`, mobile orientation change, mute, fail/win, score, health, boost, combo, inventory, and accessibility settings — connect to game signals rather than polling where practical.
- Avoid stale values after restart; re-bind or reset labels/meters when the game state resets.

## Verification

Capture evidence (the packaged `inspect_godot_viewport.py` wraps the scaffold's `tools/qa_capture.gd` harness to produce nonblank viewport screenshots and scrape `SCRIPT ERROR` / `ERROR:` lines):

- Gameplay HUD desktop viewport screenshot.
- Gameplay HUD mobile viewport screenshot when in scope (`inspect_godot_viewport.py ... --mobile`).
- Pause/fail/retry state screenshot if changed.
- Text-fit and overlap check with high values.
- Touch target and safe-area check when mobile is in scope.
- Interaction test for UI buttons and touch controls (real action change, not just visual).
- Stdout/stderr error check for `SCRIPT ERROR` / `ERROR:` after UI events.
- Generated 2D asset path and prompt when `godot-image-generator` was used.
- Imported 3D preview model path and render diagnostics when `godot-3d-generator` was used.

## Common Failures

- Generic dashboard/stat-card HUD.
- Nested cards and oversized decorative panels.
- UI covers threats, pickups, player, or next decision.
- Text explains obvious controls instead of designing affordances.
- Mobile safe areas ignored (`DisplayServer.get_display_safe_area()` not consulted).
- Touch controls look correct but do not emit intents.
- Values change width and shift layout during play.
- Decorative overlay left at `MOUSE_FILTER_STOP` and swallowing input.
- Debug UI ships as player UI.
