# Agent Instructions

This repo contains Codex/Claude Code workflow assets for **Godot 4.6 (GDScript)** game development.

## Default Technical Stack

- Prefer GDScript, Godot scenes (`.tscn`), and node-based composition. Build small games in code when it keeps the structure inspectable; author `.tscn`/`.tres` resources as the game grows.
- Target the **Forward+** renderer for desktop; switch to **Mobile** or **Compatibility** when the target hardware or a Web export needs it.
- Use simple custom (distance/overlap) collision for arcade triggers and prototype-scale interactions.
- Use Godot's physics for serious simulation: `CharacterBody3D` (`move_and_slide`), `RigidBody3D` (`continuous_cd` for high-speed contacts), `StaticBody3D`, `Area3D` sensors, and `CollisionShape3D` proxies. Choose the **Jolt** physics engine for stacks, ramps, many contacts, or high-speed collisions; the built-in Godot Physics is fine for lighter scenes.
- Load `godot-gameplay-systems/references/physics-engine-selection.md` before adding or changing physics-heavy gameplay.
- Use `@export` tuning vars and a small debug overlay (or the EditorInspector) for live iteration.
- Use the `Performance` singleton and the in-editor profiler / visual profiler for frame diagnostics when performance is in scope.
- Import 3D assets via Godot's native glTF/GLB pipeline (FBX via import); drive animation with `AnimationPlayer`/`AnimationTree` and retarget with bone maps.

## Game Quality Bar

- For broad requests to build, upgrade, polish, or finish a Godot game, route through `godot-game-director` first. The user should not have to name every specialist skill.
- Public Godot skills are consolidated around the director plus specialist systems: gameplay, AAA graphics, UI, debug/profile, QA/release, 3D generation, image generation, and audio generation.
- In Claude-style skill runners, do not assume a director skill can literally invoke other skills. The director must attempt to load sibling public `SKILL.md` files first, report a skill-loading ledger, and use the bundled phase OS only for files that cannot be loaded.
- For broad/premium director work, the director must load each phase's required `references/*.md` files at phase entry and report a reference ledger. A phase is not done if its required references were skipped.
- Premium/AAA/showcase claims must include the filled visual scorecard from `godot-aaa-graphics-builder/references/visual-scorecard.md`, including average score and automatic failures remaining. Do not substitute an improvised rubric.
- When shell tools are available, run `skills/godot-game-director/scripts/audit_reference_report.py --premium <report.md>` against the final evidence report before claiming premium, AAA, showcase, complete, release-ready, or "less basic" success.
- Build a playable loop first. A static scene is not done.
- Do not stop at first playable slice when the user asked for premium, AAA, polished, complete, release-ready, or showcase quality.
- Keep scene setup, loop, input, systems, entities, UI, assets, and debug tools separated once the prototype grows beyond a single simple script.
- Tune movement, camera, collisions, feedback, and HUD through short playtest loops.
- For physics-heavy games, report engine choice (Jolt vs Godot Physics), `physics_ticks_per_second` / fixed `_physics_process` timestep, collider strategy, sensors, CCD use, body/collider counts, and restart cleanup evidence.
- Avoid decorative-only UI, generic purple gradients, particle clutter, and unchecked post-processing/glow.
- Keep mobile input, content scale, and resize behavior in the first implementation path, not as a final afterthought.
- Use screenshot-based art-direction critique when visual priorities are unclear.
- Use `godot-aaa-graphics-builder` when the viewport still looks basic across multiple visual surfaces. Do not split that broad graphics problem into isolated small polish tasks.
- Use focused UI passes for HUDs, menus, text fit, icon controls, and safe-area layout instead of treating interface craft as generic polish.
- Use focused procedural-model passes for scratch-built assets, prop kits, material variation, `MultiMesh` instancing, mesh LOD, and draw-call-aware detail.
- For premium/AAA/showcase/high-fidelity/less-basic work with characters, vehicles, ships, weapons, buildings, signature props, skies, textures, decals, logos, icons, GUI art, SFX, ambience, or voice, load `godot-3d-generator`, `godot-image-generator`, and/or `godot-audio-generator` before deciding generated assets are unnecessary.
- Run the director credential probe before claiming 3D/image/audio generation credentials are unavailable. A missing key is not a valid blocker unless the SET/MISSING probe output is reported.
- Report an external asset sourcing ledger for premium graphics work: procedural / godot-image-generator / godot-3d-generator / hybrid per high-value surface, plus task IDs/output paths or real blocker evidence.
- For premium hero surfaces, procedural-only is not a valid final answer unless credential probe output or attempted generation shows a real blocker.
- Use `godot-3d-generator` for high-value external AI-generated 3D assets, auto-rigging, animation, texture, conversion, and GLB/FBX game asset workflows.
- Use `godot-image-generator` before `godot-3d-generator` when 2D concept/reference images, T-pose/A-pose character sheets, texture references, decals, logos, icons, skies, backgrounds, or GUI art would improve the result.
- Use `godot-audio-generator` for game SFX, ambience loops, UI sounds, announcer/dialogue, voice conversion, and audio cleanup.
- Treat generic stat-card HUDs, box obstacles, and skyline boxes as prototype placeholders unless the user explicitly wants that style.
- Require active-play screenshot scoring for premium/AAA claims. A build is not premium if the visual scorecard has any category below 2.

## Verification Bar

For meaningful Godot changes, gather evidence before claiming success:

- `godot --headless --path <project> --import` with no script/parse errors
- a local in-engine run (`godot --path <project>`)
- output-log scan for `SCRIPT ERROR` / `ERROR:`
- viewport screenshot
- nonblank viewport pixel check
- at least one desktop and one mobile viewport
- interaction check for the main control path
- performance snapshot (`Performance` singleton: draw calls, primitives, video memory, FPS) when render cost, asset counts, shaders, or post-processing changed
- UI text-fit, overlap, safe-area, and touch-target evidence when interface layout changed
- renderer diagnostics when procedural model fidelity, material count, or repeated props changed
- external asset sourcing ledger when premium graphics include high-value 3D or 2D asset categories
- credential probe output plus real external asset outputs or blocker evidence for premium asset-category claims
- visual scorecard before/after when the user asks for premium, AAA, showcase, or "less basic" graphics

Use the scaffold's QA harness via `skills/godot-qa-release/scripts/inspect_godot_viewport.py` (which drives `tools/qa_capture.gd`), or run it directly: `godot --path <project> -- --qa --out "$PWD/artifacts/qa" --warmup 60` (add `--mobile`).
