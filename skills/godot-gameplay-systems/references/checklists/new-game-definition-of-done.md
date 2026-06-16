# New Game Definition Of Done

- The project opens in Godot 4.6 and imports cleanly (`godot --headless --import`).
- `godot --path .` starts a local windowed run.
- An export preset is configured and `godot --headless --export-release` completes (Web/HTML5 preset for browser parity when in scope).
- The first screen is the game, not a title/landing scene.
- The player can interact within 5 seconds.
- There is a clear objective, score, timer, health, level target, or fail condition.
- Keyboard/mouse InputMap actions work on desktop.
- Touch or pointer input works if mobile is in scope.
- The `Camera3D` frames the playable area at desktop and mobile window sizes.
- HUD text (`Control` under a `CanvasLayer`) is readable and does not cover critical gameplay.
- Godot stdout/stderr has no blocking `SCRIPT ERROR` / `ERROR:` lines.
- A screenshot proves the viewport rendered.
- A viewport-pixel check proves the viewport is not blank.
- Final report names controls, verification evidence, and remaining risks.
