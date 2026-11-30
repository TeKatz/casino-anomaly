extends Node3D
## Sorting uses an instance of the authored hall, not a second copy of its assets.
## The rear 12 metres of the west wing are closed off by a solid staff partition.
const HallScene = preload("res://gameplay/casino/main.tscn")
const PlayerScript = preload("res://gameplay/player.gd")
const State = preload("res://gameplay/sorting/state.gd")
const ChipVisual = preload("res://gameplay/sorting/chip_visual.gd")
const ChipField = preload("res://gameplay/sorting/chip_field.gd")
const SaveStore = preload("res://gameplay/sorting/save_store.gd")
const SortingSfx = preload("res://gameplay/sorting/sorting_sfx.gd")
const Controls = preload("res://gameplay/input_bindings.gd")
const Loc = preload("res://gameplay/localization.gd")
const ButtonSkin = preload("res://ui/luminous_button.gd")
const UI = preload("res://gameplay/sorting/sorting_ui.gd")
const MenuStyle = preload("res://ui/menu_style.gd")
const MenuIcons = preload("res://ui/menu_icons.gd")
const Dressing = preload("res://gameplay/sorting/workspace_dressing.gd")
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
var field := ChipField.new()
var sfx := SortingSfx.new()
var source_poses: Array[Transform3D] = []
var source_shape := BoxShape3D.new()
var source_groups: Dictionary = {}
var save_enabled := false
var save_dirty := false
var save_clock := 0.0
var save_status: Label
var reset_dialog: ConfirmationDialog
var preview_signature := ""
var pickup_fx_count := 0
var active_pickup_fx: Array[Node3D] = []
var tool_preview: Node3D
var cards: Array[StaticBody3D] = []
var card_bins: Array[StaticBody3D] = []
var card_sources: Array[Vector3] = []
var card_labels: Array[Label3D] = []
var card_status: Label
var card_progress: ProgressBar
var capacity_bar: ProgressBar
var wallet_label: Label
var shift_label: Label
var denomination_counts: Array[Label] = []
var denomination_panels: Array[PanelContainer] = []
var prompt_panel: PanelContainer
var prompt_key: Label
var toast_panel: PanelContainer
var toast_icon: TextureRect
var save_icon: TextureRect
var shop_status: Dictionary = {}
var shop_cost: Dictionary = {}
var shop_cards: Dictionary = {}
var hud_root: Control
var focus_marker: MeshInstance3D
var focus_material: StandardMaterial3D
var machine_indicators: Array[MeshInstance3D] = []
var machine_status_material: StandardMaterial3D
var bin_status_materials: Array[StandardMaterial3D] = []
var bin_flash: Array[float] = []
var dressing := Dressing.new()

func _ready() -> void:
    save_enabled = DisplayServer.get_name() != "headless"
    if save_enabled:
        SaveStore.load_state(state)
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
    felt = dressing.felt_material()
    dressing.configure(gold, felt, WOOD, PANEL)
    field.name = "ChipField"
    work.add_child(field)
    field.configure(visuals, state)
    source_shape.size = Vector3(0.145, 0.042, 0.145)
    add_child(sfx)
    _build_partition()
    _build_stations()
    _sync_board(false)
    _build_equipment()
    _build_cards()
    dressing.decorate_workspace(work)
    _build_focus_marker()
    _sync_cards()
    _build_player()
    _build_hud()
    _refresh_hud()
    if state.is_complete():
        _feedback("sorting.complete")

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
    dressing.bench(bench, length)
    return bench

func _station_sign(text: String, at: Vector3, yaw: float) -> void:
    var board := Node3D.new()
    board.position = at
    board.rotation.y = yaw
    work.add_child(board)
    dressing.sign_frame(board)
    _sign(board, text, Vector3(0, 0, 0.054), 0.0, 0.0019)

func _work_light(x: float, z: float) -> void:
    var lamp := OmniLight3D.new()
    lamp.position = Vector3(x, 3.25, z)
    lamp.light_color = Color("#ffe4c5")
    lamp.light_energy = 1.10
    lamp.omni_range = 4.1
    work.add_child(lamp)
    dressing.task_fixture(work, Vector3(x, 3.25, z))

func _spawn_chip(at: Vector3, yaw: float, surface: String) -> void:
    var id := chips.size()
    var chip := StaticBody3D.new()
    chip.name = "Chip_%04d" % id
    chip.position = at
    chip.collision_layer = 2
    chip.collision_mask = 0
    chip.set_meta("sorting_chip", id)
    chip.set_meta("sorting_surface", surface)
    var collision := CollisionShape3D.new()
    collision.shape = source_shape
    chip.add_child(collision)
    work.add_child(chip)
    chips.append(chip)
    source_poses.append(Transform3D(Basis(Vector3.UP, yaw), at))
    if not source_groups.has(surface):
        source_groups[surface] = []
    source_groups[surface].append(id)

func _build_stations() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = State.BATCH_SEED + 1
    # 240 table chips: 80 per intake, 5 columns by 16 rows.
    for station in range(SOURCE_Z.size()):
        var z_center: float = SOURCE_Z[station]
        var source := _bench(Vector3(-3.55, 0.47, z_center))
        source.name = "SourceTable_%02d" % (station + 1)
        _station_sign("%s %02d" % [Loc.t("sorting.source", self), station + 1], Vector3(-4.18, 1.48, z_center), PI / 2.0)
        _work_light(-3.55, z_center)
        for local_id in range(80):
            var x := -3.55 + (float(local_id % 5) - 2.0) * 0.185 + rng.randf_range(-0.009, 0.009)
            var z := z_center + (floorf(float(local_id) / 5.0) - 7.5) * 0.18 + rng.randf_range(-0.009, 0.009)
            _spawn_chip(Vector3(x, 0.970, z), rng.randf_range(-PI, PI), "table_%d" % station)
    # 120 chips in two low wooden intake crates, away from the floor patch.
    for crate_id in range(2):
        var cx := -1.85 if crate_id == 0 else 1.85
        var crate := _body(work, Vector3(cx, 0.095, 0.10), Vector3(1.80, 0.19, 1.17))
        crate.name = "IntakeCrate_%d" % crate_id
        _box(crate, Vector3(0, -0.035, 0), Vector3(1.8, 0.12, 1.17), PANEL)
        _box(crate, Vector3(0, 0.032, 0), Vector3(1.65, 0.025, 1.01), felt)
        for side in [-1.0, 1.0]:
            _box(crate, Vector3(side * 0.865, 0.035, 0), Vector3(0.07, 0.18, 1.17), WOOD)
            _box(crate, Vector3(0, 0.035, side * 0.55), Vector3(1.65, 0.18, 0.07), WOOD)
        dressing.crate_details(crate)
        # Collider top must not block a ray toward the chips on the inset.
        var shape_node := crate.get_child(0) as CollisionShape3D
        var shape := BoxShape3D.new()
        shape.size = Vector3(1.8, 0.13, 1.17)
        shape_node.shape = shape
        shape_node.position.y = -0.03
        for local_id in range(60):
            var x := cx + (float(local_id % 10) - 4.5) * 0.163 + rng.randf_range(-0.005, 0.005)
            var z := 0.10 + (floorf(float(local_id) / 10.0) - 2.5) * 0.16 + rng.randf_range(-0.005, 0.005)
            _spawn_chip(Vector3(x, 0.152, z), rng.randf_range(-PI, PI), "crate_%d" % crate_id)
    # 840 floor chips across the clear entry aisle. Jittered cells keep
    # the proxies individually selectable; carpet and wood have different heights.
    for row in range(35):
        for col in range(24):
            var x := (float(col) - 11.5) * 0.18 + (0.023 if row % 2 == 0 else -0.023) + rng.randf_range(-0.014, 0.014)
            # Uneven bands of dense spills, with clear breathing space between them.
            var band_gap := float(floori(float(row) / 7.0)) * 0.24
            var z := 1.65 + float(row) * 0.26 + band_gap + rng.randf_range(-0.047, 0.047)
            var y := 0.047 if absf(x) <= 1.57 else 0.019
            _spawn_chip(Vector3(x, y, z), rng.randf_range(-PI, PI), "floor")
    assert(chips.size() == State.TOTAL)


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
            # Twenty lanes of ten chips fit inside each original tray.
            for index in range(20):
                var sx := (float(index % 4) - 1.5) * 0.18
                var sz := (floorf(float(index) / 4.0) - 2.0) * 0.17
                _box(bin, Vector3(sx, -0.034, sz), Vector3(0.15, 0.008, 0.15), felt)
            var status_mat := dressing.tray_details(bin, visuals.colors[k], State.VALUES[k])
            bin_status_materials.append(status_mat)
            bin_flash.append(0.0)
            bin_labels.append(_sign(bin, "", Vector3(-0.48, 0.22, 0), -PI / 2.0, 0.0025))

func _stack_chip(id: int, k: int, index: int) -> void:
    var stack_id := floori(float(index) / 10.0)
    var height := index % 10
    var x := (float(stack_id % 4) - 1.5) * 0.18
    var z := (floorf(float(stack_id) / 4.0) - 2.0) * 0.17
    var at := bins[k].position + Vector3(x, -0.019 + float(height) * 0.022, z)
    field.set_chip(id, Transform3D(Basis(Vector3.UP, float(index % 3) * 0.1), at))

func _sync_board(reconfigure: bool = true) -> void:
    if reconfigure:
        field.configure(visuals, state)
    for id in range(chips.size()):
        var available := not state.sorted.has(id) and not state.held.has(id) and not state.queued.has(id)
        chips[id].visible = available
        chips[id].collision_layer = 2 if available else 0
        field.set_chip(id, source_poses[id], available)
    var positions: Array[int] = [0, 0, 0, 0, 0, 0]
    for id in state.sorted:
        var k: int = state.kind(id)
        _stack_chip(id, k, positions[k])
        positions[k] += 1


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
    dressing.shop_details(shop)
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
    machine_status_material = dressing.machine_details(machine)
    _station_sign(Loc.t("sorting.machine", self), Vector3(-4.11, 1.93, 0.62), PI / 2.0)
    _work_light(3.55, 0.75)
    _work_light(-3.55, 0.62)

func _build_cards() -> void:
    var source := _bench(Vector3(-3.55, 0.47, -2.95), 2.4)
    source.name = "CardIntake"
    var target := _bench(Vector3(3.55, 0.47, -2.95), 2.4)
    target.name = "CardSorting"
    _station_sign(Loc.t("sorting.card_source", self), Vector3(-4.18, 1.48, -2.95), PI / 2.0)
    _station_sign(Loc.t("sorting.card_trays", self), Vector3(4.18, 1.48, -2.95), -PI / 2.0)
    _work_light(-3.55, -2.95)
    _work_light(3.55, -2.95)
    var order: Array[int] = []
    for id in range(State.CARD_IDS.size()):
        order.append(id)
    var rng := RandomNumberGenerator.new()
    rng.seed = State.BATCH_SEED + 44
    for i in range(order.size() - 1, 0, -1):
        var j := rng.randi_range(0, i)
        var old := order[i]
        order[i] = order[j]
        order[j] = old
    for id in range(State.CARD_IDS.size()):
        var cell := order.find(id)
        var at := Vector3(-3.55 + (float(cell % 4) - 1.5) * 0.23, 0.965,
            -2.95 + (floorf(float(cell) / 4.0) - 1.5) * 0.44)
        var body := _body(work, at, Vector3(0.20, 0.040, 0.29), 2)
        body.name = "PlayingCard_%02d" % id
        body.set_meta("sorting_card", id)
        var path := "res://models/playing_cards/individual/card_%02d.gltf" % State.CARD_IDS[id]
        var model := load(path) as PackedScene
        if model != null:
            var card := model.instantiate() as Node3D
            card.scale = Vector3.ONE * 0.32
            card.rotation.y = rng.randf_range(-0.15, 0.15)
            body.add_child(card)
        else:
            _box(body, Vector3.ZERO, Vector3(0.16, 0.003, 0.25), _material(Color("#f4e7cf"), 0.8))
            var label := _sign(body, state.card_name(id), Vector3(0, 0.004, 0), 0.0, 0.0014)
            label.rotation.x = -PI / 2.0
            label.modulate = Color("#401b1c")
        cards.append(body)
        card_sources.append(at)
    for k in range(State.CARD_SUITS.size()):
        var z := -2.95 + (float(k) - 1.5) * 0.52
        var tray := _body(work, Vector3(3.55, 1.015, z), Vector3(0.84, 0.12, 0.48), 2)
        tray.name = "CardTray_%d" % k
        tray.set_meta("sorting_card_bin", k)
        _box(tray, Vector3(0, -0.035, 0), Vector3(0.84, 0.045, 0.48), PANEL)
        _box(tray, Vector3(0, -0.008, 0), Vector3(0.76, 0.012, 0.40), felt)
        for side in [-1.0, 1.0]:
            _box(tray, Vector3(side * 0.40, 0.015, 0), Vector3(0.035, 0.06, 0.48), gold)
            _box(tray, Vector3(0, 0.015, side * 0.22), Vector3(0.76, 0.06, 0.035), gold)
        dressing.card_tray_details(tray, k)
        card_bins.append(tray)
        card_labels.append(_sign(tray, "", Vector3(0.31, 0.19, 0), -PI / 2.0, 0.0022))

func _sync_cards() -> void:
    for id in range(cards.size()):
        cards[id].position = card_sources[id]
        cards[id].visible = id != state.card_held
        cards[id].collision_layer = 0 if id == state.card_held else 2
    var counts: Array[int] = [0, 0, 0, 0]
    for id in state.card_sorted:
        var k: int = state.card_kind(id)
        cards[id].position = card_bins[k].position + Vector3(0, 0.008 + float(counts[k]) * 0.005, 0)
        cards[id].collision_layer = 0
        counts[k] += 1
    for k in range(card_labels.size()):
        card_labels[k].text = "%s  %d/4" % [State.CARD_SUITS[k], counts[k]]
        card_labels[k].modulate = Color("#8be4a5") if counts[k] == 4 else Color("#f5e3b9")

func _refresh_held_preview() -> void:
    if not is_instance_valid(held_preview):
        return
    var signature := str(state.held) + str(state.upgrades.keys())
    if signature == preview_signature:
        return
    preview_signature = signature
    for child in held_preview.get_children():
        held_preview.remove_child(child)
        child.queue_free()
    for i in range(mini(state.held.size(), 5)):
        var visual := visuals.build(held_preview, Vector3(float(i) * 0.035, float(i) * 0.024, -float(i) * 0.005), state.kind(state.held[i]))
        visual.rotation.y = float(i) * 0.24
    _refresh_tool_preview()

func _refresh_tool_preview() -> void:
    if not is_instance_valid(tool_preview):
        return
    for child in tool_preview.get_children():
        tool_preview.remove_child(child)
        child.queue_free()
    var metal := _material(Color("#68717a"), 0.38, 0.6)
    var rubber := _material(Color("#302b28"), 0.8)
    if state.upgrades.has("vacuum"):
        _box(tool_preview, Vector3(0, 0, 0), Vector3(0.15, 0.12, 0.26), metal)
        _box(tool_preview, Vector3(0, 0, -0.20), Vector3(0.08, 0.07, 0.20), rubber)
        _box(tool_preview, Vector3(0, 0, -0.34), Vector3(0.22, 0.055, 0.11), metal)
    elif state.upgrades.has("scoop"):
        var width := 0.22 if state.upgrades.has("wide_scoop") else 0.15
        _box(tool_preview, Vector3(0, 0, -0.13), Vector3(width, 0.025, 0.18), metal)
        for side in [-1.0, 1.0]:
            _box(tool_preview, Vector3(side * width * 0.48, 0.03, -0.13), Vector3(0.018, 0.07, 0.18), metal)
        _box(tool_preview, Vector3(0, 0.025, 0.04), Vector3(0.055, 0.055, 0.18), rubber)
    elif state.upgrades.has("pouch"):
        var width := 0.24 if state.upgrades.has("basket") else 0.17
        _box(tool_preview, Vector3(0, -0.025, 0), Vector3(width, 0.10, 0.16), rubber)
        _box(tool_preview, Vector3(0, 0.025, 0), Vector3(width * 0.85, 0.012, 0.13), gold)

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
    tool_preview = Node3D.new()
    tool_preview.name = "EquipmentPreview"
    tool_preview.position = Vector3(-0.26, -0.27, -0.62)
    tool_preview.rotation.x = -0.12
    camera.add_child(tool_preview)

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
    hud_root = Control.new()
    hud_root.name = "WorkHUD"
    hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(hud_root)
    hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var panel := UI.panel(hud_root, false, 15)
    panel.name = "WorkOverview"
    panel.position = Vector2(22, 22)
    panel.custom_minimum_size.x = 280
    var top := UI.column(panel, 8)
    UI.icon_label(top, "stats", Loc.t("sorting.title", self), 18, UI.GOLD)
    UI.divider(top)
    shift_label = UI.icon_label(top, "history", "", 15)
    progress = UI.label(top, "", 23)
    progress_bar = UI.progress(top, State.TOTAL)
    card_status = UI.icon_label(top, "archive", "", 15)
    card_progress = UI.progress(top, State.CARD_IDS.size(), Color("#83a9bf"))
    UI.divider(top)
    wallet_label = UI.icon_label(top, "credits", "", 20, UI.GOLD)
    economy_label = UI.icon_label(top, "settings", "", 14, UI.MUTED)
    var save_line := UI.row(top)
    save_icon = UI.icon(save_line, "save", Color("#75c899"), 18)
    save_status = UI.label(save_line, Loc.t("sorting.save_enabled", self), 13, UI.MUTED)

    var inventory := UI.panel(hud_root, false, 13)
    inventory.name = "CarryInventory"
    inventory.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
    inventory.offset_left = 22
    inventory.offset_top = -184
    inventory.offset_right = 336
    inventory.offset_bottom = -22
    var inv := UI.column(inventory, 7)
    hand = UI.icon_label(inv, "gameplay", "", 17, UI.GOLD)
    capacity_bar = UI.progress(inv, State.CAPACITY, Color("#77bfa0"))
    var grid := GridContainer.new()
    grid.columns = 3
    grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
    grid.add_theme_constant_override("h_separation", 5)
    grid.add_theme_constant_override("v_separation", 5)
    inv.add_child(grid)
    for k in range(State.VALUES.size()):
        var tile := UI.panel(grid, false, 5)
        denomination_panels.append(tile)
        tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        var line := UI.row(tile, 5)
        var swatch := ColorRect.new()
        swatch.color = visuals.colors[k]
        swatch.custom_minimum_size = Vector2(9, 20)
        swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
        line.add_child(swatch)
        denomination_counts.append(UI.label(line, "", 14))

    var center := CenterContainer.new()
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud_root.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    crosshair = UI.label(center, "•", 23, Color.WHITE)
    crosshair.add_theme_color_override("font_outline_color", Color("#111216"))
    crosshair.add_theme_constant_override("outline_size", 4)

    var bottom := CenterContainer.new()
    bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud_root.add_child(bottom)
    bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    bottom.offset_top = -126
    bottom.offset_bottom = -22
    var prompts := UI.column(bottom, 5)
    toast_panel = UI.panel(prompts, false, 8)
    var toast := UI.row(toast_panel, 9)
    toast_icon = UI.icon(toast, "info", UI.GOLD, 20)
    message = UI.label(toast, "", 16)
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    toast_panel.hide()
    prompt_panel = UI.panel(prompts, false, 8)
    var prompt := UI.row(prompt_panel, 10)
    var key_panel := UI.panel(prompt, false, 5)
    prompt_key = UI.label(key_panel, Controls.hint(self), 16, UI.GOLD)
    hint = UI.label(prompt, "", 18)
    prompt_panel.hide()
    var help := UI.label(prompts, Loc.t("sorting.help", self) % Controls.hint(self), 13, UI.MUTED)
    help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

    pause_overlay = UI.overlay(root, Color("#101116", 0.86))
    var pause_fit := UI.fitted(pause_overlay)
    var pause_panel := UI.panel(pause_fit, true, 28)
    pause_panel.name = "PauseCard"
    var menu := UI.column(pause_panel, 13)
    menu.custom_minimum_size.x = 430
    UI.icon_label(menu, "gameplay", Loc.t("sorting.title", self), 17, UI.GOLD)
    UI.label(menu, Loc.t("sorting.pause", self), 30)
    UI.label(menu, Loc.t("sorting.pause_subtitle", self), 15, UI.MUTED)
    UI.divider(menu)
    _pause_button(menu, "sorting.resume", _set_paused.bind(false))
    _pause_button(menu, "sorting.restart_session", _confirm_reset)
    _pause_button(menu, "sorting.menu", _return_to_menu)
    pause_overlay.hide()
    _build_shop(root)
    reset_dialog = ConfirmationDialog.new()
    reset_dialog.title = Loc.t("sorting.reset_title", self)
    reset_dialog.dialog_text = Loc.t("sorting.reset_warning", self)
    reset_dialog.confirmed.connect(_restart)
    root.add_child(reset_dialog)
    MenuStyle.apply_confirmation(reset_dialog, true)

func _confirm_reset() -> void:
    reset_dialog.popup_centered()

func _build_shop(root: Control) -> void:
    shop_overlay = UI.overlay(root, Color("#101319", 0.93))
    var fit := UI.fitted(shop_overlay)
    var frame := UI.panel(fit, true, 22)
    frame.name = "EquipmentCatalog"
    var stack := UI.column(frame, 12)
    var header := UI.row(stack, 18)
    var heading := UI.column(header, 3)
    heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    UI.icon_label(heading, "settings", Loc.t("sorting.shop", self), 27, UI.GOLD)
    UI.label(heading, Loc.t("sorting.shop_subtitle", self), 15, UI.MUTED)
    var credits_panel := UI.panel(header, false, 10)
    shop_wallet = UI.icon_label(credits_panel, "credits", "", 19, UI.GOLD)
    UI.divider(stack)
    var columns := UI.row(stack, 12)
    var categories := [
        ["transport", "archive", ["pouch", "basket", "cart", "industrial_cart"]],
        ["collection", "gameplay", ["scoop", "wide_scoop", "vacuum"]],
        ["automation", "settings", ["sorter", "turbo", "industrial_sorter"]]
    ]
    for spec in categories:
        var col := UI.column(columns, 7)
        col.custom_minimum_size.x = 300
        UI.icon_label(col, str(spec[1]), Loc.t("sorting.category." + str(spec[0]), self), 17, UI.GOLD)
        for id in spec[2]:
            var card := UI.panel(col, false, 8)
            shop_cards[id] = card
            var content := UI.column(card, 4)
            var title := UI.label(content, Loc.t("sorting.name." + str(id), self), 16)
            title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            var description := UI.label(content, Loc.t("sorting.desc." + str(id), self), 13, UI.MUTED)
            description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            shop_status[id] = UI.label(content, "", 12, UI.MUTED)
            var button := UI.button(content, "", "install", _buy.bind(str(id)), "green")
            button.custom_minimum_size.y = 36
            shop_buttons[id] = button
    UI.divider(stack)
    var footer := UI.row(stack, 12)
    next_button = UI.button(footer, Loc.t("sorting.next", self), "new", _next_shift, "green", true)
    next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var back := UI.button(footer, Loc.t("sorting.resume", self), "back", _set_shop.bind(false))
    back.custom_minimum_size.x = 180
    shop_overlay.hide()

func _refresh_shop() -> void:
    shop_wallet.text = Loc.t("sorting.wallet", self) % state.wallet
    for id in State.UPGRADES:
        var button: Button = shop_buttons[id]
        var status: Label = shop_status[id]
        var spec: Dictionary = State.UPGRADES[id]
        var requirement: String = spec["requires"]
        button.text = Loc.t("sorting.purchase", self) % int(spec["cost"])
        button.disabled = not state.can_buy(str(id))
        if state.upgrades.has(id):
            button.text = Loc.t("sorting.owned", self)
            status.text = Loc.t("sorting.active", self)
            status.modulate = Color("#75c899")
        elif not requirement.is_empty() and not state.upgrades.has(requirement):
            status.text = Loc.t("sorting.requires", self) % Loc.t("sorting.name." + requirement, self)
            status.modulate = Color("#f2ae70")
        elif state.wallet < int(spec["cost"]):
            status.text = Loc.t("sorting.insufficient", self)
            status.modulate = Color("#f2ae70")
        else:
            status.text = Loc.t("sorting.available", self)
            status.modulate = Color("#75c899")
    next_button.disabled = not state.is_complete()

func _set_shop(value: bool) -> void:
    shop_open = value
    pending_interact = false
    shop_overlay.visible = value
    hud_root.visible = not value
    focus_marker.hide()
    player.call("set_interaction_locked", value)
    held_preview.visible = not value
    if is_instance_valid(tool_preview):
        tool_preview.visible = not value
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED
    if value:
        _refresh_shop()
        for id in State.UPGRADES:
            if not (shop_buttons[id] as Button).disabled:
                (shop_buttons[id] as Button).grab_focus()
                break

func _buy(id: String) -> void:
    if shop_open and state.buy(id):
        _mark_dirty()
        sfx.play_event("buy")
        _refresh_hud()
        _refresh_shop()

func _pause_button(parent: Control, key: String, action: Callable) -> void:
    var icon_name := "resume"
    var accent := "green"
    if key == "sorting.restart_session":
        icon_name = "delete"
        accent = "red"
    elif key == "sorting.menu":
        icon_name = "home"
        accent = "gold"
    UI.button(parent, Loc.t(key, self), icon_name, action, accent, key == "sorting.resume")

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
    if save_dirty:
        save_clock += delta
        if save_clock >= 1.0:
            _flush_save()
    if paused_for_sorting or shop_open or not is_instance_valid(camera):
        return
    if not state.queued.is_empty():
        machine_rotor.rotate_y(delta * (14.0 if state.upgrades.has("industrial_sorter") else (8.0 if state.upgrades.has("turbo") else 3.5)))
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
        elif focused.has_meta("sorting_card"):
            hint.text = Loc.t("sorting.card_pick", self) % state.card_name(int(focused.get_meta("sorting_card")))
            actionable = state.card_held < 0
        elif focused.has_meta("sorting_card_bin"):
            var suit := int(focused.get_meta("sorting_card_bin"))
            hint.text = Loc.t("sorting.card_deposit", self) % State.CARD_SUITS[suit]
            actionable = state.card_kind(state.card_held) == suit
        elif focused.has_meta("sorting_shop"):
            hint.text = Loc.t("sorting.shop_open", self)
            actionable = true
        elif focused.has_meta("sorting_machine"):
            var unlocked := state.upgrades.has("sorter")
            hint.text = Loc.t("sorting.machine_feed" if unlocked else "sorting.machine_locked", self)
            actionable = unlocked and not state.held.is_empty()
    crosshair.modulate = Color("#89e4a5") if actionable else Color.WHITE
    prompt_panel.visible = not hint.text.is_empty()
    prompt_key.modulate = Color("#89e4a5") if actionable else UI.GOLD
    _update_focus(actionable)
    _update_station_fx(delta)
    if Time.get_ticks_msec() > message_until:
        message.text = ""
        toast_panel.hide()

func _build_focus_marker() -> void:
    focus_material = _material(Color("#dabd84"), 0.4)
    focus_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    focus_material.emission_enabled = true
    focus_material.emission = Color("#dabd84")
    focus_material.emission_energy_multiplier = 0.7
    focus_marker = MeshInstance3D.new()
    focus_marker.name = "InteractionHalo"
    var ring := TorusMesh.new()
    ring.inner_radius = 0.078
    ring.outer_radius = 0.087
    ring.rings = 24
    ring.ring_segments = 8
    focus_marker.mesh = ring
    focus_marker.material_override = focus_material
    focus_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    work.add_child(focus_marker)
    focus_marker.hide()

func _update_focus(actionable: bool) -> void:
    if not is_instance_valid(focused) or not actionable or not focused.has_meta("sorting_chip") or focused.collision_layer == 0:
        focus_marker.hide()
        return
    focus_marker.position = focused.position + Vector3(0, 0.016, 0)
    focus_marker.show()

func _update_station_fx(delta: float) -> void:
    for k in range(bin_flash.size()):
        bin_flash[k] = maxf(0.0, bin_flash[k] - delta)
        var color := Color("#75c899") if state.counts[k] == State.PER_KIND else Color("#bc9a64")
        bin_status_materials[k].emission = color.lerp(Color("#fff2c7"), bin_flash[k] / 0.45)
        bin_status_materials[k].emission_energy_multiplier = 0.7 + bin_flash[k] * 2.8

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
    field.show_chip(id, false)
    if pickup_fx_count < 3:
        _animate_pickup(id)
        pickup_fx_count += 1
    return true

func _collect(id: int) -> int:
    pickup_fx_count = 0
    if not _pick_one(id):
        return 0
    var picked := 1
    var radius := state.scoop_radius()
    if radius <= 0.0:
        return picked
    var center := chips[id].position
    var candidates: Array[int] = []
    var group: Array = source_groups.get(str(chips[id].get_meta("sorting_surface")), [])
    for other in group:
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

func _animate_pickup(id: int) -> void:
    if DisplayServer.get_name() == "headless" or active_pickup_fx.size() >= 9:
        return
    var ghost := visuals.build(work, source_poses[id].origin, state.kind(id), false)
    active_pickup_fx.append(ghost)
    var destination := work.to_local(camera.global_position - camera.global_transform.basis.z * 0.35 - camera.global_transform.basis.y * 0.25)
    var tween := ghost.create_tween().set_parallel(true)
    tween.tween_property(ghost, "position", destination, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    tween.tween_property(ghost, "scale", Vector3.ONE * 0.15, 0.16)
    tween.finished.connect(func() -> void:
        active_pickup_fx.erase(ghost)
        ghost.queue_free())

func _interact(target: StaticBody3D) -> void:
    if target == null:
        return
    if target.has_meta("sorting_card"):
        if state.card_pick(int(target.get_meta("sorting_card"))):
            _sync_cards()
            _mark_dirty()
            sfx.play_event("pick")
            _refresh_hud()
        else:
            _feedback("sorting.card_hand_full")
    elif target.has_meta("sorting_card_bin"):
        if state.card_deposit(int(target.get_meta("sorting_card_bin"))) >= 0:
            _sync_cards()
            _mark_dirty()
            sfx.play_event("deposit")
            _refresh_hud()
            _feedback("sorting.cards_done" if state.card_sorted.size() == State.CARD_IDS.size() else "sorting.card_sorted")
        else:
            _feedback("sorting.card_wrong")
    elif target.has_meta("sorting_shop"):
        _set_shop(true)
    elif target.has_meta("sorting_machine"):
        if not state.upgrades.has("sorter"):
            _feedback("sorting.machine_locked")
        elif state.held.is_empty():
            _feedback("sorting.need_chip")
        else:
            var count := state.enqueue()
            _mark_dirty()
            sfx.play_event("deposit")
            _refresh_hud()
            _feedback("sorting.queued", count)
    elif target.has_meta("sorting_chip"):
        var id := int(target.get_meta("sorting_chip"))
        var count := _collect(id)
        if count > 0:
            _mark_dirty()
            sfx.play_event("pick")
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
                _stack_chip(moved[i], k, first + i)
            bin_flash[k] = 0.45
            _mark_dirty()
            sfx.play_event("deposit")
            _refresh_hud()
            _feedback("sorting.complete" if state.is_complete() else "sorting.batch", moved.size())

func _sort_one() -> void:
    var id := state.process_one()
    if id < 0:
        return
    var k := state.kind(id)
    _stack_chip(id, k, state.counts[k] - 1)
    bin_flash[k] = 0.45
    _mark_dirty()
    sfx.play_event("deposit", true)
    _refresh_hud()
    if state.is_complete():
        _feedback("sorting.complete")

func _return_chip() -> void:
    var ids := state.return_held()
    for id in ids:
        chips[id].show()
        chips[id].collision_layer = 2
        field.set_chip(id, source_poses[id])
    var returned_card := state.card_return()
    if returned_card >= 0:
        _sync_cards()
    if not ids.is_empty() or returned_card >= 0:
        _mark_dirty()
        sfx.play_event("return")
        _refresh_hud()
        _feedback("sorting.returned")

func _refresh_hud() -> void:
    progress.text = Loc.t("sorting.progress", self) % [state.sorted.size(), State.TOTAL]
    progress_bar.value = state.sorted.size()
    card_progress.value = state.card_sorted.size()
    capacity_bar.max_value = state.capacity()
    capacity_bar.value = state.held.size()
    for k in range(State.VALUES.size()):
        var count := state.matching(k)
        denomination_counts[k].text = "%s × %d" % [State.VALUES[k], count]
        denomination_panels[k].modulate = Color.WHITE if count > 0 else Color(0.65, 0.65, 0.65)
    hand.text = Loc.t("sorting.capacity", self) % [state.held.size(), state.capacity()]
    for k in range(bins.size()):
        bin_labels[k].text = "%s  |  %d / %d" % [State.VALUES[k], state.counts[k], State.PER_KIND]
        bin_labels[k].modulate = Color("#8be4a5") if state.counts[k] == State.PER_KIND else Color("#f5e3b9")
    shift_label.text = Loc.t("sorting.shift_label", self) % state.shift
    wallet_label.text = Loc.t("sorting.wallet", self) % state.wallet
    economy_label.text = Loc.t("sorting.queue_label", self) % state.queued.size()
    card_status.text = Loc.t("sorting.cards_progress", self) % [state.card_sorted.size(), State.CARD_IDS.size()]
    if state.card_held >= 0:
        card_status.text += "  ·  " + state.card_name(state.card_held)
    if state.upgrades.has("sorter"):
        machine_label.text = Loc.t("sorting.machine_count", self) % state.queued.size()
        machine_light.light_color = Color("#83e7a4") if state.queued.is_empty() else Color("#ffcf76")
        machine_light.light_energy = 0.65
    else:
        machine_label.text = Loc.t("sorting.locked", self)
        machine_light.light_color = Color("#d98272")
        machine_light.light_energy = 0.45
    machine_status_material.albedo_color = machine_light.light_color
    machine_status_material.emission = machine_light.light_color
    _refresh_held_preview()

func _feedback(key: String, count: int = 0) -> void:
    message.text = Loc.t(key, self) % count if key in ["sorting.batch", "sorting.collected", "sorting.queued"] else Loc.t(key, self)
    message.modulate = Color("#f3aa97") if key in ["sorting.wrong", "sorting.full_hand", "sorting.need_chip", "sorting.machine_locked", "sorting.card_wrong", "sorting.card_hand_full"] else Color("#a5e8b3")
    toast_icon.modulate = message.modulate
    toast_panel.show()
    message_until = Time.get_ticks_msec() + (6500 if key == "sorting.complete" else 2600)


func _set_paused(value: bool) -> void:
    paused_for_sorting = value
    pending_interact = false
    if is_instance_valid(held_preview):
        held_preview.visible = not value
    if is_instance_valid(tool_preview):
        tool_preview.visible = not value
    player.call("set_interaction_locked", value)
    pause_overlay.visible = value
    hud_root.visible = not value
    focus_marker.hide()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED

func _reset_board() -> void:
    sorter_elapsed = 0.0
    for ghost in active_pickup_fx:
        if is_instance_valid(ghost):
            ghost.queue_free()
    active_pickup_fx.clear()
    _sync_board()
    _sync_cards()
    player.position = Vector3(0, 0.06, 11)
    player.rotation = Vector3.ZERO
    camera.rotation = Vector3.ZERO
    message.text = ""
    toast_panel.hide()
    _mark_dirty()
    _refresh_hud()
    _flush_save()

func _mark_dirty() -> void:
    if save_enabled:
        if not save_dirty and is_instance_valid(save_status):
            save_status.text = Loc.t("sorting.save_pending", self)
            save_icon.modulate = Color("#f2ae70")
        save_dirty = true

func _flush_save() -> void:
    if not save_enabled or not save_dirty:
        return
    save_clock = 0.0
    if SaveStore.save_state(state):
        save_dirty = false
        if is_instance_valid(save_status):
            save_status.text = Loc.t("sorting.saved", self)
            save_icon.modulate = Color("#75c899")
    elif is_instance_valid(save_status):
        save_status.text = Loc.t("sorting.save_failed", self)
        save_icon.modulate = Color("#df8490")

func _exit_tree() -> void:
    _flush_save()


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
    _flush_save()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    get_tree().change_scene_to_file("res://ui/menu.tscn")
