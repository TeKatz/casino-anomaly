extends SceneTree
## Offline Hotel Wing bake from the saved, editable room scene.
## Requires a real Forward+ rendering device. Never edits the room scene.
const Targets = preload("res://addons/casino_model_preview/voxel_bake_targets.gd")

func _initialize() -> void:
    call_deferred("_bake")

func _fail(message: String) -> void:
    push_error("Hotel VoxelGI bake: " + message)
    quit(1)

func _bake() -> void:
    if DisplayServer.get_name() == "headless" or RenderingServer.get_rendering_device() == null:
        _fail("Forward+ GPU required; run WITHOUT --headless.")
        return
    var packed := load(Targets.HOTEL_ROOM) as PackedScene
    if packed == null:
        _fail("Cannot load saved Hotel Wing room.")
        return
    var scene := packed.instantiate() as Node3D
    if scene == null:
        _fail("Cannot instantiate Hotel Wing.")
        return
    var probe := scene.get_node_or_null("HotelVoxelGI") as VoxelGI
    if probe == null:
        scene.free()
        _fail("Missing HotelVoxelGI probe.")
        return
    # Skyline is outside the interior bake and must not contribute fake
    # window emissions or distant geometry. This is a temporary instance.
    var city := scene.get_node_or_null("CityExterior")
    if city != null:
        city.free()
    root.add_child(scene)
    await process_frame
    await process_frame
    for child in scene.find_children("*", "Light3D", true, false):
        var light := child as Light3D
        if not light.is_visible_in_tree():
            light.light_bake_mode = Light3D.BAKE_DISABLED
    # Preserve authored mesh GI flags; do not turn moving geometry or
    # disabled meshes into baked static blockers.
    for floor_name: String in ["GroundFloor", "UpperFloor"]:
        var lift := scene.get_node(floor_name + "/Elevator")
        lift.call("set_open_immediate", true)
    probe.data = null
    probe.visible = true
    await process_frame
    print("Hotel Wing VoxelGI baking: ", probe.size, " subdivisions=", probe.subdiv)
    probe.bake(scene)
    if probe.data == null or probe.data.get_data_cells().is_empty() or probe.data.get_octree_cells().is_empty():
        _fail("Bake contains no voxel cells; previous output unchanged.")
        return
    probe.data.interior = true
    probe.data.energy = 0.72
    probe.data.propagation = 0.42
    probe.data.use_two_bounces = true
    probe.data.bias = 0.70
    probe.data.normal_bias = 0.25
    var temporary := "res://.godot/hotel_wing.pending-" + str(OS.get_process_id()) + ".res"
    var result := ResourceSaver.save(probe.data, temporary)
    if result != OK:
        DirAccess.remove_absolute(temporary)
        _fail("Cannot save temporary bake: " + str(result))
        return
    var verified := ResourceLoader.load(temporary, "VoxelGIData", ResourceLoader.CACHE_MODE_IGNORE) as VoxelGIData
    if verified == null or verified.get_data_cells().is_empty() or verified.get_octree_cells().is_empty():
        DirAccess.remove_absolute(temporary)
        _fail("Saved bake failed validation.")
        return
    result = DirAccess.rename_absolute(temporary, Targets.HOTEL_OUTPUT)
    if result != OK:
        DirAccess.remove_absolute(temporary)
        _fail("Cannot replace bake resource: " + str(result))
        return
    print("Saved ", Targets.HOTEL_OUTPUT, " cells=", verified.get_data_cells().size())
    print("Casino Anomaly Hotel Wing VoxelGI OFFLINE BAKE PASS")
    scene.queue_free()
    await process_frame
    quit(0)
