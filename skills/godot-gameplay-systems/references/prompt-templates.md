# Godot Gameplay Systems Prompt Templates

Reusable prompt templates packaged with this skill. Use only templates relevant to the current request, and adapt placeholders to the game/project context.

---

# Gameplay System Prompt

Use `godot-gameplay-systems` to add or modify this gameplay system:

System:
- Player-facing behavior:
- Entities affected:
- State changes:
- Collision/physics needs:
- Audio/visual/HUD feedback:
- Edge cases:

Constraints:
- Preserve existing controls and camera unless the task asks to change them.
- Keep update order deterministic across `_process` and `_physics_process`.
- Use simple custom collision unless the mechanics justify Godot Physics / Jolt.
- Add debug controls only when they speed tuning.
- Verify through import/parse, a local windowed run (`godot --path .`), `SCRIPT ERROR`/`ERROR:` check, screenshot, nonblank-viewport check, and an interaction test.
