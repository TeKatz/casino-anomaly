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
    var mesh := BoxMesh.new()
    mesh.size = size
    return _mesh(parent, mesh, at, material)

func _cylinder(parent: Node3D, at: Vector3, radius: float, height: float, material: Material, top_radius: float = -1.0) -> MeshInstance3D:
    var mesh := CylinderMesh.new()
    mesh.bottom_radius = radius
    mesh.top_radius = radius if top_radius < 0.0 else top_radius
    mesh.height = height
    mesh.radial_segments = 20
    mesh.rings = 0
    return _mesh(parent, mesh, at, material)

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
            _cylinder(frame, Vector3(side * 0.51, -0.065, z), 0.072, 0.69, VENEER)
            _cylinder(frame, Vector3(side * 0.51, -0.365, z), 0.084, 0.075, brass)
            _cylinder(frame, Vector3(side * 0.51, 0.23, z), 0.084, 0.055, brass)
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

func task_fixture(parent: Node3D, at: Vector3) -> void:
    var fixture := Node3D.new()
    fixture.position = at + Vector3(0, 0.18, 0)
    fixture.name = "TaskPendant"
    parent.add_child(fixture)
    _bar(fixture, Vector3(0, 0.10, 0), Vector3(0, 2.40, 0), 0.016, brass)
    _cylinder(fixture, Vector3(0, 2.40, 0), 0.13, 0.05, DARK_WOOD)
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

func tray_details(parent: Node3D, color: Material, value: String) -> StandardMaterial3D:
    # Fascia is outside the pocket, not on the chip positions.
    _box(parent, Vector3(-0.462, 0.015, 0), Vector3(0.025, 0.16, 0.92), dark)
    _box(parent, Vector3(-0.48, 0.015, 0), Vector3(0.012, 0.112, 0.47), brass)
    _box(parent, Vector3(-0.49, 0.015, 0), Vector3(0.012, 0.085, 0.42), color)
    _label(parent, value, Vector3(-0.50, 0.015, 0), -PI / 2.0, 0.0018)
    var status := _emissive(Color("#bc9a64"), 0.7)
    for z in [-0.37, 0.37]:
        _box(parent, Vector3(-0.481, 0.073, z), Vector3(0.016, 0.03, 0.14), status)
    return status

func card_tray_details(parent: Node3D, suit: int) -> void:
    var accent := _material(Color("#8d343c") if suit < 2 else Color("#343c49"), 0.42, 0.12)
    _box(parent, Vector3(-0.435, 0.013, 0), Vector3(0.018, 0.085, 0.36), accent)
    for z in [-0.18, 0.18]:
        _box(parent, Vector3(-0.45, 0.02, z), Vector3(0.02, 0.07, 0.025), brass)

func shop_details(parent: Node3D) -> void:
    for side in [-1.0, 1.0]:
        _box(parent, Vector3(side * 0.535, -0.38, 0), Vector3(0.025, 0.055, 1.18), brass)
        for z in [-0.49, 0.49]:
            _box(parent, Vector3(side * 0.538, -0.10, z), Vector3(0.028, 0.56, 0.055), brass)
    _box(parent, Vector3(-0.31, 0.79, 0), Vector3(0.018, 0.23, 0.69), glass)
    _label(parent, "SERVICE", Vector3(-0.323, 0.79, 0), -PI / 2.0, 0.002)
    _box(parent, Vector3(0.30, 0.64, -0.42), Vector3(0.23, 0.032, 0.29), DARK_WOOD)
    _box(parent, Vector3(0.30, 0.660, -0.42), Vector3(0.20, 0.006, 0.24), ivory)
    _bar(parent, Vector3(0.22, 0.67, -0.50), Vector3(0.37, 0.67, -0.35), 0.008, dark)
    _cylinder(parent, Vector3(0.33, 0.69, 0.45), 0.08, 0.12, ivory, 0.065)

func machine_details(parent: Node3D) -> StandardMaterial3D:
    # Existing rotor remains visible inside the intake; no cover over it.
    for side in [-1.0, 1.0]:
        _box(parent, Vector3(side * 0.545, -0.28, 0), Vector3(0.034, 0.25, 1.19), DARK_WOOD)
        for j in range(7):
            _box(parent, Vector3(side * 0.569, -0.22 - float(j % 3) * 0.045, (float(j) - 3.0) * 0.15), Vector3(0.012, 0.027, 0.10), steel)
    for z in [-0.59, 0.59]:
        _box(parent, Vector3(0.58, -0.015, z), Vector3(0.035, 0.75, 0.035), brass)
    _box(parent, Vector3(0.613, 0.07, 0), Vector3(0.015, 0.36, 0.80), glass)
    _box(parent, Vector3(0.58, -0.32, 0), Vector3(0.10, 0.10, 0.73), rubber)
    _box(parent, Vector3(0.64, -0.37, 0), Vector3(0.19, 0.035, 0.80), brass)
    _label(parent, "CS–1200  /  AUTOMATIC", Vector3(0.626, 0.36, 0), PI / 2.0, 0.0015)
    var led := _emissive(Color("#d98272"), 1.4)
    for i in range(3):
        var node := _cylinder(parent, Vector3(0.639, 0.28, (float(i) - 1.0) * 0.15), 0.026, 0.021, led)
        node.rotation.z = PI / 2.0
    return led

func decorate_workspace(parent: Node3D) -> void:
    # Wall-side dressing only. Keep the floor, interaction lanes and every
    # chip position clear; props are decoration, not collectible items.
    var group := Node3D.new()
    group.name = "ServiceDressing"
    parent.add_child(group)
    for side in [-1.0, 1.0]:
        var at := Vector3(side * 4.93, 0.0, 11.9)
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
