# Runtime performance (phases 1–2)

Runtime asset cache: bounded FIFO references (32 packed scenes, 128 entries per
geometry/bounds category, 16 weak GI validation entries). Live nodes own their
own transforms, materials and collision state. Cache-only references are
released when entering the main menu. The editor bypasses all shared
cache entries. Imported bounds are cached only for newly instantiated source
models, keyed by source path and variant; authored overrides remain measured.
Portal meshes and shapes are immutable after construction. The fixed dust mesh
and material may be shared; no generic mutable material deduplication is used.

The existing streaming diagnostic hotkey (Ctrl+F9) also logs
p99 frame time per sampling window, engine static/video memory, live nodes,
resources, orphan count and cache counters. Engine-reported static/video memory
is not OS process RSS or a complete GPU timing measurement. The sampling array
is bounded. Compare identical settings, driver and route before/after, including
many loops and a Backrooms return. Headless QA verifies correctness and cache
bounds, not real GPU FPS. No FPS gain is claimed without measurement.

The Windows export excludes QA scripts and raw asset-source ZIP archives;
imported assets, JSON catalogues, authored scenes, editor source files and
baked lighting remain in the project. No existing scene or import is rewritten.

## Phases 3–4: scene and rendering

Graphics settings use a per-type live node index, with removal on SceneTree
exit. Material sampler changes on newly attached meshes are batched, and
each shared material is updated once per pass. Lighting, environment and UI
deferred initialization are deliberately not reordered. The three streaming
phases, thresholds, choice labels, and GI/reflective prewarm contract stay
unchanged. Foliage only skips updates while a staged room is still behind
the opaque connector. The elapsed clock continues and transforms are
restored at prewarm. Menu collision generation is skipped for imported
model colliders, and existing collision layers are disabled before entry.
The menu still uses the actual artist-edited casino.

Structural box occluders and identical runtime-generated velvet stool
cushions share render resources. Every instance retains its individual node
and transform (including the stool anomaly); editor mode bypasses the cache.
This enables existing Forward+ automatic instancing without combining
anomaly targets or changing visibility granularity. Manual MultiMesh
replacement is not enabled without measured draw-call benefit and visual QA.

Run the asset inventory after restoring/extracting assets:
`python tools/audit_render_assets.py > render-asset-audit.json`.
The development workflow also uploads the JSON report. It reports source
triangles, mesh-node triangle counts, surfaces, materials, texture
dimensions/bytes, duplicate source hashes and relevant import settings.
No geometry or texture is resized or rewritten. Sampled existing glTF
sidecars already generate LODs and shadow meshes. Example source counts:
chess set 76,920 triangles (37 primitives), chandelier 01 26,860,
chandelier 02 21,514, monstera 9,310, sofa 2,728. These are not GPU frame
measurements. Review full extracted asset inventory and visual comparisons
before changing LOD or texture compression.

Optional developer-only GPU dust comparison: launch the game with
`-- --gpu-dust` after the usual executable/engine arguments. Existing
particle quality options apply to both backends. The default remains
12 CPU emitters with unchanged appearance and particle budget; headless
QA also uses CPU. Compare visually and measure on the target GPU before
considering a default backend switch. GPU particle motion is not
guaranteed identical to CPU simulation.

## Diagnosing repeatable streaming hitches

Press Ctrl+F9 shortly before walking through the suspected preload threshold.
Walk normally through the portal into the next hall (repeat once if possible),
then press Ctrl+F9 again. An on-screen recording badge remains visible
throughout capture; a temporary success or error notice confirms saving.
The shortcut is available in the active casino loop, not the menu/tutorial.
The console prints the full path to
`user://streaming_trace.json`. It is written after capture, not during it.
A genuine scene teardown also saves an active capture. Captures are bounded.

The trace associates wall-clock frame intervals and local X/Z positions with
synchronous spans for scene instantiation, duplicate-player disposal, portal
construction, environment preparation, SceneTree attachment, signs, deferred
models/furniture/lights/particles/GI/material batches/audio, GI prewarm,
reflection activation, anomaly application, retirement and handoff. A large
interval following a short synchronous span may be queued rendering/physics
or destruction work, not evidence that the last GDScript call was slow.
Do not interpret CPU monitors as GPU timings.

No thresholds or staging sequence were changed by this diagnostic. Avoid
moving an unverified hitch or enabling unsafe render-node worker threads
until its actual phase is known.

## Incremental casino attachment and retirement

The runtime still instantiates the authoritative gameplay/casino/main.tscn once per hall.
Its known authored sections are detached off-tree, then attached in small
batches (2.5 ms soft CPU budget, at most 12 subtree attachments per tick).
Owners are restored, room-level initialization is delayed until the complete
hierarchy exists, and Poly Haven population uses ordered jobs (2.5 ms,
at most four placements per tick). The next hall is not published as staged
until population completes. Immediate fallback drains the queue if the player
reaches the choice gate unusually early. The original source scene, its
editor-selectable nodes, geometry, choices and lighting remain authoritative.
Old sealed rooms are hidden, disabled and destroyed bottom-up after handoff
(2.5 ms / 96 nodes per tick); the adopted arrival connector is excluded.
Trace labels distinguish shell attachment, section splitting, chunk attachment,
population and disposal. Budgets are soft CPU limits, not GPU frame guarantees:
individual subtree operations and PackedScene.instantiate() are indivisible.

Duplicate-player disposal is deferred until the portal-preparation step; no second player enters the SceneTree. Instantiation itself is still atomic and must be measured independently.


## Lossless project and release footprint optimization

See [ASSET_FOOTPRINT.md](ASSET_FOOTPRINT.md). The Windows export keeps all
runtime resources, including dynamically selected anomalies, frozen dev-only
Midnight Pool and baked GI, with explicit development/source-only exclusions. Scene-attached editor scripts
remain included.
The build checks the actual standalone PCK directory and writes a JSON size
report. No texture resolution, compression preset, authored geometry,
lighting resolution or active material has been changed. Import-cache keys
skip only explicitly Godot-ignored documentation and raw-source folders.
