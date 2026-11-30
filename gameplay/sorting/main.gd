extends Node3D
## Sorting uses an instance of the authored hall, not a second copy of its assets.
## The rear 12 metres of the west wing are closed off by a solid staff partition.
const HallScene = preload("res://gameplay/casino/main.tscn")
const PlayerScript = preload("res://gameplay/player.gd")
const State = preload("res://gameplay/sorting/state.gd")
const Controls = preload("res://gameplay/input_bindings.gd")
const Loc = preload("res://gameplay/localization.gd")
const ButtonSkin = preload("res://ui/luminous_button.gd")
const WOOD = preload("res://assets/materials/bar_top_material.tres")
const PANEL = preload("res://assets/materials/lower_wall_material.tres")
const WALL = preload("res://assets/materials/upper_wall_material.tres")
const CUT_X := -34.0
const CHIP_COLORS := [Color("#e6dfcc"), Color("#c54048"), Color("#3d995d"), Color("#393b45")]
const REACH := 3.2

var state := State.new()
var hall: Node3D
var player: CharacterBody3D
var camera: Camera3D
var work: Node3D
var chips: Array[StaticBody3D] = []
var bins: Array[StaticBody3D] = []
var stacks: Array[Node3D] = []
var bin_labels: Array[Label3D] = []
var chip_materials: Array[StandardMaterial3D] = []
var gold: StandardMaterial3D
var felt: StandardMaterial3D
var progress: Label
var hand: Label
var hint: Label
var message: Label
var pause_overlay: Control
var paused_for_sorting := false
var message_until := 0

func _ready() -> void:
    hall = HallScene.instantiate() as Node3D
    hall.name = "SortingHall"
    hall.set_meta("_sorting_mode", true)
    # Strip run-specific objects before any child enters the tree.
    for node_name in ["Player", "LoopController", "RoomSoundscape", "StreamingPortals", "VoxelGIRig", "NeonLevelSign", "ObjectiveHUD"]:
        var node := hall.get_node_or_null(node_name)
        if node != null:
            node.free()
    var slots := hall.get_node_or_null("SlotMachines")
    if slots != null:
        for child in slots.get_children():
            child.free()
    # The imported hero slot is stored outside SlotMachines in the authored map.
    for node in hall.find_children("*", "", true, false):
        if not is_instance_valid(node):
            continue
        if str(node.get_meta("source_asset", "")) == "retro_slot_machine" or str(node.name).begins_with("RetroSlot"):
            node.free()
    var world := hall.get_node_or_null("WorldEnvironment") as WorldEnvironment
    if world != null and world.environment != null:
        world.environment = world.environment.duplicate() as Environment
    add_child(hall)
    work = Node3D.new()
    work.name = "SortingWorkspace"
    hall.add_child(work)
    gold = _material(Color("#c5a16b"), 0.4, 0.65)
    felt = _material(Color("#244839"), 0.95)
    for color in CHIP_COLORS:
        chip_materials.append(_material(color, 0.48))
    _build_partition()
    _build_stations()
    _build_player()
    _build_hud()
    _refresh_hud()

func _material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    material.metallic = metallic
    return material

func _box(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    instance.mesh = mesh
    instance.material_override = material
    instance.position = at
    parent.add_child(instance)
    return instance

func _body(parent: Node3D, at: Vector3, size: Vector3, layer: int = 1) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.position = at
    body.collision_layer = layer
    body.collision_mask = 0
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    parent.add_child(body)
    return body

func _sign(parent: Node3D, text: String, at: Vector3, yaw: float = 0.0, pixel: float = 0.003) -> Label3D:
    var label := Label3D.new()
    label.text = text
    label.position = at
    label.rotation.y = yaw
    label.font_size = 56
    label.pixel_size = pixel
    label.modulate = Color("#f5e3b9")
    label.outline_size = 6
    parent.add_child(label)
    return label

func _build_partition() -> void:
    var wall_body := _body(work, Vector3(CUT_X, 3.0, -6.5), Vector3(0.35, 6.0, 13.4))
    wall_body.name = "WestWingPartition"
    _box(wall_body, Vector3.ZERO, Vector3(0.35, 6.0, 13.4), WALL)
    _box(wall_body, Vector3(0.19, -1.95, 0), Vector3(0.12, 2.0, 13.0), PANEL)
    _box(wall_body, Vector3(0.26, 2.78, 0), Vector3(0.14, 0.19, 13.0), gold)
    _sign(wall_body, Loc.t("sorting.closed", self), Vector3(0.28, 0.3, 0), PI / 2.0, 0.005)

func _bench(at: Vector3) -> Node3D:
    var bench := _body(work, at, Vector3(1.05, 0.94, 3.4))
    _box(bench, Vector3(0, -0.035, 0), Vector3(0.95, 0.87, 3.25), PANEL)
    _box(bench, Vector3(0, 0.435, 0), Vector3(1.05, 0.07, 3.4), WOOD)
    _box(bench, Vector3(0, 0.478, 0), Vector3(0.86, 0.016, 3.23), felt)
    return bench

func _build_stations() -> void:
    var source := _bench(Vector3(-3.55, 0.47, 8.6))
    source.name = "SourceTable"
    var target := _bench(Vector3(3.55, 0.47, 8.6))
    target.name = "SortingTable"
    _sign(work, Loc.t("sorting.source", self), Vector3(-4.05, 1.65, 8.6), PI / 2.0)
    _sign(work, Loc.t("sorting.trays", self), Vector3(4.05, 1.65, 8.6), -PI / 2.0)
    # Dedicated warm work lighting; the original hall lights remain shared.
    for x in [-3.55, 3.55]:
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(x, 3.25, 8.6)
        lamp.light_color = Color("#ffe4c5")
        lamp.light_energy = 1.35
        lamp.omni_range = 5.0
        work.add_child(lamp)
    for i in range(State.TOTAL):
        var x := -3.55 + (float(i % 4) - 1.5) * 0.19
        var z := 8.6 + (floorf(float(i) / 4.0) - 2.0) * 0.51
        var chip := _body(work, Vector3(x, 0.986, z), Vector3(0.15, 0.055, 0.15), 2)
        chip.name = "Chip_%02d" % i
        chip.set_meta("sorting_chip", i)
        _chip_visual(chip, Vector3.ZERO, state.kind(i))
        chips.append(chip)
    for k in range(State.VALUES.size()):
        var z := 8.6 + (float(k) - 1.5) * 0.77
        var bin := _body(work, Vector3(3.55, 1.025, z), Vector3(0.76, 0.13, 0.68), 2)
        bin.name = "Tray_" + str(State.VALUES[k])
        bin.set_meta("sorting_bin", k)
        _box(bin, Vector3(0, -0.025, 0), Vector3(0.76, 0.045, 0.68), chip_materials[k])
        for side in [-1.0, 1.0]:
            _box(bin, Vector3(side * 0.355, 0.025, 0), Vector3(0.05, 0.09, 0.68), gold)
            _box(bin, Vector3(0, 0.025, side * 0.315), Vector3(0.66, 0.09, 0.05), gold)
        var pile := Node3D.new()
        bin.add_child(pile)
        stacks.append(pile)
        bins.append(bin)
        bin_labels.append(_sign(bin, "", Vector3(0.18, 0.34, 0), -PI / 2.0, 0.0025))

func _chip_visual(parent: Node3D, at: Vector3, kind: int) -> void:
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.064
    mesh.bottom_radius = 0.064
    mesh.height = 0.019
    mesh.radial_segments = 24
    var chip := MeshInstance3D.new()
    chip.mesh = mesh
    chip.material_override = chip_materials[kind]
    chip.position = at
    parent.add_child(chip)
    var center := CylinderMesh.new()
    center.top_radius = 0.045
    center.bottom_radius = 0.045
    center.height = 0.0015
    center.radial_segments = 24
    var insert := MeshInstance3D.new()
    insert.mesh = center
    insert.material_override = gold
    insert.position = at + Vector3(0, 0.0105, 0)
    parent.add_child(insert)
    var value := Label3D.new()
    value.text = State.VALUES[kind]
    value.font_size = 38
    value.pixel_size = 0.0011
    value.modulate = Color("#241d17")
    value.outline_size = 0
    value.rotation.x = -PI / 2.0
    value.position = at + Vector3(0, 0.012, 0)
    parent.add_child(value)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PlayerScript)
    player.set_meta("_sorting_player", true)
    player.position = Vector3(0, 0.06, 11.0)
    var shape := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.32
    capsule.height = 1.78
    shape.shape = capsule
    shape.position.y = 0.89
    player.add_child(shape)
    camera = Camera3D.new()
    camera.name = "Camera3D"
    camera.position.y = 1.63
    camera.current = true
    player.add_child(camera)
    hall.add_child(player)
    camera.make_current()

func _label(parent: Control, text: String, size: int) -> Label:
    var label := Label.new()
    label.text = text
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", Color("#f5e3b9"))
    label.add_theme_color_override("font_outline_color", Color("#17120c"))
    label.add_theme_constant_override("outline_size", 5)
    parent.add_child(label)
    return label

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.name = "SortingHUD"
    layer.layer = 45
    add_child(layer)
    var root := Control.new()
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(root)
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var top := VBoxContainer.new()
    top.position = Vector2(26, 22)
    top.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(top)
    _label(top, Loc.t("sorting.title", self), 26)
    progress = _label(top, "", 23)
    hand = _label(top, "", 18)
    var center := CenterContainer.new()
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _label(center, "+", 22)
    var bottom := VBoxContainer.new()
    bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(bottom)
    bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    bottom.offset_top = -126
    bottom.offset_bottom = -18
    hint = _label(bottom, "", 20)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message = _label(bottom, "", 18)
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    var help := _label(bottom, Loc.t("sorting.help", self) % Controls.hint(self), 16)
    help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

    pause_overlay = ColorRect.new()
    (pause_overlay as ColorRect).color = Color("#121018", 0.88)
    root.add_child(pause_overlay)
    pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var pause_center := CenterContainer.new()
    pause_overlay.add_child(pause_center)
    pause_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var menu := VBoxContainer.new()
    menu.custom_minimum_size.x = 340
    menu.add_theme_constant_override("separation", 14)
    pause_center.add_child(menu)
    var title := _label(menu, Loc.t("sorting.pause", self), 26)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _pause_button(menu, "sorting.resume", _set_paused.bind(false))
    _pause_button(menu, "sorting.restart", _restart)
    _pause_button(menu, "sorting.menu", _return_to_menu)
    pause_overlay.hide()

func _pause_button(parent: Control, key: String, action: Callable) -> void:
    var button := ButtonSkin.new() as Button
    button.text = Loc.t(key, self)
    button.custom_minimum_size.y = 48
    parent.add_child(button)
    button.pressed.connect(action)

func _process(_delta: float) -> void:
    if paused_for_sorting or not is_instance_valid(camera):
        return
    hint.text = ""
    var hit := _target()
    if hit != null:
        if hit.has_meta("sorting_chip"):
            hint.text = Loc.t("sorting.pick", self) % State.VALUES[state.kind(int(hit.get_meta("sorting_chip")))]
        elif hit.has_meta("sorting_bin"):
            hint.text = Loc.t("sorting.bin", self) % State.VALUES[int(hit.get_meta("sorting_bin"))]
    if not state.is_complete() and Time.get_ticks_msec() > message_until:
        message.text = ""

func _target() -> StaticBody3D:
    var from := camera.global_position
    var query := PhysicsRayQueryParameters3D.create(from, from - camera.global_transform.basis.z * REACH, 3, [player.get_rid()])
    var result := camera.get_world_3d().direct_space_state.intersect_ray(query)
    return result.get("collider") as StaticBody3D

func _unhandled_input(event: InputEvent) -> void:
    if not is_instance_valid(player):
        return
    var loader := get_node_or_null("/root/SceneLoader")
    if loader != null and bool(loader.get("active")):
        return
    if Controls.pressed(event, "pause"):
        _set_paused(not paused_for_sorting)
    elif paused_for_sorting:
        return
    elif Controls.pressed(event, "interact"):
        _interact(_target())
    elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_R:
        _return_chip()
    else:
        return
    get_viewport().set_input_as_handled()

func _interact(target: StaticBody3D) -> void:
    if target == null:
        return
    if target.has_meta("sorting_chip"):
        var id := int(target.get_meta("sorting_chip"))
        if state.pick(id):
            chips[id].hide()
            chips[id].collision_layer = 0
            _refresh_hud()
        else:
            _feedback("sorting.full_hand")
    elif target.has_meta("sorting_bin"):
        var k := int(target.get_meta("sorting_bin"))
        if state.held < 0:
            _feedback("sorting.need_chip")
        elif state.deposit(k):
            _chip_visual(stacks[k], Vector3(0, 0.045 + float(state.counts[k] - 1) * 0.022, 0), k)
            _refresh_hud()
            _feedback("sorting.complete" if state.is_complete() else "sorting.success")
        else:
            _feedback("sorting.wrong")

func _return_chip() -> void:
    var id := state.return_held()
    if id >= 0:
        chips[id].show()
        chips[id].collision_layer = 2
        _refresh_hud()
        _feedback("sorting.returned")

func _refresh_hud() -> void:
    progress.text = Loc.t("sorting.progress", self) % [state.sorted.size(), State.TOTAL]
    hand.text = Loc.t("sorting.empty", self) if state.held < 0 else Loc.t("sorting.held", self) % State.VALUES[state.kind(state.held)]
    for k in range(bins.size()):
        bin_labels[k].text = "%s  |  %d / 5" % [State.VALUES[k], state.counts[k]]

func _feedback(key: String) -> void:
    message.text = Loc.t(key, self)
    message_until = Time.get_ticks_msec() + 2600

func _set_paused(value: bool) -> void:
    paused_for_sorting = value
    player.call("set_interaction_locked", value)
    pause_overlay.visible = value
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED

func _restart() -> void:
    state.reset()
    for chip in chips:
        chip.show()
        chip.collision_layer = 2
    for pile in stacks:
        for child in pile.get_children():
            child.queue_free()
    player.position = Vector3(0, 0.06, 11)
    player.rotation = Vector3.ZERO
    camera.rotation = Vector3.ZERO
    message.text = ""
    _refresh_hud()
    _set_paused(false)

func _return_to_menu() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    get_tree().change_scene_to_file("res://ui/menu.tscn")
