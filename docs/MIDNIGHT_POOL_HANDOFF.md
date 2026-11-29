# Midnight Pool — frozen prototype handoff

Status: paused after the November 2026 model benchmark. The Hotel Wing is the
active development priority. Do not expand or visually redesign the pool until
that work is complete and the area is explicitly resumed.

## Access and source of truth

- Public entry is disabled in `gameplay/scene_loader.gd` via
  `POOL_PUBLIC_ACCESS`. The reserved west-gallery entrance is marked under
  construction; even a profile with a Hotel Wing completion cannot enter.
- Developer access: in the Grand Entrance Hall press **G**, select
  **TEST MIDNIGHT POOL**. No unlock is required; completion writes are disabled
  for test visits (including a direct editor launch while frozen).
- Retain the intended future unlock: one completed Hotel Wing run. Existing
  hotel completion statistics are preserved; never fabricate old completions.
- `gameplay/midnight_pool/room.tscn` is the editable authored source of truth.
  `main.tscn` holds the player and the correctly aligned room instance.
- The one-time generator and inference-rewrite helper were removed from the
  active tree. Their exact original sources remain in commit
  [56655ef](https://github.com/TeKatz/casino-anomaly/tree/56655efb604e302c55fcc2172e34599b49587f98/tools/pool_build).
  Do not regenerate over hand-edited scenery.

## Manual acceptance notes (29 November 2026)

Preserve the premium Art Deco visual language and the current lighting layout.
The in-game impression was very positive, especially the lighting placement.
The following issues are explicitly **not** fixed by the freeze:

| Priority | Observed / identified | Acceptance when resumed |
|---|---|---|
| P1 | Numerous z-fighting surfaces | Systematic coplanar surface audit; no visible flicker during a full walk, from close and oblique angles. |
| P1 | Misplaced and wrongly scaled models | Review reception, corridors, showers, pool and lounge; props rest on intended supports, no floating, clipping or oversized objects; collision matches visuals. |
| P1 | No readable level/loop indicator in game | Show correct 01–12 progress and verdict throughout the loop; test under both languages. Existing Label3D text passing headless QA is not visual proof. |
| P2 | Fade to black and respawn loop | Agree on an appropriate transition; test normal, anomaly, incorrect decision, final completion, restart and lobby return. |
| P2 | Incomplete profile/archive integration | Integrate the area-local Empty Basin definition into level-aware discovery and statistics, without allowing it in Casino Hall or awarding progress for developer visits. |
| P2 | Mosaics and water shader issues from static audit | Check encoded normal maps, null/default uniforms, unused surface_alpha, stone/plaster ripple maps and correct anomaly restoration visually. |
| P2 | Render complexity | Profile actual Forward+ frame times and draw calls; baseline 2,309 declared nodes, 1,880 mesh instances and 71 lights (2 with shadows). Optimize selectively while preserving the approved lighting. |
| P2 | Full run, controls and settings coverage incomplete | Exercise 12 decisions, wrong-choice reset, actual button interaction, pause/restart, developer overrides, unlock and persistent profile isolation. |

The initial room offset and missing SceneLoader integration were fixed before
this freeze. The prototype is not a released or accepted main area.

## Test and capture tooling

The single `tests/midnight_pool_qa.gd` remains in the cross-platform
`entrance-blockout` catalog. It checks architecture, basic collision, water
anomaly and round reset, then the frozen door, actual developer transition,
profile isolation and lobby return. There is no separate duplicate test suite.
Headless tests do not verify GPU rendering or full manual playability.

Optional screenshots (real Forward+ renderer, no `--headless`):

```text
Godot --path . --script res://tools/capture_midnight_pool.gd
```

Ten fixed review viewpoints are saved to `user://midnight_pool_review`.
The capture script uses the real anomaly handler; no personal path, generated
screenshots or temporary scene-generation scripts are required. This is a
manual visual aid, not automated visual acceptance.

## Shared resources

The 34 import sidecars changed during the benchmark were restored byte-for-byte
from its parent commit `34c1393`. Original textures and models, pool geometry,
materials, lighting and shaders are otherwise untouched. Godot can regenerate
local import data when the editor is opened; inspect any new import-sidecar
diff before committing it. Recheck the accepted visuals after reimport.

## Resume sequence

Finish and accept Hotel Wing first. Then address geometry and model placement,
loop/UI and profile integration, shader corrections, and measured performance.
Use the retained capture tool and regression suite; add a full-run test before
enabling public access. Keep the existing lighting as a visual baseline.
