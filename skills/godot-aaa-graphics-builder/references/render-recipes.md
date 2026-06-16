# Render, Lighting, And VFX Recipes

Use this after authored forms exist. Rendering polish cannot compensate for missing models, props, or readable gameplay silhouettes.

## Renderer Setup

- Choose the rendering method in `project.godot` (`renderer/rendering_method`): Forward+ for desktop fidelity (SDFGI, SSIL, clustered lights), Mobile for phones and most web targets, Compatibility for the widest hardware reach (web parity uses the Web/HTML5 export preset).
- Godot renders in linear space and applies the output transform automatically; choose the look with `Environment.tonemap_mode`. ACES or AgX often works for cinematic stylized scenes; Linear/Reinhard can be better for bright arcade readability.
- Tune `Environment.tonemap_exposure` against active gameplay, not a static title view.
- Cap render cost on mobile/high-density displays with `Viewport.scaling_3d_mode`/`scaling_3d_scale` (render below native, upscale) instead of rendering native 4K; profile after.
- Window resize is handled by `window/stretch/*` project settings and `Control` anchors; update HUD theme scale and camera framing on resize.
- Use a transparent or explicit background (`Environment.background_mode`) only when composition requires it; otherwise use a sky.

## Camera Composition

- Keep the next decision visible. The `Camera3D` should show player, immediate threat/reward, and route.
- Add depth layers: foreground speed elements, playable midground, background scale cues.
- Use `Camera3D.fov` and camera distance to communicate speed without hiding hazards.
- Use camera shake sparingly and clamp intensity.
- Add camera impulses for hits/near misses/boosts, then ease back quickly (`Tween`).
- Check mobile framing separately; vertical and narrow layouts often need different offsets.

## Lighting Stack

Use a small readable stack:

- Key light: `DirectionalLight3D` defining form and direction.
- Fill light: keeps gameplay objects legible (second softer directional or ambient from the `Environment`).
- Rim/back light: separates player and hazards from background.
- Practical/emissive lights: `OmniLight3D`/`SpotLight3D` and emissive materials for authored beacons, engines, pickups, arena markers.
- Contact shadows or shadow blobs: ground important objects (small `Decal` or transparent plane).

Avoid many unmeasured dynamic shadow-casting lights. Prefer baked GI (`LightmapGI`) or `VoxelGI`/SDFGI for static worlds, light cards, or small unlit emissive decals for repeated signals. `ReflectionProbe` adds local reflections for glossy hero surfaces.

## Shadows And Contact

- Enable shadows for the `DirectionalLight3D` covering hero/player, major hazards, and large world anchors.
- Tune directional shadow splits (`directional_shadow_max_distance`, split distances) and the positional shadow atlas size (`rendering/lights_and_shadows/positional_shadow/atlas_size`) when profiling shows cost.
- Add cheap contact discs or transparent planes for pickups/hovering objects.
- Tune `shadow_bias`/`shadow_normal_bias` to avoid acne and peter-panning.
- Do not let shadows hide collision reads.

## Materials

- Prefer material contrast before post effects: matte vs glossy, metal vs plastic, transparent vs opaque, bright trim vs dark contact.
- Use `StandardMaterial3D`/`ORMMaterial3D` for most objects and clearcoat/refraction or a `ShaderMaterial` only where the premium feature is visible.
- Use emissive (with glow) or small emissive parts for signals instead of making entire objects glow.
- Use `next_pass` to layer trim/decal/rim materials on a single mesh without extra geometry.
- Match material roles across UI and world: danger, reward, shield, boost, objective.

## Fog, Background, And Depth

- Use `Environment` depth fog and `volumetric_fog` to reveal depth and mood, not to hide empty worlds.
- Layer background silhouettes at varied scales and heights.
- Add parallax or slow-moving far layers for motion-heavy games.
- Avoid single flat sky colors when the world needs scale; use a `Sky`/`PhysicalSkyMaterial`/`ProceduralSkyMaterial` gradient as support, not the whole art direction.
- Keep hazards/rewards readable against fog and background values.

## Post-Processing

Use post as a finishing pass, configured on the `Environment` (or a custom `CompositorEffect`):

- Glow/bloom: only authored emissive elements (tune glow HDR threshold), not all bright materials.
- SSAO/SSIL: contact darkening and bounced light where it grounds forms; measure the cost.
- Vignette/adjustments: subtle focus and color grade, never heavy darkness (use `adjustment_*` and an optional `Compositor`).
- Film grain/sharpen: low intensity; avoid compression-like artifacts.
- Chromatic aberration / custom screen effects: only brief event-driven impacts or very subtle style, via `CompositorEffect`/screen-reading shader.
- Motion blur/trails: prefer geometry trails or `GPUParticles3D` that preserve gameplay clarity.

Always compare screenshots with post enabled/disabled and profile the cost with the Performance singleton.

## Event-Driven VFX

Tie effects to state, built on `GPUParticles3D` (or `CPUParticles3D` on low-end/Compatibility):

- Boost: engine cones, trail ribbons, FOV ease, side streaks, audio pitch.
- Pickup: ring snap, shard particles, score line to HUD, short light pulse.
- Hit: impact ring, debris, damage flash, brief hit pause, camera impulse.
- Near miss/combo: edge spark, badge pulse, streak counter animation.
- Shield: shell mesh, rim pulse, absorbed impact ripple.
- Spawn/despawn: anticipation pulse, telegraph, dissolve or scale snap.

Pool emitters and reuse process materials/meshes. Permanent particle fields should be cheap and sparse. Use `GPUParticlesCollision*` only where collision-aware particles add readable value.

## Readability Checks

During active play, confirm:

- Player orientation is clear.
- Threats differ from rewards by both shape and material.
- Important pickups are visible before reaction time expires.
- UI feedback does not cover the play path.
- VFX clarifies state instead of obscuring collisions.
- Background contrast does not swallow dark objects.

## Performance Checks

After render changes, report from the Performance singleton:

- FPS/frame time (`Engine.get_frames_per_second()`, `Performance.TIME_PROCESS`/`TIME_FPS`).
- Draw calls (`RENDER_TOTAL_DRAW_CALLS_IN_FRAME`).
- Primitives/triangles (`RENDER_TOTAL_PRIMITIVES_IN_FRAME`).
- Video memory used (`RENDER_VIDEO_MEM_USED`), meshes, textures, and materials.
- Active post-processing passes (glow, SSAO, SSIL, SDFGI, volumetric fog, compositor effects).
- Shadow casters, shadow atlas size, and directional split settings.
- Viewport scaling factor and mobile notes.

If performance drops, reduce post/shadow/GI cost first, then cull/LOD/instance (`visibility_range_*`, `MultiMeshInstance3D`), then reduce asset density only where it is least visible.
