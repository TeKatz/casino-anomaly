extends SceneTree

const State = preload("res://gameplay/sorting/state.gd")

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error("Sorting QA: " + reason)
    quit(1)

func _run() -> void:
    var state := State.new()
    if State.START_KINDS.size() != State.TOTAL or state.pick(-1) or state.pick(20) or state.deposit(0):
        _fail("Invalid inventory accepted")
        return
    if not state.pick(0) or state.pick(1) or state.deposit(0) or state.held != 0 or state.return_held() != 0:
        _fail("Pickup, wrong tray or return failed")
        return
    for i in range(State.TOTAL):
        if not state.pick(i) or not state.deposit(state.kind(i)) or state.pick(i):
            _fail("Chip lost or counted twice")
            return
    if not state.is_complete() or state.counts != [5, 5, 5, 5]:
        _fail("Expected exactly five chips per tray")
        return
    state.reset()
    if state.is_complete() or state.held != -1 or state.counts != [0, 0, 0, 0]:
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
    if chips.size() != State.TOTAL or bins.size() != 4:
        _fail("Physical chip/tray count wrong")
        return
    scene.call("_interact", chips[0])
    scene.call("_interact", bins[0])
    if chips[0].visible or int(chips[0].collision_layer) != 0 or int(scene.get("state").held) != 0:
        _fail("Wrong physical tray must retain held chip")
        return
    scene.call("_interact", bins[2])
    if scene.get("state").sorted.size() != 1:
        _fail("Physical sorting failed")
        return
    scene.call("_restart")
    if not chips[0].visible or scene.get("state").sorted.size() != 0:
        _fail("Physical reset failed")
        return
    print("Casino Anomaly independent sorting QA PASS")
    quit(0)
