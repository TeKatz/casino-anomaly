extends RefCounted
## Sorting-only premium workshop furniture. Shared PBR textures are referenced,
## never copied or modified; all additional pieces stay within known station bounds.
const DARK_WOOD = preload("res://assets/materials/bar_side_material.tres")
const VENEER = preload("res://assets/materials/pillar_material.tres")
var brass: Material
var felt: Material
var wood: Material
var panel: Material
var dark: StandardMaterial3D
var steel: StandardMaterial3D
var rubber: StandardMaterial3D
var ivory: StandardMaterial3D
var glass: StandardMaterial3D
var lamp: StandardMaterial3D
var mesh_cache: Dictionary = {}
var brushed_black: StandardMaterial3D
var cream_enamel: StandardMaterial3D
var ruby_signal: StandardMaterial3D
var mint_signal: StandardMaterial3D

func _material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    m.metallic = metallic
    return m

func felt_material() -> StandardMaterial3D:
    var image := Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
    var rng := RandomNumberGenerator.new()
    rng.seed = 925
    for y in range(128):
        for x in range(128):
            var weave := 0.91 + 0.045 * sin(float(x) * PI / 2.0) * sin(float(y) * PI / 2.0)
            var grain := weave + rng.randf_range(-0.075, 0.075)
            image.set_pixel(x, y, Color(0.25, 0.44, 0.34) * grain)
    image.generate_mipmaps()
    var m := _material(Color.WHITE, 0.98)
    m.albedo_texture = ImageTexture.create_from_image(image)
    m.uv1_scale = Vector3(8, 8, 1)
    m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    return m

func configure(gold: Material, fabric: Material, top: Material, wall: Material) -> void:
    brass = gold
    felt = fabric
    wood = top
    panel = wall
    dark = _material(Color("#20272a"), 0.46, 0.6)
    steel = _material(Color("#687078"), 0.36, 0.74)
    rubber = _material(Color("#151718"), 0.9)
    ivory = _material(Color("#e6d9bb"), 0.84)
    glass = _material(Color("#15262b"), 0.20, 0.28)
    lamp = _emissive(Color("#ffe3b4"), 1.65)
    brushed_black = _material(Color("#303638"), 0.31, 0.72)
    cream_enamel = _material(Color("#d8c6a1"), 0.48, 0.12)
    ruby_signal = _emissive(Color("#bb493c"), 0.55)
    mint_signal = _emissive(Color("#73bca1"), 0.65)

func _emissive(color: Color, energy: float) -> StandardMaterial3D:
    var m := _material(color, 0.35)
    m.emission_enabled = true
    m.emission = color
    m.emission_energy_multiplier = energy
    return m

func _mesh(parent: Node3D, model: Mesh, at: Vector3, material: Material) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.mesh = model
    node.material_override = material
    node.position = at
    node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(node)
    return node

func _box(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
    if not mesh_cache.has(size):
        var mesh := BoxMesh.new()
        mesh.size = size
        mesh_cache[size] = mesh
    return _mesh(parent, mesh_cache[size], at, material)

func _cylinder(parent: Node3D, at: Vector3, radius: float, height: float, material: Material, top_radius: float = -1.0) -> MeshInstance3D:
    # Vector4 keeps the primitive namespace and full float dimensions separate
    # from the Vector3 keys used by boxes.
    var cache_key := Vector4(radius, height, top_radius, 1.0)
    if not mesh_cache.has(cache_key):
        var mesh := CylinderMesh.new()
        mesh.bottom_radius = radius
        mesh.top_radius = radius if top_radius < 0.0 else top_radius
        mesh.height = height
        mesh.radial_segments = 20
        mesh.rings = 0
        mesh_cache[cache_key] = mesh
    return _mesh(parent, mesh_cache[cache_key], at, material)

func _bar(parent: Node3D, a: Vector3, b: Vector3, radius: float, material: Material) -> void:
    var offset := b - a
    var node := _cylinder(parent, (a + b) * 0.5, radius, offset.length(), material)
    node.quaternion = Quaternion(Vector3.UP, offset.normalized())

func _label(parent: Node3D, text: String, at: Vector3, yaw: float, size: float, color: Color = Color("#eed6a4")) -> void:
    var label := Label3D.new()
    label.text = text
    label.position = at
    label.rotation.y = yaw
    label.font_size = 48
    label.pixel_size = size
    label.modulate = color
    label.outline_size = 3
    parent.add_child(label)

func bench(parent: Node3D, length: float) -> void:
    # Top surface remains at the original 0.956 m world height.
    var frame := Node3D.new()
    frame.name = "ArtDecoCabinet"
    parent.add_child(frame)
    _box(frame, Vector3(0, -0.07, 0), Vector3(1.05, 0.70, length - 0.19), DARK_WOOD)
    _box(frame, Vector3(0, -0.39, 0), Vector3(1.18, 0.08, length - 0.09), rubber)
    _box(frame, Vector3(0, -0.34, 0), Vector3(1.19, 0.035, length - 0.07), brass)
    _box(frame, Vector3(0, 0.39, 0), Vector3(1.19, 0.055, length - 0.045), DARK_WOOD)
    _box(frame, Vector3(0, 0.427, 0), Vector3(1.25, 0.076, length), wood)
    _box(frame, Vector3(0, 0.478, 0), Vector3(1.02, 0.016, length - 0.18), felt)
    for side in [-1.0, 1.0]:
        var x: float = float(side) * 0.547
        _box(frame, Vector3(side * 0.595, 0.385, 0), Vector3(0.038, 0.025, length - 0.06), brass)
        for end in [-1.0, 1.0]:
            var z: float = float(end) * (length * 0.5 - 0.14)
            # The old shaft's upper cap coincided with the cabinet top at y=0.28.
            # Shorten the shaft and seat both ends INSIDE wider collars, without
            # any shared exposed horizontal faces. Column ends never meet drawer panels.
            var corner_x: float = float(side) * 0.551
            var shaft := _cylinder(frame, Vector3(corner_x, -0.025, z), 0.055, 0.55, VENEER)
            shaft.set_meta("corner_shaft", true)
            var foot := _cylinder(frame, Vector3(corner_x, -0.318, z), 0.069, 0.058, brass)
            foot.set_meta("corner_foot", true)
            var cap := _cylinder(frame, Vector3(corner_x, 0.262, z), 0.069, 0.052, brass)
            cap.set_meta("corner_cap", true)
            _cylinder(frame, Vector3(corner_x, 0.319, z), 0.060, 0.072, VENEER)
        for i in range(3):
            var z := (float(i) - 1.0) * length / 3.0
            var width := length / 3.0 - 0.23
            _box(frame, Vector3(x, 0.02, z), Vector3(0.030, 0.51, width), brass)
            _box(frame, Vector3(x + side * 0.019, 0.02, z), Vector3(0.022, 0.465, width - 0.045), VENEER)
            _box(frame, Vector3(x + side * 0.035, 0.16, z), Vector3(0.023, 0.12, width - 0.10), DARK_WOOD)
            _bar(frame, Vector3(x + side * 0.073, 0.16, z - 0.10), Vector3(x + side * 0.073, 0.16, z + 0.10), 0.013, brass)
            for e in [-1.0, 1.0]:
                _box(frame, Vector3(x + side * 0.048, 0.16, z + e * 0.10), Vector3(0.055, 0.035, 0.030), brass)
            # Fine horizontal inlays add furniture-scale detail.
            for line in range(3):
                _box(frame, Vector3(x + side * 0.031, -0.085 - float(line) * 0.035, z), Vector3(0.004, 0.009, width - 0.13), brass)
    for end in [-1.0, 1.0]:
        var end_z: float = float(end) * (length * 0.5 - 0.018)
        _box(frame, Vector3(0, 0.385, end_z), Vector3(1.16, 0.025, 0.026), brass)
        _box(frame, Vector3(0, 0.01, end * (length * 0.5 - 0.082)), Vector3(0.81, 0.44, 0.024), VENEER)

func sign_frame(parent: Node3D) -> void:
    parent.name = "FramedStationSign"
    _box(parent, Vector3.ZERO, Vector3(1.92, 0.37, 0.066), DARK_WOOD)
    _box(parent, Vector3(0, 0, 0.034), Vector3(1.85, 0.31, 0.024), brass)
    _box(parent, Vector3(0, 0, 0.049), Vector3(1.78, 0.255, 0.008), dark)
    for side in [-1.0, 1.0]:
        _box(parent, Vector3(side * 0.90, 0, 0.051), Vector3(0.024, 0.22, 0.014), brass)
        _box(parent, Vector3(0, side * 0.144, 0.051), Vector3(1.77, 0.012, 0.013), brass)

func task_fixture(parent: Node3D, at: Vector3, rod_height: float = 2.55) -> void:
    var fixture := Node3D.new()
    fixture.position = at + Vector3(0, 0.18, 0)
    fixture.name = "TaskPendant"
    parent.add_child(fixture)
    _bar(fixture, Vector3(0, 0.10, 0), Vector3(0, rod_height, 0), 0.016, brass)
    _cylinder(fixture, Vector3(0, rod_height, 0), 0.13, 0.05, DARK_WOOD)
    _cylinder(fixture, Vector3(0, 0.10, 0), 0.15, 0.09, brass, 0.10)
    _cylinder(fixture, Vector3(0, 0, 0), 0.32, 0.17, dark, 0.15)
    _cylinder(fixture, Vector3(0, -0.087, 0), 0.32, 0.027, brass)
    _cylinder(fixture, Vector3(0, -0.105, 0), 0.27, 0.015, lamp)

func crate_details(parent: Node3D) -> void:
    for side in [-1.0, 1.0]:
        for end in [-1.0, 1.0]:
            _box(parent, Vector3(side * 0.87, 0.04, end * 0.55), Vector3(0.08, 0.21, 0.08), steel)
            _box(parent, Vector3(side * 0.88, 0.05, end * 0.37), Vector3(0.025, 0.10, 0.18), brass)
        _bar(parent, Vector3(side * 0.91, 0.05, -0.14), Vector3(side * 0.91, 0.05, 0.14), 0.016, steel)
        _box(parent, Vector3(0, 0.035, side * 0.59), Vector3(0.42, 0.095, 0.018), dark)
        _label(parent, "INTAKE", Vector3(0, 0.037, side * 0.603), 0.0 if side > 0 else PI, 0.0015)
        for x in [-0.60, 0.60]:
            _box(parent, Vector3(x, -0.03, side * 0.589), Vector3(0.045, 0.17, 0.024), steel)

func tray_details(parent: Node3D, _color: Material, _value: String) -> StandardMaterial3D:
    # Fascia is outside the pocket, not on the chip positions.
    _box(parent, Vector3(-0.462, 0.015, 0), Vector3(0.025, 0.16, 0.92), dark)
    var status := _emissive(Color("#bc9a64"), 0.7)
    for z in [-0.445, 0.445]:
        _box(parent, Vector3(-0.481, 0.062, z), Vector3(0.016, 0.022, 0.035), status)
    return status

func collection_six_details(parent: Node3D) -> void:
    # External cabinet fascia only; no extra label, collision or chip overlap.
    for z in [-0.38, 0.38]:
        _box(parent, Vector3(-0.488, -0.023, z), Vector3(0.019, 0.07, 0.028), brass)
    _box(parent, Vector3(-0.488, -0.062, 0), Vector3(0.020, 0.012, 0.79), brass)

func card_tray_details(parent: Node3D, suit: int) -> void:
    var accent := _material(Color("#8d343c") if suit < 2 else Color("#343c49"), 0.42, 0.12)
    _box(parent, Vector3(-0.435, 0.013, 0), Vector3(0.018, 0.085, 0.36), accent)
    for z in [-0.18, 0.18]:
        _box(parent, Vector3(-0.45, 0.02, z), Vector3(0.02, 0.07, 0.025), brass)

# Eight-sided cabinet profile: bevelled vertical corners with independent
# normals and UVs. This avoids stacking coplanar decorative box faces.
func _facet(surface: SurfaceTool, points: Array[Vector3], normal: Vector3, uv: Array[Vector2]) -> void:
    for index in [0, 1, 2, 0, 2, 3]:
        surface.set_normal(normal)
        surface.set_uv(uv[index])
        surface.add_vertex(points[index])

func _bevel_case(parent: Node3D, at: Vector3, size: Vector3, bevel: float, material: Material) -> MeshInstance3D:
    var hx := size.x * 0.5
    var hz := size.z * 0.5
    var hy := size.y * 0.5
    var c := minf(bevel, minf(hx, hz) * 0.8)
    var ring: Array[Vector2] = [
        Vector2(-hx + c, -hz), Vector2(hx - c, -hz),
        Vector2(hx, -hz + c), Vector2(hx, hz - c),
        Vector2(hx - c, hz), Vector2(-hx + c, hz),
        Vector2(-hx, hz - c), Vector2(-hx, -hz + c)]
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in range(ring.size()):
        var a := ring[i]
        var b := ring[(i + 1) % ring.size()]
        var outward := Vector3(b.y - a.y, 0, a.x - b.x).normalized()
        var p0 := Vector3(a.x, -hy, a.y)
        var p1 := Vector3(b.x, -hy, b.y)
        var p2 := Vector3(b.x, hy, b.y)
        var p3 := Vector3(a.x, hy, a.y)
        _facet(surface, [p0, p1, p2, p3], outward,
            [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
        for top in [true, false]:
            var y: float = hy if top else -hy
            var cap: Array[Vector3] = [Vector3(0, y, 0), Vector3(a.x, y, a.y), Vector3(b.x, y, b.y)]
            if not top:
                cap.reverse()
            for p in cap:
                surface.set_normal(Vector3.UP if top else Vector3.DOWN)
                surface.set_uv(Vector2(p.x / size.x + 0.5, p.z / size.z + 0.5))
                surface.add_vertex(p)
    surface.generate_tangents()
    var mesh := surface.commit()
    return _mesh(parent, mesh, at, material)

func _cabinet_plate(parent: Node3D, x: float, y: float, z: float, width: float, height: float, facing: float) -> void:
    _box(parent, Vector3(x, y, z), Vector3(0.026, height, width), brass)
    _box(parent, Vector3(x + facing * 0.020, y, z), Vector3(0.018, height - 0.05, width - 0.05), VENEER)
    _bar(parent, Vector3(x + facing * 0.053, y + height * 0.22, z - 0.10),
        Vector3(x + facing * 0.053, y + height * 0.22, z + 0.10), 0.014, brass)
    for edge in [-1.0, 1.0]:
        _box(parent, Vector3(x + facing * 0.035, y + height * 0.22, z + edge * 0.10),
            Vector3(0.040, 0.036, 0.034), brass)

func build_shop(parent: Node3D) -> void:
    var model := Node3D.new()
    model.name = "EquipmentStoreModel"
    parent.add_child(model)
    # A standalone service counter with a stepped plinth, inset cabinet doors,
    # rounded counter edge and a stocked back display. Faces the central aisle.
    _bevel_case(model, Vector3(0, -0.545, 0), Vector3(1.05, 0.10, 1.24), 0.08, rubber)
    _bevel_case(model, Vector3(0, -0.472, 0), Vector3(1.03, 0.044, 1.22), 0.07, brass)
    _bevel_case(model, Vector3(0, -0.075, 0), Vector3(0.96, 0.75, 1.15), 0.07, DARK_WOOD)
    _bevel_case(model, Vector3(0, 0.322, 0), Vector3(1.03, 0.06, 1.24), 0.08, VENEER)
    _bevel_case(model, Vector3(0, 0.363, 0), Vector3(1.09, 0.025, 1.28), 0.075, brass)
    _bevel_case(model, Vector3(0, 0.411, 0), Vector3(1.12, 0.072, 1.30), 0.075, wood)
    for z in [-0.29, 0.29]:
        _cabinet_plate(model, -0.482, -0.09, float(z), 0.49, 0.52, -1.0)
    for z in [-0.51, 0.51]:
        _box(model, Vector3(-0.49, -0.05, z), Vector3(0.020, 0.58, 0.038), brass)
    # Countertop point-of-sale: screen inset in a bevelled case, angled toward
    # the customer with a slim pedestal and brass foot.
    _bevel_case(model, Vector3(0.025, 0.470, 0.29), Vector3(0.25, 0.045, 0.32), 0.045, dark)
    _cylinder(model, Vector3(0.025, 0.545, 0.29), 0.037, 0.12, steel)
    var terminal := Node3D.new()
    terminal.name = "ServiceTerminal"
    terminal.position = Vector3(-0.01, 0.72, 0.29)
    terminal.rotation.z = -0.25
    model.add_child(terminal)
    _bevel_case(terminal, Vector3.ZERO, Vector3(0.11, 0.30, 0.48), 0.045, dark)
    _box(terminal, Vector3(-0.061, 0, 0), Vector3(0.015, 0.25, 0.42), brass)
    _box(terminal, Vector3(-0.075, 0, 0), Vector3(0.012, 0.215, 0.38), glass)
    _label(terminal, "POS", Vector3(-0.083, 0.025, 0), -PI / 2.0, 0.0015)
    var online := _emissive(Color("#75c899"), 0.9)
    _box(terminal, Vector3(-0.086, -0.074, 0), Vector3(0.009, 0.012, 0.25), online)
    # Stock display on the wall-side half, entirely off the walking aisle.
    _bevel_case(model, Vector3(0.34, 0.86, -0.17), Vector3(0.29, 0.82, 0.82), 0.035, DARK_WOOD)
    _box(model, Vector3(0.184, 0.86, -0.17), Vector3(0.025, 0.72, 0.73), felt)
    for y in [0.52, 0.90, 1.23]:
        _box(model, Vector3(0.26, y, -0.17), Vector3(0.44, 0.044, 0.84), wood)
        _box(model, Vector3(0.033, y, -0.17), Vector3(0.016, 0.023, 0.83), brass)
    # Display stock: a tray, folded cloth and two small metal scoops.
    _bevel_case(model, Vector3(0.21, 0.59, -0.37), Vector3(0.29, 0.10, 0.28), 0.025, dark)
    _box(model, Vector3(0.21, 0.65, -0.37), Vector3(0.25, 0.018, 0.24), felt)
    _bevel_case(model, Vector3(0.20, 0.58, 0.03), Vector3(0.25, 0.085, 0.22), 0.025, ivory)
    for z in [-0.37, 0.03]:
        _bevel_case(model, Vector3(0.21, 0.963, z), Vector3(0.23, 0.08, 0.22), 0.04, steel)
        _bar(model, Vector3(0.12, 0.985, z), Vector3(0.025, 1.08, z), 0.022, rubber)
    # Recessed keyboard, ticket printer, drawer lock and decorative desk blotter.
    _bevel_case(model, Vector3(-0.32, 0.477, 0.28), Vector3(0.25, 0.036, 0.36), 0.018, brushed_black)
    var keys: Array[Transform3D] = []
    for row in range(4):
        for col in range(8):
            keys.append(Transform3D(Basis.IDENTITY, Vector3(-0.405 + float(row) * 0.047, 0.502, 0.125 + float(col) * 0.042)))
    _batched_boxes(model, "TerminalKeys", keys, Vector3(0.032, 0.012, 0.030), cream_enamel)
    _bevel_case(model, Vector3(-0.18, 0.535, -0.02), Vector3(0.24, 0.16, 0.18), 0.025, brushed_black)
    _box(model, Vector3(-0.18, 0.616, -0.02), Vector3(0.15, 0.004, 0.025), rubber)
    _box(model, Vector3(-0.18, 0.627, -0.02), Vector3(0.12, 0.018, 0.06), ivory)
    _box(model, Vector3(-0.296, 0.56, -0.02), Vector3(0.009, 0.013, 0.045), mint_signal)
    for z in [-0.29, 0.29]:
        var lock := _cylinder(model, Vector3(-0.54, -0.22, z), 0.024, 0.014, brass)
        lock.rotation.z = PI / 2.0
    # Receipt pad beside terminal.
    _box(model, Vector3(-0.20, 0.459, -0.31), Vector3(0.25, 0.016, 0.30), dark)
    _box(model, Vector3(-0.20, 0.471, -0.31), Vector3(0.22, 0.006, 0.27), ivory)
    for i in range(5):
        _box(model, Vector3(-0.20, 0.476, -0.40 + float(i) * 0.034), Vector3(0.16, 0.002, 0.006), dark)

# Separate product display bays flank the checkout. All are visual
# parts of the existing single Equipment interaction body.
func build_shop_wings(parent: Node3D) -> Dictionary:
    var display := Node3D.new()
    display.name = "EquipmentShowroom"
    parent.add_child(display)
    var stock: Dictionary = {}
    for side in [-1.0, 1.0]:
        var z: float = float(side) * 1.12
        _bevel_case(display, Vector3(0, -0.10, z), Vector3(1.07, 0.78, 1.03), 0.06, DARK_WOOD)
        _bevel_case(display, Vector3(0, 0.411, z), Vector3(1.12, 0.072, 1.04), 0.05, wood)
        _box(display, Vector3(0.46, 0.91, z), Vector3(0.12, 1.07, 1.02), VENEER)
        _box(display, Vector3(0.37, 1.45, z), Vector3(0.29, 0.07, 1.03), brass)
        for y in [0.59, 1.02]:
            _box(display, Vector3(0.17, y, z), Vector3(0.60, 0.045, 0.96), wood)
            _box(display, Vector3(-0.145, y, z), Vector3(0.025, 0.025, 0.96), brass)
        _cabinet_plate(display, -0.542, -0.06, z, 0.83, 0.55, -1.0)
        var ids := ["pouch", "basket", "cart"] if side < 0 else ["scoop", "vacuum", "industrial_vacuum"]
        for i in range(ids.size()):
            var item_z := z + (float(i) - 1.0) * 0.27
            var item := Node3D.new()
            item.name = "Stock_" + str(ids[i])
            display.add_child(item)
            var accent := _emissive(Color("#675b4b"), 0.3)
            stock[ids[i]] = accent
            _box(item, Vector3(-0.17, 0.64, item_z), Vector3(0.022, 0.027, 0.15), accent)
            _stock_model(item, str(ids[i]), Vector3(0.13, 0.625, item_z))
        for y in [0.59, 1.02]:
            _box(display, Vector3(0.18, y - 0.030, z - 0.47), Vector3(0.50, 0.016, 0.016), lamp)
            _box(display, Vector3(0.18, y - 0.030, z + 0.47), Vector3(0.50, 0.016, 0.016), lamp)
        for edge in [-0.49, 0.49]:
            _box(display, Vector3(0.39, 0.98, z + edge), Vector3(0.065, 0.92, 0.035), brass)
        _label(display, "TRANSPORT" if side < 0 else "TOOLS", Vector3(-0.17, 1.12, z), -PI / 2.0, 0.0021)
    _bevel_case(display, Vector3(0.29, 1.58, 0), Vector3(0.42, 0.18, 3.32), 0.04, DARK_WOOD)
    _box(display, Vector3(0.066, 1.58, 0), Vector3(0.040, 0.21, 3.16), brass)
    for z in [-1.12, 1.12]:
        _box(display, Vector3(0.39, 1.48, z), Vector3(0.12, 0.18, 0.12), VENEER)
    return stock

func build_sorter(parent: Node3D) -> Dictionary:
    var model := Node3D.new()
    model.name = "ChipSorterModel"
    parent.add_child(model)
    var enamel := _material(Color("#29423c"), 0.37, 0.40)
    var dial := _material(Color("#14191b"), 0.30, 0.25)
    var light_green := _emissive(Color("#75c899"), 0.9)
    # Floor-standing machine: a stepped art-deco plinth, bevelled enamel
    # housing, a real open feed hopper and an exposed rotating paddle.
    _bevel_case(model, Vector3(0, -0.59, 0), Vector3(1.11, 0.10, 1.38), 0.09, rubber)
    _bevel_case(model, Vector3(0, -0.52, 0), Vector3(1.08, 0.035, 1.34), 0.08, brass)
    _bevel_case(model, Vector3(0, -0.065, 0), Vector3(1.00, 0.88, 1.25), 0.11, enamel)
    _bevel_case(model, Vector3(0, 0.39, 0), Vector3(1.05, 0.055, 1.31), 0.10, brass)
    _bevel_case(model, Vector3(0, 0.435, 0), Vector3(0.96, 0.04, 1.21), 0.08, steel)
    # Four angled hopper walls terminate below the lip; center stays open.
    for side in [-1.0, 1.0]:
        var x_wall := _box(model, Vector3(side * 0.407, 0.615, 0), Vector3(0.045, 0.34, 1.05), steel)
        x_wall.rotation.z = -side * 0.30
        var z_wall := _box(model, Vector3(0, 0.615, side * 0.50), Vector3(0.77, 0.34, 0.045), steel)
        z_wall.rotation.x = side * 0.30
        _box(model, Vector3(side * 0.46, 0.78, 0), Vector3(0.07, 0.04, 1.12), brass)
        _box(model, Vector3(0, 0.78, side * 0.54), Vector3(0.84, 0.04, 0.07), brass)
    _cylinder(model, Vector3(0, 0.465, 0), 0.34, 0.035, dial)
    var rotor := Node3D.new()
    rotor.name = "HopperRotor"
    rotor.position = Vector3(0, 0.51, 0)
    model.add_child(rotor)
    _cylinder(rotor, Vector3.ZERO, 0.10, 0.075, brass)
    for i in range(4):
        var angle := float(i) * TAU / 4.0
        var paddle := _bevel_case(rotor, Vector3(cos(angle) * 0.19, 0, sin(angle) * 0.19),
            Vector3(0.27, 0.045, 0.085), 0.027, steel)
        paddle.rotation.y = -angle
    # Aisle-facing status console and service controls.
    _bevel_case(model, Vector3(0.52, 0.20, 0), Vector3(0.14, 0.30, 0.88), 0.045, brass)
    _box(model, Vector3(0.598, 0.20, 0), Vector3(0.018, 0.25, 0.82), dial)
    _box(model, Vector3(0.612, 0.20, 0), Vector3(0.012, 0.18, 0.55), glass)
    var status := _emissive(Color("#d98272"), 1.4)
    for z in [-0.35, 0.35]:
        var indicator := _cylinder(model, Vector3(0.620, 0.20, z), 0.030, 0.025, status)
        indicator.rotation.z = PI / 2.0
    _label(model, "CS–1200", Vector3(0.513, 0.045, 0), PI / 2.0, 0.00145)
    # The output compartment is intentionally a visual representation;
    # actual sorted chips continue to appear in their existing sorting trays.
    _box(model, Vector3(0.512, -0.20, 0), Vector3(0.027, 0.23, 0.87), brass)
    _box(model, Vector3(0.532, -0.20, 0), Vector3(0.019, 0.18, 0.81), dial)
    _bevel_case(model, Vector3(0.57, -0.33, 0), Vector3(0.18, 0.055, 0.93), 0.025, steel)
    for i in range(7):
        _box(model, Vector3(0.57, -0.283, (float(i) - 3.0) * 0.123), Vector3(0.17, 0.045, 0.018), brass)
    for side in [-1.0, 1.0]:
        _box(model, Vector3(0, -0.13, side * 0.635), Vector3(0.69, 0.37, 0.016), dial)
        for i in range(7):
            _box(model, Vector3(0, -0.27 + float(i) * 0.047, side * 0.651), Vector3(0.61, 0.022, 0.016), steel)
        _box(model, Vector3(0.0, 0.12, side * 0.64), Vector3(0.62, 0.024, 0.018), brass)
    _box(model, Vector3(0.512, -0.432, 0), Vector3(0.023, 0.055, 0.30), dark)
    _box(model, Vector3(0.531, -0.432, 0), Vector3(0.012, 0.025, 0.20), light_green)
    # Analog control bank and mechanical service detail below the display.
    for z in [-0.30, 0.0, 0.30]:
        _dial(model, Vector3(0.522, -0.035, z), Color("#e1c38a"))
    _box(model, Vector3(0.517, -0.365, -0.37), Vector3(0.025, 0.066, 0.16), brushed_black)
    var vents: Array[Transform3D] = []
    for i in range(9):
        vents.append(Transform3D(Basis.IDENTITY, Vector3(0.536, -0.365, -0.432 + float(i) * 0.016)))
    _batched_boxes(model, "AirIntakeSlots", vents, Vector3(0.012, 0.046, 0.006), steel)
    for side in [-1.0, 1.0]:
        var pipe_z: float = float(side) * 0.58
        _bar(model, Vector3(-0.42, -0.40, pipe_z), Vector3(-0.42, 0.25, pipe_z), 0.025, brass)
        _bar(model, Vector3(-0.42, 0.25, pipe_z), Vector3(-0.20, 0.25, pipe_z), 0.025, brass)
        for y in [-0.30, 0.12]:
            _cylinder(model, Vector3(-0.42, y, pipe_z), 0.037, 0.030, steel)
    return {"rotor": rotor, "status": status}

# The top automation tier is a visible retrofit on the existing cabinet.
func build_executive_module(parent: Node3D) -> Node3D:
    var module := Node3D.new()
    module.name = "ExecutiveDriveModule"
    parent.add_child(module)
    var turquoise := _emissive(Color("#63d6c6"), 0.9)
    for side in [-1.0, 1.0]:
        var z: float = float(side) * 0.53
        _bevel_case(module, Vector3(0.55, -0.02, z), Vector3(0.12, 0.28, 0.13), 0.025, dark)
        _box(module, Vector3(0.616, -0.02, z), Vector3(0.013, 0.21, 0.095), brass)
        for i in range(4):
            _box(module, Vector3(0.628, -0.095 + float(i) * 0.05, z), Vector3(0.009, 0.017, 0.062), turquoise)
    module.hide()
    return module

func packaging_details(parent: Node3D) -> StandardMaterial3D:
    var frame := _material(Color("#243a36"), 0.42, 0.30)
    var status := _emissive(Color("#75c899"), 0.18)
    # A recessed-look facade assembled outside the original panel surface.
    _bevel_case(parent, Vector3(0, -0.04, 0.382), Vector3(1.23, 0.43, 0.055), 0.035, frame)
    for side in [-1.0, 1.0]:
        _box(parent, Vector3(side * 0.55, -0.04, 0.419), Vector3(0.025, 0.34, 0.012), brass)
    _box(parent, Vector3(0, 0.07, 0.418), Vector3(0.84, 0.032, 0.012), dark)
    _box(parent, Vector3(0, 0.07, 0.428), Vector3(0.76, 0.014, 0.008), status)
    for i in range(4):
        var x := (float(i) - 1.5) * 0.28
        _box(parent, Vector3(x, 0.598, 0.215), Vector3(0.16, 0.016, 0.019), status)
    # Real-looking rack press bridge, guide rails and actuator.
    for x in [-0.61, 0.61]:
        _bevel_case(parent, Vector3(x, 0.70, -0.12), Vector3(0.11, 0.30, 0.16), 0.02, brushed_black)
        _bar(parent, Vector3(x, 0.59, -0.08), Vector3(x, 0.86, -0.08), 0.022, steel)
    _bevel_case(parent, Vector3(0, 0.87, -0.12), Vector3(1.32, 0.12, 0.19), 0.025, frame)
    _box(parent, Vector3(0, 0.87, -0.016), Vector3(1.13, 0.025, 0.012), brass)
    for i in range(4):
        var x := (float(i) - 1.5) * 0.28
        _cylinder(parent, Vector3(x, 0.777, -0.12), 0.033, 0.09, steel)
        _box(parent, Vector3(x, 0.727, -0.12), Vector3(0.17, 0.023, 0.11), brushed_black)
    return status

func decorate_workspace(parent: Node3D) -> void:
    # Wall-side dressing only. Keep the floor, interaction lanes and every
    # chip position clear; props are decoration, not collectible items.
    var group := Node3D.new()
    group.name = "ServiceDressing"
    parent.add_child(group)
    for side in [-1.0, 1.0]:
        var at := Vector3(side * 4.93, 0.0, -0.85)
        var cart := Node3D.new()
        cart.position = at
        cart.name = "ServiceCart"
        group.add_child(cart)
        for x in [-0.24, 0.24]:
            for z in [-0.32, 0.32]:
                _bar(cart, Vector3(x, 0.13, z), Vector3(x, 0.91, z), 0.022, brass)
                var wheel := _cylinder(cart, Vector3(x, 0.08, z), 0.07, 0.04, rubber)
                wheel.rotation.z = PI / 2.0
        for y in [0.26, 0.72]:
            _box(cart, Vector3(0, y, 0), Vector3(0.52, 0.055, 0.76), DARK_WOOD)
            for z in [-0.35, 0.35]:
                _box(cart, Vector3(0, y + 0.047, z), Vector3(0.52, 0.035, 0.025), brass)
        _bar(cart, Vector3(-0.24, 0.92, 0.32), Vector3(0.24, 0.92, 0.32), 0.022, brass)
        for i in range(3):
            _box(cart, Vector3(0, 0.77 + float(i) * 0.043, -0.10), Vector3(0.32, 0.039, 0.28), panel)
        _box(cart, Vector3(0, 0.41, 0), Vector3(0.40, 0.24, 0.48), VENEER)
        _box(cart, Vector3(0, 0.49, 0.249), Vector3(0.17, 0.06, 0.012), brass)

## Distinct full-size quality machinery. Every mesh is attached to the existing
## interactable body, with no second gameplay station or overlapping flat faces.
func build_quality(parent: Node3D, cleaning: bool) -> Dictionary:
    var model := Node3D.new()
    model.name = "CleaningMachine" if cleaning else "InspectionMachine"
    parent.add_child(model)
    var accent := Color("#e6a961") if cleaning else Color("#a2b9ec")
    var enamel := _material(Color("#29423c") if cleaning else Color("#293348"), 0.39, 0.34)
    var brushed := _material(Color("#88999c"), 0.29, 0.76)
    var status := _emissive(accent, 0.25)
    var active := _emissive(Color("#8be0d0") if cleaning else Color("#a3cbff"), 0.0)
    var basin := _material(Color("#183c42") if cleaning else Color("#121c2c"), 0.25, 0.25)
    # Plinth, beveled housing, inset maintenance doors, separate face trim.
    _bevel_case(model, Vector3(0, -0.46, 0), Vector3(1.11, 0.105, 0.88), 0.055, rubber)
    _bevel_case(model, Vector3(0, -0.388, 0), Vector3(1.08, 0.033, 0.85), 0.045, brass)
    _bevel_case(model, Vector3(0, -0.025, 0), Vector3(1.03, 0.70, 0.80), 0.055, DARK_WOOD)
    _bevel_case(model, Vector3(0, 0.365, 0), Vector3(1.10, 0.065, 0.86), 0.050, brass)
    _bevel_case(model, Vector3(0, 0.416, 0), Vector3(1.14, 0.042, 0.89), 0.055, enamel)
    for side in [-1.0, 1.0]:
        var x := float(side) * 0.28
        _box(model, Vector3(x, -0.105, 0.405), Vector3(0.47, 0.37, 0.018), brass)
        _box(model, Vector3(x, -0.105, 0.419), Vector3(0.425, 0.325, 0.013), enamel)
        _bar(model, Vector3(x - 0.085, -0.005, 0.438), Vector3(x + 0.085, -0.005, 0.438), 0.012, brass)
        for i in range(4):
            _box(model, Vector3(x, -0.12 - float(i) * 0.035, 0.428), Vector3(0.25, 0.012, 0.006), dark)
    for x in [-0.46, 0.46]:
        _box(model, Vector3(x, 0.27, 0.409), Vector3(0.040, 0.085, 0.022), status)
    # Work surface with a genuine recessed pocket, no lid over the intake.
    _box(model, Vector3(0, 0.445, 0.015), Vector3(0.82, 0.014, 0.62), dark)
    _box(model, Vector3(0, 0.458, 0.015), Vector3(0.75, 0.009, 0.55), basin)
    for side in [-1.0, 1.0]:
        _box(model, Vector3(side * 0.416, 0.486, 0.015), Vector3(0.036, 0.065, 0.65), brushed)
        _box(model, Vector3(0, 0.486, 0.015 + side * 0.312), Vector3(0.80, 0.065, 0.032), brushed)
    var moving: Array[Node3D] = []
    var sweep: Node3D
    if cleaning:
        # Rear-mounted paired brush drums above the wash bed.
        for x in [-0.37, 0.37]:
            _bevel_case(model, Vector3(x, 0.615, -0.20), Vector3(0.11, 0.27, 0.30), 0.025, enamel)
        for z in [-0.27, -0.115]:
            var roller := Node3D.new()
            roller.name = "BrushRoller_%02d" % (moving.size() + 1)
            roller.position = Vector3(0, 0.596, z)
            model.add_child(roller)
            var shaft := _cylinder(roller, Vector3.ZERO, 0.033, 0.68, brushed)
            shaft.rotation.z = PI / 2.0
            for i in range(10):
                var band := _cylinder(roller, Vector3((float(i) - 4.5) * 0.062, 0, 0), 0.061, 0.045, rubber)
                band.rotation.z = PI / 2.0
            for i in range(6):
                var angle := float(i) * TAU / 6.0
                var bristle := _box(roller, Vector3(0, cos(angle) * 0.061, sin(angle) * 0.061), Vector3(0.60, 0.014, 0.020), brushed)
                bristle.rotation.x = angle
            moving.append(roller)
        # Detergent reservoir at the rear corner, with sight glass and cap.
        _cylinder(model, Vector3(0.465, 0.598, -0.27), 0.065, 0.25, enamel)
        _cylinder(model, Vector3(0.465, 0.737, -0.27), 0.069, 0.025, brass)
        _box(model, Vector3(0.465, 0.603, -0.203), Vector3(0.047, 0.15, 0.008), active)
        sweep = _box(model, Vector3(0, 0.468, 0.13), Vector3(0.72, 0.004, 0.050), active)
        sweep.name = "WashLight"
    else:
        # Scanner gantry and instrument housing on two brass supports.
        for x in [-0.42, 0.42]:
            _bevel_case(model, Vector3(x, 0.665, -0.225), Vector3(0.095, 0.38, 0.12), 0.021, enamel)
            _box(model, Vector3(x, 0.665, -0.155), Vector3(0.038, 0.28, 0.014), brass)
        _bevel_case(model, Vector3(0, 0.85, -0.225), Vector3(0.94, 0.14, 0.25), 0.035, enamel)
        _box(model, Vector3(0, 0.85, -0.088), Vector3(0.70, 0.075, 0.014), dark)
        _box(model, Vector3(0, 0.85, -0.077), Vector3(0.64, 0.022, 0.008), active)
        _box(model, Vector3(0, 0.773, -0.19), Vector3(0.68, 0.011, 0.060), active)
        # Scanner grid lines and a moving illumination bar on the examination bed.
        for i in range(5):
            _box(model, Vector3((float(i) - 2.0) * 0.13, 0.465, 0.015), Vector3(0.006, 0.002, 0.49), brushed)
        sweep = _box(model, Vector3(0, 0.469, -0.23), Vector3(0.72, 0.004, 0.018), active)
        sweep.name = "ScanSweep"
    # Separate instrument and plumbing treatment for each workstation.
    if cleaning:
        for x in [-0.47, 0.47]:
            _bar(model, Vector3(x, 0.46, -0.36), Vector3(x, 0.72, -0.36), 0.019, brass)
            _bar(model, Vector3(x, 0.72, -0.36), Vector3(x * 0.62, 0.72, -0.36), 0.019, steel)
        _bevel_case(model, Vector3(-0.44, 0.57, 0.20), Vector3(0.16, 0.18, 0.18), 0.02, enamel)
        _dial(model, Vector3(-0.349, 0.58, 0.20), Color("#e6a961"))
        for i in range(3):
            _box(model, Vector3(-0.28 + float(i) * 0.06, 0.497, -0.33), Vector3(0.018, 0.035, 0.035), brass)
    else:
        for x in [-0.27, 0.27]:
            _cylinder(model, Vector3(x, 0.748, -0.22), 0.048, 0.044, brushed_black)
            _cylinder(model, Vector3(x, 0.722, -0.22), 0.033, 0.010, glass)
        _bevel_case(model, Vector3(0.43, 0.57, 0.19), Vector3(0.18, 0.16, 0.20), 0.025, enamel)
        _box(model, Vector3(0.43, 0.657, 0.19), Vector3(0.12, 0.008, 0.13), glass)
        for i in range(3):
            _box(model, Vector3(0.39 + float(i) * 0.04, 0.665, 0.19), Vector3(0.021, 0.007, 0.045), mint_signal if i < 2 else ruby_signal)
    sweep.hide()
    return {"root": model, "status": status, "active": active, "moving": moving, "sweep": sweep, "accent": accent}

# Repeated micro-detail is rendered as one local batch, never as individual
# shadow-casting nodes. Parent visibility still follows the existing station.
func _batched_boxes(parent: Node3D, name: String, poses: Array[Transform3D], size: Vector3, material: Material) -> void:
    var mesh := BoxMesh.new()
    mesh.size = size
    var mm := MultiMesh.new()
    mm.transform_format = MultiMesh.TRANSFORM_3D
    mm.mesh = mesh
    mm.instance_count = poses.size()
    for i in range(poses.size()):
        mm.set_instance_transform(i, poses[i])
    var instance := MultiMeshInstance3D.new()
    instance.name = name
    instance.multimesh = mm
    instance.material_override = material
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(instance)

func _dial(parent: Node3D, at: Vector3, color: Color) -> void:
    var bezel := _cylinder(parent, at, 0.045, 0.024, brass)
    bezel.rotation.z = PI / 2.0
    var face := _cylinder(parent, at + Vector3(0.016, 0, 0), 0.036, 0.010, ivory)
    face.rotation.z = PI / 2.0
    var needle := _box(parent, at + Vector3(0.023, 0.010, 0), Vector3(0.005, 0.040, 0.006), dark)
    needle.rotation.x = -0.55
    var dot := _cylinder(parent, at + Vector3(0.025, 0, 0), 0.007, 0.007, _material(color, 0.4))
    dot.rotation.z = PI / 2.0

func _stock_model(parent: Node3D, id: String, at: Vector3) -> void:
    var model := Node3D.new()
    # Seat each item on its own plinth, not on a shared coplanar surface.
    var lowest := 0.005
    match id:
        "cart":
            lowest = -0.008
        "scoop":
            lowest = 0.0125
        "vacuum", "industrial_vacuum":
            lowest = 0.0105
    model.position = at + Vector3.UP * (0.004 - lowest)
    model.name = "ProductModel"
    parent.add_child(model)
    match id:
        "pouch":
            _bevel_case(model, Vector3(0, 0.105, 0), Vector3(0.21, 0.20, 0.20), 0.055, felt)
            _bevel_case(model, Vector3(0, 0.207, 0), Vector3(0.16, 0.035, 0.15), 0.025, DARK_WOOD)
            _bar(model, Vector3(-0.075, 0.20, -0.07), Vector3(-0.075, 0.20, 0.07), 0.009, brass)
            _box(model, Vector3(-0.108, 0.12, 0), Vector3(0.012, 0.048, 0.067), cream_enamel)
        "basket", "cart":
            _bevel_case(model, Vector3(0, 0.035, 0), Vector3(0.25, 0.06, 0.22), 0.025, DARK_WOOD)
            for x in [-0.115, 0.115]:
                _box(model, Vector3(x, 0.095, 0), Vector3(0.015, 0.10, 0.22), steel)
            for z in [-0.10, 0.10]:
                _box(model, Vector3(0, 0.095, z), Vector3(0.215, 0.10, 0.015), steel)
            if id == "basket":
                for z in [-0.065, 0.065]:
                    _bar(model, Vector3(-0.09, 0.14, z), Vector3(-0.09, 0.24, z), 0.009, brass)
                _bar(model, Vector3(-0.09, 0.24, -0.065), Vector3(-0.09, 0.24, 0.065), 0.012, brass)
            else:
                for x in [-0.09, 0.09]:
                    for z in [-0.078, 0.078]:
                        var wheel := _cylinder(model, Vector3(x, 0.018, z), 0.026, 0.016, rubber)
                        wheel.rotation.x = PI / 2.0
                _bar(model, Vector3(0.10, 0.11, 0), Vector3(0.15, 0.25, 0), 0.012, steel)
                _bar(model, Vector3(0.15, 0.25, -0.07), Vector3(0.15, 0.25, 0.07), 0.015, rubber)
        "scoop":
            _box(model, Vector3(-0.045, 0.025, 0), Vector3(0.17, 0.025, 0.18), steel)
            for z in [-0.085, 0.085]:
                _box(model, Vector3(-0.045, 0.056, z), Vector3(0.17, 0.065, 0.012), steel)
            _bar(model, Vector3(0.02, 0.045, 0), Vector3(0.15, 0.17, 0), 0.020, rubber)
        _:
            var industrial := id == "industrial_vacuum"
            _bevel_case(model, Vector3(0.025, 0.10, 0), Vector3(0.20, 0.18 if industrial else 0.13, 0.19), 0.035, brushed_black)
            _cylinder(model, Vector3(0.025, 0.19, 0), 0.055, 0.045, brass)
            _bar(model, Vector3(-0.045, 0.10, 0), Vector3(-0.14, 0.04, 0), 0.028, rubber)
            _box(model, Vector3(-0.145, 0.028, 0), Vector3(0.10, 0.035, 0.14), steel)
            _box(model, Vector3(-0.086, 0.125, 0), Vector3(0.014, 0.025, 0.070), mint_signal)
    _box(parent, at + Vector3(0, -0.003, 0), Vector3(0.30, 0.018, 0.23), dark)

func returns_details(parent: Node3D) -> void:
    var enamel := _material(Color("#592d38"), 0.43, 0.30)
    _bevel_case(parent, Vector3(0, -0.08, 0.40), Vector3(1.23, 0.56, 0.060), 0.04, enamel)
    for x in [-0.33, 0.33]:
        _box(parent, Vector3(x, -0.10, 0.439), Vector3(0.50, 0.37, 0.017), dark)
        _box(parent, Vector3(x, -0.10, 0.452), Vector3(0.45, 0.31, 0.012), enamel)
        _bar(parent, Vector3(x - 0.12, 0.01, 0.468), Vector3(x + 0.12, 0.01, 0.468), 0.013, brass)
    _box(parent, Vector3(0, 0.69, -0.27), Vector3(1.12, 0.17, 0.11), brushed_black)
    _box(parent, Vector3(0, 0.69, -0.204), Vector3(0.94, 0.025, 0.012), ruby_signal)
