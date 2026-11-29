extends SceneTree
## Midnight Pool architectural and loop QA.
const POOL = preload("res://gameplay/midnight_pool/main.tscn")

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
    var exit_script = exit_door.get_script()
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
    print("Casino Anomaly Midnight Pool QA PASS")
    root.get_node("AudioDirector").call("request_quit")
