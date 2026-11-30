# Four selected Sketchfab props

All four complete, original-resolution game-ready glTFs, textures, buffers
and attribution files are tracked under `models/tutorial_user/`.
The default CI importer now verifies those files without repeatedly
extracting or replacing them. The original source archives were redundant
with these installed assets and are recoverable without a new download.

Original archive snapshot:
[77cdd21](https://github.com/TeKatz/casino-anomaly/tree/77cdd211faa9cc95bd25d74a72097cbda44a7e3c/source_assets/tutorial_assets_drop).

Restore an archive when needed (does not alter any existing game-ready file):

```powershell
git restore --source=77cdd211faa9cc95bd25d74a72097cbda44a7e3c --worktree -- source_assets/tutorial_assets_drop/wall_light.zip
```

The other original names are `vintage_gramophone.zip`, `books_with_magnifier.zip`
and `desk_bell.zip`. Restored archives are ignored by Git. To intentionally
re-extract all four original archives, restore all four and run
`py -3.12 tools/import_tutorial_sketchfab.py --reimport`. This replaces the
installed source files while preserving corresponding Godot import sidecars.
Review the diff before committing any changes.

The author, license and source URL remain in `catalog.json`, individual
model license files and `ASSET_CREDITS.md`. The Books with Magnifier
adapted asset remains CC BY-SA 4.0; the other three are CC BY 4.0.
No texture resolution, mesh data or image encoding was modified in this cleanup.
