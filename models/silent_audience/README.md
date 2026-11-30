# Former Silent Audience character assets

The former crowd event was removed. Two character models remain live:
- `security_guard/`: the Escort anomaly (security guard).
- `suit_man/`: the Seated Guest anomaly.

Do not remove or exclude these two folders. The three unused character
folders `female/`, `guard/` and `old_man/` were archived in Git history
during the size optimization. Exact former versions, textures, rigs and
licenses are available at [77cdd21](https://github.com/TeKatz/casino-anomaly/tree/77cdd211faa9cc95bd25d74a72097cbda44a7e3c/models/silent_audience).
Restore an individual folder with `git restore --source=77cdd211faa9cc95bd25d74a72097cbda44a7e3c --worktree -- models/silent_audience/old_man`
if a future design needs it. Update the export exclusions and retired-path
guard before integrating a restored character. No live NPC asset was
downscaled, re-encoded or modified. Attribution and the source manifest
remain here for all five models.
