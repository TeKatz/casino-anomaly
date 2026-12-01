extends RefCounted
const State = preload("res://gameplay/sorting/state.gd")
## The main career is derived from durable work counters and owned equipment.
## No claim step, timer, extra reward ledger or fragile quest ID is needed.
const QUESTS := [
    {"id":"first_chips", "target":30, "route":"chips"},
    {"id":"pouch", "target":1, "route":"shop", "upgrade":"pouch"},
    {"id":"scoop", "target":1, "route":"shop", "upgrade":"scoop"},
    {"id":"packing_intro", "target":150, "route":"chips"},
    {"id":"first_rack", "target":1, "route":"pack"},
    {"id":"first_cards", "target":8, "route":"cards"},
    {"id":"first_shift", "target":1, "route":"shift"},
    {"id":"cart", "target":1, "route":"shop", "upgrade":"cart"},
    {"id":"sorter", "target":1, "route":"shop", "upgrade":"sorter"},
    {"id":"machine_work", "target":50, "route":"machine"},
    {"id":"quality_intro", "target":3, "route":"shift_number"},
    {"id":"quality_work", "target":10, "route":"quality"},
    {"id":"dice_station", "target":1, "route":"shop", "upgrade":"dice_station"},
    {"id":"dice_work", "target":12, "route":"dice"},
    {"id":"cash_station", "target":1, "route":"shop", "upgrade":"cash_station"},
    {"id":"cash_work", "target":15, "route":"cash"},
    {"id":"turbo", "target":1, "route":"shop", "upgrade":"turbo"},
    {"id":"gravity_feed", "target":1, "route":"shop", "upgrade":"gravity_feed"},
    {"id":"industrial_sorter", "target":1, "route":"shop", "upgrade":"industrial_sorter"},
    {"id":"director", "target":20000, "route":"chips"},
    {"id":"freight", "target":1, "route":"shop", "upgrade":"freight_cart"},
    {"id":"automation_master", "target":1, "route":"shop", "upgrade":"dual_channel"},
    {"id":"veteran", "target":50000, "route":"chips"},
    {"id":"quality_master", "target":5000, "route":"quality"},
    {"id":"collector_xl", "target":1, "route":"shop", "upgrade":"collector_max"},
    {"id":"machine_master", "target":25000, "route":"machine"},
    {"id":"freight_xl", "target":1, "route":"shop", "upgrade":"freight_cart_xl"},
    {"id":"collector_pro", "target":1, "route":"shop", "upgrade":"collector_pro"},
    {"id":"sorter_pro", "target":1, "route":"shop", "upgrade":"sorter_pro"},
    {"id":"executive", "target":100000, "route":"chips"},
    {"id":"chip_master", "target":150000, "route":"chips"},
    {"id":"legend", "target":250000, "route":"chips"}
]

static func progress(state, quest: Dictionary) -> int:
    if quest.has("upgrade"):
        return 1 if state.upgrades.has(quest["upgrade"]) else 0
    match str(quest["id"]):
        "first_chips", "packing_intro", "chip_master", "director", "veteran", "executive", "legend": return state.manual_total + state.machine_total
        "first_rack": return state.packed_total
        "first_cards": return state.cards_total
        "first_shift": return 1 if state.completed_shifts > 0 or (state.large_schedule_after != State.LEGACY_SCHEDULE and state.manual_total + state.machine_total >= 1000) else 0
        "machine_work", "machine_master": return state.machine_total
        "quality_intro": return state.content_tier()
        "quality_work", "quality_master": return state.career_quality
        "dice_work": return state.side_totals[0]
        "cash_work": return state.side_totals[1]
    return 0

static func current(state) -> int:
    for index in range(QUESTS.size()):
        if progress(state, QUESTS[index]) < int(QUESTS[index]["target"]):
            return index
    return QUESTS.size()

static func route(state, quest: Dictionary) -> String:
    var target := str(quest["route"])
    if target == "shop":
        var id := str(quest["upgrade"])
        var spec: Dictionary = State.UPGRADES[id]
        if not state.upgrade_milestone_met(id):
            return "shift" if state.is_complete() else "chips"
        var requirement := str(spec["requires"])
        if not requirement.is_empty() and not state.upgrades.has(requirement):
            if state.wallet < int(State.UPGRADES[requirement]["cost"]):
                return "chips"
            return "shop"
        if state.wallet < int(spec["cost"]):
            return "shift" if state.is_complete() else "chips"
    if target == "pack" and state.ready_racks() == 0:
        return "shift" if state.is_complete() else "chips"
    if state.is_complete() and target in ["chips", "quality", "machine"] and state.queued.is_empty():
        return "shift"
    if target == "shift_number":
        return "shift"
    return target

static func recommended_upgrade(state, quest: Dictionary) -> String:
    if not quest.has("upgrade"):
        return ""
    var id := str(quest["upgrade"])
    while true:
        var spec: Dictionary = State.UPGRADES[id]
        var requirement := str(spec["requires"])
        if requirement.is_empty() or state.upgrades.has(requirement):
            return id
        id = requirement
    return id
