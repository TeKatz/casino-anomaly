extends SceneTree
## Hotel blockout contract; isolated in-memory profile state, no save writes.
const HOTEL = preload("res://gameplay/hotel_wing/main.tscn")
const LOBBY = preload("res://gameplay/tutorial.tscn")

func _initialize() -> void:
    call_deferred("_run")

func _fail(reason: String) -> void:
    push_error("Hotel wing QA: " + reason)
    quit(1)

func _run() -> void:
    var profiles := root.get_node("ProfileManager")
    var previous_slot: int = profiles.get("active_slot")
    var previous_stats: Dictionary = profiles.get("stats")
    var lobby := LOBBY.instantiate() as Node3D
    root.add_child(lobby)
    profiles.set("active_slot", 1)
    profiles.set("stats", {"classic_completions": 0, "completions": 9})
    if bool(lobby.call("_hotel_unlocked")):
        _fail("Other completions unlock the hotel")
        return
    profiles.set("stats", {"classic_completions": 1})
    if not bool(lobby.call("_hotel_unlocked")):
        _fail("Classic completion did not unlock the hotel")
        return
    lobby.call("_refresh_hint")
    var door := lobby.get_node("SideGalleries/EastGallery/AccessBays/ReservedAccess_3") as Node3D
    var sign := door.get_node("TemporarySign") as Label3D
    if sign.text != "HOTEL WING" and sign.text != "HOTELTRAKT":
        _fail("Unlocked hotel door sign not updated")
        return
    var lobby_player := lobby.get_node("Player") as CharacterBody3D
    lobby_player.global_position = door.to_global(Vector3(0,1.02,1.8))
    var lobby_camera := lobby_player.get_node("Camera3D") as Camera3D
    lobby_camera.look_at(door.to_global(Vector3(0,1.6,0)),Vector3.UP)
    await physics_frame
    await physics_frame
    if not bool(lobby.call("_is_looking_at_access", door)):
        _fail("Hotel entrance cannot be aimed at")
        return
    profiles.set("active_slot", 0)
    if bool(lobby.call("_hotel_unlocked")):
        _fail("Unlock leaked across profiles")
        return
    profiles.set("active_slot", previous_slot)
    profiles.set("stats", previous_stats)
    lobby.queue_free()
    await process_frame
    var hotel := HOTEL.instantiate() as Node3D
    root.add_child(hotel)
    await physics_frame
    await physics_frame
    var player := hotel.get_node("Player") as CharacterBody3D
    var probe := hotel.get_node("HotelVoxelGI") as VoxelGI
    if probe.visible and probe.data == null:
        _fail("Empty VoxelGI probe is active")
        return
    var exclude: Array[RID] = [player.get_rid()]
    var space := hotel.get_world_3d().direct_space_state
    # Sample actual ramp heights, landing, both corridors and their joins.
    var points := [
        Vector3(-0.89,0,0.3), Vector3(-0.89,0,0.0),
        Vector3(-0.89,0.8,-1.35), Vector3(-0.89,1.6,-2.7),
        Vector3(0,1.6,-3.5), Vector3(0.89,1.6,-2.7),
        Vector3(0.89,2.4,-1.35), Vector3(0.89,3.2,0.0),
        Vector3(0.89,3.2,0.3), Vector3(0,3.2,6.5)
    ]
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.34
    capsule.height = 1.87
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape = capsule
    query.exclude = exclude
    query.collision_mask = 1
    for p: Vector3 in points:
        var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*0.45,p-Vector3.UP*0.45,1,exclude))
        if hit.is_empty() or absf((hit["position"] as Vector3).y-p.y)>0.035:
            _fail("Missing or incorrect walkable surface at " + str(p))
            return
        query.transform = Transform3D(Basis.IDENTITY,p+Vector3.UP*1.16)
        if not space.intersect_shape(query,1).is_empty():
            _fail("Player headroom or route obstructed at " + str(p))
            return
    hotel.queue_free()
    await process_frame
    print("Casino Anomaly Hotel Wing blockout QA PASS")
    root.get_node("AudioDirector").call("request_quit")
