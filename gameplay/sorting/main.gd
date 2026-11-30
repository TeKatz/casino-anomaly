extends Node3D
## Sorting uses an instance of the authored hall, not a second copy of its assets.
## The rear 12 metres of the west wing are closed off by a solid staff partition.
const HallScene = preload("res://gameplay/casino/main.tscn")
const PlayerScript = preload("res://gameplay/player.gd")
const State = preload("res://gameplay/sorting/state.gd")
const ChipVisual = preload("res://gameplay/sorting/chip_visual.gd")
const Controls = preload("res://gameplay/input_bindings.gd")
const Loc = preload("res://gameplay/localization.gd")
const ButtonSkin = preload("res://ui/luminous_button.gd")
const WOOD = preload("res://assets/materials/bar_top_material.tres")
const PANEL = preload("res://assets/materials/lower_wall_material.tres")
const WALL = preload("res://assets/materials/upper_wall_material.tres")
const CUT_X := -34.0
const REACH := 3.2
const SOURCE_Z := [3.1, 6.6, 10.1]
const TARGET_Z := [4.1, 8.9]
const BENCH_LENGTH := 3.15

var state := State.new()
var hall: Node3D
var player: CharacterBody3D
var camera: Camera3D
var work: Node3D
var chips: Array[StaticBody3D] = []
var bins: Array[StaticBody3D] = []
var stacks: Array[Node3D] = []
var bin_labels: Array[Label3D] = []
var visuals := ChipVisual.new()
var held_preview: Node3D
var progress_bar: ProgressBar
var crosshair: Label
var focused: StaticBody3D
var pending_interact := false
var gold: StandardMaterial3D
var felt: StandardMaterial3D
var progress: Label
var hand: Label
var hint: Label
var message: Label
var pause_overlay: Control
var paused_for_sorting := false
var message_until := 0
var economy_label: Label
var machine_label: Label3D
var machine_light: OmniLight3D
var machine_rotor: Node3D
var shop_overlay: Control
var shop_open := false
var shop_wallet: Label
var shop_buttons: Dictionary = {}
var next_button: Button
var sorter_elapsed := 0.0
var shop_body: StaticBody3D
var sorter_body: StaticBody3D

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
    _build_partition()
    _build_stations()
    _build_equipment()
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

func _bench(at: Vector3, length: float = BENCH_LENGTH) -> Node3D:
    var bench := _body(work, at, Vector3(1.25, 0.94, length))
    # Layered cabinet, inset panels, brass kick plate and rounded-looking rail.
    _box(bench, Vector3(0, -0.035, 0), Vector3(1.10, 0.84, length - 0.18), PANEL)
    _box(bench, Vector3(0, -0.40, 0), Vector3(1.18, 0.095, length - 0.06), gold)
    _box(bench, Vector3(0, 0.425, 0), Vector3(1.25, 0.09, length), WOOD)
    _box(bench, Vector3(0, 0.478, 0), Vector3(1.02, 0.016, length - 0.18), felt)
    for side in [-1.0, 1.0]:
        _box(bench, Vector3(side * 0.59, 0.37, 0), Vector3(0.036, 0.025, length - 0.05), gold)
        for i in range(3):
            var z := (float(i) - 1.0) * (length / 3.0)
            _box(bench, Vector3(side * 0.56, -0.035, z), Vector3(0.025, 0.57, length / 3.0 - 0.11), WOOD)
            _box(bench, Vector3(side * 0.58, 0.10, z), Vector3(0.045, 0.032, 0.23), gold)
    return bench

func _station_sign(text: String, at: Vector3, yaw: float) -> void:
    var board := Node3D.new()
    board.position = at
    board.rotation.y = yaw
    work.add_child(board)
    _box(board, Vector3.ZERO, Vector3(1.85, 0.31, 0.055), gold)
    _box(board, Vector3(0, 0, 0.032), Vector3(1.77, 0.25, 0.016), PANEL)
    _sign(board, text, Vector3(0, 0, 0.044), 0.0, 0.0019)

func _work_light(x: float, z: float) -> void:
    var lamp := OmniLight3D.new()
    lamp.position = Vector3(x, 3.25, z)
    lamp.light_color = Color("#ffe4c5")
    lamp.light_energy = 1.05
    lamp.omni_range = 4.1
    work.add_child(lamp)

func _build_stations() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = State.BATCH_SEED + 1
    # Three independently reachable intake islands, 40 chips each. Cell
    # jitter and yaw add disorder without overlapping click targets.
    for station in range(SOURCE_Z.size()):
        var z_center: float = SOURCE_Z[station]
        var source := _bench(Vector3(-3.55, 0.47, z_center))
        source.name = "SourceTable_%02d" % (station + 1)
        _station_sign("%s %02d" % [Loc.t("sorting.source", self), station + 1], Vector3(-4.18, 1.48, z_center), PI / 2.0)
        _work_light(-3.55, z_center)
        for local_id in range(40):
            var id := station * 40 + local_id
            var x := -3.55 + (float(local_id % 5) - 2.0) * 0.185 + rng.randf_range(-0.012, 0.012)
            var z := z_center + (floorf(float(local_id) / 5.0) - 3.5) * 0.35 + rng.randf_range(-0.055, 0.055)
            var chip := _body(work, Vector3(x, 0.970, z), Vector3(0.15, 0.042, 0.15), 2)
            chip.name = "Chip_%03d" % id
            chip.set_meta("sorting_chip", id)
            var visual := visuals.build(chip, Vector3.ZERO, state.kind(id))
            visual.rotation.y = rng.randf_range(-PI, PI)
            chips.append(chip)
    for station in range(TARGET_Z.size()):
        var z_center: float = TARGET_Z[station]
        var target := _bench(Vector3(3.55, 0.47, z_center), 3.6)
        target.name = "SortingTable_%02d" % (station + 1)
        _station_sign("%s %02d" % [Loc.t("sorting.trays", self), station + 1], Vector3(4.18, 1.48, z_center), -PI / 2.0)
        _work_light(3.55, z_center)
        for offset in range(3):
            var k := station * 3 + offset
            var z := z_center + (float(offset) - 1.0) * 1.08
            var bin := _body(work, Vector3(3.55, 1.065, z), Vector3(0.91, 0.22, 0.98), 2)
            bin.name = "Tray_" + str(State.VALUES[k])
            bin.set_meta("sorting_bin", k)
            _box(bin, Vector3(0, -0.080, 0), Vector3(0.91, 0.05, 0.98), PANEL)
            _box(bin, Vector3(0, -0.048, 0), Vector3(0.82, 0.015, 0.89), visuals.colors[k])
            for side in [-1.0, 1.0]:
                _box(bin, Vector3(side * 0.43, -0.005, 0), Vector3(0.05, 0.18, 0.98), WOOD)
                _box(bin, Vector3(side * 0.43, 0.09, 0), Vector3(0.065, 0.025, 0.98), gold)
                _box(bin, Vector3(0, -0.005, side * 0.465), Vector3(0.81, 0.18, 0.05), WOOD)
                _box(bin, Vector3(0, 0.09, side * 0.465), Vector3(0.81, 0.025, 0.065), gold)
            var pile := Node3D.new()
            bin.add_child(pile)
            stacks.append(pile)
            bins.append(bin)
            # Four stacks of five, low enough to keep the tray target clear.
            for index in range(4):
                var sx := (float(index % 2) - 0.5) * 0.25
                var sz := (floorf(float(index) / 2.0) - 0.5) * 0.28
                _box(bin, Vector3(sx, -0.034, sz), Vector3(0.18, 0.008, 0.19), felt)
            bin_labels.append(_sign(bin, "", Vector3(0.30, 0.25, 0), -PI / 2.0, 0.0025))

func _stack_chip(k: int, index: int) -> void:
    var stack_id := floori(float(index) / 5.0)
    var height := index % 5
    var x := (float(stack_id % 2) - 0.5) * 0.25
    var z := (floorf(float(stack_id) / 2.0) - 0.5) * 0.28
    var visual := visuals.build(stacks[k], Vector3(x, -0.019 + float(height) * 0.022, z), k, true)
    # Only the top face needs a denomination label; bury previous labels.
    if height > 0:
        var previous := stacks[k].get_child(index - 1) as Node3D
        for child in previous.get_children():
            if child is Label3D:
                child.hide()
    visual.rotation.y = float(index % 3) * 0.1

func _build_equipment() -> void:
    var shop := _body(work, Vector3(3.55, 0.61, 0.75), Vector3(1.05, 1.22, 1.24), 3)
    shop.name = "EquipmentDesk"
    shop.set_meta("sorting_shop", true)
    shop_body = shop
    _box(shop, Vector3.ZERO, Vector3(1.05, 1.16, 1.24), PANEL)
    _box(shop, Vector3(0, 0.58, 0), Vector3(1.12, 0.08, 1.30), WOOD)
    _box(shop, Vector3(-0.02, 0.78, 0), Vector3(0.52, 0.36, 0.84), gold)
    _box(shop, Vector3(-0.29, 0.78, 0), Vector3(0.025, 0.31, 0.77), felt)
    _sign(shop, Loc.t("sorting.shop", self), Vector3(-0.31, 0.78, 0), -PI / 2.0, 0.002)
    _station_sign(Loc.t("sorting.shop", self), Vector3(4.10, 1.93, 0.75), -PI / 2.0)
    var machine := _body(work, Vector3(-3.55, 0.66, 0.62), Vector3(1.10, 1.32, 1.40), 3)
    machine.name = "AutomaticSorter"
    machine.set_meta("sorting_machine", true)
    sorter_body = machine
    var metal := _material(Color("#30343b"), 0.35, 0.62)
    var dark := _material(Color("#14191c"), 0.7)
    _box(machine, Vector3(0, -0.035, 0), Vector3(1.07, 1.25, 1.37), metal)
    _box(machine, Vector3(0, -0.54, 0), Vector3(1.12, 0.12, 1.40), gold)
    _box(machine, Vector3(0.56, 0.05, 0), Vector3(0.035, 0.72, 1.13), gold)
    _box(machine, Vector3(0.59, 0.05, 0), Vector3(0.035, 0.64, 1.05), dark)
    _box(machine, Vector3(0, 0.62, 0), Vector3(0.96, 0.09, 1.22), gold)
    _box(machine, Vector3(0, 0.68, 0), Vector3(0.80, 0.06, 1.06), dark)
    for side in [-1.0, 1.0]:
        _box(machine, Vector3(side * 0.43, 0.76, 0), Vector3(0.09, 0.19, 1.13), metal)
        _box(machine, Vector3(0, 0.76, side * 0.55), Vector3(0.86, 0.19, 0.09), metal)
    machine_rotor = Node3D.new()
    machine_rotor.position = Vector3(0, 0.73, 0)
    machine.add_child(machine_rotor)
    for i in range(4):
        var angle := float(i) * TAU / 4.0
        var blade := _box(machine_rotor, Vector3(cos(angle) * 0.16, 0, sin(angle) * 0.16), Vector3(0.28, 0.045, 0.05), gold)
        blade.rotation.y = -angle
    machine_label = _sign(machine, "", Vector3(0.62, 0.08, 0), PI / 2.0, 0.0024)
    machine_light = OmniLight3D.new()
    machine_light.position = Vector3(0.64, 0.50, 0)
    machine_light.omni_range = 1.5
    machine.add_child(machine_light)
    _station_sign(Loc.t("sorting.machine", self), Vector3(-4.11, 1.93, 0.62), PI / 2.0)
    _work_light(3.55, 0.75)
    _work_light(-3.55, 0.62)

func _refresh_held_preview() -> void:
    if not is_instance_valid(held_preview):
        return
    for child in held_preview.get_children():
        held_preview.remove_child(child)
        child.queue_free()
    for i in range(mini(state.held.size(), 5)):
        var visual := visuals.build(held_preview, Vector3(float(i) * 0.035, float(i) * 0.024, -float(i) * 0.005), state.kind(state.held[i]))
        visual.rotation.y = float(i) * 0.24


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
    held_preview = Node3D.new()
    held_preview.name = "HeldChipPreview"
    held_preview.position = Vector3(0.28, -0.23, -0.62)
    held_preview.rotation.x = PI / 3.0
    held_preview.scale = Vector3.ONE * 0.82
    camera.add_child(held_preview)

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
    var panel := PanelContainer.new()
    panel.position = Vector2(24, 22)
    panel.custom_minimum_size.x = 285
    panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var skin := StyleBoxFlat.new()
    skin.bg_color = Color("#171a20", 0.88)
    skin.border_color = Color("#bb9761")
    skin.set_border_width_all(1)
    skin.set_corner_radius_all(8)
    skin.content_margin_left = 16
    skin.content_margin_right = 16
    skin.content_margin_top = 12
    skin.content_margin_bottom = 12
    panel.add_theme_stylebox_override("panel", skin)
    root.add_child(panel)
    var top := VBoxContainer.new()
    top.mouse_filter = Control.MOUSE_FILTER_IGNORE
    top.add_theme_constant_override("separation", 6)
    panel.add_child(top)
    _label(top, Loc.t("sorting.title", self), 20)
    progress = _label(top, "", 19)
    progress_bar = ProgressBar.new()
    progress_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    progress_bar.max_value = State.TOTAL
    progress_bar.show_percentage = false
    progress_bar.custom_minimum_size.y = 8
    var fill := StyleBoxFlat.new()
    fill.bg_color = Color("#bfa168")
    fill.set_corner_radius_all(4)
    progress_bar.add_theme_stylebox_override("fill", fill)
    top.add_child(progress_bar)
    hand = _label(top, "", 16)
    economy_label = _label(top, "", 16)
    var center := CenterContainer.new()
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    crosshair = _label(center, "+", 22)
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
    _pause_button(menu, "sorting.restart_session", _restart)
    _pause_button(menu, "sorting.menu", _return_to_menu)
    pause_overlay.hide()
    _build_shop(root)

func _build_shop(root: Control) -> void:
    shop_overlay = ColorRect.new()
    (shop_overlay as ColorRect).color = Color("#101319", 0.94)
    root.add_child(shop_overlay)
    shop_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var scroll := ScrollContainer.new()
    shop_overlay.add_child(scroll)
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.offset_left = 36
    scroll.offset_right = -36
    scroll.offset_top = 30
    scroll.offset_bottom = -30
    var center := CenterContainer.new()
    center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.add_child(center)
    var stack := VBoxContainer.new()
    stack.custom_minimum_size.x = 480
    stack.add_theme_constant_override("separation", 6)
    center.add_child(stack)
    _label(stack, Loc.t("sorting.shop", self), 26)
    shop_wallet = _label(stack, "", 20)
    for id in State.UPGRADES:
        var button := ButtonSkin.new() as Button
        button.custom_minimum_size.y = 36
        stack.add_child(button)
        button.pressed.connect(_buy.bind(str(id)))
        shop_buttons[id] = button
    next_button = ButtonSkin.new() as Button
    next_button.text = Loc.t("sorting.next", self)
    next_button.custom_minimum_size.y = 40
    stack.add_child(next_button)
    next_button.pressed.connect(_next_shift)
    _pause_button(stack, "sorting.resume", _set_shop.bind(false))
    shop_overlay.hide()

func _refresh_shop() -> void:
    shop_wallet.text = Loc.t("sorting.wallet", self) % state.wallet
    for id in State.UPGRADES:
        var button: Button = shop_buttons[id]
        var spec: Dictionary = State.UPGRADES[id]
        var requirement: String = spec["requires"]
        var status := "%d" % int(spec["cost"])
        if state.upgrades.has(id):
            status = Loc.t("sorting.owned", self)
        elif not requirement.is_empty() and not state.upgrades.has(requirement):
            status = Loc.t("sorting.requires", self) % Loc.t("sorting.upgrade." + requirement, self)
        button.text = "%s  |  %s" % [Loc.t("sorting.upgrade." + str(id), self), status]
        button.disabled = not state.can_buy(str(id))
    next_button.disabled = not state.is_complete()

func _set_shop(value: bool) -> void:
    shop_open = value
    pending_interact = false
    shop_overlay.visible = value
    player.call("set_interaction_locked", value)
    held_preview.visible = not value
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED
    if value:
        _refresh_shop()

func _buy(id: String) -> void:
    if shop_open and state.buy(id):
        _refresh_hud()
        _refresh_shop()

func _pause_button(parent: Control, key: String, action: Callable) -> void:
    var button := ButtonSkin.new() as Button
    button.text = Loc.t(key, self)
    button.custom_minimum_size.y = 48
    parent.add_child(button)
    button.pressed.connect(action)

func _physics_process(delta: float) -> void:
    if paused_for_sorting or shop_open or not is_instance_valid(camera):
        focused = null
        pending_interact = false
        return
    var loader := get_node_or_null("/root/SceneLoader")
    if loader != null and bool(loader.get("active")):
        return
    focused = _target()
    if pending_interact:
        pending_interact = false
        _interact(focused)
    if shop_open:
        return
    if not state.queued.is_empty():
        sorter_elapsed += delta
        if sorter_elapsed >= state.sorter_interval():
            sorter_elapsed -= state.sorter_interval()
            _sort_one()
    else:
        sorter_elapsed = 0.0

func _process(delta: float) -> void:
    if paused_for_sorting or shop_open or not is_instance_valid(camera):
        return
    if not state.queued.is_empty():
        machine_rotor.rotate_y(delta * (8.0 if state.upgrades.has("turbo") else 3.5))
    hint.text = ""
    var actionable := false
    if is_instance_valid(focused):
        if focused.has_meta("sorting_chip") and focused.collision_layer != 0:
            hint.text = Loc.t("sorting.pick", self) % State.VALUES[state.kind(int(focused.get_meta("sorting_chip")))]
            if state.scoop_radius() > 0.0:
                hint.text += "  ·  " + Loc.t("sorting.scoop_hint", self)
            actionable = state.held.size() < state.capacity()
        elif focused.has_meta("sorting_bin"):
            var k := int(focused.get_meta("sorting_bin"))
            hint.text = Loc.t("sorting.bin", self) % State.VALUES[k]
            actionable = state.matching(k) > 0
        elif focused.has_meta("sorting_shop"):
            hint.text = Loc.t("sorting.shop_open", self)
            actionable = true
        elif focused.has_meta("sorting_machine"):
            var unlocked := state.upgrades.has("sorter")
            hint.text = Loc.t("sorting.machine_feed" if unlocked else "sorting.machine_locked", self)
            actionable = unlocked and not state.held.is_empty()
    crosshair.modulate = Color("#89e4a5") if actionable else Color.WHITE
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
        if shop_open:
            _set_shop(false)
        else:
            _set_paused(not paused_for_sorting)
    elif paused_for_sorting or shop_open:
        return
    elif Controls.pressed(event, "interact"):
        pending_interact = true
    elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_R:
        _return_chip()
    else:
        return
    get_viewport().set_input_as_handled()

func _pick_one(id: int) -> bool:
    if not state.pick(id):
        return false
    chips[id].hide()
    chips[id].collision_layer = 0
    return true

func _collect(id: int) -> int:
    if not _pick_one(id):
        return 0
    var picked := 1
    var radius := state.scoop_radius()
    if radius <= 0.0:
        return picked
    var center := chips[id].position
    var candidates: Array[int] = []
    for other in range(chips.size()):
        if chips[other].collision_layer == 2 and chips[other].position.distance_to(center) <= radius:
            candidates.append(other)
    candidates.sort_custom(func(a: int, b: int) -> bool:
        return chips[a].position.distance_squared_to(center) < chips[b].position.distance_squared_to(center))
    for other in candidates:
        if state.held.size() >= state.capacity():
            break
        if _pick_one(other):
            picked += 1
    return picked

func _interact(target: StaticBody3D) -> void:
    if target == null:
        return
    if target.has_meta("sorting_shop"):
        _set_shop(true)
    elif target.has_meta("sorting_machine"):
        if not state.upgrades.has("sorter"):
            _feedback("sorting.machine_locked")
        elif state.held.is_empty():
            _feedback("sorting.need_chip")
        else:
            var count := state.enqueue()
            _refresh_hud()
            _feedback("sorting.queued", count)
    elif target.has_meta("sorting_chip"):
        var id := int(target.get_meta("sorting_chip"))
        var count := _collect(id)
        if count > 0:
            _refresh_hud()
            _feedback("sorting.collected", count)
        elif state.held.size() >= state.capacity():
            _feedback("sorting.full_hand")
    elif target.has_meta("sorting_bin"):
        var k := int(target.get_meta("sorting_bin"))
        if state.held.is_empty():
            _feedback("sorting.need_chip")
        else:
            var first := state.counts[k]
            var moved := state.deposit(k)
            if moved.is_empty():
                _feedback("sorting.wrong")
                return
            for i in range(moved.size()):
                _stack_chip(k, first + i)
            _refresh_hud()
            _feedback("sorting.complete" if state.is_complete() else "sorting.batch", moved.size())

func _sort_one() -> void:
    var id := state.process_one()
    if id < 0:
        return
    var k := state.kind(id)
    _stack_chip(k, state.counts[k] - 1)
    _refresh_hud()
    if state.is_complete():
        _feedback("sorting.complete")

func _return_chip() -> void:
    var ids := state.return_held()
    for id in ids:
        chips[id].show()
        chips[id].collision_layer = 2
    if not ids.is_empty():
        _refresh_hud()
        _feedback("sorting.returned")

func _refresh_hud() -> void:
    progress.text = Loc.t("sorting.progress", self) % [state.sorted.size(), State.TOTAL]
    progress_bar.value = state.sorted.size()
    var values: Array[String] = []
    for k in range(State.VALUES.size()):
        var count := state.matching(k)
        if count > 0:
            values.append("%s×%d" % [State.VALUES[k], count])
    hand.text = Loc.t("sorting.capacity", self) % [state.held.size(), state.capacity()]
    if not values.is_empty():
        hand.text += "\n" + "  ·  ".join(values)
    for k in range(bins.size()):
        bin_labels[k].text = "%s  |  %d / %d" % [State.VALUES[k], state.counts[k], State.PER_KIND]
        bin_labels[k].modulate = Color("#8be4a5") if state.counts[k] == State.PER_KIND else Color("#f5e3b9")
    economy_label.text = Loc.t("sorting.economy", self) % [state.shift, state.wallet, state.queued.size()]
    if state.upgrades.has("sorter"):
        machine_label.text = Loc.t("sorting.machine_count", self) % state.queued.size()
        machine_light.light_color = Color("#83e7a4") if state.queued.is_empty() else Color("#ffcf76")
        machine_light.light_energy = 0.65
    else:
        machine_label.text = Loc.t("sorting.locked", self)
        machine_light.light_color = Color("#d98272")
        machine_light.light_energy = 0.45
    _refresh_held_preview()

func _feedback(key: String, count: int = 0) -> void:
    message.text = Loc.t(key, self) % count if key in ["sorting.batch", "sorting.collected", "sorting.queued"] else Loc.t(key, self)
    message.modulate = Color("#f3aa97") if key in ["sorting.wrong", "sorting.full_hand", "sorting.need_chip", "sorting.machine_locked"] else Color("#a5e8b3")
    message_until = Time.get_ticks_msec() + 2600


func _set_paused(value: bool) -> void:
    paused_for_sorting = value
    pending_interact = false
    if is_instance_valid(held_preview):
        held_preview.visible = not value
    player.call("set_interaction_locked", value)
    pause_overlay.visible = value
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED

func _reset_board() -> void:
    sorter_elapsed = 0.0
    for id in range(chips.size()):
        var chip := chips[id]
        for child in chip.get_children():
            if child is Node3D and not child is CollisionShape3D:
                chip.remove_child(child)
                child.queue_free()
        var visual := visuals.build(chip, Vector3.ZERO, state.kind(id))
        visual.rotation.y = float(id % 19) * 0.33
        chip.show()
        chip.collision_layer = 2
    for pile in stacks:
        for child in pile.get_children():
            pile.remove_child(child)
            child.queue_free()
    player.position = Vector3(0, 0.06, 11)
    player.rotation = Vector3.ZERO
    camera.rotation = Vector3.ZERO
    message.text = ""
    _refresh_hud()

func _next_shift() -> void:
    if not shop_open or not state.next_shift():
        return
    _reset_board()
    _set_shop(false)
    _feedback("sorting.shift_started")

func _restart() -> void:
    state.reset()
    _reset_board()
    _set_paused(false)

func _return_to_menu() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    get_tree().change_scene_to_file("res://ui/menu.tscn")
