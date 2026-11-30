extends Node3D
## One render instance per material/mesh/denomination, not per physical chip.
## Physics proxies remain individual so the shared player ray still respects walls.
const State = preload("res://gameplay/sorting/state.gd")
const HIDDEN_SCALE := 0.0001

var groups: Array = []
var slot_by_id: PackedInt32Array
var kind_by_id: PackedInt32Array
var visible_by_id: PackedByteArray
var transforms: Array[Transform3D] = []
var offsets: Array[Transform3D] = []
var batch_count := 0
var source_state: RefCounted

func configure(visuals: RefCounted, state: RefCounted) -> void:
    for child in get_children():
        remove_child(child)
        child.queue_free()
    source_state = state
    groups.clear()
    transforms.clear()
    offsets.clear()
    offsets.append(Transform3D.IDENTITY)
    offsets.append(Transform3D.IDENTITY)
    offsets.append(Transform3D(Basis.IDENTITY, Vector3(0, 0.0105, 0)))
    offsets.append(Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, 0.012, 0)))
    var active: int = state.call("batch_size")
    slot_by_id.resize(active)
    kind_by_id.resize(active)
    visible_by_id.resize(active)
    var ink := StandardMaterial3D.new()
    ink.albedo_color = Color("#241d17")
    ink.roughness = 0.8
    ink.cull_mode = BaseMaterial3D.CULL_DISABLED
    for k in range(State.VALUES.size()):
        var digit := TextMesh.new()
        digit.text = State.VALUES[k]
        digit.font = ThemeDB.fallback_font
        digit.font_size = 40
        digit.pixel_size = 0.00075
        digit.depth = 0.0004
        var batches: Array[MultiMesh] = []
        var meshes: Array = [visuals.body_mesh, visuals.rim_mesh, visuals.center_mesh, digit]
        var materials: Array = [visuals.colors[k], visuals.rim, visuals.center, ink]
        for j in range(meshes.size()):
            var batch := MultiMesh.new()
            batch.transform_format = MultiMesh.TRANSFORM_3D
            batch.use_colors = j < 3
            batch.mesh = meshes[j]
            batch.instance_count = maxi(1, int(state.call("quota", k)))
            batch.visible_instance_count = int(state.call("quota", k))
            # Explicit bounds include both intake and output stations.
            batch.custom_aabb = AABB(Vector3(-22, -0.2, -10), Vector3(29, 3.2, 25))
            var node := MultiMeshInstance3D.new()
            node.name = "Denomination_%d_%d" % [k, j]
            node.multimesh = batch
            node.material_override = materials[j]
            node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            add_child(node)
            batches.append(batch)
        groups.append(batches)
    batch_count = groups.size() * offsets.size()
    var next_slot: Array[int] = []
    next_slot.resize(State.VALUES.size())
    next_slot.fill(0)
    for id in range(active):
        var kind: int = state.call("kind", id)
        kind_by_id[id] = kind
        slot_by_id[id] = next_slot[kind]
        next_slot[kind] += 1
        transforms.append(Transform3D.IDENTITY)
        set_chip(id, Transform3D.IDENTITY, false)

func set_chip(id: int, pose: Transform3D, shown: bool = true) -> void:
    transforms[id] = pose
    visible_by_id[id] = 1 if shown else 0
    var transform := pose if shown else Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * HIDDEN_SCALE), pose.origin)
    var batches: Array = groups[kind_by_id[id]]
    for j in range(batches.size()):
        var batch: MultiMesh = batches[j]
        batch.set_instance_transform(slot_by_id[id], transform * offsets[j])
        if j < 3:
            # Keep denominations readable and never reveal hidden counterfeit status.
            var hint: String = source_state.call("condition_hint", id)
            var untreated: bool = source_state.call("needs_service", id)
            var tint := Color.WHITE
            if untreated and hint == "Dirty":
                tint = Color(0.64, 0.55, 0.43)
            elif untreated and hint == "Suspect":
                tint = Color(0.83, 0.83, 1.0)
            elif untreated and hint in ["Damaged", "Foreign"]:
                tint = Color(0.72, 0.72, 0.72)
            elif hint == "VIP":
                tint = Color(1.0, 0.94, 0.69)
            elif hint == "Commemorative":
                tint = Color(0.73, 1.0, 0.94)
            batch.set_instance_color(slot_by_id[id], tint)

func show_chip(id: int, shown: bool) -> void:
    set_chip(id, transforms[id], shown)

func is_chip_visible(id: int) -> bool:
    return id >= 0 and id < visible_by_id.size() and visible_by_id[id] == 1
