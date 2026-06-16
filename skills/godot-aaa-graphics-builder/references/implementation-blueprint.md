# AAA Graphics Implementation Blueprint

Use this when a Godot game reads as basic even after it is playable. The goal is a production graphics architecture that can be iterated, scored, profiled, and reused.

## Recommended Ownership

```text
scripts/assets/material_library.gd
scripts/assets/procedural_textures.gd
scripts/assets/decal_shapes.gd
scripts/assets/model_diagnostics.gd
scripts/assets/imported_asset_registry.gd
scripts/assets/model_factories/hero_factory.gd
scripts/assets/model_factories/obstacle_factory.gd
scripts/assets/model_factories/reward_factory.gd
scripts/assets/model_factories/world_prop_kit.gd
scripts/systems/lighting_rig.gd
scripts/systems/render_pipeline.gd
scripts/systems/vfx_system.gd
scripts/systems/world_art_director.gd
scripts/systems/quality_diagnostics.gd
```

Keep these boundaries lightweight. In small projects, a single script can contain multiple factories, but the concepts must remain separate: materials, authored geometry, repeated props, effects, render settings, and diagnostics. Materials, meshes, and shaders that are reused across scenes belong in `.tres`/`.res` resources under `res://` so they can be shared, not duplicated per node.

## Hybrid AI Asset Pipeline

Choose the asset path per surface:

- Procedural Godot: repeated detail, simple props, rails, track parts, decals, collision proxies, VFX geometry, debug-friendly primitive meshes.
- `godot-image-generator`: concept sheets, T-pose/A-pose references, texture references, trim sheets, decals, icons, logos, skies, backgrounds, UI art.
- `godot-3d-generator`: hero/player, characters, creatures, vehicles, buildings, weapons, signature props, pickups, bosses, complex terrain modules.
- Hybrid: image-generator concept/reference -> 3D-generator image-to-model -> Godot GLB/GLTF import -> procedural collision/VFX/prop kit -> visual scorecard.

For premium/AAA/showcase/high-fidelity/less-basic games, do not decide `godot-3d-generator` or `godot-image-generator` is unnecessary before loading the relevant skill when the game includes characters, creatures, vehicles, ships, weapons, buildings, signature props, hero pickups, skies, textures, decals, logos, icons, or GUI art. Load first, run the credential probe, then document the tradeoff.

Use `godot-3d-generator` when generated model fidelity will materially improve the active screenshot. Do not use generated 3D for every repeated small prop; use `MultiMeshInstance3D`/procedural kits for volume.

For premium hero surfaces, procedural-only is not a valid final choice unless a real blocker is recorded: missing key from the credential probe, API/network/quota error after an attempted command, user requested no external assets, or offline-only constraint. Repeated low-value props can stay procedural.

Asset sourcing ledger:

```text
External asset sourcing:
- Credential probe output:
- Hero/player:
- Enemies/vehicles/weapons:
- Signature props/pickups:
- World/sky/background:
- Materials/textures/decals:
- Logos/icons/GUI art:
- Chosen sources per surface: procedural / godot-image-generator / godot-3d-generator / hybrid
- External assets generated: yes/no, task IDs/paths or allowed skip reason:
```

## Production Surfaces

A premium pass must touch every weak visible surface:

- Hero/player: authored silhouette, state feedback, decals/trim, readable front/up/side, collision proxy.
- Hazards/enemies: at least three distinct silhouettes with telegraphs and material cues.
- Rewards/interactables: at least two forms with collection states and motion/VFX hooks.
- World kit: foreground, playable lane/arena, midground, background/parallax, set dressing, scale cues.
- Materials/textures: shared PBR/stylized material library, procedural panel lines, noise, trim, wear, emissive masks.
- Lighting/render: tonemap/color management, exposure, shadows/contact, fog/depth, post-processing discipline.
- VFX/motion: event-driven bursts, trails, impact rings, speed lines, shield/boost states, pickup/fail feedback.
- UI/world cohesion: UI colors, icons, alerts, and meters echo gameplay materials and status colors.
- Diagnostics: Performance singleton counts, material/mesh/texture counts, screenshots, scorecard.

For imported generated 3D assets, also require downloaded/imported GLB/PBR output, import wrappers (or `PackedScene` scene instances) with scale/pivot/bounds, simple collision proxies via `CollisionShape3D`, `AnimationPlayer` clips when relevant, and triangle/material/texture/file-size diagnostics.

## Material Library

Create named material roles instead of one-off colors:

- `body_primary`: dominant player/world shell.
- `body_secondary`: panel contrast.
- `trim`: rails, bevel highlights, borders.
- `hazard`: danger surfaces, damage cues, warning stripes.
- `reward`: collectible surfaces with readable value.
- `glass`: cockpit, shield, lens, visor.
- `emissive_signal`: authored glow strips, status lights, beacon cores.
- `ground_contact`: dark matte surfaces and shadow receivers.
- `decal_dark` and `decal_light`: panel lines, scratches, numbers, icons.

Use `StandardMaterial3D` (or `ORMMaterial3D` when packing occlusion/roughness/metallic in one texture) for most surfaces. Use `StandardMaterial3D` clearcoat/refraction/transparency, or a `ShaderMaterial`, selectively for cockpit glass, clearcoat panels, iridescent shields, or premium hero details. Use `next_pass` to layer a second material (trim overlay, rim shell, decal coat) on a single mesh. Share materials across repeated meshes by saving them as `.tres` resources.

## Procedural Texture And Decal Kit

Use `NoiseTexture2D`, `GradientTexture1D`/`GradientTexture2D`, `Decal` nodes, or thin offset `MeshInstance3D` meshes for detail that would otherwise require external assets:

- Panel lines and access hatches.
- Trim sheets and edge bands.
- Window strips, city light grids, arena markings.
- Hazard stripes, arrows, target indicators, lane glyphs.
- Scratches, wear, noise, dirt, heat tint, scorch marks.
- UI/world icon motifs reused in HUD and diegetic markers.

Set texture filtering, mipmaps, repeat/wrap, color space (sRGB vs linear), and anisotropy intentionally in the Import dock (VRAM compression for shipped textures). Avoid unique full-size textures for tiny repeated marks; project them with `Decal` nodes instead.

Use `godot-image-generator` for high-value 2D source art: terrain/rock/asphalt/snow/moss texture references, sci-fi trim sheets, signs, hazard stripes, cockpit decals, sky/background plates, menu/loading art, faction logos, pickup icons, ability icons, and GUI glyphs. Use the resulting images either as actual 2D assets/decals or as image-to-3D inputs.

## Model Factories

Factories should return a grouped node plus metadata:

```gdscript
# Returns { root, collision, lod, bounds, diagnostics }
func build() -> Dictionary:
    var root := Node3D.new()
    # ... assemble named MeshInstance3D children ...
    return {
        "root": root,                       # Node3D
        "collision": collision_shape,       # CollisionShape3D / StaticBody3D, optional
        "bounds": aabb,                     # AABB, optional
        "diagnostics": {
            "meshes": mesh_count,
            "materials": material_count,
            "surfaces": surface_count,
            "triangles": triangle_count,    # optional
        },
    }
```

Use named child meshes for readable debugging in the Scene/Remote tree. Separate visual detail from collision proxies. Keep repeated detail in `MultiMeshInstance3D` where practical, and use import-time mesh LOD plus `GeometryInstance3D.visibility_range_*` for distance reduction.

For imported generated 3D models, create an `imported_asset_registry.gd` or loader wrapper that returns similar metadata: root scene instance, AABB bounds, collision proxy, `AnimationPlayer`/clips, and diagnostics. Never put 3D/image/audio generation API calls in game runtime scripts; generation happens offline via the provider tools and the GLB/texture lands under `res://assets/...`.

## World Art Director

Build the world as layers:

- Play layer: ground, lanes, rails, objective path, hazards, pickups.
- Near layer: speed props, signs, arches, barriers, debris, foreground occluders used carefully.
- Mid layer: buildings, cliffs, hangars, pillars, platforms, arena machinery.
- Far layer: skyline, terrain silhouettes, sky shader, clouds, fog cards, parallax planes.
- Motion layer: speed lines, `GPUParticles3D`, trail strips, dust, sparks, screen-space UI feedback.

Every layer should support gameplay readability. Do not obscure threats or the next decision. CSG nodes are fine for fast blockout, but bake or replace them with `MeshInstance3D`/`ArrayMesh` for the shipped world.

## Render Pipeline

Own render setup in one place, centered on `WorldEnvironment` + `Environment`:

- Choose the rendering method per target in `project.godot` (`renderer/rendering_method`): Forward+ for desktop, Mobile for phones/web, Compatibility for the widest reach.
- `Environment.tonemap_mode` (Linear/Reinhard/Filmic/ACES/AgX) and `tonemap_exposure` selected for the art direction; Godot works in linear space and applies sRGB on output.
- Cap resolution scaling for mobile/high-density displays via `Viewport` scaling (`scaling_3d_mode`/`scaling_3d_scale`) instead of rendering native 4K.
- Shadows enabled only for lights/objects that benefit from grounding; tune the directional shadow splits and the positional shadow atlas size.
- Post-processing is limited and measured: glow/bloom, SSAO, SSIL, SDFGI, volumetric fog, adjustments (brightness/contrast/saturation), or a custom `CompositorEffect` only when they improve authored forms.
- Window resize is handled by the project stretch settings (`window/stretch/*`) and `Control` anchors; update HUD theme/scale and camera framing on resize.

## VFX System

Effects should be event-driven, pooled, and readable, built on `GPUParticles3D` (or `CPUParticles3D` on Compatibility/low-end) with a `ParticleProcessMaterial`:

- Pickup: ring contraction, shard burst, score trail, brief HUD echo.
- Hit/fail: impact flash, debris, camera impulse, temporary slow/hit pause.
- Boost/speed: engine trail, lane streaks, FOV ease, audio pitch.
- Near miss/combo: side spark, line snap, badge pulse.
- Shield/invulnerable: refractive shell, rim pulse, material swap.

Avoid permanent particle clutter. Effects must clarify state. Use `GPUParticlesCollision*` nodes only where collision-aware particles add readable value. Pool emitters and reuse process materials/meshes instead of instancing fresh particle systems per event.

## Diagnostics

Expose or log (via the `Diagnostics` autoload and the `Performance` singleton):

- `Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_TOTAL_PRIMITIVES_IN_FRAME`, `RENDER_VIDEO_MEM_USED`, and `Engine.get_frames_per_second()`.
- Scene `MeshInstance3D` count, `MultiMeshInstance3D` instance count, unique materials/meshes/textures.
- Approximate visible prop counts by layer.
- Screenshot paths and visual scorecard.
- Performance notes after post-processing, shadows, GI, or many repeated props.

## Godot Game Budgets

Budgets vary by game and device, but start with explicit targets:

- Keep draw calls low through `MultiMeshInstance3D` instancing and shared materials.
- Prefer many small details through instanced meshes over many unique mesh/material pairs.
- Cap viewport resolution scaling before removing all visual detail.
- Use mesh LOD and `visibility_range_*` distance culling for background props.
- Measure with the Performance singleton after every major graphics pass.

## Implementation Order

1. Score active screenshots and identify the weakest three categories.
2. Add material and diagnostic foundations.
3. Decide which weak surfaces need procedural, `godot-image-generator`, `godot-3d-generator`, or hybrid treatment.
4. Build/import hero/player and one complete obstacle/reward family.
5. Add world prop kit and layered composition.
6. Add lighting/render polish.
7. Add event-driven VFX.
8. Re-score desktop/mobile active screenshots.
9. Optimize measured bottlenecks.
