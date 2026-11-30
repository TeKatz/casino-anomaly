# Sorting — Content & Economy Update

## Progression
- 50 purchasable upgrades in transport, collection, automation, services, workspace and cosmetics.
- Basic sorter: shift 2, cart required, 2,500 CR, 20-chip queue, 1 chip/s. Commercial and industrial tiers unlock at shifts 4 and 7. Separate hopper/motor upgrade chains.
- Shift types range from 1,200 to 10,000 chips. Deliveries contain at most 1,200 active chips, including a smaller final delivery if necessary. Only the last delivery pays the shift bonus.
- Staff XP and career ranks are derived from lifetime work. Purchases also require their listed shift and prerequisite.
- Higher denominations unlock in shifts 5 and 8. Dirty/suspect chips appear from shift 3; damaged, counterfeit, foreign and collectible chips follow.

## Physical work
- The two floor intake crates and their colliders are removed; their 120 chips are redistributed to the source benches.
- Clean dirty chips; inspect suspect chips; return damaged/foreign chips. Counterfeits are automatically rejected during inspection.
- Pack complete 100-chip racks, excluding rejected chips. Card tasks expand to 52 cards from shift 3; complete sets can be packed.
- Dice and cash stations are unlocked by purchases from shifts 4 and 7. Their inventories are separate.
- Optional contracts, milestones, career display, visible machine modules and cosmetic lighting/trim.

## Persistence and tests
Schema 3 keeps historical prices paid, migrates v1/v2 saves, and tracks delivery number, inventories, rack/deck packaging and side jobs. Legacy purchases remain owned. Old manual/machine attribution was not recorded and is treated as manual on migration. Old in-progress shifts retain their old batch size.

The headless sorting QA now covers queue capacity, historical price migration, delivery transitions, packing, full-deck mapping, service/return rules, side-job inventory isolation, and physical tray removal. Final visual and balancing acceptance still requires in-engine playtesting. Large jobs are delivered in waves rather than allocating all 10,000 individual colliders simultaneously.
