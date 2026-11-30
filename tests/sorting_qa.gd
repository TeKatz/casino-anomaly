extends SceneTree

const State = preload("res://gameplay/sorting/state.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error("Sorting QA: " + reason)
    quit(1)

func _run() -> void:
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
    if not state.is_complete() or state.counts != [20, 20, 20, 20, 20, 20]:
        _fail("Expected exactly twenty chips per tray")
        return
    if state.wallet != State.TOTAL * State.PAY + State.SHIFT_BONUS or state.completed_shifts != 1:
        _fail("Shift payout or completion bonus incorrect")
        return
    if state.buy("cart") or not state.buy("pouch") or state.buy("pouch") or not state.buy("basket") or not state.buy("scoop") or not state.buy("sorter"):
        _fail("Upgrade requirements, duplicate purchase or wallet failed")
        return
    if state.capacity() != 20 or state.scoop_radius() <= 0.0 or state.wallet != State.TOTAL * State.PAY + State.SHIFT_BONUS - 18 - 45 - 30 - 90:
        _fail("Upgrade effects or cost incorrect")
        return
    var retained_wallet := state.wallet
    if not state.next_shift() or state.shift != 2 or state.wallet != retained_wallet or state.capacity() != 20 or state.kinds == original or state.next_shift():
        _fail("Next shift must retain upgrades and wallet, change batch and require completion")
        return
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
    var chips: Array = scene.get("chips")
    var bins: Array = scene.get("bins")
    var stacks: Array = scene.get("stacks")
    if chips.size() != State.TOTAL or bins.size() != State.VALUES.size():
        _fail("Physical chip/tray count wrong")
        return
    var first_kind: int = scene.get("state").kind(0)
    scene.call("_interact", chips[0])
    scene.call("_interact", bins[(first_kind + 1) % State.VALUES.size()])
    if chips[0].visible or int(chips[0].collision_layer) != 0 or scene.get("state").held != [0]:
        _fail("Wrong physical tray must retain held chip")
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
    if scene.get("state").sorted.size() != 2 or stacks[first_kind].get_child_count() != 2:
        _fail("Physical batch sorting or visible stack failed")
        return
    var live = scene.get("state")
    if live.wallet != 2 * State.PAY or hall.get_node_or_null("SortingWorkspace/EquipmentDesk") == null or hall.get_node_or_null("SortingWorkspace/AutomaticSorter") == null:
        _fail("Missing physical equipment or manual rewards")
        return
    live.wallet = 100
    scene.call("_set_shop", true)
    scene.call("_buy", "sorter")
    scene.call("_set_shop", false)
    var third := 1 if second_id != 1 else 2
    scene.call("_interact", chips[third])
    scene.call("_interact", scene.get("sorter_body"))
    if live.queued.size() != 1 or not live.held.is_empty():
        _fail("Physical sorter intake failed")
        return
    scene.call("_sort_one")
    if live.sorted.size() != 3 or not live.queued.is_empty() or live.wallet != 100 - 90 + State.PAY:
        _fail("Physical sorter output or credit failed")
        return
    scene.call("_restart")
    if not chips[0].visible or not chips[second_id].visible or scene.get("state").sorted.size() != 0 or stacks[first_kind].get_child_count() != 0:
        _fail("Physical reset failed")
        return
    print("Casino Anomaly independent sorting QA PASS")
    quit(0)
