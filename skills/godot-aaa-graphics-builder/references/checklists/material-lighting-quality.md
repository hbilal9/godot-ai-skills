# Material and Lighting Quality Checklist

- Rendering method, tone mapping, exposure, and shadow settings are intentional (`WorldEnvironment` + `Environment`, `renderer/rendering_method`).
- Key, fill, rim, ambient, and environment/GI lighting clarify depth and gameplay roles.
- Materials avoid flat default looks through roughness/metalness/emissive/vertex-color variation (`StandardMaterial3D`/`ORMMaterial3D`).
- Important objects have readable silhouettes against background, fog, and effects.
- Shadows help ground assets without obscuring navigation or collision boundaries.
- Fog, glow/bloom, particles, SSAO/SSIL/GI, and post-processing support readability instead of hiding it.
- Procedural textures or decals (`NoiseTexture2D`/`GradientTexture`/`Decal`) are scaled, stable, and not visually noisy during movement.
- Materials and meshes are reused as shared resources where possible and not duplicated per node.
- Desktop and mobile screenshots are checked after lighting/material changes.
- Performance singleton info or frame-time evidence is gathered when render cost changes.
