extends SceneTree
## Midnight Pool architectural and loop QA.
const POOL = preload("res://gameplay/midnight_pool/main.tscn")
const POOL_PATH := "res://gameplay/midnight_pool/main.tscn"
const LOBBY_PATH := "res://gameplay/tutorial.tscn"

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error("Midnight Pool QA: " + reason)
    quit(1)

func _run() -> void:
    var pool := POOL.instantiate() as Node3D
    root.add_child(pool)
    await physics_frame
    await physics_frame
    var player := pool.get_node("Player") as CharacterBody3D
    if player == null:
        _fail("Missing player")
        return
    var room := pool.get_node("Room") as Node3D
    if room == null:
        _fail("Missing room")
        return
    for path in [
        "Architecture/Floors", "Architecture/Walls", "Architecture/Ceilings",
        "Pool", "Pool/PoolBarrier", "PoolWater", "Columns", "Doors/PoolExit",
        "Interior", "Lighting", "Fixtures", "WorldEnvironment", "SpawnPoint"
    ]:
        if not room.has_node(path):
            _fail("Missing architecture node: " + path)
            return
    var water := room.get_node("PoolWater") as MeshInstance3D
    if water == null or not (water.material_override is ShaderMaterial):
        _fail("Pool water is not using the custom shader")
        return
    if not (water.mesh is PlaneMesh) or (water.mesh as PlaneMesh).subdivide_width < 8:
        _fail("Pool water surface is not subdivided")
        return
    var barrier := room.get_node("Pool/PoolBarrier")
    if barrier.get_child_count() != 4:
        _fail("Pool barrier does not have four sides")
        return
    var columns := room.get_node("Columns")
    if columns.get_child_count() != 6:
        _fail("Expected six columns, found %d" % columns.get_child_count())
        return
    var exit_door := room.get_node("Doors/PoolExit")
    if exit_door.get_script() == null:
        _fail("Pool exit has no interaction script")
        return
    if not exit_door.has_node("NormalButton") or not exit_door.has_node("AnomalyButton"):
        _fail("Pool exit decision buttons missing")
        return
    if not exit_door.has_node("LoopPanel/Display"):
        _fail("Pool exit loop panel missing")
        return
    exit_door.call("set_selectable", true)
    var normal_button := exit_door.get_node("NormalButton")
    var anomaly_button := exit_door.get_node("AnomalyButton")
    if int(exit_door.call("choice", normal_button)) != 0:
        _fail("Normal button does not report choice 0")
        return
    if int(exit_door.call("choice", anomaly_button)) != 1:
        _fail("Anomaly button does not report choice 1")
        return
    exit_door.call("set_panel", "07 / 12")
    if (exit_door.get_node("LoopPanel/Display") as Label3D).text != "07 / 12":
        _fail("Loop panel text did not update")
        return
    # Physics: floor under spawn, solid perimeter, open route.
    var space := pool.get_world_3d().direct_space_state
    var floor_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0, 2, 15.4), Vector3(0, -0.5, 15.4), 1))
    if floor_hit.is_empty():
        _fail("No floor collision at the spawn")
        return
    var wall_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0, 1.2, 15.4), Vector3(0, 1.2, 18.0), 1))
    if wall_hit.is_empty():
        _fail("Reception south wall has no collision")
        return
    var pool_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0, 0.6, -4.0), Vector3(0, 0.6, -5.4), 1))
    if pool_hit.is_empty():
        _fail("Pool barrier does not block the basin")
        return
    for check in [
        [Vector3(0, 1.2, 12.4), Vector3(0, 1.2, 11.6), "reception/corridor"],
        [Vector3(0, 1.2, 4.4), Vector3(0, 1.2, 3.6), "corridor/shower"],
        [Vector3(0, 1.2, -0.6), Vector3(0, 1.2, -1.4), "shower/pool hall"],
        [Vector3(0, 1.2, -25.1), Vector3(0, 1.2, -25.9), "pool hall/relax"],
    ]:
        var opening_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(check[0], check[1], 1))
        if not opening_hit.is_empty():
            _fail("Route opening blocked: " + str(check[2]))
            return
    # Anomaly: the water plane must lower and restore.
    var state = pool.get("state")
    if state == null:
        _fail("Missing loop state")
        return
    state.anomaly_id = "midnight_pool_empty_basin"
    state.apply(room, state.anomaly_id)
    if water.position.y > -0.5:
        _fail("Water not lowered for anomaly")
        return
    state.anomaly_id = ""
    state.apply(room, state.anomaly_id)
    if water.position.y < -0.1:
        _fail("Water not restored")
        return
    if not pool.has_node("Player/AnomalyDevMenu"):
        _fail("Missing dev menu")
        return
    # Loop: a correct normal decision must advance the streak, fade, and
    # return the player to the reception spawn with a fresh anomaly roll.
    player.global_position = Vector3(0, 1.02, -29.0)
    await physics_frame
    await physics_frame
    var before_streak := int(state.streak)
    if not bool(pool.call("_commit_choice", false)):
        _fail("Normal decision was rejected at the exit")
        return
    await create_timer(3.0).timeout
    await physics_frame
    if int(state.streak) != before_streak + 1:
        _fail("Correct normal decision did not advance the streak")
        return
    if int(pool.call("get_phase")) != 0:
        _fail("Loop did not return to the walking phase")
        return
    if player.global_position.z < 14.0:
        _fail("Loop did not respawn the player at reception")
        return
    pool.queue_free()
    await process_frame
    if not await _test_lobby_entry():
        return
    print("Casino Anomaly Midnight Pool QA PASS")
    root.get_node("AudioDirector").call("request_quit")


func _wait_scene(path: String, loader: Node) -> bool:
    var start := Time.get_ticks_msec()
    while Time.get_ticks_msec() - start < 45000:
        await process_frame
        if bool(loader.get("failed")):
            return false
        if not bool(loader.get("active")):
            return current_scene != null and current_scene.scene_file_path == path
    return false


func _test_lobby_entry() -> bool:
    var loader := root.get_node("SceneLoader")
    var profiles := root.get_node("ProfileManager")
    var old_slot: int = profiles.get("active_slot")
    var old_stats: Dictionary = profiles.get("stats")
    profiles.set("active_slot", 1)
    profiles.set("stats", {"classic_completions": 1})
    if not loader.call("travel_to", LOBBY_PATH) or not await _wait_scene(LOBBY_PATH, loader):
        _fail("Cannot load lobby for pool access regression")
        return false
    var lobby := current_scene as Node3D
    var door := lobby.get_node("SideGalleries/WestGallery/AccessBays/ReservedAccess_1") as Node3D
    var player := lobby.get_node("Player") as CharacterBody3D
    var camera := player.get_node("Camera3D") as Camera3D
    player.global_position = door.to_global(Vector3(0, 1.02, 2.0))
    camera.look_at(door.to_global(Vector3(0, 1.55, 0)), Vector3.UP)
    if not bool(lobby.call("_is_looking_at_access", door)):
        _fail("Pool entrance cannot be targeted")
        return false
    var interact := InputEventAction.new()
    interact.action = "casino_interact"
    interact.pressed = true
    lobby.call("_unhandled_input", interact)
    if bool(loader.get("active")) or bool(lobby.call("_midnight_pool_unlocked")):
        _fail("Pool door ignored the profile lock")
        return false
    profiles.set("stats", {"classic_completions": 1, "hotel_wing_completions": 1})
    lobby.call("_refresh_hint")
    lobby.call("_unhandled_input", interact)
    if bool(loader.get("active")) or bool(lobby.call("_midnight_pool_unlocked")):
        _fail("Frozen pool door opened after hotel completion")
        return false
    if bool(loader.call("travel_to", POOL_PATH)):
        _fail("SceneLoader accepted a non-developer visit to the frozen pool")
        return false
    profiles.set("stats", {"classic_completions": 1})
    lobby.call("_refresh_hint")
    var menu := lobby.get_node("Player/AnomalyDevMenu")
    menu.call("_open_menu")
    var button := menu.find_child("TestMidnightPool", true, false) as Button
    if not bool(menu.get("open")) or button == null or not button.visible:
        _fail("Lobby developer test entry missing")
        return false
    button.pressed.emit()
    if not bool(loader.get("active")) or not bool(loader.get("debug_visit")) or str(loader.get("target_path")) != POOL_PATH:
        _fail("Developer entry did not request isolated pool travel")
        return false
    if not await _wait_scene(POOL_PATH, loader):
        _fail("Developer pool entry did not load")
        return false
    if not bool(current_scene.get("debug_visit")) or paused:
        _fail("Developer visit lost its isolation or retained pause")
        return false
    current_scene.call("_record_completion")
    if int((profiles.get("stats") as Dictionary).get("midnight_pool_completions", 0)) != 0:
        _fail("Developer visit wrote completion progress")
        return false
    current_scene.call("_return_to_lobby")
    if not await _wait_scene(LOBBY_PATH, loader):
        _fail("Developer pool return to lobby failed")
        return false
    profiles.set("active_slot", old_slot)
    profiles.set("stats", old_stats)
    var finished_scene := current_scene
    current_scene = null
    finished_scene.queue_free()
    await process_frame
    await process_frame
    return true
