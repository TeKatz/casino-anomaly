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
    state.reset()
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
    scene.call("_restart")
    if not chips[0].visible or not chips[second_id].visible or scene.get("state").sorted.size() != 0 or stacks[first_kind].get_child_count() != 0:
        _fail("Physical reset failed")
        return
    print("Casino Anomaly independent sorting QA PASS")
    quit(0)
