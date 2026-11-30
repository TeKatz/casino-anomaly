extends RefCounted
## Reuse the same three meshes and per-denomination materials for all chips.
## Edge inlays are one combined mesh rather than eight extra draw calls.
const COLORS := [Color("#eee6d0"), Color("#b92d43"), Color("#2377be"), Color("#268457"), Color("#252735"), Color("#8050a3"), Color("#c59b35"), Color("#d77d37")]
const State = preload("res://gameplay/sorting/state.gd")
const RADIUS := 0.067
const HEIGHT := 0.019

var body_mesh: CylinderMesh
var center_mesh: CylinderMesh
var rim_mesh: ArrayMesh
var colors: Array[StandardMaterial3D] = []
var rim: StandardMaterial3D
var center: StandardMaterial3D

func _init() -> void:
    body_mesh = CylinderMesh.new()
    body_mesh.top_radius = RADIUS
    body_mesh.bottom_radius = RADIUS
    body_mesh.height = HEIGHT
    body_mesh.radial_segments = 32
    body_mesh.rings = 0
    center_mesh = CylinderMesh.new()
    center_mesh.top_radius = 0.043
    center_mesh.bottom_radius = 0.043
    center_mesh.height = 0.0014
    center_mesh.radial_segments = 32
    center_mesh.rings = 0
    rim = _material(Color("#f4d899"), 0.45, 0.18)
    rim.cull_mode = BaseMaterial3D.CULL_DISABLED
    center = _material(Color("#e0c691"), 0.65)
    for color in COLORS:
        colors.append(_material(color, 0.36))
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in range(8):
        var a := float(i) * TAU / 8.0
        # Flat face inlays and the matching side stripe.
        var left := a - 0.12
        var right := a + 0.12
        var y := HEIGHT * 0.5 + 0.0007
        var inner_l := _radial(0.050, left, y)
        var inner_r := _radial(0.050, right, y)
        var outer_l := _radial(RADIUS - 0.0004, left, y)
        var outer_r := _radial(RADIUS - 0.0004, right, y)
        _quad(surface, inner_l, outer_l, outer_r, inner_r, Vector3.UP)
        var side_radius := RADIUS + 0.001
        _quad(surface, _radial(side_radius, left, -HEIGHT * 0.5),
            _radial(side_radius, right, -HEIGHT * 0.5),
            _radial(side_radius, right, HEIGHT * 0.5),
            _radial(side_radius, left, HEIGHT * 0.5),
            Vector3(cos(a), 0, sin(a)))
    # Fine concentric engraving, batched into the existing rim mesh.
    for i in range(48):
        var a := float(i) * TAU / 48.0
        var b := float(i + 1) * TAU / 48.0
        var y := HEIGHT * 0.5 + 0.0009
        _quad(surface, _radial(0.0445, a, y), _radial(0.046, a, y), _radial(0.046, b, y), _radial(0.0445, b, y), Vector3.UP)
    rim_mesh = surface.commit()

func _material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    material.metallic = metallic
    material.vertex_color_use_as_albedo = true
    return material

func _radial(radius: float, angle: float, y: float) -> Vector3:
    return Vector3(cos(angle) * radius, y, sin(angle) * radius)

func _quad(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3) -> void:
    for vertex in [a, b, c, a, c, d]:
        surface.set_normal(normal)
        surface.add_vertex(vertex)

func _instance(parent: Node3D, mesh: Mesh, material: Material, at: Vector3) -> void:
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.material_override = material
    node.position = at
    node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(node)

func build(parent: Node3D, at: Vector3, kind: int, show_value: bool = true) -> Node3D:
    var root := Node3D.new()
    root.position = at
    parent.add_child(root)
    _instance(root, body_mesh, colors[kind], Vector3.ZERO)
    _instance(root, rim_mesh, rim, Vector3.ZERO)
    _instance(root, center_mesh, center, Vector3(0, HEIGHT * 0.5 + 0.001, 0))
    if show_value:
        var value := Label3D.new()
        value.text = State.VALUES[kind]
        value.font_size = 40
        value.pixel_size = 0.00092
        value.modulate = Color("#241d17")
        value.outline_size = 0
        value.rotation.x = -PI / 2.0
        value.position.y = HEIGHT * 0.5 + 0.002
        root.add_child(value)
    return root
