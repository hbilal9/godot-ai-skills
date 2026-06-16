# Procedural Model Quality Checklist

- The model has a recognizable silhouette from the gameplay camera.
- Primary forms read clearly before material or post-processing detail.
- Secondary detail supports the asset role: panels, trims, ridges, tubes, fins, sockets, decals, or emissive accents.
- Tertiary detail is visible at intended camera distance and does not create noise.
- Materials have purposeful contrast in roughness, metalness, color, emissive, or texture.
- Bevels, curves, and subdivision counts improve silhouette or highlight behavior.
- Repeated props use shared meshes/materials, `MultiMeshInstance3D` instancing, or pools when practical.
- Visual mesh and gameplay collision/proxy (`CollisionShape3D`) are intentionally separated when needed.
- The factory returns named nodes/meshes (or a `PackedScene`) and keeps ownership/lifetime clear.
- Performance singleton diagnostics are checked when primitives, materials, textures, or draw calls increase.
- Mobile screenshot still shows the asset as more than a primitive placeholder.
