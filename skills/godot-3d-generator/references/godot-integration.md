# Godot Integration

Use this after `godot-3d-generator` generates or post-processes a model.

## Preferred Outputs

- Godot runtime: GLB/PBR model first (native GLTF/GLB import).
- Animation/game-engine interchange: FBX when needed (Godot imports it via FBX2glTF / built-in), then import carefully.
- Static asset exchange: GLTF/GLB.
- 3D print only: STL or 3MF, not for textured game runtime.
- Apple AR: USDZ.

## Import Pattern

Godot imports `.glb`/`.gltf`/`.fbx`/`.blend` natively. Drop the file under the project (e.g. `res://assets/models/asset/model.glb`) and Godot's Import dock generates an imported scene. Two ways to consume it:

- Instance the imported scene in the editor (drag into a scene tree), or
- Load it at runtime:

```gdscript
var scene: PackedScene = load("res://assets/models/asset/model.glb")
var instance := scene.instantiate()
add_child(instance)
```

Import dock presets (set per-file, then Reimport):

- Import As: choose `Scene` for full models, `Mesh` when you only need geometry.
- Generate Tangents, Generate LODs (mesh LOD), Create Shadow Meshes — enable for hero assets.
- Root Type / Root Name — set when you want a specific node class at the imported root.
- Materials → Storage: keep materials embedded, or extract to `.tres` for editing as `StandardMaterial3D`/`ORMMaterial3D`.
- Skins / Animations: enable "Import" for rigged GLBs; set the AnimationPlayer storage and looping per clip in the Import dock's animation sub-resources.

For animation, the imported scene contains an `AnimationPlayer` (and a `Skeleton3D` for rigged meshes):

```gdscript
var anim: AnimationPlayer = instance.get_node("AnimationPlayer")
anim.play("walk")

# For blending/state machines, drive it through an AnimationTree:
# AnimationTree.anim_player -> the imported AnimationPlayer,
# tree_root -> AnimationNodeStateMachine / AnimationNodeBlendTree.
```

Animation intake notes:

- A batched retarget returns ONE GLB whose clips are named `NlaTrack`, `NlaTrack.001`, … in request order. The names carry no meaning: map clips to presets by index against the order you requested. In the Import dock's animation sub-resources (or after instancing) rename the clips to your own names (`walk`, `idle`, …), then select by your own names from the `AnimationPlayer`.
- After import, log the clip list and track counts: iterate `AnimationPlayer.get_animation_list()` and `Animation.get_track_count()` per clip. A healthy humanoid clip drives many tracks; clips with only a handful of tracks mean the upstream auto-rig was degenerate — fix the rig, not the runtime.
- Do NOT strip or neutralize twist-bone tracks (`UpperarmTwist`, `ForearmTwist`, …) on v1.0 rigs: Tripo skins most of the limb mesh to the twist bones, and their baked values differ greatly from the GLB rest pose — removing the tracks collapses the limbs into the torso. Tripo's slightly open, palm-forward hands are the preset house style, not corruption.
- Never retarget with `animate_in_place=true` (it corrupts the bake — mirrored limbs, exploded skinning). Convert to in-place after import instead, and do it precisely:
  - Touch ONLY the top root bone's position track (the root bone's `position` 3D track). Tripo clips bake position tracks on EVERY bone with values that differ from the imported rest transforms; filtering Hip/Pelvis or pattern-matching broadly collapses the skeleton into a hunch.
  - Zero the HORIZONTAL components only — keep Y. Vertical root motion IS the animation for jumps (and the bob in gaits); deleting the whole track turns a jump into grounded hand-waving.

Operate on the imported `AnimationPlayer` clip's root position track (run once on the imported resource, e.g. in an `@tool` script or an import post-process script). Pin X and Z to their first-frame value, leave Y untouched:

```gdscript
func strip_horizontal_root_motion(player: AnimationPlayer, root_bone: String) -> void:
    for clip_name in player.get_animation_list():
        var anim := player.get_animation(clip_name)
        for t in anim.get_track_count():
            if anim.track_get_type(t) != Animation.TYPE_POSITION_3D:
                continue
            # Match ONLY the root bone's position track (e.g. "Skeleton3D:Root").
            if not String(anim.track_get_path(t)).ends_with(":" + root_bone):
                continue
            var key_count := anim.track_get_key_count(t)
            if key_count == 0:
                continue
            var first: Vector3 = anim.position_track_get_key(t, 0)
            for k in key_count:
                var v: Vector3 = anim.position_track_get_key(t, k)
                # keep Y (jump height / gait bob), pin X and Z to frame 0
                anim.track_set_key_value(t, k, Vector3(first.x, v.y, first.z))
```

Gameplay code then drives locomotion (`CharacterBody3D.move_and_slide`) while the clip animates in place.

FBX intake specifics (v1.0 humanoid retargets):

- Godot imports FBX via FBX2glTF (it prompts to install once) or the built-in FBX importer; the FBX is converted to an imported scene the same way GLB is. Use ONE FBX per animation (the pipeline does this automatically) and play that file's single imported clip as exported. The variant order of duplicate takes differs per file — the first/sole clip is always the correct one.
- Tripo's FBX exports each take twice under different node-path prefixes (`Armature.001|walk_…` and `Armature|Armature.001|walk_…`). Keep the variant with the SHALLOWER path (fewer `|` segments); the deep variant's tracks bind incorrectly. In Godot, prefer the imported clip whose track paths are shallower; rename/keep that one and drop the duplicate in the Import dock.
- Clips carry real names (`walk_normal_m_remap`, `idle_251105_remap`) — select by keyword (slash arrives as an attack/swing name), not by index.
- Play the clips otherwise untouched. Every post-import "fix" beyond the single root-position strip has been tested and makes things worse.
- FBX import can yield darker materials than GLB PBR depending on the source. For final art parity, convert FBX→GLB offline (Blender import/export or FBX2glTF) — the corrected animation survives conversion — or rebuild materials as `StandardMaterial3D`/`ORMMaterial3D` after import.
- Tripo preset retargeting only works on `spec=tripo` rigs. A `spec=mixamo` rig is for external animation pipelines (Mixamo clips, custom libraries) — retarget those in a DCC tool, or use Godot's animation retargeting (`Skeleton3D` + `SkeletonProfileHumanoid` bone maps in the Import dock) to remap an external clip onto the imported skeleton; expect to supply bone-name mappings and check bind-pose orientation when skeleton conventions differ.

## Skeleton Retargeting In Godot

When clips and mesh come from different skeleton conventions, use Godot's import-time retargeting:

- In the Import dock, set the model's BoneMap and assign `SkeletonProfileHumanoid` (or a custom `SkeletonProfile`) so bones map to a common profile.
- Retarget options (Remove Tracks / Overwrite Axis / Use External, plus Rest Fixer / Pose / Keep Global Rest) reconcile rest poses and silhouette differences.
- A correctly mapped `Skeleton3D` lets a clip authored for one humanoid drive another without manual track surgery.

## Asset Intake Checklist

Inspect before shipping:

- File size.
- Triangle count (`Mesh.get_faces()` / RenderingServer mesh info, or the Import dock mesh summary).
- Mesh count (number of `MeshInstance3D` nodes in the imported scene).
- Material count (`StandardMaterial3D`/`ORMMaterial3D` instances).
- Texture count and texture dimensions (imported textures; prefer VRAM-compressed with mipmaps).
- PBR material behavior under the game's `WorldEnvironment` lighting rig.
- Scale in meters and `auto_size` assumptions (Godot is 1 unit = 1 meter).
- Pivot/origin and bounds (`AABB` via `MeshInstance3D.get_aabb()`).
- Collision proxy separate from the detailed mesh (a `CollisionShape3D` on a `StaticBody3D`/`CharacterBody3D`, not the visual mesh).
- Animation clip names, durations, root motion, and in-place behavior (`AnimationPlayer`).
- Mobile memory/performance impact.

## Game Asset Strategy

- Use `godot-3d-generator` for hero assets, characters, creatures, bosses, buildings, weapons, signature props, and complex pickups.
- Use procedural Godot kits for high-volume repeated detail such as bolts, windows, track plates, rails, debris, markers, and background silhouettes (`MultiMeshInstance3D`/`MultiMesh` for instancing).
- Use `godot-image-generator` for concept art, texture references, decals, logos, UI icons, and backdrop images.
- Combine: image-generator concept -> 3D-generator model -> Godot import -> procedural set dressing -> visual scorecard.

## Performance Discipline

- Use `face_limit`, `smart_low_poly`, conversion, or low-poly postprocess for browser/mobile budgets.
- Prefer one high-fidelity hero asset plus instanced/procedural supporting detail over many unique heavy models. Use `MultiMeshInstance3D` for repeated geometry and enable import-time mesh LOD (`Generate LODs`) plus `GeometryInstance3D.visibility_range_*` for distance fade.
- Keep textures VRAM-compressed (import dock) with mipmaps and reasonable sizes.
- Reuse resources. Share `Mesh` and material resources across instances instead of duplicating; `duplicate()` only when an instance needs unique material params.
- Free loaded assets when leaving scenes (`queue_free()`); avoid leaking instanced `PackedScene` nodes.
- Run performance diagnostics after importing via the `Performance` singleton and `Engine.get_frames_per_second()`: draw calls (`Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME`), primitives (`Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME`), video memory (`Performance.RENDER_VIDEO_MEM_USED`), object/node counts, and file sizes. The scaffold's `Diagnostics` autoload (`Diagnostics.snapshot`) wraps these.

## Common Fixes

- Model too large/small: normalize bounds in a wrapper `Node3D` (scale the parent), or set scale in the Import dock.
- Wrong orientation: set a wrapper rotation, fix the import root rotation, or use Tripo image `orientation=align_image` for image inputs.
- Animations move out of place: keep exported root motion intact, then strip only the horizontal root-position components on the imported `AnimationPlayer` clip as shown above. Do not retarget with `animate_in_place=true`.
- Too expensive: lower `face_limit`, use `smart_low_poly`, reduce texture quality/size, enable mesh LOD, or convert with a face limit.
- Materials too dark/bright: check the `WorldEnvironment.Environment` tonemap mode (Linear/Reinhard/Filmic/ACES/AgX) and exposure, color space, ambient/reflected light, and the import's albedo color space (sRGB vs linear).
- Collision too complex: build primitive proxies in Godot (`CollisionShape3D` with `BoxShape3D`/`CapsuleShape3D`/`ConvexPolygonShape3D`, or a generated trimesh `StaticBody3D` only for static world geometry) and keep the Tripo mesh visual-only.

## Final Evidence

Report:

- 3D generator task IDs.
- Downloaded asset paths (under `assets/models/...`, read as `res://assets/...`).
- Model version and generation options.
- Post-process tasks: texture, rig, animation, conversion.
- Godot import files/scenes changed.
- Performance diagnostics before/after import (draw calls, primitives, video memory, FPS).
- Screenshot evidence in active gameplay (viewport).
