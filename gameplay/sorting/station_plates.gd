extends RefCounted
## Furniture-mounted enamel plates. Glyphs are flush with the face, not
## billboarded; a separate emissive inlay gives feedback without moving text.
var entries: Array[Dictionary] = []
var brass: Material
var enamel: StandardMaterial3D
var backing: StandardMaterial3D
var font: Font

func configure(metal: Material) -> void:
    brass = metal
    font = ThemeDB.fallback_font
    enamel = _material(Color("#202c29"), 0.43, 0.20)
    backing = _material(Color("#171a1a"), 0.55, 0.25)

func _material(color: Color, roughness: float, metallic: float) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = roughness
    mat.metallic = metallic
    return mat

func _box(parent: Node3D, at: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.material_override = mat
    node.position = at
    node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(node)
    return node

func build(parent: Node3D, value: String, at: Vector3, yaw: float, size: Vector2, accent: Color = Color("#c5a16b"), display: bool = false) -> Label3D:
    var root := Node3D.new()
    root.name = "MountedPlate"
    root.position = at
    root.rotation.y = yaw
    root.set_meta("station_plate", true)
    root.set_meta("plate_size", size)
    parent.add_child(root)
    # Back, edge and enamel sit on distinct depth planes.
    _box(root, Vector3(0, 0, -0.005), Vector3(size.x, size.y, 0.016), backing).name = "Mount"
    _box(root, Vector3(0, 0, 0.005), Vector3(size.x - 0.006, size.y - 0.006, 0.010), brass).name = "BrassFrame"
    _box(root, Vector3(0, 0, 0.012), Vector3(size.x - 0.020, size.y - 0.020, 0.008), enamel).name = "EnamelFace"
    var glow := _material(accent, 0.38, 0.12)
    glow.emission_enabled = true
    glow.emission = accent
    glow.emission_energy_multiplier = 0.25
    for side in [-1.0, 1.0]:
        var x := float(side) * (size.x * 0.5 - 0.025)
        _box(root, Vector3(x, 0, 0.017), Vector3(0.008, size.y - 0.034, 0.003), glow)
    var label := Label3D.new()
    label.name = "SurfaceInk"
    label.font = font
    label.font_size = 48
    label.outline_size = 0
    label.position = Vector3(0, 0, 0.0175)
    label.modulate = Color("#f3e5c4")
    label.shaded = true
    label.double_sided = false
    label.no_depth_test = false
    label.text = value
    root.add_child(label)
    var entry := {"root":root, "owner":parent, "label":label, "size":size, "glow":glow, "accent":accent, "display":display, "last":value, "visible":false, "energy":0.25, "pulse":0.0, "color":accent}
    entries.append(entry)
    _fit(label, size)
    return label

func _fit(label: Label3D, size: Vector2) -> void:
    var width := 1.0
    var lines := label.text.split("\n")
    for line in lines:
        width = maxf(width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, label.font_size).x)
    var height := font.get_height(label.font_size) * maxi(1, lines.size())
    label.pixel_size = minf((size.x - 0.065) / width, (size.y - 0.028) / maxf(height, 1.0))

func update(delta: float, target: Node3D, focus: Node3D, reduced: bool = false) -> void:
    var blend := 1.0 if reduced else 1.0 - exp(-delta * 9.0)
    for entry in entries:
        var root: Node3D = entry["root"]
        var label: Label3D = entry["label"]
        var mat: StandardMaterial3D = entry["glow"]
        var owner: Node3D = entry["owner"]
        var visible := root.is_visible_in_tree()
        if label.text != entry["last"]:
            entry["last"] = label.text
            _fit(label, entry["size"])
            if visible and entry["visible"] and entry["display"]:
                entry["pulse"] = 1.0
        if visible and not entry["visible"]:
            entry["pulse"] = 1.0
        entry["visible"] = visible
        var relevant := owner == target or owner == focus
        var pulse := maxf(0.0, float(entry["pulse"]) - delta * 1.7)
        entry["pulse"] = pulse
        var accent: Color = entry["accent"]
        var goal := Color("#eac986") if relevant else accent
        var energy := (0.95 if relevant else 0.22) + (0.0 if reduced else smoothstep(0.0, 1.0, pulse) * 1.15)
        entry["energy"] = lerpf(float(entry["energy"]), energy, blend)
        var current: Color = entry["color"]
        entry["color"] = current.lerp(goal, blend)
        mat.emission = entry["color"]
        mat.emission_energy_multiplier = entry["energy"]
