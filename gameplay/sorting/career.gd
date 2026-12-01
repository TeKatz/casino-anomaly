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
    {"id":"first_shift", "target":1, "route":"shift"},
    {"id":"cart", "target":1, "route":"shop", "upgrade":"cart"},
    {"id":"sorter", "target":1, "route":"shop", "upgrade":"sorter"},
    {"id":"machine_work", "target":50, "route":"machine"},
    {"id":"quality_intro", "target":3, "route":"shift_number"},
    {"id":"quality_work", "target":10, "route":"quality"},
    {"id":"turbo", "target":1, "route":"shop", "upgrade":"turbo"},
    {"id":"gravity_feed", "target":1, "route":"shop", "upgrade":"gravity_feed"},
    {"id":"industrial_sorter", "target":1, "route":"shop", "upgrade":"industrial_sorter"},
    {"id":"director", "target":20000, "route":"chips"},
    {"id":"freight", "target":1, "route":"shop", "upgrade":"freight_cart"},
    {"id":"automation_master", "target":1, "route":"shop", "upgrade":"dual_channel"},
    {"id":"veteran", "target":50000, "route":"chips"},
    {"id":"quality_master", "target":3000, "route":"quality"},
    {"id":"collector_xl", "target":1, "route":"shop", "upgrade":"collector_max"},
    {"id":"machine_master", "target":18000, "route":"machine"},
    {"id":"freight_xl", "target":1, "route":"shop", "upgrade":"freight_cart_xl"},
    {"id":"collector_pro", "target":1, "route":"shop", "upgrade":"collector_pro"},
    {"id":"sorter_pro", "target":1, "route":"shop", "upgrade":"sorter_pro"},
    {"id":"executive", "target":100000, "route":"chips"},
    {"id":"chip_master", "target":150000, "route":"chips"},
    {"id":"legend", "target":250000, "route":"chips"},
    {"id":"selective_master", "target":1, "route":"shop", "upgrade":"selective_collector"},
    {"id":"prewash_master", "target":1, "route":"shop", "upgrade":"prewash_module"},
    {"id":"dispatch_master", "target":1, "route":"shop", "upgrade":"dispatch_line"},
    {"id":"archive_curator", "target":6, "route":"chips"},
    {"id":"audit_master", "target":1, "route":"shop", "upgrade":"audit_module"},
    {"id":"reclaim_master", "target":1, "route":"shop", "upgrade":"reclaim_module"},
    {"id":"crate_master", "target":5000, "route":"pack"},
    {"id":"signature_master", "target":1, "route":"shop", "upgrade":"showroom_finish"},
    {"id":"archive_complete", "target":12, "route":"chips"},
    {"id":"production_master", "target":1, "route":"shop", "upgrade":"production_profile"},
    {"id":"heritage_master", "target":1, "route":"shop", "upgrade":"heritage_finish"},
    {"id":"legacy_master", "target":2000000, "route":"chips"}
]

static func progress(state, quest: Dictionary) -> int:
    if quest.has("upgrade"):
        return 1 if state.upgrades.has(quest["upgrade"]) else 0
    match str(quest["id"]):
        "first_chips", "packing_intro", "chip_master", "director", "veteran", "executive", "legend": return state.manual_total + state.machine_total
        "legacy_master": return state.manual_total + state.machine_total
        "archive_curator", "archive_complete": return state.archive.size()
        "crate_master", "first_rack": return state.packed_total
        "first_shift": return 1 if state.completed_shifts > 0 or (state.large_schedule_after != State.LEGACY_SCHEDULE and state.manual_total + state.machine_total >= 1000) else 0
        "machine_work", "machine_master": return state.machine_total
        "quality_intro": return state.content_tier()
        "quality_work", "quality_master": return state.career_quality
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
            if state.manual_total + state.machine_total >= state.unlock_work(id) and not state.upgrade_mastery_met(id):
                match str(spec.get("mastery", "")):
                    "quality": return "quality"
                    "pack": return "pack"
                    "machine": return "machine"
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
