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
const UI = preload("res://gameplay/sorting/sorting_ui.gd")
const MenuStyle = preload("res://ui/menu_style.gd")
const Dressing = preload("res://gameplay/sorting/workspace_dressing.gd")
const SideJobs = preload("res://gameplay/sorting/side_jobs.gd")
const Career = preload("res://gameplay/sorting/career.gd")
const Motion = preload("res://gameplay/sorting/ui_motion.gd")
const Plates = preload("res://gameplay/sorting/station_plates.gd")
const QualityFX = preload("res://gameplay/sorting/quality_fx.gd")
const ChipLayout = preload("res://gameplay/sorting/chip_layout.gd")
const UpperWorkshop = preload("res://gameplay/sorting/upper_workshop.gd")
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
var source_shape := CylinderShape3D.new()
var plates := Plates.new()
var quest_plate_target: Node3D
var source_groups: Dictionary = {}
var save_enabled := false
var save_dirty := false
var save_clock := 0.0
var save_status: Label
var reset_dialog: ConfirmationDialog
var pickup_fx_count := 0
var active_pickup_fx: Array[Node3D] = []
var cards: Array[StaticBody3D] = []
var card_bins: Array[StaticBody3D] = []
var card_sources: Array[Vector3] = []
var card_labels: Array[Label3D] = []
var card_status: Label
var capacity_bar: ProgressBar
var wallet_label: Label
var shift_label: Label
var denomination_counts: Array[Label] = []
var denomination_panels: Array[PanelContainer] = []
var inventory_grid: GridContainer
var queue_line: HBoxContainer
var save_line: HBoxContainer
var inventory_panel: PanelContainer
var work_overview: PanelContainer
var prompt_panel: PanelContainer
var prompt_key: Label
var toast_panel: PanelContainer
var toast_icon: TextureRect
var save_icon: TextureRect
var shop_status: Dictionary = {}
var contract_buttons: Array[Button] = []
var shop_summary: Label
var service_body: StaticBody3D
var quality_fx := QualityFX.new()
var quality_rows: Dictionary = {}
var quality_counts: Dictionary = {}
var quality_previous: Dictionary = {}
var quality_styles: Array[StyleBoxFlat] = []
const QUALITY_COLORS := {"Dirty": Color("#e6a961"), "Suspect": Color("#b2b9f4"), "Reject": Color("#e3918b")}
var task_lights: Array[OmniLight3D] = []
var special_labels: Dictionary = {}
var commercial_module: Node3D
var industrial_module: Node3D
var milestone_label: Label
var pack_body: StaticBody3D
var pack_label: Label3D
var reject_body: StaticBody3D
var trophy_label: Label3D
var trophy_chips: Array[Node3D] = []
var side_jobs := SideJobs.new()
var career_groups: Dictionary = {}
var career_gates: Dictionary = {}
var career_visibility: Dictionary = {}
var career_index := -1
var quest_title: Label
var quest_detail: Label
var quest_distance: Label
var quest_bar: ProgressBar
var quest_marker: Label3D
var quest_clock := 0.0
var career_shop_title: Label
var career_shop_detail: Label
var career_shop_action: Button
var career_tabs: TabContainer
var shop_cards: Dictionary = {}
var shop_category_tabs: Dictionary = {}
var shop_jobs_tab: Control
var shop_stats_tab: Control
var quest_block: Control
var quest_notice: PanelContainer
var quest_notice_title: Label
var quest_notice_detail: Label
var quest_notice_until := 0
var last_wallet := -1
var last_shift := -1
var last_wave := -1
var motion_ready := false
var shop_nav: Dictionary = {}
var shop_pages: Dictionary = {}
var shop_notice: Label
var shop_notice_until := 0
var career_total_bar: ProgressBar
var career_total_label: Label
var career_steps: Array[Label] = []
var career_step_bars: Array[ProgressBar] = []
var contract_rows: Array[PanelContainer] = []
var contract_labels: Array[Label] = []
var contract_bars: Array[ProgressBar] = []
var stat_values: Array[Label] = []
var milestone_bars: Array[ProgressBar] = []
var last_shop_page := -1
var hud_root: Control
var focus_marker: MeshInstance3D
var focus_material: StandardMaterial3D
var machine_status_material: StandardMaterial3D
var bin_status_materials: Array[StandardMaterial3D] = []
var bin_flash: Array[float] = []
var dressing := Dressing.new()
var machine_phase := 0.0
var machine_visual_speed := 0.0
var last_hand_counts: Array[int] = []
var last_progress := -1
var contract_ready: Dictionary = {}
var executive_module: Node3D
var hopper_samples: Array[Node3D] = []
var packaging_samples: Array[Node3D] = []
var packaging_status: StandardMaterial3D
var packaging_remaining := 0.0
var packaging_ready := false
var upper := UpperWorkshop.new()
var feed_body: StaticBody3D
var feed_label: Label3D
var contract_summary: Label
var service_jobs: Dictionary = {}
var shop_filter := 0
var shop_filter_buttons: Array[Button] = []
var shop_category_summary: Dictionary = {}
var shop_unlock_bars: Dictionary = {}
var shop_empty: Dictionary = {}
var store_stock: Dictionary = {}
var chip_cells: Dictionary = {}
const CHIP_CELL_SIZE := 0.75
const MARKER_RANGE := 7.0

func _ready() -> void:
    state.start_expanded_career()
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
    # Sorting repurposes the west wing; the anomaly-mode hall is untouched.
    var gaming := hall.get_node_or_null("GamingTables")
    if gaming != null:
        for child in gaming.get_children():
            child.free()
    work = Node3D.new()
    work.name = "SortingWorkspace"
    hall.add_child(work)
    gold = _material(Color("#c5a16b"), 0.4, 0.65)
    felt = dressing.felt_material()
    dressing.configure(gold, felt, WOOD, PANEL)
    plates.configure(gold)
    field.name = "ChipField"
    work.add_child(field)
    field.configure(visuals, state)
    source_shape.radius = 0.070
    source_shape.height = 0.042
    add_child(sfx)
    _clear_sorting_intake_props()
    _build_partition()
    upper.build(self)
    _build_stations()
    _index_chip_cells()
    _build_equipment()
    var feed_parts: Dictionary = upper.build_feed(self)
    feed_body = feed_parts["body"]
    feed_label = feed_parts["label"]
    career_groups["gravity_feed"] = feed_parts["root"]
    var before := work.get_child_count()
    _build_cards()
    _group_station("cards", before, Vector3(-12, 0, -3.25))
    before = work.get_child_count()
    _build_service_counter()
    _group_station("quality", before, Vector3(-19, 0, -3.25))
    before = work.get_child_count()
    _build_packaging()
    _group_station("pack", before, Vector3.ZERO)
    before = work.get_child_count()
    _build_returns()
    _group_station("returns", before, Vector3(-19, 0, -3.25))
    before = work.get_child_count()
    _build_trophy_display()
    _group_station("collection", before, Vector3.ZERO)
    _build_career_gates()
    _sync_board(false)
    side_jobs.build(self)
    side_jobs.sync(self)
    dressing.decorate_workspace(work)
    _build_focus_marker()
    _sync_cards()
    _build_player()
    _build_hud()
    _build_quest_marker()
    _refresh_hud()
    plates.update(0.0, quest_plate_target, null, true)
    motion_ready = true
    var settings := get_node_or_null("/root/GameSettings")
    if settings != null:
        settings.connect("options_changed", _on_sorting_motion_option)
    if state.is_complete():
        _delivery_feedback()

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

func _group_station(key: String, first: int, offset: Vector3) -> void:
    var nodes := work.get_children().slice(first)
    var group := Node3D.new()
    group.name = "Career_" + key
    work.add_child(group)
    for node in nodes:
        node.reparent(group, true)
    group.position = offset
    career_groups[key] = group

func _build_career_gates() -> void:
    for spec in [["cards", -6.45], ["quality", -16.65], ["side", -24.0]]:
        var key := str(spec[0])
        var gate := _body(work, Vector3(float(spec[1]), 3.0, -6.5), Vector3(0.26, 6.0, 13.0))
        gate.name = "CareerGate_" + key
        _box(gate, Vector3.ZERO, Vector3(0.26, 6.0, 13.0), WALL)
        _box(gate, Vector3(0.15, -1.95, 0), Vector3(0.05, 2.0, 12.9), PANEL)
        _box(gate, Vector3(0.18, 0.8, 0), Vector3(0.05, 0.07, 12.9), gold)
        _plate(gate, Loc.t("sorting.career.gate." + key, self), Vector3(0.195, 0.1, 0), PI / 2.0, Vector2(2.6, 0.34))
        career_gates[key] = gate

func _set_station_visible(key: String, enabled: bool) -> void:
    if career_visibility.get(key) == enabled:
        return
    career_visibility[key] = enabled
    var group: Node3D = career_groups.get(key)
    if group == null:
        return
    group.visible = enabled
    var bodies := group.find_children("*", "StaticBody3D", true, false)
    if group is StaticBody3D:
        bodies.append(group)
    for node in bodies:
        var body := node as StaticBody3D
        if not body.has_meta("career_layer"):
            body.set_meta("career_layer", body.collision_layer)
        body.collision_layer = int(body.get_meta("career_layer")) if enabled else 0

func _sync_career_world() -> void:
    for key in ["pack", "cards", "sorter", "quality", "returns", "collection"]:
        _set_station_visible(key, state.station_open(key))
    _set_station_visible("gravity_feed", state.upgrades.has("gravity_feed"))
    for key in career_gates:
        var gate: StaticBody3D = career_gates[key]
        var enabled := state.station_open("cards") if key == "cards" else (state.station_open("quality") if key == "quality" else (state.station_open("dice") or state.station_open("cash")))
        gate.visible = not enabled
        gate.collision_layer = 0 if enabled else 1
    # Card proxies have independent held/sorted/active state.
    _sync_cards()
    for k in range(bins.size()):
        bins[k].visible = state.quota(k) > 0
        bins[k].collision_layer = 2 if bins[k].visible else 0

func _clear_sorting_intake_props() -> void:
    for path in ["ModelInteriors/MarbleBust_01", "ModelInteriors/BustPedestal_01", "Decor/Plant_00", "Decor/Plant_01", "CasinoAtmosphere/BustHighlight"]:
        var node := hall.get_node_or_null(path)
        if node != null:
            node.free()

func _build_partition() -> void:
    var wall_body := _body(work, Vector3(CUT_X, 3.0, -6.5), Vector3(0.35, 6.0, 13.4))
    wall_body.name = "WestWingPartition"
    _box(wall_body, Vector3.ZERO, Vector3(0.35, 6.0, 13.4), WALL)
    _box(wall_body, Vector3(0.19, -1.95, 0), Vector3(0.12, 2.0, 13.0), PANEL)
    _box(wall_body, Vector3(0.26, 2.78, 0), Vector3(0.14, 0.19, 13.0), gold)
    _plate(wall_body, Loc.t("sorting.closed", self), Vector3(0.25, 0.3, 0), PI / 2.0, Vector2(2.6, 0.36))

func _bench(at: Vector3, length: float = BENCH_LENGTH) -> Node3D:
    var bench := _body(work, at, Vector3(1.25, 0.94, length))
    dressing.bench(bench, length)
    return bench

func _plate(parent: Node3D, value: String, at: Vector3, yaw: float, size: Vector2, accent: Color = Color("#c5a16b"), display: bool = false) -> Label3D:
    return plates.build(parent, value, at, yaw, size, accent, display)

func _bench_plate(bench: Node3D, value: String, facing: float) -> void:
    # Front upper cabinet fascia, attached under the counter overhang.
    _plate(bench, value, Vector3(facing * 0.585, 0.27, 0), facing * PI / 2.0, Vector2(0.94, 0.16))

func _work_light(x: float, z: float) -> void:
    var lamp := OmniLight3D.new()
    lamp.position = Vector3(x, 3.25, z)
    lamp.light_color = Color("#ffe4c5")
    lamp.light_energy = 1.10
    lamp.omni_range = 4.1
    work.add_child(lamp)
    task_lights.append(lamp)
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
    var layout := ChipLayout.poses(state.shift, state.wave, SOURCE_Z, true)
    for station in range(SOURCE_Z.size()):
        var table_x: float = ChipLayout.REAR_TABLE_X[station]
        var source := _bench(Vector3(table_x, 0.47, ChipLayout.REAR_TABLE_Z))
        source.rotation.y = PI / 2.0
        source.name = "SourceTable_%02d" % (station + 1)
        _bench_plate(source, "%s %02d" % [Loc.t("sorting.source", self), station + 1], 1.0)
        _work_light(table_x, ChipLayout.REAR_TABLE_Z)
        for local_id in range(120):
            var pose: Transform3D = layout[station * 120 + local_id]
            _spawn_chip(pose.origin, pose.basis.get_euler().y, "table_%d" % station)
    for id in range(360, layout.size()):
        var pose: Transform3D = layout[id]
        var surface := "floor" if id < State.TOTAL else ("upper_floor" if id < State.EXPANDED_BATCH else ("upper_west" if id < 3600 else "upper_annex"))
        _spawn_chip(pose.origin, pose.basis.get_euler().y, surface)
    assert(chips.size() == State.MAX_BATCH)


    bins.resize(State.VALUES.size())
    stacks.resize(State.VALUES.size())
    bin_labels.resize(State.VALUES.size())
    bin_status_materials.resize(State.VALUES.size())
    bin_flash.resize(State.VALUES.size())
    for station in range(TARGET_Z.size()):
        var z_center: float = TARGET_Z[station]
        var target := _bench(Vector3(3.55, 0.47, z_center), 4.35)
        target.name = "SortingTable_%02d" % (station + 1)
        _bench_plate(target, "%s %02d" % [Loc.t("sorting.trays", self), station + 1], -1.0)
        _work_light(3.55, z_center)
        for offset in range(4):
            var k := station * 3 + offset if offset < 3 else 6 + station
            var z := z_center + (float(offset) - 1.5) * 1.04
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
            stacks[k] = pile
            bins[k] = bin
            # Twenty lanes of ten chips fit inside each original tray.
            for index in range(20):
                var sx := (float(index % 4) - 1.5) * 0.18
                var sz := (floorf(float(index) / 4.0) - 2.0) * 0.17
                _box(bin, Vector3(sx, -0.034, sz), Vector3(0.15, 0.008, 0.15), felt)
            var status_mat := dressing.tray_details(bin, visuals.colors[k], State.VALUES[k])
            bin_status_materials[k] = status_mat
            bin_flash[k] = 0.0
            var accent: Color = visuals.colors[k].albedo_color
            bin_labels[k] = _plate(bin, State.VALUES[k], Vector3(-0.481, 0.012, 0), -PI / 2.0, Vector2(0.84, 0.15), accent.lightened(0.25), true)

func _stack_chip(id: int, k: int, index: int) -> void:
    if state.rejected.has(id):
        var slot := state.rejected.keys().find(id)
        var reject_position := work.to_local(reject_body.global_position) + Vector3((float(slot % 6) - 2.5) * 0.16, 0.59 + floorf(float(slot) / 24.0) * 0.022, (float(floori(float(slot) / 6.0) % 4) - 1.5) * 0.15)
        field.set_chip(id, Transform3D(Basis.IDENTITY, reject_position))
        return
    var per_stack := maxi(10, ceili(float(state.quota(k)) / 20.0))
    var stack_id := floori(float(index) / per_stack)
    var height := index % per_stack
    var x := (float(stack_id % 4) - 1.5) * 0.18
    var z := (floorf(float(stack_id) / 4.0) - 2.0) * 0.17
    var at := bins[k].position + Vector3(x, -0.019 + float(height) * 0.022, z)
    field.set_chip(id, Transform3D(Basis(Vector3.UP, float(index % 3) * 0.1), at))

func _chip_cell(at: Vector3) -> Vector3i:
    return Vector3i(floori(at.x / CHIP_CELL_SIZE), floori(at.y / CHIP_CELL_SIZE), floori(at.z / CHIP_CELL_SIZE))

func _index_chip_cells() -> void:
    chip_cells.clear()
    for chip_id in range(source_poses.size()):
        var key := _chip_cell(source_poses[chip_id].origin)
        if not chip_cells.has(key):
            chip_cells[key] = []
        chip_cells[key].append(chip_id)

func _sync_board(reconfigure: bool = true) -> void:
    if reconfigure:
        field.configure(visuals, state)
        source_poses = ChipLayout.poses(state.shift, state.wave, SOURCE_Z, true)
        for id in range(chips.size()):
            chips[id].position = source_poses[id].origin
        _index_chip_cells()
    for id in range(chips.size()):
        var active := id < state.batch_size()
        var available := active and not state.sorted.has(id) and not state.held.has(id) and not state.queued.has(id)
        chips[id].visible = available
        chips[id].collision_layer = 2 if available else 0
        if active:
            field.set_chip(id, source_poses[id], available)
        _sync_special_marker(id, available)
    var positions: Array[int] = []
    positions.resize(State.VALUES.size())
    positions.fill(0)
    for id in state.sorted:
        var k: int = state.kind(id)
        _stack_chip(id, k, positions[k])
        if not state.rejected.has(id):
            positions[k] += 1


func _sync_special_marker(id: int, available: bool) -> void:
    var condition_name: String = state.condition_hint(id) if available and not state.treated.has(id) else ""
    if condition_name.is_empty():
        if special_labels.has(id):
            var old: Label3D = special_labels[id]
            old.queue_free()
            special_labels.erase(id)
        return
    if not special_labels.has(id) and available:
        var marker := _sign(chips[id], condition_name, Vector3(0, 0.055, 0), 0.0, 0.0010)
        marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        special_labels[id] = marker
    if special_labels.has(id):
        var marker: Label3D = special_labels[id]
        marker.text = {"Dirty": "D", "Suspect": "?", "Damaged": "!", "Foreign": "F", "VIP": "VIP", "Commemorative": "★"}.get(condition_name, condition_name)
        marker.modulate = Color("#ecc76f") if condition_name in ["VIP", "Commemorative"] else Color("#ffb992")
        marker.visible = available and is_instance_valid(player) and player.global_position.distance_squared_to(chips[id].global_position) <= MARKER_RANGE * MARKER_RANGE

func _update_marker_visibility() -> void:
    var at := player.global_position
    for chip_id in special_labels:
        var marker: Label3D = special_labels[chip_id]
        if is_instance_valid(marker):
            marker.visible = chips[chip_id].collision_layer == 2 and at.distance_squared_to(chips[chip_id].global_position) <= MARKER_RANGE * MARKER_RANGE

func _build_equipment() -> void:
    var shop := _body(work, Vector3(-4.10, 0.61, 4.35), Vector3(1.20, 1.22, 3.36), 3)
    shop.name = "EquipmentDesk"
    shop.rotation.y = PI
    shop.set_meta("sorting_shop", true)
    shop_body = shop
    dressing.build_shop(shop)
    store_stock = dressing.build_shop_wings(shop)
    _plate(shop, Loc.t("sorting.shop", self), Vector3(-0.63, 1.48, 0), -PI / 2.0, Vector2(2.65, 0.30))
    _work_light(-4.10, 4.35)

    var first := work.get_child_count()
    var machine := _body(work, Vector3(-5.10, 0.66, 1.22), Vector3(1.10, 1.56, 1.40), 3)
    machine.name = "AutomaticSorter"
    machine.set_meta("sorting_machine", true)
    sorter_body = machine
    var collider := machine.get_child(0) as CollisionShape3D
    collider.position.y = 0.10
    var parts: Dictionary = dressing.build_sorter(machine)
    machine_rotor = parts["rotor"] as Node3D
    machine_status_material = parts["status"] as StandardMaterial3D
    commercial_module = Node3D.new()
    commercial_module.name = "CommercialHopperExtension"
    machine.add_child(commercial_module)
    for side in [-1.0, 1.0]:
        _box(commercial_module, Vector3(side * 0.46, 0.86, 0), Vector3(0.055, 0.15, 1.10), gold)
        _box(commercial_module, Vector3(0, 0.86, side * 0.54), Vector3(0.85, 0.15, 0.055), gold)
    industrial_module = Node3D.new()
    industrial_module.name = "IndustrialDriveModule"
    machine.add_child(industrial_module)
    var motor_mat := _material(Color("#465b60"), 0.34, 0.6)
    for side in [-1.0, 1.0]:
        _box(industrial_module, Vector3(0, 0.08, side * 0.665), Vector3(0.65, 0.43, 0.07), motor_mat)
        for i in range(5):
            _box(industrial_module, Vector3(0, -0.07 + float(i) * 0.07, side * 0.71), Vector3(0.55, 0.027, 0.025), gold)
    executive_module = dressing.build_executive_module(machine)
    for i in range(8):
        var angle := float(i) * TAU / 8.0
        var sample := visuals.build(machine_rotor, Vector3(cos(angle) * 0.23, 0.065, sin(angle) * 0.23), i, false)
        sample.name = "HopperSample_%02d" % i
        sample.hide()
        hopper_samples.append(sample)
    machine_label = _plate(machine, Loc.t("sorting.machine", self), Vector3(0.625, 0.20, 0), PI / 2.0, Vector2(0.55, 0.18), Color("#75c899"), true)
    machine_light = OmniLight3D.new()
    machine_light.position = Vector3(0.65, 0.41, 0)
    machine_light.omni_range = 1.25
    machine.add_child(machine_light)
    _work_light(-5.10, 1.22)
    _group_station("sorter", first, Vector3.ZERO)

func _build_service_counter() -> void:
    for service in ["Dirty", "Suspect"]:
        var cleaning: bool = service == "Dirty"
        var x := -1.15 if cleaning else 1.15
        var counter := _body(work, Vector3(x, 0.52, -2.95), Vector3(1.14, 1.04, 0.90), 3)
        counter.name = "CleaningStation" if cleaning else "InspectionStation"
        counter.set_meta("sorting_service", service)
        var parts := dressing.build_quality(counter, cleaning)
        # A second shape on the same body makes the brush/gantry selectable.
        var upper := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = Vector3(0.98, 0.43 if cleaning else 0.58, 0.34)
        upper.shape = shape
        upper.position = Vector3(0, 0.62 if cleaning else 0.70, -0.20)
        counter.add_child(upper)
        var label := _plate(counter, Loc.t("sorting.plate.clean" if cleaning else "sorting.plate.inspect", self), Vector3(0, 0.27, 0.415), 0.0, Vector2(0.82, 0.17), QUALITY_COLORS[service], true)
        var samples: Array[Node3D] = []
        for i in range(4):
            var sample: Node3D = visuals.build(parts["root"], Vector3((float(i) - 1.5) * 0.17, 0.475, 0.12), 0, false)
            sample.name = "ServiceSample"
            sample.hide()
            samples.append(sample)
        parts["chip_colors"] = visuals.colors
        quality_fx.register_station(service, counter, parts, label, samples)
        if cleaning:
            service_body = counter


func _build_packaging() -> void:
    pack_body = _body(work, Vector3(0, 0.50, -1.08), Vector3(1.38, 1.0, 0.72), 3)
    pack_body.name = "ChipPackagingStation"
    pack_body.set_meta("sorting_packaging", true)
    _box(pack_body, Vector3.ZERO, Vector3(1.38, 1.0, 0.72), PANEL)
    _box(pack_body, Vector3(0, 0.51, 0), Vector3(1.44, 0.065, 0.76), WOOD)
    for i in range(4):
        var x := (float(i) - 1.5) * 0.28
        _box(pack_body, Vector3(x, 0.57, 0), Vector3(0.23, 0.045, 0.46), gold)
        for side in [-1.0, 1.0]:
            _box(pack_body, Vector3(x + side * 0.105, 0.61, 0), Vector3(0.022, 0.055, 0.46), PANEL)
    packaging_status = dressing.packaging_details(pack_body)
    for i in range(4):
        var rack := Node3D.new()
        rack.position = Vector3((float(i) - 1.5) * 0.28, 0.61, 0)
        rack.name = "PackagingSample_%02d" % i
        pack_body.add_child(rack)
        for j in range(3):
            visuals.build(rack, Vector3(0, 0.016 + float(j) * 0.021, 0), i, false)
        rack.hide()
        packaging_samples.append(rack)
    pack_label = _plate(pack_body, "", Vector3(0, 0.33, 0.364), 0.0, Vector2(1.22, 0.23), Color("#c5a16b"), true)

func _build_returns() -> void:
    reject_body = _body(work, Vector3(0, 0.52, -4.53), Vector3(1.38, 1.04, 0.78), 3)
    reject_body.name = "ChipReturnStation"
    reject_body.set_meta("sorting_service", "Reject")
    _box(reject_body, Vector3.ZERO, Vector3(1.38, 1.04, 0.78), PANEL)
    _box(reject_body, Vector3(0, 0.53, 0), Vector3(1.44, 0.065, 0.82), WOOD)
    _box(reject_body, Vector3(0, 0.57, 0), Vector3(1.18, 0.025, 0.66), _material(Color("#542d34"), 0.7))
    for side in [-1.0, 1.0]:
        _box(reject_body, Vector3(side * 0.60, 0.66, 0), Vector3(0.035, 0.18, 0.69), gold)
        _box(reject_body, Vector3(0, 0.66, side * 0.34), Vector3(1.16, 0.18, 0.035), gold)
    _plate(reject_body, Loc.t("sorting.plate.returns", self), Vector3(0, 0.34, 0.394), 0.0, Vector2(1.22, 0.20), Color("#d98272"))

func _build_trophy_display() -> void:
    var display := Node3D.new()
    display.name = "CareerDisplay"
    display.position = Vector3(5.43, 1.25, 12.6)
    work.add_child(display)
    _box(display, Vector3.ZERO, Vector3(0.32, 0.08, 1.12), WOOD)
    _box(display, Vector3(0.14, 0.25, 0), Vector3(0.05, 0.49, 1.12), PANEL)
    _box(display, Vector3(0, 0.50, 0), Vector3(0.32, 0.06, 1.12), gold)
    trophy_label = _plate(display, "", Vector3(-0.164, 0.51, 0), -PI / 2.0, Vector2(1.08, 0.12), Color("#c5a16b"), true)
    for i in range(5):
        var trophy: Node3D = visuals.build(display, Vector3(-0.02, 0.19, (float(i) - 2.0) * 0.19), 6, false)
        trophy.rotation.z = PI / 2.0
        trophy_chips.append(trophy)

func _build_cards() -> void:
    var source := _bench(Vector3(-3.55, 0.47, -2.95), 2.75)
    source.name = "CardIntake"
    var target := _bench(Vector3(3.55, 0.47, -2.95), 2.4)
    target.name = "CardSorting"
    _bench_plate(source, Loc.t("sorting.card_source", self), 1.0)
    _bench_plate(target, Loc.t("sorting.card_trays", self), -1.0)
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
        var at := Vector3(-3.55 + (float(cell % 6) - 2.5) * 0.185, 0.965,
            -2.95 + (floorf(float(cell) / 6.0) - 4.0) * 0.28)
        var body := _body(work, at, Vector3(0.17, 0.040, 0.26), 2)
        body.name = "PlayingCard_%02d" % id
        body.set_meta("sorting_card", id)
        var path := "res://models/playing_cards/individual/card_%02d.gltf" % State.CARD_IDS[id]
        var model: PackedScene = load(path) as PackedScene if State.CARD_IDS[id] >= 0 else null
        if model != null:
            var card := model.instantiate() as Node3D
            card.scale = Vector3.ONE * 0.32
            card.rotation.y = rng.randf_range(-0.15, 0.15)
            body.add_child(card)
        else:
            _box(body, Vector3.ZERO, Vector3(0.16, 0.003, 0.25), _material(Color("#f4e7cf"), 0.8))
            var label := _sign(body, state.card_name(id), Vector3(0, 0.004, 0), 0.0, 0.0014)
            label.rotation.x = -PI / 2.0
            label.modulate = Color("#972c3a") if state.card_kind(id) < 2 else Color("#25262d")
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
        card_labels.append(_plate(tray, State.CARD_SUITS[k], Vector3(-0.451, 0.012, 0), -PI / 2.0, Vector2(0.42, 0.10), Color("#bd777a") if k < 2 else Color("#8da2b5"), true))

func _sync_cards() -> void:
    for id in range(cards.size()):
        cards[id].position = card_sources[id]
        cards[id].visible = state.station_open("cards") and id < state.card_count() and id != state.card_held
        cards[id].collision_layer = 2 if cards[id].visible else 0
    var counts: Array[int] = [0, 0, 0, 0]
    var ordered: Array = state.card_sorted.keys()
    ordered.sort_custom(func(a: int, b: int) -> bool:
        return state.card_rank_index(a) < state.card_rank_index(b))
    for id in ordered:
        var k: int = state.card_kind(id)
        cards[id].position = card_bins[k].position + Vector3(0, 0.008 + float(counts[k]) * 0.005, 0)
        cards[id].collision_layer = 0
        counts[k] += 1
    for k in range(card_labels.size()):
        var target_count := floori(float(state.card_count()) / 4.0)
        card_labels[k].text = "%s  %d/%d" % [State.CARD_SUITS[k], counts[k], target_count]
        card_labels[k].modulate = Color("#8be4a5") if counts[k] == target_count else Color("#f5e3b9")



func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PlayerScript)
    player.set_meta("_sorting_player", true)
    player.floor_snap_length = 0.32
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

    # Compact HUD: only useful session information is persistent.
    var panel := UI.hud_panel(hud_root, 8)
    panel.name = "WorkOverview"
    work_overview = panel
    panel.position = Vector2(14, 14)
    panel.custom_minimum_size.x = 202
    var top := UI.column(panel, 4)
    var headline := UI.row(top, 8)
    shift_label = UI.label(headline, "", 13, UI.MUTED)
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
    headline.add_child(spacer)
    UI.icon(headline, "credits", UI.GOLD, 14)
    wallet_label = UI.label(headline, "", 13, UI.GOLD)
    progress = UI.label(top, "", 16)
    progress_bar = UI.progress(top, State.TOTAL)
    progress_bar.custom_minimum_size.y = 5
    card_status = UI.label(top, "", 12, UI.MUTED)
    UI.divider(top)
    quest_block = UI.column(top, 4)
    quest_block.name = "CurrentAssignment"
    quest_title = UI.icon_label(quest_block, "info", "", 13, UI.GOLD)
    quest_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    quest_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    quest_detail = UI.label(quest_block, "", 12, UI.PALE)
    quest_detail.custom_minimum_size.x = 220
    quest_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    quest_bar = UI.progress(quest_block, 1, Color("#77bfa0"))
    quest_bar.custom_minimum_size.y = 4
    quest_distance = UI.label(quest_block, "", 11, UI.MUTED)
    quest_distance.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    queue_line = UI.row(top, 5)
    UI.icon(queue_line, "settings", UI.MUTED, 13)
    economy_label = UI.label(queue_line, "", 12, UI.MUTED)
    queue_line.hide()
    save_line = UI.row(top, 5)
    save_icon = UI.icon(save_line, "save", Color("#75c899"), 12)
    save_status = UI.label(save_line, "", 11, UI.MUTED)
    save_line.hide()

    inventory_panel = UI.hud_panel(hud_root, 7)
    inventory_panel.name = "CarryInventory"
    inventory_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
    inventory_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
    inventory_panel.custom_minimum_size.x = 202
    inventory_panel.offset_left = 14
    inventory_panel.offset_right = 216
    inventory_panel.offset_top = -53
    inventory_panel.offset_bottom = -14
    var inv := UI.column(inventory_panel, 4)
    hand = UI.label(inv, "", 14, UI.GOLD)
    capacity_bar = UI.progress(inv, State.CAPACITY, Color("#77bfa0"))
    capacity_bar.custom_minimum_size.y = 5
    inventory_grid = GridContainer.new()
    inventory_grid.columns = 3
    inventory_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
    inventory_grid.add_theme_constant_override("h_separation", 4)
    inventory_grid.add_theme_constant_override("v_separation", 3)
    inv.add_child(inventory_grid)
    for k in range(State.VALUES.size()):
        var tile := UI.hud_panel(inventory_grid, 3)
        denomination_panels.append(tile)
        var style := tile.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
        tile.add_theme_stylebox_override("panel", style)
        quality_styles.append(style)
        var line := UI.row(tile, 4)
        var swatch := ColorRect.new()
        swatch.color = visuals.colors[k].albedo_color
        swatch.custom_minimum_size = Vector2(6, 12)
        swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
        line.add_child(swatch)
        denomination_counts.append(UI.label(line, "", 11))
        tile.hide()
    inventory_grid.hide()
    for service in ["Dirty", "Suspect", "Reject"]:
        var notice := UI.hud_panel(inv, 4)
        notice.name = "Held" + service
        var color: Color = QUALITY_COLORS[service]
        var style := notice.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
        style.border_color = color.darkened(0.25)
        style.bg_color = Color("#17181d", 0.92)
        notice.add_theme_stylebox_override("panel", style)
        var line := UI.row(notice, 5)
        UI.icon(line, "info", color, 14)
        var title := UI.label(line, "", 12, color)
        quality_rows[service] = notice
        quality_counts[service] = title
        notice.hide()
    work_overview.minimum_size_changed.connect(_schedule_hud_layout)
    inventory_panel.minimum_size_changed.connect(_schedule_hud_layout)
    hud_root.resized.connect(_schedule_hud_layout)

    var center := CenterContainer.new()
    center.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud_root.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    crosshair = UI.label(center, "•", 17, Color.WHITE)
    crosshair.add_theme_color_override("font_outline_color", Color("#111216"))
    crosshair.add_theme_constant_override("outline_size", 4)

    var bottom := CenterContainer.new()
    bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud_root.add_child(bottom)
    bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    bottom.offset_top = -96
    bottom.offset_bottom = -12
    var prompts := UI.column(bottom, 5)
    toast_panel = UI.hud_panel(prompts, 5)
    var toast := UI.row(toast_panel, 9)
    toast_icon = UI.icon(toast, "info", UI.GOLD, 14)
    message = UI.label(toast, "", 13)
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    toast_panel.hide()
    prompt_panel = UI.hud_panel(prompts, 5)
    var prompt := UI.row(prompt_panel, 10)
    var key_panel := UI.hud_panel(prompt, 3)
    prompt_key = UI.label(key_panel, Controls.hint(self), 12, UI.GOLD)
    hint = UI.label(prompt, "", 14)
    prompt_panel.hide()
    var notice_anchor := CenterContainer.new()
    notice_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud_root.add_child(notice_anchor)
    notice_anchor.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
    notice_anchor.offset_left = -210
    notice_anchor.offset_right = 210
    notice_anchor.offset_top = 18
    notice_anchor.offset_bottom = 90
    quest_notice = UI.hud_panel(notice_anchor, 12)
    quest_notice.name = "CareerNotification"
    var notice_column := UI.column(quest_notice, 5)
    quest_notice_title = UI.icon_label(notice_column, "new", "", 16, Color("#a5e8b3"))
    quest_notice_detail = UI.label(notice_column, "", 13, UI.PALE)
    quest_notice_detail.custom_minimum_size.x = 245
    quest_notice_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    quest_notice.hide()
    # Full key guide lives in pause menu instead of covering the play view.

    pause_overlay = UI.overlay(root, Color("#101116", 0.86))
    var pause_fit := UI.fitted(pause_overlay)
    var pause_panel := UI.panel(pause_fit, true, 28)
    pause_panel.name = "PauseCard"
    var menu := UI.column(pause_panel, 13)
    menu.custom_minimum_size.x = 430
    UI.icon_label(menu, "gameplay", Loc.t("sorting.title", self), 17, UI.GOLD)
    UI.label(menu, Loc.t("sorting.pause", self), 30)
    UI.label(menu, Loc.t("sorting.pause_subtitle", self), 15, UI.MUTED)
    UI.label(menu, Loc.t("sorting.help", self) % Controls.hint(self), 12, UI.MUTED)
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

func _schedule_hud_layout() -> void:
    call_deferred("_layout_compact_hud")

func _layout_compact_hud() -> void:
    if not is_instance_valid(work_overview) or not is_instance_valid(inventory_panel):
        return
    work_overview.reset_size()
    var needed := inventory_panel.get_combined_minimum_size()
    inventory_panel.offset_top = -14.0 - needed.y
    inventory_panel.offset_bottom = -14.0
    inventory_panel.offset_right = 14.0 + needed.x

func _confirm_reset() -> void:
    if paused_for_sorting:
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
    shop_summary = UI.label(heading, "", 13, UI.MUTED)
    var credits_panel := UI.panel(header, false, 10)
    shop_wallet = UI.icon_label(credits_panel, "credits", "", 19, UI.GOLD)
    UI.divider(stack)
    var body := UI.row(stack, 12)
    var nav_panel := UI.panel(body, false, 8)
    nav_panel.name = "CareerNavigation"
    var nav := UI.column(nav_panel, 5)
    nav.custom_minimum_size.x = 184
    UI.label(nav, Loc.t("sorting.ui.navigation", self), 12, UI.MUTED)
    var tabs := TabContainer.new()
    career_tabs = tabs
    tabs.name = "CareerPages"
    tabs.tabs_visible = false
    tabs.custom_minimum_size = Vector2(615, 430)
    tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    tabs.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
    body.add_child(tabs)
    var career_page := _shop_page("career", Loc.t("sorting.career.tab", self), "gameplay", nav)
    var hero := UI.panel(career_page, false, 12)
    var hero_stack := UI.column(hero, 7)
    UI.label(hero_stack, Loc.t("sorting.ui.active_assignment", self), 12, UI.GOLD)
    career_shop_title = UI.label(hero_stack, "", 22)
    career_shop_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    career_shop_detail = UI.label(hero_stack, "", 14, UI.PALE)
    career_shop_detail.custom_minimum_size.x = 500
    career_shop_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    career_shop_action = UI.button(hero_stack, Loc.t("sorting.career.find_upgrade", self), "install", _show_recommended_upgrade, "green")
    UI.divider(career_page)
    career_total_label = UI.label(career_page, "", 14, UI.GOLD)
    career_total_bar = UI.progress(career_page, Career.QUESTS.size(), Color("#77bfa0"))
    for index in range(Career.QUESTS.size()):
        var quest: Dictionary = Career.QUESTS[index]
        var step := UI.hud_panel(career_page, 7)
        var column := UI.column(step, 4)
        var title := UI.label(column, "", 14)
        title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        career_steps.append(title)
        career_step_bars.append(UI.progress(column, int(quest["target"]), Color("#77bfa0")))
    UI.label(career_page, Loc.t("sorting.career.guide", self), 12, UI.MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    UI.divider(nav)
    UI.label(nav, Loc.t("sorting.shop.equipment_section", self), 12, UI.GOLD)
    for category in ["Transport", "Collection", "Automation", "Services", "Workspace", "Cosmetics"]:
        var page := _shop_page(category, Loc.t("sorting.content.category." + category, self), "settings", nav)
        shop_category_tabs[category] = shop_pages[category]
        var category_header := UI.hud_panel(page, 12)
        var category_column := UI.column(category_header, 5)
        UI.label(category_column, Loc.t("sorting.content.category." + category, self), 23, UI.GOLD)
        shop_category_summary[category] = UI.label(category_column, "", 13, UI.PALE)
        var filter_row := UI.row(category_column, 6)
        for filter_index in range(3):
            var filter_button := UI.button(filter_row, Loc.t("sorting.shop.filter.%d" % filter_index, self), "settings", _set_shop_filter.bind(filter_index))
            filter_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            filter_button.custom_minimum_size.y = 34
            filter_button.add_theme_font_size_override("font_size", 12)
            filter_button.set_meta("catalog_filter", filter_index)
            shop_filter_buttons.append(filter_button)
        var empty := UI.label(page, Loc.t("sorting.shop.empty", self), 14, UI.MUTED)
        empty.hide()
        shop_empty[category] = empty
        var grid := GridContainer.new()
        grid.columns = 1
        grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        grid.add_theme_constant_override("h_separation", 10)
        grid.add_theme_constant_override("v_separation", 8)
        page.add_child(grid)
        for id in State.UPGRADES:
            var spec: Dictionary = State.UPGRADES[id]
            if spec["category"] != category:
                continue
            var card := UI.panel(grid, false, 8)
            shop_cards[id] = card
            card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            var content := UI.row(card, 12)
            UI.icon(content, "settings", UI.GOLD, 29)
            var details := UI.column(content, 4)
            details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            details.custom_minimum_size.x = 260
            UI.label(details, Loc.t("sorting.content.name." + str(id), self), 17).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            var description := UI.label(details, Loc.t("sorting.content.desc." + str(id), self), 13, UI.MUTED)
            description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            shop_status[id] = UI.label(details, "", 12, UI.MUTED)
            shop_status[id].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            shop_unlock_bars[id] = UI.progress(details, maxi(1, state.unlock_work(str(id))), Color("#d2b779"))
            var actions := UI.column(content, 5)
            actions.custom_minimum_size.x = 155
            UI.label(actions, "%d CR" % int(spec["cost"]), 15, UI.GOLD)
            var button := UI.button(actions, "", "install", _buy.bind(str(id)), "green")
            button.custom_minimum_size.y = 38
            shop_buttons[id] = button
    UI.divider(nav)
    UI.label(nav, Loc.t("sorting.shop.records_section", self), 12, UI.GOLD)
    var jobs := _shop_page("contracts", Loc.t("sorting.content.contracts", self), "credits", nav)
    shop_jobs_tab = shop_pages["contracts"]
    UI.label(jobs, Loc.t("sorting.content.contract.subtitle", self), 18, UI.GOLD).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    contract_summary = UI.label(jobs, "", 15, Color("#a5e8b3"))
    contract_summary.hide()
    for index in range(State.CONTRACT_TARGETS.size()):
        var card := UI.panel(jobs, false, 10)
        contract_rows.append(card)
        var column := UI.column(card, 6)
        var line := UI.row(column, 8)
        var title := UI.label(line, Loc.t("sorting.content.contract.%d" % index, self), 15)
        title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        contract_labels.append(UI.label(line, "", 13, UI.GOLD))
        contract_bars.append(UI.progress(column, State.CONTRACT_TARGETS[index], Color("#77bfa0")))
        var button := UI.button(column, "", "credits", _claim_contract.bind(index), "green")
        button.custom_minimum_size.y = 36
        contract_buttons.append(button)
    UI.label(jobs, Loc.t("sorting.content.contract.footer", self), 13, UI.MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    var stats := _shop_page("stats", Loc.t("sorting.content.milestones", self), "info", nav)
    shop_stats_tab = shop_pages["stats"]
    UI.label(stats, Loc.t("sorting.content.stats.title", self), 22, UI.GOLD)
    for index in range(4):
        var card := UI.panel(stats, false, 9)
        var column := UI.column(card, 4)
        UI.label(column, Loc.t("sorting.ui.stat.%d" % index, self), 12, UI.GOLD)
        var value := UI.label(column, "", 14)
        value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        stat_values.append(value)
    UI.divider(stats)
    for target in [1000, 5000, 10000, 25000, 50000, 100000, 150000, 250000, 500000, 1000000, 2000000]:
        var column := UI.column(stats, 3)
        UI.label(column, Loc.t("sorting.ui.chip_goal", self) % target, 13, UI.MUTED)
        milestone_bars.append(UI.progress(column, target, Color("#77bfa0")))
    milestone_label = UI.label(stats, "", 12, UI.MUTED)
    tabs.tab_changed.connect(_on_shop_page_changed)
    var notice_slot := Control.new()
    notice_slot.custom_minimum_size.y = 22
    stack.add_child(notice_slot)
    shop_notice = UI.label(notice_slot, "", 13, Color("#a5e8b3"))
    shop_notice.name = "ShopFeedback"
    shop_notice.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shop_notice.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    shop_notice.hide()
    UI.divider(stack)
    var footer := UI.row(stack, 12)
    next_button = UI.button(footer, Loc.t("sorting.next", self), "new", _next_shift, "green", true)
    next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var back := UI.button(footer, Loc.t("sorting.resume", self), "back", _set_shop.bind(false))
    back.custom_minimum_size.x = 180
    shop_overlay.hide()

func _shop_page(key: String, title: String, symbol: String, nav: Control) -> VBoxContainer:
    var scroll := ScrollContainer.new()
    scroll.name = "Page_" + key
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    career_tabs.add_child(scroll)
    shop_pages[key] = scroll
    var button := UI.button(nav, title, symbol, _select_shop_page.bind(key))
    button.custom_minimum_size.y = 37
    button.add_theme_font_size_override("font_size", 14)
    button.alignment = HORIZONTAL_ALIGNMENT_LEFT
    shop_nav[key] = button
    var page := UI.column(scroll, 8)
    page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    return page

func _select_shop_page(key: String) -> void:
    if not shop_open or not shop_pages.has(key):
        return
    var page: Control = shop_pages[key]
    var index := career_tabs.get_tab_idx_from_control(page)
    if not career_tabs.is_tab_hidden(index):
        career_tabs.current_tab = index

func _on_shop_page_changed(index: int) -> void:
    if index < 0:
        return
    var page := career_tabs.get_tab_control(index)
    for key in shop_nav:
        var button: Button = shop_nav[key]
        var selected: bool = shop_pages[key] == page
        if bool(button.get_meta("_sorting_selected", false)) != selected:
            button.set_meta("_sorting_selected", selected)
            button.call("set_accent", "gold", selected)
    if shop_open and is_instance_valid(page) and last_shop_page != index:
        Motion.reveal(page, 0.20)
    last_shop_page = index

func _show_shop_notice(value: String) -> void:
    shop_notice.text = value
    shop_notice_until = Time.get_ticks_msec() + 3200
    Motion.reveal(shop_notice, 0.18)

func _claim_contract(index: int) -> void:
    if shop_open and state.claim_contract(index):
        _mark_dirty()
        sfx.play_event("contract")
        _refresh_hud()
        _refresh_shop()
        _show_shop_notice(Loc.t("sorting.ui.contract_claimed", self))
        Motion.pulse(contract_rows[index], Color(1.20, 1.35, 1.16))

func _set_shop_filter(value: int) -> void:
    shop_filter = value
    _refresh_shop()

func _refresh_shop() -> void:
    _refresh_career_shop()
    shop_summary.text = Loc.t("sorting.content.summary", self) % [state.staff_level(), Loc.t("sorting.content.rank." + state.staff_rank(), self), Loc.t("sorting.content.shift." + state.shift_type(), self), state.shift_total()]
    for index in range(contract_buttons.size()):
        var button := contract_buttons[index]
        var goal: int = state.contract_target(index)
        var done: int = state.contract_progress(index)
        contract_labels[index].text = "%d/%d" % [mini(done, goal), goal]
        Motion.range_to(contract_bars[index], goal, mini(done, goal))
        button.text = Loc.t("sorting.content.claimed", self) if state.claimed.has(index) else ("+%d CR" % state.contract_reward(index))
        contract_rows[index].visible = state.contract_available(index)
        button.disabled = state.claimed.has(index) or done < goal or not state.contract_available(index)
        var ready := not button.disabled
        if ready and not bool(contract_ready.get(index, false)):
            Motion.pulse(contract_rows[index], Color(1.20, 1.40, 1.12), 0.55)
        contract_ready[index] = ready
    var available_claims := state.ready_contract_count()
    var claim_value := 0
    for contract_index in range(State.CONTRACT_TARGETS.size()):
        if state.contract_available(contract_index) and not state.claimed.has(contract_index) and state.contract_progress(contract_index) >= state.contract_target(contract_index):
            claim_value += state.contract_reward(contract_index)
    var contract_nav: Button = shop_nav["contracts"]
    contract_nav.text = Loc.t("sorting.contract.ready", self) % available_claims if available_claims > 0 else Loc.t("sorting.content.contracts", self)
    contract_nav.modulate = Color("#a5e8b3") if available_claims > 0 else Color.WHITE
    contract_summary.text = Loc.t("sorting.contract.summary", self) % [available_claims, claim_value]
    Motion.fade(contract_summary, available_claims > 0)
    var total := state.manual_total + state.machine_total
    var lines: Array[String] = [Loc.t("sorting.content.stats.earned", self) % [state.lifetime_earned, state.completed_shifts]]
    lines.append(Loc.t("sorting.content.stats.work", self) % [state.manual_total, state.machine_total, state.cards_total])
    lines.append(Loc.t("sorting.content.stats.extra", self) % [state.packed_total, state.decks_total, state.side_totals[0], state.side_totals[1]])
    lines.append(Loc.t("sorting.content.stats.quality", self) % [state.rejected_total, state.vip_total, state.collectibles_total])
    for index in range(stat_values.size()):
        stat_values[index].text = lines[index]
    for bar in milestone_bars:
        Motion.range_to(bar, bar.max_value, mini(total, int(bar.max_value)))
    milestone_label.text = Loc.t("sorting.ui.chip_total", self) % total
    Motion.counter(shop_wallet, state.wallet, false, Loc.t("sorting.wallet", self))
    for id in State.UPGRADES:
        var button: Button = shop_buttons[id]
        var status: Label = shop_status[id]
        var spec: Dictionary = State.UPGRADES[id]
        var requirement: String = spec["requires"]
        button.text = Loc.t("sorting.purchase", self) % int(spec["cost"])
        button.disabled = not state.can_buy(str(id))
        var meter: ProgressBar = shop_unlock_bars[id]
        var goal_work := state.unlock_work(str(id))
        meter.visible = not state.upgrades.has(id) and not state.upgrade_milestone_met(str(id)) and goal_work > 0
        Motion.range_to(meter, maxi(1, goal_work), mini(goal_work, state.manual_total + state.machine_total))
        if state.upgrades.has(id):
            button.text = Loc.t("sorting.owned", self)
            status.text = Loc.t("sorting.active", self)
            status.modulate = Color("#75c899")
        elif not requirement.is_empty() and not state.upgrades.has(requirement):
            status.text = Loc.t("sorting.requires", self) % Loc.t("sorting.content.name." + requirement, self)
            status.modulate = Color("#f2ae70")
        elif not state.upgrade_milestone_met(str(id)):
            status.text = Loc.t("sorting.unlock.work", self) % state.unlock_work(str(id))
            status.modulate = Color("#f2ae70")
        elif state.wallet < int(spec["cost"]):
            status.text = Loc.t("sorting.insufficient", self)
            status.modulate = Color("#f2ae70")
        else:
            status.text = Loc.t("sorting.available", self)
            status.modulate = Color("#75c899")
    next_button.disabled = not state.is_complete()
    next_button.text = Loc.t("sorting.next", self) if state.wave == state.wave_count() else Loc.t("sorting.content.next_delivery", self) % [state.wave + 1, state.wave_count()]

func _set_shop(value: bool) -> void:
    if paused_for_sorting:
        return
    shop_open = value
    if is_instance_valid(quest_marker):
        quest_marker.visible = false
        if not value:
            _update_quest_marker()
    pending_interact = false
    if not value:
        _release_menu_focus(shop_overlay)
    shop_overlay.mouse_filter = Control.MOUSE_FILTER_STOP if value else Control.MOUSE_FILTER_IGNORE
    Motion.modal(shop_overlay, value)
    Motion.fade(hud_root, not value, 0.18)
    focus_marker.hide()
    player.call("set_interaction_locked", value)
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED
    if value:
        shop_filter = 0
        last_shop_page = -1
        career_tabs.current_tab = 0
        _refresh_shop()
        _on_shop_page_changed(career_tabs.current_tab)
        if career_shop_action.visible:
            career_shop_action.grab_focus()

func _buy(id: String) -> void:
    if shop_open and state.buy(id):
        _mark_dirty()
        sfx.play_event("buy")
        side_jobs.sync(self)
        _refresh_hud()
        _refresh_shop()
        var purchase_text := Loc.t("sorting.ui.purchase_success", self) % Loc.t("sorting.content.name." + id, self)
        if quest_notice.visible and quest_notice_until > Time.get_ticks_msec():
            purchase_text += "  ·  " + Loc.t("sorting.ui.quest_complete", self)
        _show_shop_notice(purchase_text)
        Motion.pulse(shop_cards[id], Color(1.15, 1.30, 1.14))
        Motion.pulse(shop_wallet, Color(1.20, 1.08, 0.80))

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
    _tick_quality(delta)
    var near_feed := state.upgrades.has("gravity_feed") and player.global_position.distance_to(feed_body.global_position) < 2.0
    if state.upgrades.has("auto_feed") and not state.held.is_empty() and (player.global_position.distance_to(sorter_body.global_position) < 2.0 or near_feed):
        if state.enqueue() > 0:
            sfx.play_event("feed")
            _mark_dirty()
            _refresh_hud()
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
    if is_instance_valid(quest_notice) and Time.get_ticks_msec() >= quest_notice_until:
        Motion.fade(quest_notice, false, 0.24)
    if is_instance_valid(shop_notice) and Time.get_ticks_msec() >= shop_notice_until:
        Motion.fade(shop_notice, false, 0.20)
    sfx.set_machine(not paused_for_sorting and not shop_open and not state.queued.is_empty(), sorter_body.global_position, 1.0 / state.sorter_interval())
    if paused_for_sorting or shop_open or not is_instance_valid(camera):
        return
    quest_clock += delta
    if quest_clock >= 0.25:
        quest_clock = 0.0
        _update_quest_marker()
        _update_marker_visibility()
    var reduced_motion := bool(Controls.pref(self, "reduced_menu_motion", false))
    var running := not state.queued.is_empty() and state.upgrades.has("sorter")
    var desired_speed := (18.0 if state.upgrades.has("sorter_pro") else (14.0 if state.upgrades.has("industrial_sorter") else (8.0 if state.upgrades.has("turbo") else 3.5))) if running else 0.0
    machine_visual_speed = lerpf(machine_visual_speed, desired_speed, 1.0 - exp(-delta * 6.0))
    if not reduced_motion:
        machine_rotor.rotate_y(delta * machine_visual_speed)
        machine_phase = fposmod(machine_phase + delta * 4.0, TAU)
    var load_ratio := float(state.queued.size()) / maxi(1, state.sorter_capacity())
    var energy := 0.45 + load_ratio * 0.7 + (0.18 * sin(machine_phase) if running and not reduced_motion else 0.0)
    machine_light.light_energy = lerpf(machine_light.light_energy, energy, 1.0 - exp(-delta * 7.0))
    machine_status_material.emission_energy_multiplier = lerpf(machine_status_material.emission_energy_multiplier, energy, 1.0 - exp(-delta * 7.0))
    var previous_hint := hint.text
    hint.text = ""
    var actionable := false
    if is_instance_valid(focused):
        if focused.has_meta("sorting_chip") and focused.collision_layer != 0:
            hint.text = Loc.t("sorting.pick", self) % State.VALUES[state.kind(int(focused.get_meta("sorting_chip")))]
            if state.scoop_radius() > 0.0:
                hint.text += "  ·  " + Loc.t("sorting.scoop_hint", self)
            var chip_id := int(focused.get_meta("sorting_chip"))
            if not state.treated.has(chip_id) and not state.condition_hint(chip_id).is_empty():
                hint.text += "  ·  " + Loc.t("sorting.content.condition." + state.condition_hint(chip_id), self)
            actionable = state.held.size() < state.capacity()
        elif focused.has_meta("sorting_bin"):
            var k := int(focused.get_meta("sorting_bin"))
            hint.text = Loc.t("sorting.bin", self) % State.VALUES[k]
            actionable = state.ready_matching(k) > 0
        elif focused.has_meta("sorting_card"):
            hint.text = Loc.t("sorting.card_pick", self) % state.card_name(int(focused.get_meta("sorting_card")))
            actionable = state.card_held < 0
        elif focused.has_meta("sorting_card_bin"):
            var suit := int(focused.get_meta("sorting_card_bin"))
            hint.text = Loc.t("sorting.card_deposit", self) % State.CARD_SUITS[suit]
            actionable = state.card_kind(state.card_held) == suit
        elif focused.has_meta("sorting_side_item"):
            var job := int(focused.get_meta("sorting_side_job"))
            var id := int(focused.get_meta("sorting_side_item"))
            hint.text = Loc.t("sorting.content.side_pick", self) % [Loc.t("sorting.content.side." + State.SIDE_NAMES[job], self), _side_kind_name(job, state.side_kind(job, id))]
            actionable = state.side_held.size() < state.side_capacity(job) and (state.side_held_job < 0 or state.side_held_job == job)
        elif focused.has_meta("sorting_side_bin"):
            var job := int(focused.get_meta("sorting_side_job"))
            var kind := int(focused.get_meta("sorting_side_bin"))
            hint.text = Loc.t("sorting.content.side_sort", self) % [Loc.t("sorting.content.side." + State.SIDE_NAMES[job], self), _side_kind_name(job, kind)]
            actionable = state.side_held_job == job and not state.side_held.is_empty()
        elif focused.has_meta("sorting_packaging"):
            hint.text = Loc.t("sorting.content.pack_prompt", self) % state.ready_racks()
            if state.can_package_deck():
                hint.text += Loc.t("sorting.content.deck_ready", self)
            actionable = state.ready_racks() > 0 or state.can_package_deck()
        elif focused.has_meta("sorting_service"):
            var service := str(focused.get_meta("sorting_service"))
            hint.text = Loc.t("sorting.content.clean_prompt" if service == "Dirty" else ("sorting.content.return_prompt" if service == "Reject" else "sorting.content.inspect_prompt"), self)
            var pending := state.held_service_count(service)
            if pending > 0:
                hint.text += "  ·  %d" % pending
            actionable = pending > 0 and not service_jobs.has(service)
            if service_jobs.has(service):
                hint.text = Loc.t("sorting.quality.busy", self) % float(service_jobs[service]["remaining"])
        elif focused.has_meta("sorting_shop"):
            hint.text = Loc.t("sorting.shop_open", self)
            actionable = true
        elif focused.has_meta("sorting_machine") or focused.has_meta("sorting_gravity_feed"):
            var unlocked := state.upgrades.has("sorter") and (not focused.has_meta("sorting_gravity_feed") or state.upgrades.has("gravity_feed"))
            hint.text = Loc.t("sorting.upper.feed" if focused.has_meta("sorting_gravity_feed") else ("sorting.machine_feed" if unlocked else "sorting.machine_locked"), self)
            if unlocked:
                hint.text += "  %d/%d" % [state.queued.size(), state.sorter_capacity()]
            actionable = unlocked and not state.held.is_empty() and state.queued.size() < state.sorter_capacity()
    crosshair.modulate = Color("#89e4a5") if actionable else Color.WHITE
    var has_hint := not hint.text.is_empty()
    if not has_hint and prompt_panel.visible:
        hint.text = previous_hint
    Motion.fade(prompt_panel, has_hint, 0.12)
    prompt_key.modulate = Color("#89e4a5") if actionable else UI.GOLD
    _update_focus(actionable)
    _update_station_fx(delta)
    if Time.get_ticks_msec() > message_until:
        Motion.fade(toast_panel, false, 0.20)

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
    var service := state.service_category(int(focused.get_meta("sorting_chip")))
    var tint: Color = QUALITY_COLORS.get(service, Color("#dabd84"))
    focus_material.albedo_color = tint
    focus_material.emission = tint
    focus_marker.show()

func _update_station_fx(delta: float) -> void:
    var reduced := bool(Controls.pref(self, "reduced_menu_motion", false))
    plates.update(delta, quest_plate_target, focused, reduced)
    quality_fx.update(delta, reduced)
    packaging_remaining = maxf(0.0, packaging_remaining - delta)
    var packing := packaging_remaining > 0.0
    var pack_phase := 1.0 - packaging_remaining / 0.9
    for sample in packaging_samples:
        if not packing:
            sample.hide()
        sample.position.y = 0.61 + (sin(pack_phase * PI) * 0.08 if packing and not reduced else 0.0)
        sample.rotation.y = pack_phase * 0.65 if packing and not reduced else 0.0
    var pack_energy := 1.5 if packing else (0.65 if packaging_ready else 0.18)
    packaging_status.emission_energy_multiplier = lerpf(packaging_status.emission_energy_multiplier, pack_energy, 1.0 if reduced else 1.0 - exp(-delta * 9.0))
    for k in range(bin_flash.size()):
        bin_flash[k] = maxf(0.0, bin_flash[k] - delta)
        var base_color := Color("#66c9ca") if state.upgrades.has("premium_trim") else (Color("#edc46f") if state.upgrades.has("tray_trim") else Color("#bc9a64"))
        var color := Color("#75c899") if state.quota(k) > 0 and state.counts[k] == state.quota(k) else base_color
        var strength := smoothstep(0.0, 1.0, bin_flash[k] / 0.45) if not reduced else 0.0
        var target_color := color.lerp(Color("#fff2c7"), strength)
        var blend := 1.0 if reduced else 1.0 - exp(-delta * 12.0)
        bin_status_materials[k].emission = bin_status_materials[k].emission.lerp(target_color, blend)
        bin_status_materials[k].emission_energy_multiplier = lerpf(bin_status_materials[k].emission_energy_multiplier, 0.45 + strength * 1.4, blend)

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
    var surface := str(chips[id].get_meta("sorting_surface"))
    var cell := _chip_cell(center)
    var reach_cells := ceili(radius / CHIP_CELL_SIZE)
    for dx in range(-reach_cells, reach_cells + 1):
        for dz in range(-reach_cells, reach_cells + 1):
            for other in chip_cells.get(cell + Vector3i(dx, 0, dz), []):
                if chips[other].collision_layer == 2 and str(chips[other].get_meta("sorting_surface")) == surface and chips[other].position.distance_squared_to(center) <= radius * radius:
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
    if not Motion.enabled(self) or active_pickup_fx.size() >= 9:
        return
    var ghost := visuals.build(work, source_poses[id].origin, state.kind(id), false)
    active_pickup_fx.append(ghost)
    var destination := work.to_local(camera.global_position - camera.global_transform.basis.z * 0.35 - camera.global_transform.basis.y * 0.25)
    var tween := ghost.create_tween().set_parallel(true)
    var origin := ghost.position
    var apex := origin.lerp(destination, 0.45) + Vector3.UP * 0.16
    tween.tween_method(func(t: float) -> void:
        ghost.position = origin.lerp(apex, t).lerp(apex.lerp(destination, t), t), 0.0, 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    tween.tween_property(ghost, "rotation:y", ghost.rotation.y + TAU * 0.65, 0.22)
    tween.tween_property(ghost, "scale", Vector3.ONE * 0.15, 0.22)
    tween.finished.connect(func() -> void:
        active_pickup_fx.erase(ghost)
        ghost.queue_free())

# A small representative transfer, not a second physics object or payout.
func _animate_deposit(id: int, k: int) -> void:
    if not Motion.enabled(self) or active_pickup_fx.size() >= 9:
        return
    var origin := work.to_local(camera.global_position - camera.global_transform.basis.z * 0.45 - camera.global_transform.basis.y * 0.3)
    var destination: Vector3 = field.transforms[id].origin
    var ghost := visuals.build(work, origin, k, false)
    active_pickup_fx.append(ghost)
    var apex := origin.lerp(destination, 0.5) + Vector3.UP * 0.22
    var tween := ghost.create_tween().set_parallel(true)
    tween.tween_method(func(t: float) -> void:
        ghost.position = origin.lerp(apex, t).lerp(apex.lerp(destination, t), t), 0.0, 1.0, 0.23).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    tween.tween_property(ghost, "rotation:y", TAU * 0.5, 0.23)
    tween.tween_property(ghost, "scale", Vector3.ONE * 0.25, 0.23)
    tween.finished.connect(func() -> void:
        active_pickup_fx.erase(ghost)
        ghost.queue_free())

func _interact(target: StaticBody3D) -> void:
    if target == null or target.collision_layer == 0:
        return
    if target.has_meta("sorting_card"):
        if state.card_pick(int(target.get_meta("sorting_card"))):
            _sync_cards()
            _mark_dirty()
            sfx.play_event("card_pick")
            _refresh_hud()
        else:
            _feedback("sorting.card_hand_full")
    elif target.has_meta("sorting_card_bin"):
        if state.card_deposit(int(target.get_meta("sorting_card_bin"))) >= 0:
            _sync_cards()
            _mark_dirty()
            sfx.play_event("card_place")
            _refresh_hud()
            _feedback("sorting.cards_done" if state.card_sorted.size() == state.card_count() else "sorting.card_sorted")
        else:
            _feedback("sorting.card_wrong")
    elif target.has_meta("sorting_side_item"):
        if state.side_pick(int(target.get_meta("sorting_side_job")), int(target.get_meta("sorting_side_item"))):
            side_jobs.sync(self)
            _mark_dirty()
            sfx.play_event("dice" if int(target.get_meta("sorting_side_job")) == 0 else "cash")
            _refresh_hud()
        else:
            _show_service_message(Loc.t("sorting.content.side_full", self))
    elif target.has_meta("sorting_side_bin"):
        var amount := state.side_deposit(int(target.get_meta("sorting_side_job")), int(target.get_meta("sorting_side_bin")))
        if amount > 0:
            side_jobs.sync(self)
            _mark_dirty()
            sfx.play_event("dice" if int(target.get_meta("sorting_side_job")) == 0 else "cash")
            _refresh_hud()
            _show_service_message(Loc.t("sorting.content.side_result", self) % amount)
        else:
            _show_service_message(Loc.t("sorting.content.side_wrong", self))
    elif target.has_meta("sorting_packaging"):
        var amount := state.package_racks()
        var deck := state.package_deck()
        if amount > 0 or deck:
            packaging_remaining = 0.9
            for i in range(packaging_samples.size()):
                packaging_samples[i].visible = i < maxi(amount, 1)
            _mark_dirty()
            sfx.play_event("pack")
            _refresh_hud()
            _show_service_message(Loc.t("sorting.content.pack_result", self) % [amount, Loc.t("sorting.content.deck_packed", self) if deck else ""])
        else:
            _show_service_message(Loc.t("sorting.content.pack_empty", self))
    elif target.has_meta("sorting_service"):
        var service := str(target.get_meta("sorting_service"))
        if service == "Reject":
            _finish_service(service, [])
        else:
            _start_service(service)
    elif target.has_meta("sorting_shop"):
        _set_shop(true)
    elif target.has_meta("sorting_machine") or target.has_meta("sorting_gravity_feed"):
        if target.has_meta("sorting_gravity_feed") and not state.upgrades.has("gravity_feed"):
            _show_service_message(Loc.t("sorting.upper.locked", self))
            return
        if not state.upgrades.has("sorter"):
            _feedback("sorting.machine_locked")
        elif state.held.is_empty():
            _feedback("sorting.need_chip")
        else:
            var count := state.enqueue()
            if count == 0:
                _show_service_message(Loc.t("sorting.content.buffer_full", self))
                return
            _mark_dirty()
            sfx.play_event("chute" if target.has_meta("sorting_gravity_feed") else "feed")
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
            var first := state.counts[k] - state.rejected_by_kind(k)
            var moved := state.deposit(k)
            if moved.is_empty():
                _show_service_message(Loc.t("sorting.content.wrong_tray", self))
                return
            for i in range(moved.size()):
                _stack_chip(moved[i], k, first + i)
                if i < 3:
                    _animate_deposit(moved[i], k)
            bin_flash[k] = 0.45
            _mark_dirty()
            sfx.play_event("deposit")
            _refresh_hud()
            if state.is_complete():
                _delivery_feedback()
            else:
                _feedback("sorting.batch", moved.size())

# A service reserves only the selected hand IDs. No payout or chip mutation
# occurs until the timer completes; an interrupted save retains the hand.
func _start_service(service: String) -> void:
    if service_jobs.has(service):
        _show_service_message(Loc.t("sorting.quality.busy", self) % float(service_jobs[service]["remaining"]))
        return
    var ids: Array[int] = []
    var sample_kinds: Array[int] = []
    for chip_id in state.held:
        if state.service_category(chip_id) == service and ids.size() < state.service_limit(service):
            ids.append(chip_id)
            sample_kinds.append(state.kind(chip_id))
    if ids.is_empty():
        _show_service_message(Loc.t("sorting.content.no_service", self))
        return
    var kit := "cleaner" if service == "Dirty" else "inspection"
    var per_chip := (0.13 if service == "Dirty" else 0.20) * (0.55 if state.upgrades.has(kit + "_plus") else 1.0)
    var duration := minf(22.0, (1.8 if service == "Dirty" else 2.4) + per_chip * ids.size())
    service_jobs[service] = {"ids": ids, "remaining": duration}
    quality_fx.activate(service, sample_kinds, 0, duration)
    sfx.play_event("clean_start" if service == "Dirty" else "scan_start")
    _show_service_message(Loc.t("sorting.quality.started", self) % [ids.size(), duration])
    _refresh_quality_hud()

func _tick_quality(delta: float) -> void:
    for service in service_jobs.keys():
        var job: Dictionary = service_jobs[service]
        job["remaining"] = maxf(0.0, float(job["remaining"]) - delta)
        if float(job["remaining"]) <= 0.0:
            service_jobs.erase(service)
            var ids: Array[int] = job["ids"]
            _finish_service(str(service), ids)
        else:
            var entry: Dictionary = quality_fx.stations[service]
            var label: Label3D = entry["label"]
            label.text = Loc.t("sorting.plate.clean" if service == "Dirty" else "sorting.plate.inspect", self) + "\n" + Loc.t("sorting.quality.busy", self) % float(job["remaining"])

func _finish_service(service: String, ids: Array[int]) -> void:
    var before := state.rejected_total
    var serviced := state.service_held(service, ids)
    if serviced <= 0:
        _show_service_message(Loc.t("sorting.content.no_service", self))
        _refresh_quality_hud()
        return
    if quality_fx.stations.has(service):
        quality_fx.complete(service, state.rejected_total - before)
    if state.rejected_total > before:
        _sync_board(false)
    _mark_dirty()
    sfx.play_event("clean_done" if service == "Dirty" else ("scan_done" if service == "Suspect" else "reject"))
    _refresh_hud()
    if state.is_complete():
        _delivery_feedback()
    else:
        var key := "sorting.quality.cleaned" if service == "Dirty" else ("sorting.quality.inspected" if service == "Suspect" else "sorting.content.service_result")
        var result := Loc.t(key, self) % serviced if service == "Dirty" else (Loc.t(key, self) % [serviced, state.rejected_total - before] if service == "Suspect" else Loc.t(key, self) % (state.rejected_total - before))
        _show_service_message(result)

func _sort_one() -> void:
    var id := state.process_one()
    if id < 0:
        return
    var k := state.kind(id)
    _stack_chip(id, k, state.counts[k] - 1 - state.rejected_by_kind(k))
    bin_flash[k] = 0.45
    _mark_dirty()
    sfx.play_event("machine_tick", true)
    _refresh_hud()
    if state.is_complete():
        _delivery_feedback()

func _return_chip() -> void:
    service_jobs.clear()
    quality_fx.reset()
    var ids := state.return_held()
    for id in ids:
        chips[id].show()
        chips[id].collision_layer = 2
        field.set_chip(id, source_poses[id])
        _sync_special_marker(id, true)
    var returned_card := state.card_return()
    if returned_card >= 0:
        _sync_cards()
    var returned_side := state.side_return()
    if returned_side:
        side_jobs.sync(self)
    if not ids.is_empty() or returned_card >= 0 or returned_side:
        _mark_dirty()
        sfx.play_event("return")
        _refresh_hud()
        _feedback("sorting.returned")

func _delivery_feedback() -> void:
    if state.is_shift_complete():
        _feedback("sorting.complete")
        _announce_shift(Loc.t("sorting.ui.shift_complete", self), Loc.t("sorting.complete", self))
    else:
        _show_service_message(Loc.t("sorting.content.delivery_complete", self))
        _announce_shift(Loc.t("sorting.ui.delivery_complete", self), Loc.t("sorting.content.delivery_complete", self))

func _side_kind_name(job: int, kind: int) -> String:
    var name_value: String = SideJobs.KIND_NAMES[job][kind]
    return Loc.t("sorting.content.kind." + name_value, self) if job == 0 else name_value

func _show_service_message(value: String) -> void:
    message.text = value
    message.modulate = Color("#f5e3b9")
    toast_icon.modulate = message.modulate
    message_until = Time.get_ticks_msec() + 2000
    Motion.fade(toast_panel, true, 0.15)

func _refresh_quality_hud() -> void:
    var marked: Dictionary = {}
    for chip_id in state.held:
        var service := state.service_category(chip_id)
        if service.is_empty():
            continue
        var kind := state.kind(chip_id)
        # More urgent inspection/return wins when the same value has mixed states.
        if not marked.has(kind) or service != "Dirty":
            marked[kind] = service
    for i in range(quality_styles.size()):
        var style := quality_styles[i]
        var category: String = marked.get(i, "")
        style.border_color = QUALITY_COLORS[category] if not category.is_empty() else Color("#9d8050", 0.55)
        style.bg_color = Color("#17181d", 0.79).lerp(QUALITY_COLORS[category], 0.16) if not category.is_empty() else Color("#17181d", 0.79)
    for service in ["Dirty", "Suspect", "Reject"]:
        var amount := state.held_service_count(service)
        var label: Label = quality_counts[service]
        var row: Control = quality_rows[service]
        if amount > 0:
            label.text = Loc.t("sorting.quality.held." + service, self) % amount
        Motion.fade(row, amount > 0, 0.18)
        if amount > int(quality_previous.get(service, 0)):
            Motion.pulse(label, Color(1.25, 1.25, 1.25), 0.35)
        quality_previous[service] = amount
        quality_fx.set_pending(service, amount)
        if quality_fx.stations.has(service):
            var entry: Dictionary = quality_fx.stations[service]
            var plate_label: Label3D = entry["label"]
            var title := Loc.t("sorting.plate.clean" if service == "Dirty" else "sorting.plate.inspect", self)
            plate_label.text = title + ("\n" + Loc.t("sorting.quality.busy", self) % float(service_jobs[service]["remaining"]) if service_jobs.has(service) else ("\n" + Loc.t("sorting.quality.pending", self) % amount if amount > 0 else ""))

func _refresh_hud() -> void:
    _sync_career_world()
    _refresh_quest_hud()
    progress.text = Loc.t("sorting.progress", self) % [state.shift_done(), state.shift_total()]
    var new_delivery := last_shift != state.shift or last_wave != state.wave
    Motion.range_to(progress_bar, state.shift_total(), state.shift_done(), new_delivery or not motion_ready)
    Motion.range_to(capacity_bar, state.capacity(), state.held.size(), not motion_ready)
    if not new_delivery and last_progress >= 0 and state.shift_done() > last_progress and floori(float(state.shift_done()) / 100.0) > floori(float(last_progress) / 100.0):
        Motion.pulse(progress_bar, Color(1.30, 1.45, 1.15), 0.5)
    last_progress = state.shift_done()
    last_shift = state.shift
    last_wave = state.wave
    if last_hand_counts.size() != State.VALUES.size():
        last_hand_counts.resize(State.VALUES.size())
        last_hand_counts.fill(0)
    for k in range(State.VALUES.size()):
        var count := state.matching(k)
        denomination_counts[k].text = "%s × %d" % [State.VALUES[k], count]
        if count > last_hand_counts[k] and motion_ready:
            Motion.pulse(denomination_counts[k], Color(1.35, 1.25, 1.05), 0.28)
        last_hand_counts[k] = count
        Motion.fade(denomination_panels[k], count > 0, 0.12)
    Motion.fade(inventory_grid, not state.held.is_empty(), 0.14)
    _refresh_quality_hud()
    hand.text = Loc.t("sorting.capacity", self) % [state.held.size(), state.capacity()]
    for k in range(bins.size()):
        bin_labels[k].text = "%s  |  LOCKED" % State.VALUES[k] if state.quota(k) == 0 else "%s  |  %d / %d" % [State.VALUES[k], state.counts[k], state.quota(k)]
        bin_labels[k].modulate = Color("#8be4a5") if state.quota(k) > 0 and state.counts[k] == state.quota(k) else Color("#f5e3b9")
    shift_label.text = Loc.t("sorting.shift_label", self) % state.shift
    if state.wave_count() > 1:
        shift_label.text += " · %d/%d" % [state.wave, state.wave_count()]
    Motion.counter(wallet_label, state.wallet, not motion_ready)
    if last_wallet >= 0 and state.wallet > last_wallet:
        Motion.pulse(wallet_label, Color(1.15, 1.35, 1.10), 0.30)
    last_wallet = state.wallet
    economy_label.text = Loc.t("sorting.content.queue", self) % [state.queued.size(), state.sorter_capacity()]
    Motion.fade(queue_line, not state.queued.is_empty(), 0.15)
    Motion.fade(card_status, state.station_open("cards") or state.side_held_job >= 0, 0.15)
    card_status.text = Loc.t("sorting.cards_progress", self) % [state.card_sorted.size(), state.card_count()]
    if state.card_held >= 0:
        card_status.text += "  ·  " + state.card_name(state.card_held)
    if state.side_held_job >= 0:
        card_status.text += "  ·  %s %d/%d" % [Loc.t("sorting.content.side." + State.SIDE_NAMES[state.side_held_job], self), state.side_held.size(), state.side_capacity(state.side_held_job)]
    var racks_ready := state.ready_racks()
    packaging_ready = racks_ready > 0 or state.can_package_deck()
    pack_label.text = Loc.t("sorting.plate.pack", self) % racks_ready
    if state.can_package_deck():
        pack_label.text += "\n" + Loc.t("sorting.plate.deck", self)
    trophy_label.text = Loc.t("sorting.plate.collection", self) % state.collectibles_total
    for i in range(trophy_chips.size()):
        trophy_chips[i].visible = i < state.collectibles_total
    for stock_id in store_stock:
        var light: StandardMaterial3D = store_stock[stock_id]
        light.emission = Color("#75c899") if state.upgrades.has(stock_id) else (Color("#d4ac6c") if state.can_buy(str(stock_id)) else Color("#675b4b"))
        light.emission_energy_multiplier = 0.85 if state.upgrades.has(stock_id) else 0.30
    if state.upgrades.has("gravity_feed"):
        feed_label.text = "%s\n%d / %d" % [Loc.t("sorting.upper.chute", self), state.queued.size(), state.sorter_capacity()]
    if state.upgrades.has("sorter"):
        machine_label.text = "%s\n%d / %d  ·  %.1f/s" % [Loc.t("sorting.machine", self), state.queued.size(), state.sorter_capacity(), 1.0 / state.sorter_interval()]
        machine_light.light_color = Color("#83e7a4") if state.queued.is_empty() else Color("#ffcf76")
    else:
        machine_label.text = Loc.t("sorting.machine", self)
        machine_light.light_color = Color("#d98272")
        machine_light.light_energy = 0.45
    commercial_module.visible = state.upgrades.has("turbo")
    industrial_module.visible = state.upgrades.has("industrial_sorter")
    executive_module.visible = state.upgrades.has("sorter_pro")
    for i in range(hopper_samples.size()):
        var sample := hopper_samples[i]
        sample.visible = i < state.queued.size()
        if sample.visible:
            var body_mesh := sample.get_child(0) as MeshInstance3D
            body_mesh.material_override = visuals.colors[state.kind(state.queued[i])]
    for lamp in task_lights:
        lamp.light_energy = 1.45 if state.upgrades.has("work_lighting") else 1.10
        lamp.light_color = Color("#ffd199") if state.upgrades.has("luxury_lighting") else Color("#ffe4c5")
    machine_status_material.albedo_color = machine_light.light_color
    machine_status_material.emission = machine_light.light_color
    # Refit changed strings immediately; light animation runs in _process.
    plates.update(0.0, quest_plate_target, focused)

func _quest_key(quest: Dictionary, suffix: String) -> String:
    return "sorting.career." + str(quest["id"]) + "." + suffix

func _quest_text(quest: Dictionary) -> String:
    return Loc.t(_quest_key(quest, "detail"), self)

func _refresh_quest_hud() -> void:
    var index := Career.current(state)
    var previous := career_index
    var changed := previous >= 0 and index > previous
    career_index = index
    if index >= Career.QUESTS.size():
        quest_title.text = Loc.t("sorting.career.complete", self)
        quest_detail.text = Loc.t("sorting.career.freeplay", self)
        quest_bar.hide()
        quest_distance.hide()
    else:
        var quest: Dictionary = Career.QUESTS[index]
        var goal := int(quest["target"])
        var done := mini(goal, Career.progress(state, quest))
        quest_title.text = "%02d/%02d  ·  %s" % [index + 1, Career.QUESTS.size(), Loc.t(_quest_key(quest, "title"), self)]
        quest_detail.text = _quest_text(quest)
        Motion.range_to(quest_bar, goal, done, previous != index)
        quest_bar.show()
        quest_distance.show()
    if changed:
        Motion.reveal(quest_block, 0.30)
        Motion.pulse(quest_title, Color(1.15, 1.30, 1.08), 0.55)
        _announce_career(previous, index)
    _update_quest_marker()

func _refresh_career_shop() -> void:
    var index := Career.current(state)
    var suggested := ""
    if index < Career.QUESTS.size():
        var quest: Dictionary = Career.QUESTS[index]
        suggested = Career.recommended_upgrade(state, quest)
        career_shop_title.text = "%02d/%02d  ·  %s" % [index + 1, Career.QUESTS.size(), Loc.t(_quest_key(quest, "title"), self)]
        career_shop_detail.text = "%s\n\n%d / %d" % [_quest_text(quest), mini(int(quest["target"]), Career.progress(state, quest)), int(quest["target"])]
        if not suggested.is_empty():
            career_shop_detail.text += "\n" + Loc.t("sorting.career.recommended", self) % Loc.t("sorting.content.name." + suggested, self)
    else:
        career_shop_title.text = Loc.t("sorting.career.complete", self)
        career_shop_detail.text = Loc.t("sorting.career.freeplay", self)
    career_shop_action.visible = not suggested.is_empty() and state.upgrade_introduced(suggested)
    career_total_label.text = Loc.t("sorting.ui.career_total", self) % [index, Career.QUESTS.size()]
    Motion.range_to(career_total_bar, Career.QUESTS.size(), index)
    for step_index in range(career_steps.size()):
        var step: Dictionary = Career.QUESTS[step_index]
        var title := career_steps[step_index]
        var bar := career_step_bars[step_index]
        var done := mini(int(step["target"]), Career.progress(state, step))
        var status := "done" if step_index < index else ("current" if step_index == index else "upcoming")
        title.text = "%02d · %s  —  %s" % [step_index + 1, Loc.t(_quest_key(step, "title"), self), Loc.t("sorting.ui.step." + status, self)]
        title.modulate = Color("#a5e8b3") if status == "done" else (UI.GOLD if status == "current" else UI.MUTED)
        bar.visible = step_index == index
        Motion.range_to(bar, int(step["target"]), done)
    var available_categories: Dictionary = {}
    var counts_by_category: Dictionary = {}
    for category in shop_category_tabs:
        counts_by_category[category] = [0, 0, 0, 0]
    for id in State.UPGRADES:
        var card: Control = shop_cards[id]
        var spec: Dictionary = State.UPGRADES[id]
        var prerequisite := str(spec["requires"])
        var known := state.upgrade_introduced(str(id)) or (not prerequisite.is_empty() and state.upgrades.has(prerequisite))
        var owned := state.upgrades.has(id)
        var can_purchase := state.can_buy(str(id))
        var tally: Array = counts_by_category[spec["category"]]
        tally[0] += 1
        tally[1] += 1 if owned else 0
        tally[2] += 1 if can_purchase else 0
        card.visible = known and (shop_filter == 0 or (shop_filter == 1 and not owned) or (shop_filter == 2 and owned))
        tally[3] += 1 if card.visible else 0
        if known:
            available_categories[spec["category"]] = true
    for filter_button in shop_filter_buttons:
        filter_button.call("set_accent", "gold", int(filter_button.get_meta("catalog_filter")) == shop_filter)
    for category in shop_category_tabs:
        var tally: Array = counts_by_category[category]
        var summary: Label = shop_category_summary[category]
        summary.text = Loc.t("sorting.shop.category_summary", self) % [tally[1], tally[0], tally[2]]
        var empty: Label = shop_empty[category]
        empty.visible = tally[3] == 0
        var tab: Control = shop_category_tabs[category]
        var available := available_categories.has(category)
        career_tabs.set_tab_hidden(career_tabs.get_tab_idx_from_control(tab), not available)
        shop_nav[category].visible = available
    career_tabs.set_tab_hidden(career_tabs.get_tab_idx_from_control(shop_jobs_tab), state.manual_total + state.machine_total < 150 and state.shift == 1)
    career_tabs.set_tab_hidden(career_tabs.get_tab_idx_from_control(shop_stats_tab), state.shift == 1 and state.manual_total < 30)
    shop_nav["contracts"].visible = not career_tabs.is_tab_hidden(career_tabs.get_tab_idx_from_control(shop_jobs_tab))
    shop_nav["stats"].visible = not career_tabs.is_tab_hidden(career_tabs.get_tab_idx_from_control(shop_stats_tab))

func _show_recommended_upgrade() -> void:
    var index := Career.current(state)
    if index >= Career.QUESTS.size():
        return
    var id := Career.recommended_upgrade(state, Career.QUESTS[index])
    if not shop_open or id.is_empty() or not state.upgrade_introduced(id):
        return
    shop_filter = 0
    _refresh_shop()
    var tab: Control = shop_category_tabs[State.UPGRADES[id]["category"]]
    career_tabs.current_tab = career_tabs.get_tab_idx_from_control(tab)
    var button: Button = shop_buttons[id]
    (tab as ScrollContainer).call_deferred("ensure_control_visible", button)
    Motion.pulse(shop_cards[id], Color(1.28, 1.18, 0.90), 0.60)
    if not button.disabled:
        button.grab_focus()

func _build_quest_marker() -> void:
    quest_marker = _sign(work, "", Vector3.ZERO, 0.0, 0.0025)
    quest_marker.name = "CareerWaypoint"
    quest_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    quest_marker.no_depth_test = true
    quest_marker.modulate = Color("#e7c77f")

func _nearest_chip(quality_only: bool = false) -> Node3D:
    var nearest: Node3D
    var distance := INF
    var player_on_upper := player.global_position.y > 2.8
    for id in range(state.batch_size()):
        if chips[id].collision_layer == 0 or (quality_only and not state.needs_service(id)):
            continue
        var squared := player.global_position.distance_squared_to(chips[id].global_position)
        if (chips[id].global_position.y > 2.8) != player_on_upper:
            squared += 400.0
        if squared < distance:
            distance = squared
            nearest = chips[id]
    return nearest

func _chip_destination(quality_only: bool = false) -> Node3D:
    for id in state.held:
        if state.needs_service(id):
            var condition_name := state.condition(id)
            if condition_name == "Dirty":
                return service_body
            if condition_name in ["Damaged", "Foreign"]:
                return reject_body
            return career_groups["quality"].get_node("InspectionStation")
    if not state.held.is_empty():
        return bins[state.kind(state.held[0])]
    var target := _nearest_chip(quality_only)
    return target if target != null else shop_body

func _quest_destination(route: String) -> Node3D:
    match route:
        "shop": return shop_body
        "shift": return shop_body if state.is_complete() else _chip_destination()
        "pack": return pack_body
        "chips": return _chip_destination()
        "quality": return _chip_destination(true)
        "machine":
            for id in state.held:
                if state.needs_service(id):
                    return _chip_destination()
            var intake := feed_body if state.upgrades.has("gravity_feed") and player.global_position.y > 2.0 else sorter_body
            return intake if not state.held.is_empty() or not state.queued.is_empty() else _chip_destination()
        "cards":
            if state.card_held >= 0:
                return card_bins[state.card_kind(state.card_held)]
            for id in range(state.card_count()):
                if cards[id].collision_layer != 0:
                    return cards[id]
        "dice", "cash":
            var job := 0 if route == "dice" else 1
            if state.side_held_job == job and not state.side_held.is_empty():
                return side_jobs.trays[job][state.side_kind(job, state.side_held[0])]
            for item in side_jobs.items[job]:
                if item.collision_layer != 0:
                    return item as Node3D
    return shop_body

func _update_quest_marker() -> void:
    if not is_instance_valid(quest_marker) or not is_instance_valid(player) or career_index < 0:
        return
    if career_index >= Career.QUESTS.size():
        quest_plate_target = null
        quest_marker.hide()
        return
    var quest: Dictionary = Career.QUESTS[career_index]
    var route := Career.route(state, quest)
    var destination := _quest_destination(route)
    if not is_instance_valid(destination):
        quest_plate_target = null
        quest_marker.hide()
        return
    quest_plate_target = destination
    var height := 1.1 if destination is StaticBody3D and (destination.has_meta("sorting_gravity_feed") or destination.has_meta("sorting_shop") or destination.has_meta("sorting_machine") or destination.has_meta("sorting_packaging") or destination.has_meta("sorting_service")) else 0.28
    var marker_position: Vector3 = destination.global_position + Vector3.UP * height
    var target_upper := destination.global_position.y > 2.8 and destination.global_position.x < -12.0
    var player_upper := player.global_position.y > 2.8 and player.global_position.x < -12.0
    var on_stair := player.global_position.x < -5.95 and player.global_position.x > -12.25 and absf(player.global_position.z - 8.5) < 1.3
    var via_stairs := target_upper != player_upper or on_stair
    if via_stairs:
        if target_upper:
            marker_position = Vector3(-12.65, 3.65, 8.5) if on_stair else Vector3(-5.65, 0.6, 8.5)
        else:
            marker_position = Vector3(-5.65, 0.6, 8.5) if on_stair else Vector3(-12.65, 3.65, 8.5)
    quest_marker.global_position = marker_position
    var distance := player.global_position.distance_to(marker_position)
    quest_marker.text = "◆"
    quest_marker.visible = not shop_open and not paused_for_sorting and (via_stairs or distance > 4.0 or destination.has_meta("sorting_chip") or destination.has_meta("sorting_card") or destination.has_meta("sorting_side_item"))
    quest_distance.text = "%d/%d · %s · %dm" % [mini(int(quest["target"]), Career.progress(state, quest)), int(quest["target"]), Loc.t("sorting.career.route." + route, self), roundi(distance)]

func _feedback(key: String, count: int = 0) -> void:
    message.text = Loc.t(key, self) % count if key in ["sorting.batch", "sorting.collected", "sorting.queued"] else Loc.t(key, self)
    message.modulate = Color("#f3aa97") if key in ["sorting.wrong", "sorting.full_hand", "sorting.need_chip", "sorting.machine_locked", "sorting.card_wrong", "sorting.card_hand_full"] else Color("#a5e8b3")
    toast_icon.modulate = message.modulate
    Motion.fade(toast_panel, true, 0.15)
    message_until = Time.get_ticks_msec() + (6500 if key == "sorting.complete" else 2600)


func _set_paused(value: bool) -> void:
    if shop_open:
        return
    paused_for_sorting = value
    pending_interact = false
    player.call("set_interaction_locked", value)
    if not value:
        _release_menu_focus(pause_overlay)
    pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP if value else Control.MOUSE_FILTER_IGNORE
    Motion.modal(pause_overlay, value)
    Motion.fade(hud_root, not value, 0.18)
    if is_instance_valid(quest_marker):
        quest_marker.hide()
        if not value:
            _update_quest_marker()
    focus_marker.hide()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED

func _release_menu_focus(overlay: Control) -> void:
    var owner := get_viewport().gui_get_focus_owner()
    if owner != null and overlay.is_ancestor_of(owner):
        owner.release_focus()

func _announce_shift(title: String, detail: String) -> void:
    quest_notice_title.text = title
    quest_notice_detail.text = detail
    quest_notice_until = Time.get_ticks_msec() + 4400
    Motion.reveal(quest_notice, 0.30)

func _announce_career(previous: int, next: int) -> void:
    var completed: Dictionary = Career.QUESTS[previous]
    quest_notice_title.text = Loc.t("sorting.ui.quest_complete", self)
    quest_notice_detail.text = Loc.t(_quest_key(completed, "title"), self)
    if next - previous > 1:
        quest_notice_detail.text += "  ·  " + Loc.t("sorting.ui.more_completed", self) % (next - previous - 1)
    if next < Career.QUESTS.size():
        quest_notice_detail.text += "\n" + Loc.t("sorting.ui.next_assignment", self) % Loc.t(_quest_key(Career.QUESTS[next], "title"), self)
    else:
        quest_notice_detail.text += "\n" + Loc.t("sorting.career.complete", self)
    quest_notice_until = Time.get_ticks_msec() + 4400
    Motion.reveal(quest_notice, 0.26)
    if shop_open:
        _show_shop_notice(quest_notice_detail.text.replace("\n", "  ·  "))

func _on_sorting_motion_option(key: String) -> void:
    if key != "reduced_menu_motion" or not bool(Controls.pref(self, key, false)):
        return
    for node in [hud_root, shop_overlay, pause_overlay, prompt_panel, toast_panel, quest_notice, inventory_grid, queue_line, save_line, card_status, quest_block, shop_notice]:
        Motion.fade(node, bool(node.get_meta("_sorting_fade_target", node.visible)), 0.0, true)
    for tile in denomination_panels:
        Motion.fade(tile, bool(tile.get_meta("_sorting_fade_target", tile.visible)), 0.0, true)
    for row in quality_rows.values():
        Motion.fade(row, bool(row.get_meta("_sorting_fade_target", row.visible)), 0.0, true)
    for label in quality_counts.values():
        Motion.cancel(label, "pulse")
        label.self_modulate = Color.WHITE
    quality_fx.update(0.0, true)
    for node in [quest_title, wallet_label, shop_wallet]:
        Motion.cancel(node, "pulse")
        node.self_modulate = Color.WHITE
    for overlay in [shop_overlay, pause_overlay]:
        var fit := overlay.get_child(0) as Control
        Motion.cancel(fit, "slide")
        fit.position.y = 0.0
    for page in shop_pages.values():
        Motion.cancel(page, "fade")
        page.modulate.a = 1.0
    for card in shop_cards.values():
        Motion.cancel(card, "pulse")
        card.self_modulate = Color.WHITE
    for card in contract_rows:
        Motion.cancel(card, "pulse")
        card.self_modulate = Color.WHITE
    Motion.range_to(progress_bar, state.shift_total(), state.shift_done(), true)
    Motion.range_to(capacity_bar, state.capacity(), state.held.size(), true)
    Motion.counter(wallet_label, state.wallet, true)
    _refresh_quest_hud()
    if shop_open:
        _refresh_shop()

func _reset_board() -> void:
    service_jobs.clear()
    quality_fx.reset()
    quality_previous.clear()
    machine_phase = 0.0
    machine_visual_speed = 0.0
    packaging_remaining = 0.0
    for sample in packaging_samples:
        sample.hide()
        sample.position.y = 0.61
        sample.rotation.y = 0.0
    last_hand_counts.clear()
    contract_ready.clear()
    last_progress = -1
    bin_flash.fill(0.0)
    sorter_elapsed = 0.0
    for ghost in active_pickup_fx:
        if is_instance_valid(ghost):
            ghost.queue_free()
    active_pickup_fx.clear()
    _sync_board()
    _sync_cards()
    side_jobs.sync(self)
    player.position = Vector3(0, 0.06, 11)
    player.velocity = Vector3.ZERO
    player.rotation = Vector3.ZERO
    camera.rotation = Vector3.ZERO
    message.text = ""
    Motion.fade(toast_panel, false, 0.0, true)
    Motion.fade(quest_notice, false, 0.0, true)
    quest_notice_until = 0
    Motion.fade(shop_notice, false, 0.0, true)
    shop_notice_until = 0
    last_shift = -1
    last_wave = -1
    last_wallet = -1
    Motion.counter(wallet_label, state.wallet, true)
    _mark_dirty()
    _refresh_hud()
    _flush_save()

func _mark_dirty() -> void:
    if save_enabled:
        if not save_dirty and is_instance_valid(save_status):
            Motion.fade(save_line, true, 0.15)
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
            Motion.fade(save_line, false, 0.20)
            save_status.text = Loc.t("sorting.saved", self)
            save_icon.modulate = Color("#75c899")
    elif is_instance_valid(save_status):
        Motion.fade(save_line, true, 0.15)
        save_status.text = Loc.t("sorting.save_failed", self)
        save_icon.modulate = Color("#df8490")

func _exit_tree() -> void:
    _flush_save()


func _next_shift() -> void:
    if not shop_open or not state.next_shift():
        return
    _reset_board()
    _set_shop(false)
    if state.wave > 1:
        var detail := Loc.t("sorting.content.delivery_ready", self) % [state.wave, state.wave_count()]
        _show_service_message(detail)
        _announce_shift(Loc.t("sorting.ui.delivery_started", self), detail)
    else:
        _feedback("sorting.shift_started")
        _announce_shift(Loc.t("sorting.ui.shift_started", self) % state.shift, Loc.t("sorting.content.shift." + state.shift_type(), self))

func _restart() -> void:
    career_index = -1
    state.start_expanded_career()
    _reset_board()
    _set_paused(false)

func _return_to_menu() -> void:
    if not paused_for_sorting:
        return
    _flush_save()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    get_tree().change_scene_to_file("res://ui/menu.tscn")
