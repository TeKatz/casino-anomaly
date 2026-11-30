# Asset and export footprint — lossless optimization

Baseline commit: 77cdd211faa9cc95bd25d74a72097cbda44a7e3c. Tracked source bytes: 599,536,999.
Published Windows ZIP baseline: 578,691,492 bytes.
This pass removes 75,937,293 tracked bytes of redundant
tutorial ZIP archives and three retired crowd models (recoverable from the
baseline commit). The live escort/security guard and seated guest models
remain. Both the original non-runtime Oxygen Backrooms model packs and all
their source archives remain available for authoring; only their original
vol1/vol2 geometry and archives are excluded from export, while the actual
extracted wall/floor/ceiling textures and the live Backrooms remain exported.

## Quality contract

No source image changes, no resolution limits, no re-encoding, no changed
texture import presets, no reduced baked GI resolution or altered
lighting/geometry. No mesh merging, shader or anomaly behaviour changes.
Identical referenced texture paths are already shared by Godot; arbitrary
material merging risks leaking mutations between anomaly instances.

## Export and build

The preset continues to export all game resources with explicit exclusions
for source archives, documentation, tests, offline tools and unused
authoring geometry. Scene-attached editor scripts remain exported: the Casino
hall references editor/model_placement_preview.gd. The audit reads the real unencrypted standalone Godot
4.5 PCK directory (v2/v3). It validates required scene/resource entries
and remap destinations, including dynamically loaded anomaly definitions,
footstep/flood audio, active NPCs, Hotel music, HDRI and GI. It also checks
for excluded payloads and references from live code. The Windows build
fails before publication if the audit fails; report is attached alongside
export logs. Compare pack and ZIP bytes across builds rather than equating
source bytes to VRAM. Update exclusions deliberately when restoring assets.
The existing development ZIP/updater manifest format is unchanged.

## Recovery

Tutorial originals: see source_assets/tutorial_assets_drop/README.md.
Retired crowd models: see models/silent_audience/README.md. Never rewrite
Git history for this cleanup. Git clone/history storage will not immediately
shrink. The generated editor import cache is local and is not deleted.
Close Godot before pulling if you have unsaved model or scene changes.

## Next measured runtime optimization

Use the existing streaming trace and real GPU profiling on the same route
and settings before changing meshes, materials, LODs, or GPU compression.
Do not claim FPS/VRAM improvements from export-size changes alone.
