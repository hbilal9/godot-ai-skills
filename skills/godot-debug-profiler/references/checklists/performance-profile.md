# Performance Profile Checklist

- Record target device, rendering method (Forward+ / Mobile / Compatibility), viewport size, content scale, and run/export mode.
- Measure FPS and frame time after warmup (`Engine.get_frames_per_second()`, `TIME_PROCESS`, `TIME_PHYSICS_PROCESS`).
- Capture `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_TOTAL_PRIMITIVES_IN_FRAME`, object/node/resource counts, and orphan nodes (`OBJECT_ORPHAN_NODE_COUNT`).
- Count visible objects and animated objects (`AnimationPlayer`/`AnimationTree`).
- Identify expensive materials, custom `ShaderMaterial`, shadows, reflections (`ReflectionProbe`), GI (`SDFGI`/`VoxelGI`/`LightmapGI`), and post-processing passes via the visual profiler CPU/GPU per-pass split.
- Check texture dimensions, VRAM compression, mipmaps, anisotropy, and unused assets (`RENDER_VIDEO_MEM_USED`, `RENDER_TEXTURE_MEM_USED`).
- Check mesh reuse, `MultiMesh` opportunities, mesh LOD/`visibility_range`, occlusion culling, and node churn in the update loop.
- Check allocation/GC pressure from per-frame allocations and Control layout reflows.
- Check resource and node freeing during scene changes (`queue_free`, orphan node count).
- Compare export size before and after major dependencies/assets.
- Re-measure after each optimization.
