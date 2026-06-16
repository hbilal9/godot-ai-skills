# Godot AAA Graphics Prompt Templates

Reusable prompt templates packaged with this skill. Use only templates relevant to the current request, and adapt placeholders to the game/project context.

---

# AAA Graphics Production Pass Prompt

Use `godot-aaa-graphics-builder` to upgrade this Godot game from basic prototype visuals to premium game graphics.

Current screenshot blockers:
- 

Target art direction:
- 

Required pass:
- Score current screenshots with `godot-aaa-graphics-builder/references/visual-scorecard.md`.
- Add or improve the graphics architecture from `references/implementation-blueprint.md`.
- Build material library, procedural texture/decal helpers, model factories, world prop kit, VFX system, lighting/render pipeline (`WorldEnvironment`), and diagnostics.
- Use `godot-3d-generator` for high-value hero/player, character, creature, vehicle, building, weapon, pickup, boss, rigging, animation, texture, or conversion needs when procedural code is not enough.
- Use `godot-image-generator` for 2D concepts, T-pose/A-pose references, texture references, decals, logos, icons, GUI art, skies, backgrounds, or image-to-3D inputs.
- Upgrade hero/player, obstacles/enemies, rewards/interactables, world kit, HUD cohesion, lighting, effects, and Performance singleton metrics.

Do not count as completion:
- Recolored boxes/cones/spheres.
- Glow, fog, or darkness hiding missing detail.
- One improved object while world/obstacles/UI remain placeholders.
- Idle/showroom screenshots only.
- Missing Performance singleton diagnostics after visual density changes.

Verification:
- Capture active gameplay desktop and mobile screenshots.
- Report visual score before/after.
- Report draw calls, primitives, video memory, meshes, textures, and material count when available.
- Run export, run the project, check stdout/stderr SCRIPT ERROR/ERROR lines, nonblank viewport pixels, interaction, and responsive checks.
- Continue until every scorecard category is at least 2, or report exactly why the target was not reached.

---

# Before/After Visual Critique Prompt

Use `godot-aaa-graphics-builder` to critique this Godot game's current screenshots with the visual scorecard and produce a prioritized graphics plan.

Evidence to gather:
- Desktop screenshot.
- Mobile screenshot.
- Optional before/after screenshots if a pass was already completed.
- Performance singleton diagnostics if available.
- Notes on the game genre, core verb, and target mood.

Critique dimensions:
- Gameplay readability.
- UI hierarchy and text fit.
- Procedural model silhouette and fidelity.
- Material, lighting, shadows, color, and contrast.
- Camera composition and motion clarity.
- Mobile framing and touch/control readability.
- Performance risk from proposed upgrades.

Output:
- Pass/fail on whether the game looks polished enough for the current milestone.
- Top five blockers ordered by player impact.
- Recommended next skill/phase: `godot-aaa-graphics-builder`, `godot-game-ui-designer`, `godot-debug-profiler`, or `godot-qa-release`.
- Concrete acceptance criteria for the next pass.

---

# Material, Lighting, and Render Quality Pass Prompt

Use `godot-aaa-graphics-builder` for scene-level render quality, material libraries, model materials, geometry factories, and visual scoring.

Current problem:
- 

Target look:
- 

Work areas:
- Rendering method choice, tone mapping, exposure, shadow settings, viewport scaling cap.
- Key/fill/rim/environment lighting and GI (`LightmapGI`/`VoxelGI`/SDFGI).
- Material roughness, metalness, emissive accents, vertex colors, generated textures (`NoiseTexture2D`/`GradientTexture`), and `Decal` nodes.
- Fog, sky/background, post-processing (glow, SSAO, SSIL, volumetric fog), and feedback effects only where they improve readability.
- Camera composition and gameplay-distance readability.

Constraints:
- Improve lighting and materials before adding heavy post-processing.
- Keep threats, pickups, player, and objective readable during motion.
- Avoid excessive bloom, low-contrast fog, and particle clutter.
- Re-measure the Performance singleton if visual complexity changes.

Verification:
- Capture desktop and mobile screenshots.
- Check stdout/stderr SCRIPT ERROR/ERROR lines and nonblank viewport pixels.
- Compare draw calls/primitives/textures before and after when practical.
- Play the core loop and confirm effects do not hide gameplay information.

---

# Procedural Hero Asset Pass Prompt

Use `godot-aaa-graphics-builder` to create or upgrade a high-fidelity scratch-built Godot hero asset.

Asset brief:
- Role:
- Silhouette:
- Scale:
- Camera distance:
- Style references:
- Performance budget:

Requirements:
- Build a reusable model factory that returns a named `Node3D` (or `PackedScene`).
- Establish a recognizable silhouette before adding small detail.
- Add secondary and tertiary detail through bevels, trims, panels, ridges, tubes, decals, emissive elements, and material contrast.
- Add visible subassemblies, not just a few primitive meshes: shell/body, core/cockpit, trims/rails, engines/emitters, decals/surface marks, and state feedback when relevant.
- Use shared meshes/materials (`.tres` resources) where possible.
- Use PBR-style `StandardMaterial3D`/`ORMMaterial3D`, shadows, tonemapping, and lighting intentionally.
- Keep collision or gameplay proxies (`CollisionShape3D`) simpler than the visual mesh.

Avoid:
- Placeholder stacks of primitive meshes.
- Detail visible only from a showroom camera.
- Excessive subdivision counts, unique materials, or draw calls without gameplay value.
- Glow-only upgrades that leave the silhouette primitive.

Verification:
- Run the project locally.
- Capture gameplay-camera screenshot and one inspection screenshot if useful.
- Report Performance singleton info before/after when available.
- Verify the asset reads clearly at desktop and mobile gameplay distances.

---

# Visual Polish Prompt

Use `godot-aaa-graphics-builder` to improve the game's visual clarity and identity.

Use focused prompts instead when the main problem is narrower:
- Use `godot-game-ui-designer/references/prompt-templates.md` for HUD/menu/interface quality prompts.
- Use the procedural hero asset or world prop kit sections in this file for scratch-built model fidelity inside the AAA graphics phase.
- Use the before/after visual critique section in this file when priorities are unclear.

Target feel:
- 

Constraints:
- Keep the game readable during motion.
- Avoid generic purple gradients, excessive bloom, particle clutter, and static showroom composition.
- Prefer purposeful lighting, color contrast, silhouettes, material variation, and procedural geometry that supports gameplay.
- Hand off substantial UI craft to `godot-game-ui-designer`; keep model/world/render construction under `godot-aaa-graphics-builder`.
- Keep performance visible while polishing.

Verification:
- Capture before/after screenshots where possible.
- Check desktop and mobile framing.
- Confirm the game remains interactive and no SCRIPT ERROR/ERROR lines were introduced.

---

# World Prop Detail Kit Pass Prompt

Use `godot-aaa-graphics-builder` to create a reusable procedural prop/detail kit for this Godot game's world.

World role:
- 

Kit requirements:
- Define 4-8 reusable prop factories (or `PackedScene` props) with shared materials.
- Include scale variants, color/material variants, and clear placement rules.
- Use `MultiMeshInstance3D` instancing or shared meshes/materials for repeated details.
- Add visual detail that supports navigation, danger, reward, or atmosphere.
- Keep the kit coherent with the existing game UI and world lighting.
- For city/runner worlds, include skyline modules with setbacks/window bands/roof details, foreground speed props, track hardware, signage/cables/supports, and distant parallax layers.

Performance constraints:
- Avoid unique material explosions.
- Keep repeated props instanced (`MultiMeshInstance3D`) or pooled when practical.
- Track draw calls, primitives, meshes, textures, video memory, and frame impact via the Performance singleton.

Verification:
- Capture before/after screenshots from gameplay camera.
- Check desktop and mobile readability.
- Report Performance singleton diagnostics.
- Confirm no SCRIPT ERROR/ERROR lines and no obvious collision/occlusion issues.
- If the world is still dominated by stretched boxes, continue the prop-kit pass.
