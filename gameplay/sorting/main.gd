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
const Career = preload("res://gameplay/sorting/career.gd")
const TechTree = preload("res://gameplay/sorting/tech_tree.gd")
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
var delivery_elapsed := 0.0
var shop_body: StaticBody3D
var sorter_body: StaticBody3D
var field := ChipField.new()
var sfx := SortingSfx.new()
var source_poses: Array[Transform3D] = []
var source_shape := CylinderShape3D.new()
var plates := Plates.new()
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
var shop_zoom_label: Label
var shop_zoom := 0.8
var service_body: StaticBody3D
var quality_fx := QualityFX.new()
var quality_rows: Dictionary = {}
var quality_counts: Dictionary = {}
var quality_previous: Dictionary = {}
var quality_styles: Array[StyleBoxFlat] = []
const QUALITY_COLORS := {"Dirty": Color("#e6a961"), "Suspect": Color("#b2b9f4"), "Reject": Color("#e3918b")}
var task_lights: Array[OmniLight3D] = []
var special_labels: Dictionary = {}
var marker_pool: Array[Label3D] = []
var machine_hud_elapsed := 0.0
var machine_hud_pending := false
var shared_box_meshes: Dictionary = {}
const MAX_MARKERS := 48
var commercial_module: Node3D
var industrial_module: Node3D
var milestone_label: Label
var pack_body: StaticBody3D
var pack_label: Label3D
var reject_body: StaticBody3D
var trophy_label: Label3D
var trophy_chips: Array[Node3D] = []
var career_groups: Dictionary = {}
var career_gates: Dictionary = {}
var career_visibility: Dictionary = {}
var career_index := -1
var quest_title: Label
var quest_detail: Label
var quest_distance: Label
var quest_bar: ProgressBar
var quest_hud_until := 0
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
var archive_labels: Array[Label] = []
var archive_header: Label
var mastery_labels: Array[Label] = []
var shift_focus_label: Label
var selective_button: Button
var production_button: Button
var mastery_heading: Label
var depth_modules: Dictionary = {}
var last_packed_total := -1
var pack_flash_pending := 0
var last_archive_seen: Dictionary = {}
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
var shop_trees: Dictionary = {}
var shop_next_unlock: Dictionary = {}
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
    _build_service_counter()
    _group_station("quality", before, Vector3(-19.0, UpperWorkshop.TOP, 15.05))
    before = work.get_child_count()
    _build_packaging()
    _group_station("pack", before, Vector3.ZERO)
    before = work.get_child_count()
    _build_returns()
    _group_station("returns", before, Vector3(-15.55, UpperWorkshop.TOP, 16.63))
    before = work.get_child_count()
    _build_trophy_display()
    _group_station("collection", before, Vector3.ZERO)
    _build_career_gates()
    _sync_board(false)
    dressing.decorate_workspace(work)
    _build_focus_marker()
    _build_player()
    _build_hud()
    _refresh_hud()
    plates.update(0.0, null, null, true)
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
    if not shared_box_meshes.has(size):
        var mesh := BoxMesh.new()
        mesh.size = size
        shared_box_meshes[size] = mesh
    instance.mesh = shared_box_meshes[size]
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
    # Former side-job wing is no longer part of this workplace.
    # Close the ground-floor west corridor beyond the end of the bar,
    # keeping the counter, stools and original corner pillars intact.
    var gate := _body(work, Vector3(-9.25, 3.0, -6.52), Vector3(0.26, 6.0, 12.92))
    gate.name = "CareerGate_staff"
    _box(gate, Vector3.ZERO, Vector3(0.26, 6.0, 12.92), WALL)
    _box(gate, Vector3(0.15, -1.95, 0), Vector3(0.05, 2.0, 12.84), PANEL)
    _box(gate, Vector3(0.15, -0.92, 0), Vector3(0.07, 0.07, 12.84), gold)
    _plate(gate, Loc.t("sorting.closed", self), Vector3(0.143, 0.1, 0), PI / 2.0, Vector2(2.6, 0.34))
    career_gates["staff"] = gate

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
    for key in ["pack", "sorter", "quality", "returns", "collection"]:
        _set_station_visible(key, state.station_open(key))
    _set_station_visible("gravity_feed", state.upgrades.has("gravity_feed"))
    for k in range(bins.size()):
        bins[k].visible = state.quota(k) > 0
        bins[k].collision_layer = 2 if bins[k].visible else 0

func _clear_sorting_intake_props() -> void:
    for path in ["Decor/Plant_00", "Decor/Plant_01"]:
        var node := hall.get_node_or_null(path)
        if node != null:
            node.free()
    # Remove authored busts; the model layer also skips deferred population.
    for node in hall.find_children("*", "", true, false):
        if not is_instance_valid(node):
            continue
        var node_name := str(node.name)
        if node_name.begins_with("MarbleBust") or node_name.begins_with("BustPedestal") or node_name == "BustHighlight" or str(node.get_meta("source_asset", "")) == "marble_bust_01":
            node.free()

func _build_partition() -> void:
    var wall_body := _body(work, Vector3(CUT_X, 3.0, -6.5), Vector3(0.35, 6.0, 13.4))
    wall_body.name = "WestWingPartition"
    _box(wall_body, Vector3.ZERO, Vector3(0.35, 6.0, 13.4), WALL)
    _box(wall_body, Vector3(0.19, -1.95, 0), Vector3(0.12, 2.0, 13.0), PANEL)
    _box(wall_body, Vector3(0.26, 2.78, 0), Vector3(0.14, 0.19, 13.0), gold)
    _plate(wall_body, Loc.t("sorting.closed", self), Vector3(0.188, 0.3, 0), PI / 2.0, Vector2(2.6, 0.36))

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
        var table: Vector3 = ChipLayout.INTAKE_TABLES[station]
        var source := _bench(table + Vector3.UP * 0.47)
        source.rotation.y = PI / 2.0
        source.name = "SourceTable_%02d" % (station + 1)
        _bench_plate(source, "%s %02d" % [Loc.t("sorting.source", self), station + 1], -1.0 if station == 1 else 1.0)
        if station == 0:
            _work_light(table.x, table.z)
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
            if k == 5:
                dressing.collection_six_details(bin)
            bin_status_materials[k] = status_mat
            bin_flash[k] = 0.0
            var accent: Color = visuals.colors[k].albedo_color
            bin_labels[k] = _plate(bin, State.VALUES[k], Vector3(-0.481, 0.012, 0), -PI / 2.0, Vector2(0.84, 0.15), accent.lightened(0.25), true)

func _stack_chip(id: int, k: int, index: int, reject_slot: int = -1) -> void:
    if state.rejected.has(id):
        var slot := reject_slot if reject_slot >= 0 else state.rejected.keys().find(id)
        # Rejection container has bounded visible capacity, not a tower of
        # hundreds of chips. All rejected IDs remain in the work ledger.
        if slot >= 48:
            field.show_chip(id, false)
            return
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
        for id in special_labels.keys():
            _release_marker(id)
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
    var reject_slot := 0
    var reject_slots: Dictionary = {}
    for id in state.rejected:
        reject_slots[id] = reject_slot
        reject_slot += 1
    for id in state.sorted:
        var k: int = state.kind(id)
        _stack_chip(id, k, positions[k], int(reject_slots.get(id, -1)))
        if not state.rejected.has(id):
            positions[k] += 1


func _release_marker(id: int) -> void:
    if special_labels.has(id):
        var label: Label3D = special_labels[id]
        label.hide()
        marker_pool.append(label)
        special_labels.erase(id)

func _sync_special_marker(id: int, available: bool) -> void:
    if not available or state.treated.has(id):
        _release_marker(id)

func _update_marker_visibility() -> void:
    if not is_instance_valid(player):
        return
    var at := work.to_local(player.global_position)
    var cell := _chip_cell(at)
    var radius := ceili(MARKER_RANGE / CHIP_CELL_SIZE)
    var candidates: Array[int] = []
    var distances: Dictionary = {}
    for dx in range(-radius, radius + 1):
        for dy in range(-2, 2):
            for dz in range(-radius, radius + 1):
                for id in chip_cells.get(cell + Vector3i(dx, dy, dz), []):
                    if chips[id].collision_layer != 2 or state.treated.has(id):
                        continue
                    var distance := at.distance_squared_to(chips[id].position)
                    if distance <= MARKER_RANGE * MARKER_RANGE and not state.condition_hint(id).is_empty():
                        candidates.append(id)
                        distances[id] = distance
    candidates.sort_custom(func(a: int, b: int) -> bool: return float(distances[a]) < float(distances[b]))
    candidates.resize(mini(candidates.size(), MAX_MARKERS))
    var wanted: Dictionary = {}
    for id in candidates:
        wanted[id] = true
    for id in special_labels.keys():
        if not wanted.has(id):
            _release_marker(id)
    for id in candidates:
        var condition_name: String = state.condition_hint(id)
        var marker: Label3D
        if special_labels.has(id):
            marker = special_labels[id]
        elif not marker_pool.is_empty():
            marker = marker_pool.pop_back()
            special_labels[id] = marker
        else:
            marker = _sign(work, "", Vector3.ZERO, 0.0, 0.0010)
            marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
            special_labels[id] = marker
        marker.position = chips[id].position + Vector3(0, 0.055, 0)
        marker.text = {"Dirty": "D", "Suspect": "?", "Damaged": "!", "Foreign": "F", "VIP": "VIP", "Commemorative": "★"}.get(condition_name, condition_name)
        marker.modulate = Color("#ecc76f") if condition_name in ["VIP", "Commemorative"] else Color("#ffb992")
        marker.show()

func _build_equipment() -> void:
    var shop := _body(work, Vector3(-4.65, 0.61, 4.35), Vector3(1.20, 1.22, 3.36), 3)
    shop.name = "EquipmentDesk"
    shop.rotation.y = PI
    shop.set_meta("sorting_shop", true)
    shop_body = shop
    dressing.build_shop(shop)
    store_stock = dressing.build_shop_wings(shop)
    _plate(shop, Loc.t("sorting.shop", self), Vector3(0.039, 1.58, 0), -PI / 2.0, Vector2(2.88, 0.19))
    _work_light(-4.65, 4.35)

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
    # Each functional retrofit gets a distinct installed hardware indicator.
    var module_colors := [Color("#56a886"), Color("#658ed2"), Color("#c27566"), Color("#b5a06f")]
    var module_ids := ["prewash_module", "audit_module", "reclaim_module", "production_profile"]
    for i in range(module_ids.size()):
        var module := Node3D.new()
        module.name = "Retrofit_" + str(module_ids[i])
        machine.add_child(module)
        var at := Vector3(0.568, 0.44, -0.39 + 0.26 * float(i))
        _box(module, at, Vector3(0.055, 0.15, 0.19), PANEL)
        var signal_mat := _material(module_colors[i], 0.35, 0.2)
        signal_mat.emission_enabled = true
        signal_mat.emission = module_colors[i]
        signal_mat.emission_energy_multiplier = 0.65
        _box(module, at + Vector3(0.032, 0.025, 0), Vector3(0.018, 0.042, 0.12), signal_mat)
        module.hide()
        depth_modules[module_ids[i]] = module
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
        counter.rotation.y = PI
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
    reject_body.rotation.y = PI
    reject_body.set_meta("sorting_service", "Reject")
    _box(reject_body, Vector3.ZERO, Vector3(1.38, 1.04, 0.78), PANEL)
    _box(reject_body, Vector3(0, 0.53, 0), Vector3(1.44, 0.065, 0.82), WOOD)
    _box(reject_body, Vector3(0, 0.57, 0), Vector3(1.18, 0.025, 0.66), _material(Color("#542d34"), 0.7))
    for side in [-1.0, 1.0]:
        _box(reject_body, Vector3(side * 0.60, 0.66, 0), Vector3(0.035, 0.18, 0.69), gold)
        _box(reject_body, Vector3(0, 0.66, side * 0.34), Vector3(1.16, 0.18, 0.035), gold)
    dressing.returns_details(reject_body)
    _plate(reject_body, Loc.t("sorting.plate.returns", self), Vector3(0, 0.34, 0.394), 0.0, Vector2(1.22, 0.20), Color("#d98272"))

func _build_trophy_display() -> void:
    var display := Node3D.new()
    display.name = "CareerDisplay"
    display.position = Vector3(5.66, 1.25, 13.08)
    work.add_child(display)
    # Recessed art-deco showcase with wall-side base, back and inset lighting.
    _box(display, Vector3(0, -0.07, 0), Vector3(0.42, 0.14, 1.26), WOOD)
    _box(display, Vector3(0.19, 0.24, 0), Vector3(0.15, 0.64, 1.26), PANEL)
    _box(display, Vector3(0.12, -0.19, 0), Vector3(0.24, 0.16, 1.14), WOOD)
    _box(display, Vector3(0.10, 0.24, 0), Vector3(0.025, 0.48, 1.12), felt)
    for y in [0.055, 0.245]:
        _box(display, Vector3(-0.018, y, 0), Vector3(0.20, 0.025, 1.10), WOOD)
        _box(display, Vector3(-0.125, y, 0), Vector3(0.018, 0.026, 1.10), gold)
        for i in range(6):
            _box(display, Vector3(-0.02, y + 0.018, (float(i) - 2.5) * 0.17), Vector3(0.14, 0.012, 0.15), PANEL)
    _box(display, Vector3(0, 0.53, 0), Vector3(0.42, 0.085, 1.26), WOOD)
    _box(display, Vector3(-0.15, 0.48, 0), Vector3(0.035, 0.025, 1.10), gold)
    _box(display, Vector3(-0.19, 0.01, 0), Vector3(0.035, 0.035, 1.20), gold)
    for side in [-1.0, 1.0]:
        _box(display, Vector3(0, 0.23, side * 0.59), Vector3(0.39, 0.50, 0.055), WOOD)
        _box(display, Vector3(-0.20, 0.23, side * 0.59), Vector3(0.025, 0.50, 0.038), gold)
    var showcase_light := OmniLight3D.new()
    showcase_light.position = Vector3(-0.28, 0.43, 0)
    showcase_light.light_color = Color("#ffdf9a")
    showcase_light.light_energy = 0.34
    showcase_light.omni_range = 1.1
    display.add_child(showcase_light)
    trophy_label = _plate(display, "", Vector3(-0.222, 0.54, 0), -PI / 2.0, Vector2(1.18, 0.14), Color("#c5a16b"), true)
    for i in range(State.ARCHIVE_NAMES.size()):
        var trophy: Node3D = visuals.build(display, Vector3(-0.02, 0.15 + floorf(float(i) / 6.0) * 0.19, (float(i % 6) - 2.5) * 0.17), i % State.VALUES.size(), false)
        trophy.name = "Edition_%02d" % i
        trophy.rotation.z = PI / 2.0
        trophy.hide()
        trophy_chips.append(trophy)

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
    UI.label(top, Loc.t("sorting.career.peek_hint", self), 11, UI.MUTED)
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
    quest_block.hide()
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
    # Keep the existing modal animation wrapper, but let the catalog fill it.
    fit.set_meta("fill_viewport", true)
    var frame := UI.panel(fit, true, 14)
    frame.name = "EquipmentCatalog"
    var stack := UI.column(frame, 8)
    var header := UI.row(stack, 10)
    var heading := UI.column(header, 3)
    heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    UI.icon_label(heading, "settings", Loc.t("sorting.shop", self), 27, UI.GOLD)
    shop_summary = UI.label(heading, "", 13, UI.MUTED)
    var zoom_tools := UI.row(header, 4)
    for spec in [["−", -0.1], ["+", 0.1]]:
        var zoom_button := UI.button(zoom_tools, str(spec[0]), "", _change_shop_zoom.bind(float(spec[1])))
        zoom_button.custom_minimum_size = Vector2(42, 34)
    shop_zoom_label = UI.label(zoom_tools, "80%", 14, UI.GOLD)
    var overview := UI.button(zoom_tools, "⊞", "", _fit_shop_tree)
    overview.custom_minimum_size = Vector2(44, 34)
    var credits_panel := UI.panel(header, false, 8)
    shop_wallet = UI.icon_label(credits_panel, "credits", "", 19, UI.GOLD)
    UI.divider(stack)
    var body := UI.row(stack, 8)
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    var nav_panel := UI.panel(body, false, 5)
    nav_panel.name = "CareerNavigation"
    var nav := UI.column(nav_panel, 3)
    nav.custom_minimum_size.x = 158
    UI.label(nav, Loc.t("sorting.ui.navigation", self), 12, UI.MUTED)
    var tabs := TabContainer.new()
    career_tabs = tabs
    tabs.name = "CareerPages"
    tabs.tabs_visible = false
    tabs.custom_minimum_size = Vector2(530, 380)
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
    var category_icons := {"Transport":"modes", "Collection":"archive", "Automation":"settings", "Cleaning":"edit", "Inspection":"info", "Packaging":"save", "Services":"credits", "Cosmetics":"graphics"}
    for category in TechTree.LAYOUT:
        var page := _shop_page(category, Loc.t("sorting.content.category." + category, self), str(category_icons[category]), nav)
        shop_category_tabs[category] = shop_pages[category]
        var scroll: ScrollContainer = shop_pages[category]
        scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
        scroll.follow_focus = true
        var category_header := UI.hud_panel(page, 6)
        var category_column := UI.column(category_header, 2)
        UI.label(category_column, Loc.t("sorting.content.category." + category, self), 23, UI.GOLD)
        shop_category_summary[category] = UI.label(category_column, "", 13, UI.PALE)
        shop_next_unlock[category] = UI.label(category_column, "", 12, UI.MUTED)
        UI.label(category_column, Loc.t("sorting.tech.legend", self), 12, UI.MUTED)
        if category == "Automation":
            UI.label(category_column, Loc.t("sorting.tech.sorter_link", self), 12, UI.GOLD)
            production_button = UI.button(category_column, "", "settings", _toggle_production, "green")
            production_button.hide()
        if category == "Collection":
            selective_button = UI.button(category_column, "", "settings", _toggle_selective, "green")
            selective_button.hide()
        var empty := UI.label(page, Loc.t("sorting.shop.empty", self), 14, UI.MUTED)
        empty.hide()
        shop_empty[category] = empty
        var tree := TechTree.new()
        tree.setup(str(category))
        tree.zoom = shop_zoom
        page.add_child(tree)
        shop_trees[category] = tree
        for id in TechTree.LAYOUT[category]:
            var spec: Dictionary = State.UPGRADES[id]
            var card := UI.panel(tree, false, 9)
            card.name = "Tech_" + str(id)
            shop_cards[id] = card
            tree.add_node(str(id), card)
            var details := UI.column(card, 4)
            var heading_row := UI.row(details, 5)
            UI.icon(heading_row, str(category_icons[category]), UI.GOLD, 16)
            var title := UI.label(heading_row, Loc.t("sorting.content.name." + str(id), self), 14, UI.GOLD)
            title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            title.max_lines_visible = 2
            var description := UI.label(details, Loc.t("sorting.content.desc." + str(id), self), 12, UI.MUTED)
            description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            description.max_lines_visible = 3
            shop_status[id] = UI.label(details, "", 11, UI.MUTED)
            shop_status[id].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            shop_status[id].max_lines_visible = 2
            shop_unlock_bars[id] = UI.progress(details, maxi(1, state.unlock_work(str(id))), Color("#d2b779"))
            shop_unlock_bars[id].hide()
            var spacer := Control.new()
            spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
            spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
            details.add_child(spacer)
            var button := UI.button(details, Loc.t("sorting.purchase", self) % int(spec["cost"]), "install", _buy.bind(str(id)), "green")
            button.custom_minimum_size.y = 34
            button.add_theme_font_size_override("font_size", 12)
            shop_buttons[id] = button
    UI.divider(nav)
    UI.label(nav, Loc.t("sorting.shop.records_section", self), 12, UI.GOLD)
    var jobs := _shop_page("contracts", Loc.t("sorting.content.contracts", self), "credits", nav)
    shop_jobs_tab = shop_pages["contracts"]
    UI.label(jobs, Loc.t("sorting.content.contract.subtitle", self), 18, UI.GOLD).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    shift_focus_label = UI.label(jobs, "", 14, UI.GOLD)
    shift_focus_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
    UI.divider(stats)
    archive_header = UI.label(stats, "", 20, UI.GOLD)
    for i in range(State.ARCHIVE_NAMES.size()):
        archive_labels.append(UI.label(stats, "", 14))
    UI.divider(stats)
    mastery_heading = UI.label(stats, Loc.t("sorting.depth.awards", self), 20, UI.GOLD)
    for i in range(State.AWARDS.size()):
        mastery_labels.append(UI.label(stats, "", 14, UI.PALE))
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
    button.custom_minimum_size.y = 32
    button.add_theme_font_size_override("font_size", 13)
    button.alignment = HORIZONTAL_ALIGNMENT_LEFT
    shop_nav[key] = button
    var page := UI.column(scroll, 8)
    page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    return page

func _change_shop_zoom(amount: float) -> void:
    _apply_shop_zoom(clampf(shop_zoom + amount, 0.25, 1.15))

func _apply_shop_zoom(value: float) -> void:
    shop_zoom = value
    shop_zoom_label.text = "%d%%" % roundi(value * 100.0)
    for category in shop_trees:
        shop_trees[category].set_zoom(value)

func _fit_shop_tree() -> void:
    var page := career_tabs.get_current_tab_control()
    for category in shop_category_tabs:
        if shop_category_tabs[category] == page:
            var tree: Control = shop_trees[category]
            var unscaled := tree.custom_minimum_size / shop_zoom
            var available := page.size - Vector2(24, 20)
            var column := tree.get_parent() as VBoxContainer
            for sibling in column.get_children():
                if sibling != tree and sibling is Control and sibling.visible:
                    available.y -= sibling.get_combined_minimum_size().y + column.get_theme_constant("separation")
            var factor := minf(available.x / maxf(unscaled.x, 1.0), available.y / maxf(unscaled.y, 1.0))
            _apply_shop_zoom(clampf(factor, 0.25, 1.0))
            var scroll := page as ScrollContainer
            scroll.scroll_horizontal = 0
            scroll.scroll_vertical = 0
            return
    _apply_shop_zoom(0.8)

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

func _toggle_selective() -> void:
    if not state.upgrades.has("selective_collector"):
        return
    state.selective_pickup = not state.selective_pickup
    _mark_dirty()
    _refresh_shop()

func _toggle_production() -> void:
    if not state.upgrades.has("production_profile") or not state.queued.is_empty():
        return
    state.express_mode = not state.express_mode
    _mark_dirty()
    _refresh_shop()

func _refresh_shop() -> void:
    _refresh_career_shop()
    production_button.visible = state.upgrades.has("production_profile")
    production_button.disabled = not state.queued.is_empty()
    production_button.text = Loc.t("sorting.depth.express" if state.express_mode else "sorting.depth.integrated", self)
    if production_button.disabled:
        production_button.text += " · " + Loc.t("sorting.depth.drain", self)
    selective_button.visible = state.upgrades.has("selective_collector")
    selective_button.text = Loc.t("sorting.depth.selective" if state.selective_pickup else "sorting.depth.bulk", self)
    shift_focus_label.text = Loc.t("sorting.depth.focus." + state.shift_focus(), self)
    archive_header.visible = state.station_open("collection")
    archive_header.text = Loc.t("sorting.depth.archive", self) % [state.archive.size(), State.ARCHIVE_NAMES.size()]
    for i in range(archive_labels.size()):
        var entry := archive_labels[i]
        entry.visible = state.station_open("collection")
        entry.text = "%s  ·  ×%d" % [State.ARCHIVE_NAMES[i], int(state.archive[i])] if state.archive.has(i) else Loc.t("sorting.depth.undiscovered", self)
        entry.modulate = Color("#d9bd79") if state.archive.has(i) else UI.MUTED
    var show_mastery := state.mastery_value("work") >= 10000
    mastery_heading.visible = show_mastery
    for i in range(mastery_labels.size()):
        var spec: Dictionary = State.AWARDS[i]
        var entry := mastery_labels[i]
        entry.visible = show_mastery and (state.depth_awards.has(i) or state.award_progress(i) >= int(spec["target"]) / 4.0)
        entry.text = "%s  %d/%d  ·  %s%d CR" % [Loc.t("sorting.depth.metric." + str(spec["metric"]), self), mini(state.award_progress(i), int(spec["target"])), int(spec["target"]), "✓ " if state.depth_awards.has(i) else "+", int(spec["reward"])]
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
    lines.append(Loc.t("sorting.content.stats.work", self) % [state.manual_total, state.machine_total])
    lines.append(Loc.t("sorting.content.stats.extra", self) % [state.packed_total, state.career_quality])
    lines.append(Loc.t("sorting.content.stats.quality", self) % [state.rejected_total, state.vip_total, state.collectibles_total])
    for index in range(stat_values.size()):
        stat_values[index].text = lines[index]
    for bar in milestone_bars:
        Motion.range_to(bar, bar.max_value, mini(total, int(bar.max_value)))
    milestone_label.text = Loc.t("sorting.ui.chip_total", self) % total
    Motion.counter(shop_wallet, state.wallet, false, Loc.t("sorting.wallet", self))
    for id in shop_buttons:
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
    if state.is_complete() and not state.is_shift_complete():
        delivery_elapsed += delta
        if delivery_elapsed >= 2.0:
            _advance_delivery()
        return
    delivery_elapsed = 0.0
    var near_feed := state.upgrades.has("gravity_feed") and player.global_position.distance_to(feed_body.global_position) < 2.0
    if state.upgrades.has("auto_feed") and not state.held.is_empty() and (player.global_position.distance_to(sorter_body.global_position) < 2.0 or near_feed):
        if state.enqueue() > 0:
            sfx.play_event("feed")
            _mark_dirty()
            _refresh_hud()
    if not state.queued.is_empty():
        sorter_elapsed += delta
        # Respect faster drives even if a frame spans several machine ticks.
        var steps := 0
        while sorter_elapsed >= state.sorter_interval() and not state.queued.is_empty() and steps < 8:
            sorter_elapsed -= state.sorter_interval()
            _sort_one(false)
            steps += 1
        if steps > 0:
            machine_hud_pending = true
            if state.is_complete():
                _refresh_hud()
                machine_hud_pending = false
                _delivery_feedback()
    else:
        sorter_elapsed = 0.0
    if machine_hud_pending:
        machine_hud_elapsed += delta
        if machine_hud_elapsed >= 0.08 or state.queued.is_empty():
            machine_hud_elapsed = 0.0
            machine_hud_pending = false
            _refresh_hud()

func _process(delta: float) -> void:
    if save_dirty:
        save_clock += delta
        if save_clock >= 1.0:
            _flush_save()
    if is_instance_valid(quest_notice) and Time.get_ticks_msec() >= quest_notice_until:
        Motion.fade(quest_notice, false, 0.24)
    if is_instance_valid(quest_block) and Time.get_ticks_msec() >= quest_hud_until:
        Motion.fade(quest_block, false, 0.20)
    if is_instance_valid(shop_notice) and Time.get_ticks_msec() >= shop_notice_until:
        Motion.fade(shop_notice, false, 0.20)
    sfx.set_machine(not paused_for_sorting and not shop_open and not state.queued.is_empty(), sorter_body.global_position, 1.0 / state.sorter_interval())
    if paused_for_sorting or shop_open or not is_instance_valid(camera):
        return
    quest_clock += delta
    if quest_clock >= 0.25:
        quest_clock = 0.0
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
        elif focused.has_meta("sorting_packaging"):
            hint.text = Loc.t("sorting.content.pack_prompt", self) % state.ready_racks()
            actionable = state.ready_racks() > 0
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
            if unlocked and not state.held.is_empty():
                hint.text += " · " + Loc.t("sorting.depth.eligible", self) % state.machine_eligible_count()
            actionable = unlocked and state.machine_eligible_count() > 0 and state.queued.size() < state.sorter_capacity()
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
    plates.update(delta, null, focused, reduced)
    quality_fx.update(delta, reduced)
    packaging_remaining = maxf(0.0, packaging_remaining - delta)
    if pack_flash_pending > 0 and packaging_remaining <= 0.0:
        packaging_remaining = 0.9
        for i in range(packaging_samples.size()):
            packaging_samples[i].visible = i < pack_flash_pending
        pack_flash_pending = 0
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
        var base_color := Color("#c6d9ea") if state.upgrades.has("showroom_finish") else (Color("#66c9ca") if state.upgrades.has("premium_trim") else (Color("#edc46f") if state.upgrades.has("tray_trim") else Color("#bc9a64")))
        if state.upgrades.has("heritage_finish"):
            base_color = Color("#ad8be3")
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
    elif (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_TAB) or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_BACK):
        var was_open := Time.get_ticks_msec() < quest_hud_until
        quest_hud_until = 0 if was_open else Time.get_ticks_msec() + 6500
        Motion.fade(quest_block, not was_open, 0.18)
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
    _release_marker(id)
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
        if state.matches_pickup(id, other) and _pick_one(other):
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
    if target.has_meta("sorting_packaging"):
        var amount := state.package_racks()
        if amount > 0:
            packaging_remaining = 0.9
            for i in range(packaging_samples.size()):
                packaging_samples[i].visible = i < maxi(amount, 1)
            _mark_dirty()
            sfx.play_event("pack")
            _refresh_hud()
            _show_service_message(Loc.t("sorting.content.pack_result", self) % amount)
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
                _show_service_message(Loc.t("sorting.content.buffer_full" if state.queued.size() >= state.sorter_capacity() else "sorting.depth.no_compatible", self))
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
    if service == "Dirty" and state.shift_focus() == "wash":
        duration *= 1.35
    if state.upgrades.has(kit + "_pro"):
        duration = minf(5.0, maxf(0.9, duration * 0.22))
    if state.upgrades.has("cleaner_lab" if service == "Dirty" else "inspection_lab"):
        duration = maxf(0.45, duration * 0.5)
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
    var before_batch := state.rejected.size()
    var serviced := state.service_held(service, ids)
    if serviced <= 0:
        _show_service_message(Loc.t("sorting.content.no_service", self))
        _refresh_quality_hud()
        return
    if quality_fx.stations.has(service):
        quality_fx.complete(service, state.rejected_total - before)
    if state.rejected_total > before:
        # Rejections append in order. Never scan earlier output chips.
        if before_batch < 48:
            var rejected_ids := state.rejected.keys()
            for slot in range(before_batch, mini(rejected_ids.size(), 48)):
                var id: int = rejected_ids[slot]
                _stack_chip(id, state.kind(id), 0, slot)
    _mark_dirty()
    sfx.play_event("clean_done" if service == "Dirty" else ("scan_done" if service == "Suspect" else "reject"))
    _refresh_hud()
    if state.is_complete():
        _delivery_feedback()
    else:
        var key := "sorting.quality.cleaned" if service == "Dirty" else ("sorting.quality.inspected" if service == "Suspect" else "sorting.content.service_result")
        var result := Loc.t(key, self) % serviced if service == "Dirty" else (Loc.t(key, self) % [serviced, state.rejected_total - before] if service == "Suspect" else Loc.t(key, self) % (state.rejected_total - before))
        _show_service_message(result)

func _sort_one(refresh: bool = true) -> void:
    var id := state.process_one()
    if id < 0:
        return
    var k := state.kind(id)
    if not state.rejected.has(id):
        _stack_chip(id, k, state.counts[k] - 1 - state.rejected_by_kind(k))
        bin_flash[k] = 0.45
    else:
        chips[id].hide()
        chips[id].collision_layer = 0
        _stack_chip(id, k, 0, state.rejected.size() - 1)
        _sync_special_marker(id, false)
    _mark_dirty()
    sfx.play_event("machine_tick", true)
    if refresh:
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
    if not ids.is_empty():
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
    var prior_career := career_index
    _refresh_quest_hud()
    if state.archive.size() != last_archive_seen.size():
        var discovered := PackedStringArray()
        for edition in state.archive:
            if not last_archive_seen.has(edition):
                discovered.append(State.ARCHIVE_NAMES[int(edition)])
        last_archive_seen = state.archive.duplicate()
        if motion_ready and prior_career == career_index and not discovered.is_empty():
            _announce_shift(Loc.t("sorting.depth.discovery", self), " · ".join(discovered))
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
    var hand_counts: Array[int] = []
    hand_counts.resize(State.VALUES.size())
    hand_counts.fill(0)
    for id in state.held:
        hand_counts[state.kind(id)] += 1
    for k in range(State.VALUES.size()):
        var count := hand_counts[k]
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
    var racks_ready := state.ready_racks()
    packaging_ready = racks_ready > 0
    if last_packed_total >= 0 and state.packed_total > last_packed_total and state.upgrades.has("dispatch_line"):
        pack_flash_pending += state.packed_total - last_packed_total
    last_packed_total = state.packed_total
    pack_label.text = Loc.t("sorting.plate.pack", self) % racks_ready
    if state.upgrades.has("dispatch_line"):
        pack_label.text += "\n" + Loc.t("sorting.depth.dispatch", self) % state.packed_total
    trophy_label.text = Loc.t("sorting.plate.collection", self) % state.collectibles_total
    if state.depth_active():
        trophy_label.text += "  ·  %d/%d" % [state.archive.size(), State.ARCHIVE_NAMES.size()]
    for i in range(trophy_chips.size()):
        trophy_chips[i].visible = state.archive.has(i)
    for id in depth_modules:
        depth_modules[id].visible = state.upgrades.has(id)
    for stock_id in store_stock:
        var stock_node := shop_body.get_node_or_null("EquipmentShowroom/Stock_" + str(stock_id)) as Node3D
        if stock_node != null:
            stock_node.visible = state.upgrade_introduced(str(stock_id))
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
        lamp.light_color = Color("#c4dcff") if state.upgrades.has("showroom_finish") else (Color("#ffd199") if state.upgrades.has("luxury_lighting") else Color("#ffe4c5"))
        if state.upgrades.has("heritage_finish"):
            lamp.light_color = Color("#ffe4b2")
    machine_status_material.albedo_color = machine_light.light_color
    machine_status_material.emission = machine_light.light_color
    # Refit changed strings immediately; light animation runs in _process.
    plates.update(0.0, null, focused)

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
        quest_distance.text = "%d/%d · %s" % [done, goal, Loc.t("sorting.career.route." + Career.route(state, quest), self)]
        quest_distance.show()
    if previous < 0 or changed:
        quest_hud_until = Time.get_ticks_msec() + 6500
        Motion.reveal(quest_block, 0.25)
    if changed:
        Motion.pulse(quest_title, Color(1.15, 1.30, 1.08), 0.55)
        _announce_career(previous, index)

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
        var step_panel := title.get_parent().get_parent() as Control
        step_panel.visible = step_index <= index
        bar.visible = step_index == index
        Motion.range_to(bar, int(step["target"]), done)
    var available_categories: Dictionary = {}
    var counts_by_category: Dictionary = {}
    var next_work: Dictionary = {}
    var next_mastery: Dictionary = {}
    for category in shop_category_tabs:
        counts_by_category[category] = [0, 0, 0]
    for id in shop_cards:
        var card: Control = shop_cards[id]
        var spec: Dictionary = State.UPGRADES[id]
        var category := TechTree.category_for(str(id))
        var known := state.upgrade_introduced(str(id))
        var owned := state.upgrades.has(id)
        var can_purchase := state.can_buy(str(id))
        var tally: Array = counts_by_category[category]
        tally[0] += 1 if owned else 0
        tally[1] += 1 if known else 0
        tally[2] += 1 if can_purchase else 0
        card.visible = known
        if known:
            available_categories[category] = true
        else:
            var requirement: String = spec["requires"]
            if (requirement.is_empty() or state.upgrades.has(requirement)) and not state.upgrade_milestone_met(str(id)):
                var goal := state.unlock_work(str(id))
                if goal > state.manual_total + state.machine_total:
                    next_work[category] = mini(int(next_work.get(category, goal)), goal)
                elif spec.has("mastery") and not state.upgrade_mastery_met(str(id)) and not next_mastery.has(category):
                    next_mastery[category] = spec
    for category in shop_category_tabs:
        var tally: Array = counts_by_category[category]
        var summary: Label = shop_category_summary[category]
        summary.text = Loc.t("sorting.shop.category_summary", self) % tally
        var next_label: Label = shop_next_unlock[category]
        next_label.visible = next_work.has(category) or next_mastery.has(category)
        if next_work.has(category):
            next_label.text = Loc.t("sorting.tech.next", self) % int(next_work[category])
        elif next_mastery.has(category):
            var spec: Dictionary = next_mastery[category]
            var metric := str(spec["mastery"])
            next_label.text = Loc.t("sorting.depth.next_mastery", self) % [Loc.t("sorting.depth.metric." + metric, self), state.mastery_value(metric), int(spec["mastery_target"])]
        var empty: Label = shop_empty[category]
        empty.visible = tally[1] == 0
        shop_trees[category].refresh(state.upgrades)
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
    _refresh_shop()
    var tab: Control = shop_category_tabs[TechTree.category_for(id)]
    career_tabs.current_tab = career_tabs.get_tab_idx_from_control(tab)
    var button: Button = shop_buttons[id]
    (tab as ScrollContainer).call_deferred("ensure_control_visible", button)
    Motion.pulse(shop_cards[id], Color(1.28, 1.18, 0.90), 0.60)
    if not button.disabled:
        button.grab_focus()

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
    for node in [hud_root, shop_overlay, pause_overlay, prompt_panel, toast_panel, quest_notice, inventory_grid, queue_line, save_line, quest_block, shop_notice]:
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

func _reset_board(reposition: bool = true) -> void:
    delivery_elapsed = 0.0
    service_jobs.clear()
    quality_fx.reset()
    quality_previous.clear()
    machine_phase = 0.0
    machine_visual_speed = 0.0
    packaging_remaining = 0.0
    pack_flash_pending = 0
    last_packed_total = state.packed_total
    last_archive_seen = state.archive.duplicate()
    for sample in packaging_samples:
        sample.hide()
        sample.position.y = 0.61
        sample.rotation.y = 0.0
    last_hand_counts.clear()
    contract_ready.clear()
    last_progress = -1
    bin_flash.fill(0.0)
    sorter_elapsed = 0.0
    machine_hud_elapsed = 0.0
    machine_hud_pending = false
    for ghost in active_pickup_fx:
        if is_instance_valid(ghost):
            ghost.queue_free()
    active_pickup_fx.clear()
    _sync_board()
    quest_hud_until = 0
    Motion.fade(quest_block, false, 0.0, true)
    if reposition:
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


func _advance_delivery() -> void:
    if state.is_shift_complete() or not state.next_shift():
        return
    _reset_board(false)
    var detail := Loc.t("sorting.content.delivery_ready", self) % [state.wave, state.wave_count()]
    _show_service_message(detail)
    _announce_shift(Loc.t("sorting.ui.delivery_started", self), detail)

func _next_shift() -> void:
    if not shop_open or not state.is_complete():
        return
    if not state.is_shift_complete():
        _set_shop(false)
        _advance_delivery()
        return
    if not state.next_shift():
        return
    _reset_board()
    _set_shop(false)
    _feedback("sorting.shift_started")
    var briefing := Loc.t("sorting.content.shift." + state.shift_type(), self)
    if state.shift_focus() != "standard":
        briefing += "\n" + Loc.t("sorting.depth.focus." + state.shift_focus(), self)
    _announce_shift(Loc.t("sorting.ui.shift_started", self) % state.shift, briefing)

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
