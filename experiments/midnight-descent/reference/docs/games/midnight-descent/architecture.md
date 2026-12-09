# Midnight Descent — architecture and verification

The independently editable Godot 4.5.1 project is in `games/midnight-descent/`. The native host launches its Windows x64 export as a separate process. Casino balances are not passed into the game. `run_model.gd` owns combat, hazards, room progression, rewards and deterministic route generation. Presentation layers must not change hitboxes, outcomes or saved RNG. Local Godot user data stores persistent ranks, unlocks, discoveries and records independently of the casino save.

Preserve stable character, relic, room and progression IDs. Run-local rewards and purchases must not leak across floors or persist as permanent unlocks. Oracle reveals future columns without unlocking routes; Threshold Magus offers are once per boss, accessible before the gate, and reset per floor. The model enforces purchase eligibility and boss gates, not just the UI. See [gameplay](gameplay.md) for mechanics and the [Oracle/Magus implementation record](https://github.com/TeKatz/blackjack-casino/blob/cf2e7fd2eab90d60b26eec4b2f724f96494783c4/docs/midnight-descent-oracle-threshold-magus.md) for detailed prices and historical tuning.

## Build and verification

Use the pinned shared Godot toolchain and `tools/build_midnight_descent.ps1`. See [Godot maintenance](../../development/godot-maintenance.md). Retain the single Windows executable/PCK package, original license notices and bundled fonts with OFL notices. Godot editor import serialization is required for the pinned engine's intermittent font-import crash.

Headless model and scene smoke tests cover deterministic combat, routes, collision, bosses, services, save IDs, the actual menu and geometry. Windows gameplay, display/DPI, shadow and visual/audio review remain separate. Use the current Full HD and QHD targets; no assumption of final manual approval.

See [art and UI](art-and-ui.md), [historical record index](../../history/index.md).
