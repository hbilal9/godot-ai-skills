# Godot Game Scaffold

A self-contained Godot 4.6 (GDScript, latest stable 4.6.3) starter the `godot-*` skills build on. It is a
playable "collect the relays" arena: kinematic player with dash, bobbing relays,
follow camera, code-built HUD with touch controls, procedural pickup audio, a debug
tuning overlay, a Diagnostics autoload, and a headless QA capture harness.

The whole game is built in code (`scripts/game.gd`) so the structure is easy to read
and extend. `scenes/main.tscn` just attaches that script to a root `Node3D`.

## Run it

```bash
godot --path .                 # open + play (needs a display)
godot --editor --path .        # open in the editor
```

Controls: WASD / arrows to move, Space or Shift to dash. On touch / narrow windows an
on-screen stick and dash button appear. Press F3 for the tuning overlay.

## Verify it (QA)

```bash
# via the packaged wrapper (lives in the godot-qa-release skill):
python3 <godot-qa-release>/scripts/inspect_godot_viewport.py --project . --out artifacts/qa
python3 <godot-qa-release>/scripts/inspect_godot_viewport.py --project . --out artifacts/qa --mobile
```

Or drive the harness directly:

```bash
godot --path . -- --qa --out "$PWD/artifacts/qa" --warmup 60
```

The harness warms up, screenshots the viewport, runs a nonblank-pixel check, prints a
`__QA_REPORT__{...}__END_QA_REPORT__` JSON line, and exits 0 (pass) / 1 (blank). PNG
capture needs a real GPU/display; `--headless` uses a dummy renderer and cannot
capture pixels.

## Layout

```
project.godot          autoloads (Diagnostics, QaCapture), display, rendering
scenes/main.tscn       root scene -> scripts/game.gd
scripts/game.gd        orchestrator: builds environment, arena, entities, systems
scripts/core/          input_controller.gd
scripts/entities/      player.gd, pickup.gd
scripts/systems/       camera_rig.gd, collision_system.gd, hud.gd, audio_system.gd, debug_tools.gd
scripts/autoload/      diagnostics.gd
tools/qa_capture.gd    headless screenshot + nonblank analysis harness
```
