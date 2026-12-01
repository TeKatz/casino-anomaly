extends SceneTree

const State = preload("res://gameplay/sorting/state.gd")
const Career = preload("res://gameplay/sorting/career.gd")
const ChipLayout = preload("res://gameplay/sorting/chip_layout.gd")
const Motion = preload("res://gameplay/sorting/ui_motion.gd")
const SaveStore = preload("res://gameplay/sorting/save_store.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error("Sorting QA: " + reason)
    quit(1)

func _run() -> void:
    if not _verify_depth():
        _fail("Sorting depth specialization, archive or mastery regression")
        return
    var layout := ChipLayout.poses(1, 1, [3.1, 6.6, 10.1])
    if layout.size() != State.TOTAL or layout != ChipLayout.poses(1, 1, [3.1, 6.6, 10.1]) or layout == ChipLayout.poses(2, 1, [3.1, 6.6, 10.1]):
        _fail("Chip layout must be complete, stable on reload and vary by shift")
        return
    var spatial: Dictionary = {}
    for id in range(layout.size()):
        var pos: Vector3 = layout[id].origin
        if id >= 360 and (absf(pos.x) > 2.20 or pos.z < 1.62 or pos.z > 11.55 or absf(absf(pos.x) - 1.57) < 0.079):
            _fail("Floor chips overlap carpet edge or leave the work area: chip %d at %s" % [id, str(pos)])
            return
        if id < 360 and (absf(pos.x + 3.55) > 0.445 or absf(pos.z - float([3.1, 6.6, 10.1][floori(float(id) / 120.0)])) > 1.42):
            _fail("Table chip outside felt surface")
            return
        var cell := Vector3i(floori(pos.x / 0.14), floori(pos.y / 0.14), floori(pos.z / 0.14))
        for x in range(-1, 2):
            for z in range(-1, 2):
                var key := cell + Vector3i(x, 0, z)
                for other in spatial.get(key, []):
                    if pos.distance_to(other) < 0.134:
                        _fail("Chip bodies overlap")
                        return
        if not spatial.has(cell):
            spatial[cell] = []
        spatial[cell].append(pos)
    # Drive real tween channels deterministically even in a headless run.
    var fx := Control.new()
    root.add_child(fx)
    fx.set_meta("test_motion", true)
    fx.hide()
    Motion.fade(fx, true, 0.2)
    var fade_in: Tween = fx.get_meta("_sorting_motion_fade")
    fade_in.custom_step(0.07)
    if not fx.visible or fx.modulate.a <= 0.0 or fx.modulate.a >= 1.0:
        _fail("Sorting fade did not interpolate")
        return
    Motion.fade(fx, false, 0.2)
    var fade_out: Tween = fx.get_meta("_sorting_motion_fade")
    fade_out.custom_step(0.05)
    Motion.fade(fx, true, 0.2)
    var reopened: Tween = fx.get_meta("_sorting_motion_fade")
    reopened.custom_step(0.4)
    if fade_out.is_valid() or not fx.visible or not is_equal_approx(fx.modulate.a, 1.0):
        _fail("Interrupted fade hid the newly opened surface")
        return
    Motion.fade(fx, false, 0.2)
    var final_fade: Tween = fx.get_meta("_sorting_motion_fade")
    final_fade.custom_step(0.4)
    if fx.visible or not is_equal_approx(fx.modulate.a, 1.0):
        _fail("Fade-out did not settle to hidden")
        return
    var meter := ProgressBar.new()
    fx.add_child(meter)
    meter.set_meta("test_motion", true)
    Motion.range_to(meter, 100, 0, true)
    Motion.range_to(meter, 100, 80)
    var fill: Tween = meter.get_meta("_sorting_motion_range")
    fill.custom_step(0.08)
    if meter.value <= 0 or meter.value >= 80:
        _fail("Progress interpolation missing")
        return
    Motion.range_to(meter, 100, 25)
    var updated: Tween = meter.get_meta("_sorting_motion_range")
    updated.custom_step(0.4)
    if fill.is_valid() or meter.value != 25:
        _fail("Progress retargeting did not cancel old tween")
        return
    var credit := Label.new()
    fx.add_child(credit)
    credit.set_meta("test_motion", true)
    Motion.counter(credit, 10, true)
    Motion.counter(credit, 100)
    var count: Tween = credit.get_meta("_sorting_motion_counter")
    count.custom_step(0.5)
    if credit.text != "100 CR":
        _fail("Animated credit counter did not reach actual wallet")
        return
    fx.free()
    var trainee := State.new()
    if Career.current(trainee) != 0 or trainee.station_open("cards") or trainee.station_open("pack") or trainee.station_open("quality") or trainee.station_open("sorter") or trainee.upgrade_introduced("sorter") or trainee.upgrade_introduced("scoop"):
        _fail("Fresh career must expose only basic chip work")
        return
    for id in range(30):
        if not trainee.pick(id) or trainee.deposit(trainee.kind(id)).size() != 1:
            _fail("Career first assignment cannot be completed")
            return
    if Career.current(trainee) != 1 or trainee.wallet != 60 or not trainee.buy("pouch") or Career.current(trainee) != 2 or not trainee.upgrade_introduced("scoop"):
        _fail("Career equipment introduction order wrong")
        return
    for id in range(30, 150):
        trainee.pick(id)
        trainee.deposit(trainee.kind(id))
    if not trainee.buy("scoop") or Career.current(trainee) != 4 or not trainee.station_open("pack") or trainee.station_open("cards"):
        _fail("Packing unlock did not follow basic training")
        return
    for id in range(150, State.TOTAL):
        if trainee.kind(id) == 0:
            trainee.pick(id)
            trainee.deposit(0)
    if trainee.package_racks() != 1 or trainee.station_open("cards") or Career.current(trainee) != 5:
        _fail("First rack must lead directly to the next chip milestone")
        return
    var resumed := State.new()
    if not resumed.restore(JSON.parse_string(JSON.stringify(trainee.snapshot()))) or Career.current(resumed) != 5 or resumed.station_open("cards"):
        _fail("Career continuity after save/load failed")
        return
    var state := State.new()
    if state.kinds.size() != State.TOTAL or state.pick(-1) or state.pick(State.TOTAL) or not state.deposit(0).is_empty():
        _fail("Invalid inventory accepted")
        return
    var original: Array[int] = state.kinds.duplicate()
    for i in range(State.CAPACITY):
        if not state.pick(i):
            _fail("Hand capacity rejected valid chip")
            return
    if state.pick(0) or state.pick(State.CAPACITY) or state.held.size() != State.CAPACITY or not state.deposit(-1).is_empty():
        _fail("Capacity or duplicate protection failed")
        return
    var k := state.kind(0)
    var expected := state.matching(k)
    var moved := state.deposit(k)
    if moved.size() != expected or state.counts[k] != expected or state.held.size() != State.CAPACITY - expected:
        _fail("Mixed hand batch deposit failed")
        return
    for id in moved:
        if state.pick(id) or state.kind(id) != k:
            _fail("Deposited chip accepted twice or wrong value")
            return
    var returned := state.return_held()
    if returned.size() != State.CAPACITY - expected or not state.held.is_empty():
        _fail("Return held chips failed")
        return
    state.reset()
    if state.kinds != original:
        _fail("Reset must preserve deterministic assortment")
        return
    for i in range(State.TOTAL):
        if not state.pick(i) or state.deposit(state.kind(i)).size() != 1 or state.pick(i):
            _fail("Chip lost or counted twice")
            return
    if not state.is_complete() or state.counts != [200, 200, 200, 200, 200, 200, 0, 0]:
        _fail("Expected exactly 200 chips per tray")
        return
    if state.wallet != State.TOTAL * State.PAY + State.SHIFT_BONUS or state.completed_shifts != 1:
        _fail("Shift payout or completion bonus incorrect")
        return
    if state.buy("cart") or not state.buy("pouch") or state.buy("pouch") or not state.buy("basket") or not state.buy("scoop") or state.buy("sorter"):
        _fail("Upgrade requirements, duplicate purchase or wallet failed")
        return
    if state.capacity() != 20 or state.scoop_radius() <= 0.0 or state.wallet != State.TOTAL * State.PAY + State.SHIFT_BONUS - 60 - 180 - 120:
        _fail("Upgrade effects or cost incorrect")
        return
    var retained_wallet := state.wallet
    if not state.next_shift() or state.shift != 2 or state.wallet != retained_wallet or state.capacity() != 20 or state.kinds == original or state.next_shift():
        _fail("Next shift must retain upgrades and wallet, change batch and require completion")
        return
    # Earn enough for a real second-shift purchase, keeping the save ledger valid.
    for i in range(500, 1100):
        state.pick(i)
        state.deposit(state.kind(i))
    if not state.buy("cart") or not state.buy("sorter") or state.sorter_capacity() != 20:
        _fail("Sorter must unlock after shift one and cart")
        return
    retained_wallet = state.wallet
    for i in range(3):
        if not state.pick(i):
            _fail("Upgraded hand rejected chip")
            return
    if state.enqueue() != 3 or not state.held.is_empty() or state.pick(0):
        _fail("Automatic sorter queue failed")
        return
    if state.process_one() != 0 or state.process_one() != 1 or state.process_one() != 2 or state.process_one() != -1 or state.wallet != retained_wallet + 3 * State.PAY:
        _fail("Sorter must process each chip exactly once and pay once")
        return
    # A realistic economy, held chips and queued chips
    # survive round-trip JSON and disk backup recovery without double credit.
    if not state.pick(3) or state.enqueue() != 1 or not state.pick(4) or state.card_pick(0):
        _fail("Chip save fixture or retired card gate failed")
        return
    var snapshot: Dictionary = state.snapshot()
    var legacy := State.new()
    var old := {"schema": 1, "total": State.TOTAL, "shift": 1, "upgrades": ["sorter"], "held": [], "queued": [], "sorted": []}
    for i in range(60):
        old["sorted"].append(i)
    if not legacy.restore(old) or legacy.wallet != 30 or not legacy.upgrades.has("sorter"):
        _fail("Legacy price migration failed")
        return
    var migrated := State.new()
    var migrated_snapshot: Dictionary = legacy.snapshot()
    if not migrated.restore(migrated_snapshot) or migrated.wallet != 30:
        _fail("Migrated native snapshot failed to reload")
        return
    var migrated_json: Variant = JSON.parse_string(JSON.stringify(migrated_snapshot))
    if not migrated.restore(migrated_json) or migrated.wallet != 30 or migrated.snapshot() != migrated_snapshot:
        _fail("Migrated JSON snapshot failed to reload without changes")
        return
    var fractional_schema: Dictionary = migrated_snapshot.duplicate(true)
    fractional_schema["schema"] = 2.5
    if migrated.restore(fractional_schema) or migrated.snapshot() != migrated_snapshot:
        _fail("Fractional schema accepted or valid state overwritten")
        return
    var legacy_json := State.new()
    if not legacy_json.restore(JSON.parse_string(JSON.stringify(old))) or legacy_json.wallet != 30 or legacy_json.snapshot() != migrated_snapshot:
        _fail("Original v1 JSON save migration failed")
        return
    var advanced := State.new()
    advanced.shift = 8
    advanced.call("_reset_batch")
    if advanced.kinds.size() != State.TOTAL or advanced.quota(6) <= 0 or advanced.quota(7) <= 0:
        _fail("Late shift content did not unlock")
        return
    advanced.upgrades["sorter"] = true
    advanced.upgrades["cart"] = true
    var dirty := -1
    for i in range(State.TOTAL):
        if advanced.condition(i) == "Dirty":
            dirty = i
            break
    if dirty < 0 or not advanced.pick(dirty) or advanced.enqueue() != 0 or not advanced.deposit(advanced.kind(dirty)).is_empty() or advanced.service_held("Dirty") != 1 or advanced.deposit(advanced.kind(dirty)).size() != 1:
        _fail("Dirty chip service rule failed")
        return
    for i in range(State.TOTAL):
        if advanced.held.size() >= 35:
            break
        if advanced.condition(i) == "":
            advanced.pick(i)
    if advanced.enqueue() != 20 or advanced.held.size() != 15 or advanced.enqueue() != 0:
        _fail("Sorter must preserve overflow in hand")
        return
    if advanced.card_pick(51) or advanced.card_deposit(3) != -1:
        _fail("Retired cards must not be playable at late career tiers")
        return
    var packing := State.new()
    for i in range(State.TOTAL):
        if packing.kind(i) == 0:
            packing.pick(i)
            packing.deposit(0)
    if packing.ready_racks() != 2 or packing.package_racks() != 1 or packing.package_racks() != 1 or packing.package_racks() != 0:
        _fail("Rack packing must pay exactly once per complete rack")
        return
    var packed_restore := State.new()
    if not packed_restore.restore(JSON.parse_string(JSON.stringify(packing.snapshot()))) or packed_restore.ready_racks() != 0 or packed_restore.packed_total != 2:
        _fail("Rack packing save must preserve claimed racks")
        return
    var side_test := State.new()
    side_test.upgrades["dice_station"] = true
    side_test.upgrades["cash_station"] = true
    side_test.upgrades["card_kit"] = true
    if side_test.side_unlocked(0) or side_test.side_unlocked(1) or side_test.side_pick(0, 0) or side_test.station_open("cards"):
        _fail("Legacy side licences must not reopen removed jobs")
        return
    for retired in State.RETIRED_UPGRADES:
        if side_test.upgrade_introduced(retired) or side_test.can_buy(retired):
            _fail("Retired upgrade leaked into chip shop")
            return
    for retired_contract in State.RETIRED_CONTRACTS:
        if side_test.contract_available(retired_contract) or side_test.claim_contract(retired_contract):
            _fail("Retired contract leaked into chip career")
            return
    var rejects := State.new()
    rejects.shift = 8
    rejects.call("_reset_batch")
    var reject_id := -1
    for i in range(rejects.batch_size()):
        if rejects.condition(i) == "Foreign":
            reject_id = i
            break
    if reject_id < 0 or not rejects.pick(reject_id) or rejects.service_held("Dirty") != 0 or rejects.service_held("Reject") != 1 or not rejects.rejected.has(reject_id) or not rejects.held.is_empty() or rejects.pick(reject_id):
        _fail("Foreign chip return must process exactly once")
        return
    var large_job := State.new()
    large_job.shift = 3
    large_job.call("_reset_batch")
    if large_job.shift_total() != 2000 or large_job.wave_count() != 2 or large_job.batch_size() != 1200:
        _fail("Multi-delivery shift planning failed")
        return
    for id in range(large_job.batch_size()):
        large_job.pick(id)
        large_job.service_held()
        large_job.deposit(large_job.kind(id))
    if not large_job.is_complete() or large_job.is_shift_complete() or large_job.completed_shifts != 0 or not large_job.next_shift() or large_job.wave != 2 or large_job.batch_size() != 800 or large_job.kinds.size() != 800 or large_job.shift_done() != 1200:
        _fail("Delivery transitions or final batch size failed")
        return
    for id in range(large_job.batch_size()):
        large_job.pick(id)
        large_job.service_held()
        large_job.deposit(large_job.kind(id))
    if not large_job.is_shift_complete() or large_job.shift_done() != 2000 or large_job.completed_shifts != 1:
        _fail("Large shift completion failed")
        return
    var large_career := State.new()
    large_career.start_expanded_career()
    if large_career.batch_size() != State.MAX_BATCH or large_career.shift_total() != 4800 or large_career.kinds.size() != State.MAX_BATCH:
        _fail("Large career does not spawn the full first delivery")
        return
    var mega_layout := ChipLayout.poses(1, 1, [3.1, 6.6, 10.1], true)
    if mega_layout.size() != State.MAX_BATCH or mega_layout != ChipLayout.poses(1, 1, [3.1, 6.6, 10.1], true):
        _fail("Expanded layout is incomplete or non-deterministic")
        return
    # Every floor bay remains inside its previous footprint and separated.
    for seed in [1, 7, 29]:
        var scatter := ChipLayout.poses(seed, 3, [3.1, 6.6, 10.1], true)
        var cells: Dictionary = {}
        for id in range(360, scatter.size()):
            var p := scatter[id].origin
            if id < State.TOTAL and (absf(p.x) > 2.20 or p.z < 1.62 or p.z > 11.55 or absf(absf(p.x) - 1.57) < 0.079):
                _fail("Relaxed spill escaped ground-floor work area at shift %d, chip %d: %s" % [seed, id, str(p)])
                return
            var cell := Vector3i(floori(p.x / 0.14), floori(p.y / 0.14), floori(p.z / 0.14))
            for x in range(-1, 2):
                for z in range(-1, 2):
                    for other in cells.get(cell + Vector3i(x, 0, z), []):
                        if p.distance_to(other) < 0.134:
                            _fail("Relaxed spill contains overlapping chips")
                            return
            if not cells.has(cell):
                cells[cell] = []
            cells[cell].append(p)
    var restored_large := State.new()
    if not restored_large.restore(JSON.parse_string(JSON.stringify(large_career.snapshot()))) or restored_large.kinds != large_career.kinds:
        _fail("Expanded career save round-trip failed")
        return
    var endgame := State.new()
    endgame.start_expanded_career()
    endgame.shift = 12
    endgame.call("_reset_batch")
    if endgame.shift_total() != 192000 or endgame.batch_size() != State.MAX_BATCH or endgame.wave_count() != 40:
        _fail("Endgame shift volume must grow without increasing live chip count")
        return
    var old_schedule := State.new()
    old_schedule.start_expanded_career()
    old_schedule.long_schedule_after = State.LEGACY_SCHEDULE
    var old_data := old_schedule.snapshot()
    old_data["schema"] = 6
    old_data.erase("long_schedule_after")
    old_data.erase("rack_backlog")
    var new_schedule := State.new()
    if not new_schedule.restore(old_data) or new_schedule.long_schedule_after != 1 or new_schedule.kinds != old_schedule.kinds:
        _fail("Schema 6 current delivery changed on migration")
        return
    var late := State.new()
    late.shift = 30
    late.upgrades = {"freight_cart_xl":true, "collector_pro":true, "sorter_pro":true}
    if late.upgrade_introduced("freight_cart_max") or late.upgrade_introduced("collector_elite") or late.upgrade_introduced("sorter_elite"):
        _fail("Elite modules must require lifetime work even at high shift numbers")
        return
    late.manual_total = 160000
    if not late.upgrade_introduced("freight_cart_max") or not late.upgrade_introduced("collector_elite") or not late.upgrade_introduced("sorter_elite"):
        _fail("Elite module work milestones did not unlock")
        return
    late.upgrades["freight_cart_max"] = true
    late.upgrades["collector_elite"] = true
    late.upgrades["sorter"] = true
    late.upgrades["industrial_sorter"] = true
    late.upgrades["sorter_elite"] = true
    late.upgrades["hopper_8"] = true
    late.upgrades["hopper_9"] = true
    late.upgrades["motor_8"] = true
    late.upgrades["motor_9"] = true
    if late.capacity() != 800 or not is_equal_approx(late.scoop_radius(), 3.4) or late.sorter_capacity() != 1060 or not is_equal_approx(late.sorter_interval(), 1.0 / 37.0):
        _fail("Elite modules must provide their declared mechanical benefits")
        return
    var backlog := State.new()
    backlog.start_expanded_career()
    for chip_id in range(backlog.batch_size()):
        backlog.pick(chip_id)
        backlog.deposit(backlog.kind(chip_id))
    var unpacked := backlog.ready_racks()
    if unpacked <= 0 or not backlog.next_shift() or backlog.ready_racks() != unpacked:
        _fail("Unpacked racks must carry over into the next shift")
        return
    var backlog_restore := State.new()
    if not backlog_restore.restore(JSON.parse_string(JSON.stringify(backlog.snapshot()))) or backlog_restore.ready_racks() != unpacked or backlog_restore.package_racks() != 1 or backlog_restore.ready_racks() != unpacked - 1:
        _fail("Rack backlog save or payout failed")
        return
    var part_one := State.new()
    part_one.start_expanded_career()
    part_one.mega_schedule_after = State.LEGACY_SCHEDULE
    part_one.call("_reset_batch")
    var part_one_data := part_one.snapshot()
    part_one_data["schema"] = 5
    part_one_data.erase("mega_schedule_after")
    var part_one_migrated := State.new()
    if not part_one_migrated.restore(part_one_data) or part_one_migrated.kinds != part_one.kinds or part_one_migrated.batch_size() != State.EXPANDED_BATCH:
        _fail("Part one save migration changed active delivery")
        return
    var expanded := State.new()
    expanded.shift = 18
    expanded.call("_reset_batch")
    if expanded.shift_total() <= State._base_job_total(18, 0) or expanded.batch_size() != State.TOTAL or expanded.kinds.size() != State.TOTAL:
        _fail("Expanded delivery must grow without increasing physical batch size")
        return
    var quota_sum := 0
    for quota_kind in range(State.VALUES.size()):
        quota_sum += expanded.quota(quota_kind)
    if quota_sum != expanded.batch_size() or State.CONTRACT_TARGETS.size() != 14 or not expanded.contract_available(6) or expanded.contract_available(7):
        _fail("Expanded quota or contract gating failed")
        return
    var old_v3 := State.new().snapshot()
    old_v3["schema"] = 3
    old_v3.erase("expansion_after")
    var migration := State.new()
    if not migration.restore(old_v3) or migration.snapshot()["schema"] != 7 or migration.expansion_after != 12:
        _fail("V3 expansion migration failed")
        return
    # A real v3 late-career snapshot retains its old delivery size and IDs.
    var old_late := State.new()
    old_late.shift = 18
    old_late.expansion_after = 18
    old_late.manual_total = State._previous_work(18, 0, 18)
    old_late.call("_reset_batch")
    var old_late_data := old_late.snapshot()
    old_late_data["schema"] = 3
    old_late_data.erase("expansion_after")
    if not migration.restore(old_late_data) or migration.kinds != old_late.kinds or migration.shift_total() != old_late.shift_total():
        _fail("V3 late shift or chip IDs changed on migration")
        return
    expanded.shift = 30
    expanded.upgrades = {"sorter":true, "turbo":true, "industrial_sorter":true, "dual_channel":true, "sorter_pro":true, "freight_cart_xl":true, "collector_pro":true}
    if expanded.capacity() != 600 or not is_equal_approx(expanded.scoop_radius(), 2.8) or expanded.sorter_capacity() != 460 or not is_equal_approx(expanded.sorter_interval(), 1.0 / 22.0):
        _fail("Advanced equipment values failed")
        return
    expanded.upgrades.clear()
    expanded.shift = 2
    expanded.call("_reset_batch")
    for id in range(expanded.contract_target(6)):
        expanded.pick(id)
        expanded.deposit(expanded.kind(id))
    if not expanded.claim_contract(6) or expanded.claim_contract(6):
        _fail("New contract payout must be claimable exactly once")
        return
    var restored := State.new()
    if not restored.restore(JSON.parse_string(JSON.stringify(snapshot))) or restored.snapshot() != snapshot or restored.wallet != state.wallet:
        _fail("JSON save round-trip failed")
        return
    var bad: Dictionary = snapshot.duplicate(true)
    bad["held"] = [3]
    if restored.restore(bad) or restored.snapshot() != snapshot:
        _fail("Corrupt overlapping inventory accepted or mutated state")
        return
    var path := "user://sorting_qa_%d.json" % Time.get_ticks_usec()
    if not SaveStore.save_state(state, path) or not SaveStore.save_state(state, path):
        _fail("Independent disk save failed")
        return
    var file := FileAccess.open(path, FileAccess.WRITE)
    if file == null:
        _fail("Could not corrupt test save")
        return
    file.store_string("invalid json")
    file.close()
    var disk := State.new()
    var recovered := SaveStore.load_state(disk, path)
    for suffix in ["", ".bak", ".tmp"]:
        if FileAccess.file_exists(path + suffix):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
    if not recovered or disk.snapshot() != snapshot or disk.wallet != state.wallet:
        _fail("Backup recovery failed")
        return
    state.reset()
    if state.wallet != 0 or state.capacity() != State.CAPACITY or not state.upgrades.is_empty() or state.shift != 1 or not state.queued.is_empty():
        _fail("Session reset must clear progression")
        return
    if state.is_complete() or not state.held.is_empty() or state.sorted.size() != 0:
        _fail("Session reset failed")
        return
    var packed := load("res://gameplay/sorting/main.tscn") as PackedScene
    if packed == null:
        _fail("Sorting scene missing")
        return
    var scene := packed.instantiate()
    root.add_child(scene)
    current_scene = scene
    await process_frame
    await physics_frame
    var hall := scene.get_node_or_null("SortingHall")
    if hall == null or hall.get_node_or_null("LoopController") != null or hall.get_node_or_null("Player/InGameMenu") != null:
        _fail("Sorting must not create anomaly gameplay or pause controls")
        return
    if hall.get_node("SlotMachines").get_child_count() != 0 or hall.get_node_or_null("SortingWorkspace/WestWingPartition") == null:
        _fail("Sorting hall slot removal or partition missing")
        return
    var audio := root.get_node_or_null("AudioDirector")
    if audio == null or bool(audio.get("world_ambience_enabled")):
        _fail("Sorting must keep anomaly ambience disabled")
        return
    var step_count := int(audio.get("steps_played"))
    audio.call("play_footstep", "wood", false)
    if int(audio.get("steps_played")) != step_count:
        _fail("Menu footsteps must remain gated")
        return
    audio.call("play_footstep", "wood", false, true)
    audio.call("play_footstep", "carpet", true, true)
    if int(audio.get("steps_played")) != step_count + 2:
        _fail("Sorting cannot reuse existing footstep samples")
        return
    audio.call("stop_footsteps")
    var hud := scene.get_node_or_null("SortingHUD")
    if hud == null or hud.find_children("WorkOverview", "PanelContainer", true, false).size() != 1 or hud.find_children("CarryInventory", "PanelContainer", true, false).size() != 1 or hud.find_children("EquipmentCatalog", "PanelContainer", true, false).size() != 1:
        _fail("Sorting premium HUD or catalog missing")
        return
    var inventory_tiles: Array = scene.get("denomination_panels")
    var visual_library = scene.get("visuals")
    if inventory_tiles.size() != State.VALUES.size():
        _fail("Sorting inventory must show every chip denomination")
        return
    for denomination in range(inventory_tiles.size()):
        var swatches: Array = inventory_tiles[denomination].find_children("*", "ColorRect", true, false)
        if swatches.size() != 1 or swatches[0].color != visual_library.colors[denomination].albedo_color:
            _fail("Sorting inventory swatch must match the chip material albedo")
            return
    if scene.get("camera").get_node_or_null("EquipmentPreview") != null or scene.get("camera").get_node_or_null("HeldChipPreview") != null:
        _fail("Sorting must keep camera view clear of bulky tool previews")
        return
    if scene.get("inventory_grid").visible or scene.get("queue_line").visible or scene.get("save_line").visible:
        _fail("Empty inventory and inactive status rows must be hidden")
        return
    if hud.find_children("CareerNavigation", "PanelContainer", true, false).size() != 1 or hud.find_children("CareerNotification", "PanelContainer", true, false).size() != 1 or scene.get("career_steps").size() != Career.QUESTS.size():
        _fail("Career navigation, timeline or notification missing")
        return
    var catalog: Dictionary = scene.get("shop_buttons")
    if catalog.size() != State.UPGRADES.size() - State.RETIRED_UPGRADES.size() or scene.get("shop_trees").size() != 8:
        _fail("Equipment catalog dropped upgrades")
        return
    for id in catalog:
        var button: Button = catalog[id]
        if button.icon == null or not button.get_theme_stylebox("normal") is StyleBoxTexture or not button.has_meta("_ui_click_attached"):
            _fail("Equipment must use shared Kenney skins and Nieobie icons")
            return
    var reset: ConfirmationDialog = scene.get("reset_dialog")
    if not reset.has_meta("_casino_confirmation"):
        _fail("Sorting reset must use shared confirmation skin")
        return
    var workspace := hall.get_node("SortingWorkspace")
    if workspace.get_node_or_null("ServiceDressing") == null or workspace.get_node_or_null("InteractionHalo") == null or workspace.find_children("ArtDecoCabinet", "Node3D", true, false).size() != 5:
        _fail("Sorting workspace art-deco dressing missing")
        return
    var cabinets: Array[Node] = workspace.find_children("ArtDecoCabinet", "Node3D", true, false)
    for cabinet in cabinets:
        var shaft_count := 0
        for piece in cabinet.get_children():
            if piece.has_meta("corner_shaft"):
                shaft_count += 1
                var cylinder: CylinderMesh = piece.mesh
                var top_y: float = piece.position.y + cylinder.height * 0.5
                if top_y >= 0.27 or cylinder.top_radius >= 0.069:
                    _fail("Corner shaft intersects exposed cabinet top or collar")
                    return
        if shaft_count != 4:
            _fail("Every cabinet must have four corrected corner shafts")
            return
    if workspace.get_node_or_null("EquipmentDesk/EquipmentStoreModel/ServiceTerminal") == null or workspace.get_node_or_null("Career_sorter/AutomaticSorter/ChipSorterModel/HopperRotor") == null:
        _fail("Rebuilt store terminal and open sorter hopper missing")
        return
    var executive: Node3D = scene.get("executive_module")
    var hopper_samples: Array = scene.get("hopper_samples")
    var pack_samples: Array = scene.get("packaging_samples")
    if executive == null or executive.visible or hopper_samples.size() != 8 or pack_samples.size() != 4:
        _fail("Executive retrofit or bounded machine presentation missing")
        return
    for sample in hopper_samples + pack_samples:
        if sample.visible or sample is CollisionObject3D:
            _fail("Idle presentation samples must be hidden and non-interactive")
            return
    var plate_nodes := workspace.find_children("MountedPlate*", "Node3D", true, false)
    if plate_nodes.size() < 24 or not workspace.find_children("FramedStationSign*", "Node3D", true, false).is_empty():
        _fail("Mounted plates missing or freestanding signs survived")
        return
    for node in plate_nodes:
        var plate_label := node.get_node_or_null("SurfaceInk") as Label3D
        if not node.has_meta("station_plate") or plate_label == null or node.get_node_or_null("EnamelFace") == null or plate_label.billboard != BaseMaterial3D.BILLBOARD_DISABLED or plate_label.no_depth_test or absf(plate_label.position.z - 0.0175) > 0.001:
            _fail("Station text is not mounted flush on its physical face")
            return
    var chips: Array = scene.get("chips")
    var bins: Array = scene.get("bins")
    var field = scene.get("field")
    var groups: Dictionary = scene.get("source_groups")
    if chips.size() != State.MAX_BATCH or bins.size() != State.VALUES.size() or field.batch_count != State.VALUES.size() * 4 or groups["floor"].size() != 840 or groups["upper_floor"].size() != 1200 or groups["upper_west"].size() != 1200 or groups["upper_annex"].size() != 1200 or groups.has("crate_0") or groups.has("crate_1") or groups["table_0"].size() != 120 or workspace.get_node_or_null("IntakeCrate_0") != null or workspace.get_node_or_null("IntakeCrate_1") != null:
        _fail("Physical chip/tray count wrong")
        return
    if workspace.get_node_or_null("UpperWorkshop/AnnexFloor") == null or workspace.get_node_or_null("EquipmentDesk/EquipmentShowroom") == null or hall.has_node("Decor/Plant_01") or hall.has_node("ModelInteriors/BustPedestal_01"):
        _fail("Expanded workshop or intake clearance missing")
        return
    for source_index in range(3):
        var source_table := workspace.get_node("SourceTable_%02d" % (source_index + 1)) as Node3D
        var expected_table: Vector3 = ChipLayout.INTAKE_TABLES[source_index] + Vector3.UP * 0.47
        if source_table.position.distance_to(expected_table) > 0.01 or not is_equal_approx(source_table.rotation.y, PI / 2.0):
            _fail("Intake tables block stair access")
            return
        for chip_index in range(source_index * 120, (source_index + 1) * 120):
            var local_point: Vector3 = source_table.to_local(chips[chip_index].global_position)
            if absf(local_point.x) > 0.46 or absf(local_point.z) > 1.42:
                _fail("Relocated chip outside intake table")
                return
    var groups_by_career: Dictionary = scene.get("career_groups")
    var gates: Dictionary = scene.get("career_gates")
    var locked_sorter: StaticBody3D = scene.get("sorter_body")
    if groups_by_career.has("cards") or groups_by_career["pack"].visible or groups_by_career["quality"].visible or groups_by_career["sorter"].visible or locked_sorter.collision_layer != 0 or not gates["staff"].visible or gates["staff"].collision_layer == 0 or bins[6].collision_layer != 0:
        _fail("Locked career objects must not render or collide")
        return
    if workspace.get_node_or_null("CareerWaypoint") != null or scene.get("career_index") != 0:
        _fail("World waypoint survived or first objective missing")
        return
    var tray_labels: Array = scene.get("bin_labels")
    for tray_index in range(bins.size()):
        if tray_labels[tray_index].get_parent().get_parent() != bins[tray_index] or bins[tray_index].find_children("*", "Label3D", true, false).size() != 1:
            _fail("Tray needs exactly one integrated denomination display")
            return
    scene.call("_update_marker_visibility")
    if scene.get("special_labels").size() + scene.get("marker_pool").size() > 48:
        _fail("Quality markers exceeded bounded pool")
        return
    var first_kind: int = scene.get("state").kind(0)
    scene.call("_interact", chips[0])
    scene.call("_interact", bins[(first_kind + 1) % State.VALUES.size()])
    if chips[0].visible or field.is_chip_visible(0) or int(chips[0].collision_layer) != 0 or scene.get("state").held != [0]:
        _fail("Wrong physical tray must retain held chip")
        return
    var visible_slots := 0
    for ids in field.live_ids:
        visible_slots += ids.size()
    if visible_slots != State.MAX_BATCH - 1:
        _fail("Held chips must leave visible multimesh slots")
        return
    var second_id := -1
    for i in range(1, State.TOTAL):
        if scene.get("state").kind(i) == first_kind:
            second_id = i
            break
    if second_id < 0:
        _fail("Missing second chip of same value")
        return
    scene.call("_interact", chips[second_id])
    scene.call("_interact", bins[first_kind])
    if scene.get("state").sorted.size() != 2 or not field.is_chip_visible(0) or not field.is_chip_visible(second_id) or field.transforms[0].origin.distance_to(bins[first_kind].position) > 0.6:
        _fail("Physical batch sorting or visible stack failed")
        return
    for denomination in range(State.VALUES.size()):
        var ids: Array = field.live_ids[denomination]
        for slot in range(ids.size()):
            var chip_id: int = ids[slot]
            if field.slot_by_id[chip_id] != slot or field.kind_by_id[chip_id] != denomination:
                _fail("Dense chip slot mapping corrupted by swap-removal")
                return
        for batch in field.groups[denomination]:
            if batch.visible_instance_count != ids.size():
                _fail("Visible chip count disagrees with render batch")
                return
    var live = scene.get("state")
    if live.wallet != 2 * State.PAY or hall.get_node_or_null("SortingWorkspace/EquipmentDesk") == null or hall.get_node_or_null("SortingWorkspace/Career_sorter/AutomaticSorter") == null:
        _fail("Missing physical equipment or manual rewards")
        return
    live.wallet = 4000
    live.shift = 2
    live.upgrades["pouch"] = true
    live.upgrades["basket"] = true
    live.upgrades["cart"] = true
    scene.call("_set_shop", true)
    var nav: Dictionary = scene.get("shop_nav")
    var pages: Dictionary = scene.get("shop_pages")
    var tabs: TabContainer = scene.get("career_tabs")
    if tabs.tabs_visible or not nav["career"].visible or not nav["Automation"].visible or nav.has("Workspace") or scene.get("shop_cards")["turbo"].visible or scene.get("shop_cards")["heavy_cart"].visible:
        _fail("Shop navigation does not respect career unlocks")
        return
    var tech_tree: Control = scene.get("shop_trees")["Automation"]
    if tech_tree.get_node_or_null("Tech_sorter") == null or tech_tree.get_node_or_null("Tech_turbo") == null or tech_tree.get_node("Tech_sorter").position == tech_tree.get_node("Tech_turbo").position:
        _fail("Sorter tech graph nodes must occupy distinct dependency positions")
        return
    scene.call("_select_shop_page", "Automation")
    if tabs.get_current_tab_control() != pages["Automation"] or not bool(nav["Automation"].get_meta("_sorting_selected", false)):
        _fail("Shop page navigation failed")
        return
    var before_zoom := tech_tree.custom_minimum_size
    scene.call("_apply_shop_zoom", 0.5)
    var sorter_card := tech_tree.get_node("Tech_sorter") as Control
    if not sorter_card.scale.is_equal_approx(Vector2.ONE * 0.5) or tech_tree.custom_minimum_size.x >= before_zoom.x:
        _fail("Equipment zoom must scale both cards and scroll bounds")
        return
    scene.call("_apply_shop_zoom", 0.8)
    scene.call("_buy", "sorter")
    if not scene.get("shop_notice").visible:
        _fail("Purchase feedback missing")
        return
    scene.call("_set_shop", false)
    var third := -1
    for candidate_id in range(1, live.batch_size()):
        if candidate_id != second_id and not live.needs_service(candidate_id):
            third = candidate_id
            break
    if third < 0:
        _fail("No untreated sorter fixture available")
        return
    scene.call("_interact", chips[third])
    scene.call("_interact", scene.get("sorter_body"))
    if workspace.get_node_or_null("UpperWorkshop/StairRampCollider") == null or workspace.get_node_or_null("UpperWorkshop/UpperFloor") == null or scene.get("feed_body").collision_layer != 0:
        _fail("Upper workshop or locked gravity intake missing")
        return
    if not groups_by_career["sorter"].visible or locked_sorter.collision_layer == 0 or groups_by_career.has("cards") or gates["staff"].collision_layer == 0:
        _fail("Career station installation or staff-only boundary failed")
        return
    if live.queued.size() != 1 or not live.held.is_empty():
        _fail("Physical sorter intake failed")
        return
    scene.call("_sort_one")
    if live.sorted.size() != 3 or not live.queued.is_empty() or live.wallet != 4000 - 2500 + State.PAY:
        _fail("Physical sorter output or credit failed")
        return
    live.upgrades["turbo"] = true
    live.upgrades["gravity_feed"] = true
    scene.call("_refresh_hud")
    var intake: StaticBody3D = scene.get("feed_body")
    if not intake.is_visible_in_tree() or intake.collision_layer == 0:
        _fail("Purchased gravity feed did not unlock")
        return
    var feed_id := -1
    for candidate_id in range(State.TOTAL, live.batch_size()):
        if not live.needs_service(candidate_id):
            feed_id = candidate_id
            break
    if feed_id < 0:
        _fail("Missing upper-floor chip fixture")
        return
    scene.call("_interact", chips[feed_id])
    scene.call("_interact", intake)
    if live.queued != [feed_id] or not live.held.is_empty():
        _fail("Gravity feed must share the original sorter buffer")
        return
    scene.call("_sort_one")
    var cards: Array = scene.get("cards")
    var card_bins: Array = scene.get("card_bins")
    if not cards.is_empty() or not card_bins.is_empty() or workspace.get_node_or_null("Career_cards") != null:
        _fail("Retired physical card task survived")
        return
    var cleaner: StaticBody3D = workspace.get_node("Career_quality/CleaningStation")
    var inspector: StaticBody3D = workspace.get_node("Career_quality/InspectionStation")
    var damaged: StaticBody3D = workspace.get_node("Career_returns/ChipReturnStation")
    if minf(cleaner.global_position.y, minf(inspector.global_position.y, damaged.global_position.y)) < 3.2:
        _fail("Quality stations must be upstairs")
        return
    if scene.get("shop_body").position.x - 0.60 < -5.29 or gates["staff"].position.x + 0.13 > -8.35:
        _fail("Sorting furniture or staff partition intersects original hall geometry")
        return
    scene.call("_restart")
    if not chips[0].visible or not chips[second_id].visible or scene.get("state").sorted.size() != 0 or not field.is_chip_visible(0) or field.transforms[0].origin != chips[0].position or not live.card_sorted.is_empty():
        _fail("Physical reset failed")
        return
    if groups_by_career.has("cards") or groups_by_career["sorter"].visible or locked_sorter.collision_layer != 0 or gates["staff"].collision_layer == 0 or scene.get("career_index") != 0:
        _fail("Reset must restore initial career access")
        return
    if not _verify_quality_station_flow(scene):
        return
    live = scene.get("state")
    live.shift = 2
    live.wave = 1
    live.call("_reset_batch")
    for chip_id in range(live.batch_size()):
        live.sorted[chip_id] = true
        live.counts[live.kind(chip_id)] += 1
    var sorting_player: Node3D = scene.get("player")
    var original_position := Vector3(-19.0, 3.30, 3.0)
    sorting_player.position = original_position
    scene.call("_advance_delivery")
    if live.shift != 2 or live.wave != 2 or sorting_player.position != original_position or live.rack_backlog <= 0:
        _fail("Automatic delivery must preserve shift, player position and unpacked racks")
        return
    print("Casino Anomaly independent sorting QA PASS")
    quit(0)

func _verify_quality_station_flow(scene: Node3D) -> bool:
    var live: State = scene.get("state")
    live.shift = 5
    live.call("_reset_batch")
    scene.call("_reset_board")
    var world: Node3D = scene.get("work")
    var cleaner := world.get_node("Career_quality/CleaningStation") as StaticBody3D
    var inspector := world.get_node("Career_quality/InspectionStation") as StaticBody3D
    if not cleaner.is_visible_in_tree() or not inspector.is_visible_in_tree() or cleaner.collision_layer == 0 or inspector.collision_layer == 0:
        _fail("Quality stations did not unlock")
        return false
    if cleaner.get_node_or_null("CleaningMachine/BrushRoller_01") == null or cleaner.get_node_or_null("CleaningMachine/BrushRoller_02") == null or inspector.get_node_or_null("InspectionMachine/ScanSweep") == null:
        _fail("Distinct cleaning rollers or inspection scan bed missing")
        return false
    var dirt_id := -1
    var suspect_id := -1
    var fake_id := -1
    for chip_id in range(live.batch_size()):
        match live.condition(chip_id):
            "Dirty":
                if dirt_id < 0:
                    dirt_id = chip_id
            "Suspect":
                if suspect_id < 0:
                    suspect_id = chip_id
            "Counterfeit":
                if fake_id < 0:
                    fake_id = chip_id
    if mini(dirt_id, mini(suspect_id, fake_id)) < 0 or live.service_category(fake_id) != "Suspect":
        _fail("Unknown chips must conceal counterfeit status before inspection")
        return false
    var proxies: Array = scene.get("chips")
    var rows: Dictionary = scene.get("quality_rows")
    var previous: Dictionary = scene.get("quality_previous")
    var fx = scene.get("quality_fx")
    scene.call("_interact", proxies[dirt_id])
    scene.call("_interact", proxies[suspect_id])
    scene.call("_interact", proxies[fake_id])
    if live.held_service_count("Dirty") != 1 or live.held_service_count("Suspect") != 2 or not rows["Dirty"].visible or not rows["Suspect"].visible or previous["Suspect"] != 2:
        _fail("Quality HUD did not distinguish dirty and unknown chips")
        return false
    scene.call("_interact", cleaner)
    if live.treated.has(dirt_id) or not scene.get("service_jobs").has("Dirty"):
        _fail("Cleaning must not process instantly")
        return false
    fx.update(0.10)
    var cleaning: Dictionary = fx.stations["Dirty"]
    var rotor: Node3D = cleaning["moving"][0]
    if float(cleaning["remaining"]) <= 0.0 or is_zero_approx(rotor.rotation.x) or not cleaning["sweep"].visible:
        _fail("Cleaning interaction did not animate the physical mechanism")
        return false
    scene.call("_tick_quality", 30.0)
    if live.held_service_count("Dirty") != 0 or rows["Dirty"].visible or not rows["Suspect"].visible or not live.held.has(dirt_id) or not live.treated.has(dirt_id):
        _fail("Cleaning must clear only its own warning and preserve the chip")
        return false
    scene.call("_interact", inspector)
    if live.rejected.has(fake_id) or not scene.get("service_jobs").has("Suspect"):
        _fail("Inspection must not process instantly")
        return false
    fx.update(0.10)
    if not fx.stations["Suspect"]["sweep"].visible:
        _fail("Inspection sweep missing while processing")
        return false
    scene.call("_tick_quality", 30.0)
    if live.held_service_count("Suspect") != 0 or rows["Suspect"].visible or not live.rejected.has(fake_id) or live.held.has(fake_id) or not live.held.has(suspect_id):
        _fail("Inspection HUD or counterfeit processing mismatch")
        return false
    fx.update(0.2)
    var scanning: Dictionary = fx.stations["Suspect"]
    if scanning["sweep"].visible or int(scanning["rejected"]) != 1:
        _fail("Inspection animation did not reflect the service result")
        return false
    fx.update(2.0)
    if scanning["sweep"].visible or float(scanning["remaining"]) != 0.0:
        _fail("Inspection animation did not settle")
        return false
    scene.call("_return_chip")
    scene.call("_restart")
    if rows["Dirty"].visible or rows["Suspect"].visible or cleaner.is_visible_in_tree() or inspector.is_visible_in_tree():
        _fail("Quality visuals did not reset with career")
        return false
    return true

func _verify_depth() -> bool:
    var s := State.new()
    s.start_expanded_career()
    s.shift = 6
    s.call("_reset_batch")
    if s.shift_focus() != "wash":
        return false
    var dirty := -1
    for id in range(s.batch_size()):
        if s.condition(id) == "Dirty":
            dirty = id
            break
    if dirty < 0 or s.machine_accepts(dirty):
        return false
    s.upgrades["sorter"] = true
    s.upgrades["prewash_module"] = true
    if not s.pick(dirty) or s.enqueue() != 1 or s.process_one() != dirty or s.career_quality != 1 or not s.sorted.has(dirty):
        return false
    var before := s.wallet
    s.manual_total = 20000
    if s.grant_mastery() != 2500 or s.wallet != before + 2500 or s.grant_mastery() != 0:
        return false
    s.upgrades["selective_collector"] = true
    s.selective_pickup = true
    if not s.matches_pickup(dirty, dirty):
        return false
    var fresh := State.new()
    fresh.start_expanded_career()
    fresh.shift = 3
    fresh.call("_reset_batch")
    var rare := -1
    for id in range(fresh.batch_size()):
        if fresh.condition(id) == "Commemorative":
            rare = id
            break
    if rare < 0 or not fresh.pick(rare) or fresh.deposit(fresh.kind(rare)).size() != 1 or fresh.archive.size() != 1:
        return false
    # Model a valid prior work ledger and round-trip the archive as JSON.
    fresh.manual_total += State._previous_work(3, 0, 12, 0, 0, 0)
    var loaded := State.new()
    if not loaded.restore(JSON.parse_string(JSON.stringify(fresh.snapshot()))) or loaded.archive != fresh.archive or loaded.kinds != fresh.kinds:
        return false
    s.upgrades["audit_module"] = true
    s.upgrades["reclaim_module"] = true
    s.upgrades["production_profile"] = true
    var fake := -1
    for id in range(s.batch_size()):
        if s.condition(id) == "Counterfeit":
            fake = id
            break
    if fake < 0 or not s.machine_accepts(fake):
        return false
    s.express_mode = true
    if s.machine_accepts(fake):
        return false
    s.express_mode = false
    if not s.pick(fake) or s.enqueue() != 1 or s.process_one() != fake or not s.rejected.has(fake):
        return false
    if s.upgrade_mastery_met("dispatch_line"):
        return false
    s.packed_total = 500
    if not s.upgrade_mastery_met("dispatch_line"):
        return false
    # Packaging must pay for real completed racks, not merely queue activity.
    var p := State.new()
    p.start_expanded_career()
    # The packaging station is introduced at 150 lifetime chips.
    p.manual_total = 150
    p.upgrades["packaging"] = true
    p.upgrades["packaging_plus"] = true
    p.upgrades["packaging_pro"] = true
    p.upgrades["dispatch_line"] = true
    for id in range(p.batch_size()):
        if p.kind(id) == 0:
            p.pick(id)
            p.deposit(0)
            if p.packed_total > 0:
                break
    if p.packed_total != 1 or p.ready_racks() != 0:
        return false
    # Pre-depth expanded saves retain the exact active composition.
    var old := State.new()
    old.start_expanded_career()
    old.depth_after = State.LEGACY_SCHEDULE
    old.call("_reset_batch")
    var legacy := old.snapshot()
    legacy.erase("depth_after")
    legacy.erase("archive")
    legacy.erase("depth_awards")
    legacy.erase("selective_pickup")
    legacy.erase("express_mode")
    var migrated := State.new()
    if not migrated.restore(legacy) or migrated.kinds != old.kinds or migrated.depth_active():
        return false
    return true
