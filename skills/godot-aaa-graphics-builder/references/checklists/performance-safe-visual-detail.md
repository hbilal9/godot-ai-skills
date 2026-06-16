# Performance-Safe Visual Detail Checklist

- Baseline Performance singleton info is captured when increasing fidelity.
- Draw calls, primitives, meshes, materials, textures, video memory, and frame time are reviewed after changes.
- Repeated details use `MultiMeshInstance3D` instancing, shared resources, atlases, or generated texture reuse where practical.
- High subdivision counts are limited to silhouette-critical forms.
- Shadows are scoped by light count, shadow atlas/map size, casters/receivers, and camera distance.
- Post-processing (glow, SSAO, SSIL, SDFGI, volumetric fog) is justified by gameplay readability or strong art direction.
- Viewport resolution scaling or adaptive quality is considered for mobile.
- Generated resources have a reuse/lifetime strategy and are not duplicated per node.
- The worst-case gameplay scene, not only idle view, is inspected.
- Visual detail remains readable at mobile resolution without excessive GPU cost.
