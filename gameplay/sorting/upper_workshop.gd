extends RefCounted
## Sorting-only addition: the original anomaly hall remains unchanged.
const Loc = preload("res://gameplay/localization.gd")
const FLOOR = preload("res://assets/materials/floor_material.tres")
const CEILING = preload("res://assets/materials/ceiling_material.tres")
const GOLD := Color("#b58c53")
const TOP := 3.20
const STAIR_Z := 8.50
const STAIR_LEFT := -12.25
const STAIR_RIGHT := -5.95

func _solid(scene, parent: Node3D, at: Vector3, size: Vector3, material: Material, label: String) -> StaticBody3D:
    var body: StaticBody3D = scene._body(parent, at, size)
    body.name = label
    scene._box(body, Vector3.ZERO, size, material)
    return body

func _pipe(parent: Node3D, a: Vector3, b: Vector3, radius: float, material: Material) -> void:
    var part := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = a.distance_to(b)
    mesh.radial_segments = 24
    part.mesh = mesh
    part.material_override = material
    parent.add_child(part)
    part.position = (a + b) * 0.5
    part.basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))

func build(scene) -> void:
    var work: Node3D = scene.work
    var arch: Node3D = scene.hall.get_node("Architecture")
    # Open only the chosen section of the western wall and its original collider.
    for node in arch.get_children():
        if node.name in ["LeftMainWall", "LeftMainWall_Collision"]:
            node.free()
        elif node is MeshInstance3D and absf(node.position.x + 5.99) < 0.12 and node.mesh is BoxMesh:
            var dimensions: Vector3 = node.mesh.size
            if dimensions.z > 13.0 and dimensions.y > 1.8 and dimensions.y < 2.2:
                node.free()
    var root := Node3D.new()
    root.name = "UpperWorkshop"
    work.add_child(root)
    var wood: Material = preload("res://assets/materials/bar_top_material.tres")
    var panel: Material = preload("res://assets/materials/lower_wall_material.tres")
    var wall: Material = preload("res://assets/materials/upper_wall_material.tres")
    var brass: Material = scene.gold
    var carpet: Material = scene._material(Color("#54252c"), 0.85)
    var dark: Material = scene._material(Color("#392820"), 0.55)
    var stair_min := STAIR_Z - 1.2
    var stair_max := STAIR_Z + 1.2
    for segment in [Vector2(-0.2, stair_min), Vector2(stair_max, 14.2)]:
        var depth: float = segment.y - segment.x
        var center: float = (segment.x + segment.y) * 0.5
        _solid(scene, root, Vector3(-6.18, 3, center), Vector3(0.36, 6, depth), wall, "RebuiltWestWall")
        scene._box(root, Vector3(-5.98, 1.02, center), Vector3(0.10, 2.0, depth - 0.02), panel)
    # Lintel leaves a generous opening; the stair rises away from the hall.
    _solid(scene, root, Vector3(-6.18, 4.65, STAIR_Z), Vector3(0.36, 2.7, 2.4), wall, "StairLintel")
    for side in [-1.0, 1.0]:
        var z: float = STAIR_Z + float(side) * 1.2
        scene._box(root, Vector3(-5.93, 1.65, z), Vector3(0.15, 3.3, 0.15), wood)
    var run := STAIR_RIGHT - STAIR_LEFT
    var angle := atan2(TOP, run)
    # Smooth invisible ramp supports the existing CharacterBody, avoiding
    # dependence on step-climbing code. Decorative treads sit below its plane.
    var ramp: StaticBody3D = scene._body(root, Vector3((STAIR_RIGHT + STAIR_LEFT) * 0.5, TOP * 0.5 - 0.10, STAIR_Z), Vector3(sqrt(run * run + TOP * TOP), 0.18, 2.30))
    ramp.name = "StairRampCollider"
    ramp.rotation.z = -angle
    for i in range(20):
        var t := float(i) / 20.0
        var x := STAIR_RIGHT - (t + 0.025) * run
        var y := TOP * t
        scene._box(root, Vector3(x, y - 0.06, STAIR_Z), Vector3(run / 20.0 + 0.018, 0.12, 2.32), wood)
        scene._box(root, Vector3(x + run / 40.0 - 0.014, y + 0.007, STAIR_Z), Vector3(0.035, 0.015, 2.28), brass)
        scene._box(root, Vector3(x, y + 0.002, STAIR_Z), Vector3(run / 20.0 - 0.045, 0.012, 1.18), carpet)
    for side in [-1.0, 1.0]:
        var z: float = STAIR_Z + float(side) * 1.24
        _solid(scene, root, Vector3(-9.1, 3.0, z), Vector3(6.3, 6.0, 0.18), wall, "StairEnclosure")
        _pipe(root, Vector3(STAIR_RIGHT, 0.92, z - float(side) * 0.13), Vector3(STAIR_LEFT, TOP + 0.92, z - float(side) * 0.13), 0.045, brass)
    _solid(scene, root, Vector3(-9.10, 6.20, STAIR_Z), Vector3(6.3, 0.20, 2.65), CEILING, "StairCeiling")
    # Main gallery and a perpendicular annex: separate slabs meet at
    # their edges, never with coincident top faces.
    _solid(scene, root, Vector3(-23.15, TOP - 0.15, 7.0), Vector3(21.8, 0.30, 12.0), FLOOR, "UpperFloor")
    _solid(scene, root, Vector3(-28.9, TOP - 0.15, 16.5), Vector3(10.3, 0.30, 7.0), FLOOR, "AnnexFloor")
    _solid(scene, root, Vector3(-23.15, 6.80, 7.0), Vector3(22.0, 0.20, 12.2), CEILING, "UpperCeiling")
    _solid(scene, root, Vector3(-28.9, 6.80, 16.55), Vector3(10.3, 0.20, 6.9), CEILING, "AnnexCeiling")
    _solid(scene, root, Vector3(-34.17, 4.95, 10.50), Vector3(0.24, 3.5, 19.48), wall, "UpperWestWall")
    _solid(scene, root, Vector3(-23.04, 4.95, 0.88), Vector3(22.02, 3.5, 0.24), wall, "UpperNorthWall")
    _solid(scene, root, Vector3(-17.89, 4.95, 13.12), Vector3(11.72, 3.5, 0.24), wall, "GallerySouthWall")
    _solid(scene, root, Vector3(-23.63, 4.95, 16.62), Vector3(0.24, 3.5, 6.76), wall, "AnnexEastWall")
    _solid(scene, root, Vector3(-28.78, 4.95, 20.12), Vector3(10.54, 3.5, 0.24), wall, "AnnexEndWall")
    for segment in [Vector2(1.0, stair_min), Vector2(stair_max, 13.0)]:
        var depth: float = segment.y - segment.x
        _solid(scene, root, Vector3(-12.15, 4.95, (segment.x + segment.y) * 0.5), Vector3(0.24, 3.5, depth), wall, "UpperEastWall")
    # Open three-bay colonnade separates the intake gallery from the
    # bulk hall. Columns sit in the dedicated circulation strip.
    for z in [1.32, 7.65, 12.68]:
        _solid(scene, root, Vector3(-23.1, 4.95, z), Vector3(0.48, 3.5, 0.48), dark, "GalleryPier")
        scene._box(root, Vector3(-23.1, 3.36, z), Vector3(0.69, 0.24, 0.69), wood)
        scene._box(root, Vector3(-23.1, 6.48, z), Vector3(0.73, 0.15, 0.73), brass)
    scene._box(root, Vector3(-23.1, 6.52, 7.0), Vector3(0.62, 0.35, 11.6), dark)
    for x in [-32.8, -24.9]:
        _solid(scene, root, Vector3(x, 4.95, 13.15), Vector3(0.50, 3.5, 0.50), dark, "AnnexPortalPier")
        scene._box(root, Vector3(x, 6.42, 13.15), Vector3(0.68, 0.16, 0.68), brass)
    scene._box(root, Vector3(-28.85, 6.45, 13.15), Vector3(8.35, 0.48, 0.55), wood)
    # Continuous low wall panels and contrasting ceiling coffers.
    scene._box(root, Vector3(-34.005, 3.73, 10.5), Vector3(0.10, 1.04, 18.90), panel)
    scene._box(root, Vector3(-23.15, 3.73, 1.045), Vector3(21.5, 1.04, 0.10), panel)
    scene._box(root, Vector3(-28.9, 3.73, 19.955), Vector3(10.2, 1.04, 0.10), panel)
    for x in [-32.0, -28.0, -18.0, -14.0]:
        scene._box(root, Vector3(x, 6.58, 7.0), Vector3(0.20, 0.24, 11.8), wood)
        for z in [3.0, 10.5]:
            _lamp(scene, root, Vector3(x, 5.85, z))
    for x in [-31.5, -26.0]:
        scene._box(root, Vector3(x, 6.58, 16.5), Vector3(0.20, 0.24, 6.8), wood)
        _lamp(scene, root, Vector3(x, 5.85, 17.0))
    # Shallow, wall-mounted joinery; no furniture in chip spill or walking lanes.
    _wall_detail(scene, root, Vector3(-34.05, 3.2, 10.5), PI / 2.0, 18.6, panel, wood, brass, false)
    _wall_detail(scene, root, Vector3(-23.15, 3.2, 1.0), 0.0, 21.3, panel, wood, brass, false)
    _wall_detail(scene, root, Vector3(-28.9, 3.2, 20.0), PI, 9.9, panel, wood, brass, false)
    _wall_detail(scene, root, Vector3(-18.0, 3.2, 13.0), PI, 10.9, panel, wood, brass, true)
    _wall_detail(scene, root, Vector3(-23.75, 3.2, 16.62), -PI / 2.0, 6.45, panel, wood, brass, true)
    for segment in [Vector2(1.16, stair_min - 0.12), Vector2(stair_max + 0.12, 12.85)]:
        _wall_detail(scene, root, Vector3(-12.27, 3.2, (segment.x + segment.y) * 0.5), -PI / 2.0, segment.y - segment.x, panel, wood, brass, true)
    scene._plate(root, Loc.t("sorting.upper.floor", scene), Vector3(-5.987, 3.55, STAIR_Z), PI / 2.0, Vector2(1.8, 0.25))
    scene._plate(root, Loc.t("sorting.upper.bulk", scene), Vector3(-23.425, 6.52, 7.0), -PI / 2.0, Vector2(2.40, 0.26))
    scene._plate(root, Loc.t("sorting.upper.annex", scene), Vector3(-28.85, 6.45, 12.862), PI, Vector2(2.5, 0.28))
    # The live intake tables replace the old decorative supply benches.
    for x in [-32.5, -28.5]:
        var cabinet := _solid(scene, root, Vector3(x, 3.66, 10.8), Vector3(2.8, 0.92, 0.75), dark, "BulkStorage")
        scene._box(cabinet, Vector3(0, 0.48, 0), Vector3(2.9, 0.06, 0.84), wood)
        for drawer in range(3):
            scene._box(cabinet, Vector3((float(drawer) - 1.0) * 0.85, 0.08, -0.39), Vector3(0.76, 0.48, 0.035), panel)
            scene._box(cabinet, Vector3((float(drawer) - 1.0) * 0.85, 0.21, -0.42), Vector3(0.26, 0.035, 0.035), brass)

func _wall_detail(scene, root: Node3D, at: Vector3, yaw: float, width: float, panel: Material, wood: Material, brass: Material, add_panel: bool) -> void:
    var trim := Node3D.new()
    trim.name = "WorkshopWallJoinery"
    trim.position = at
    trim.rotation.y = yaw
    root.add_child(trim)
    if add_panel:
        scene._box(trim, Vector3(0, 0.53, 0.045), Vector3(width, 1.04, 0.10), panel)
    scene._box(trim, Vector3(0, 0.09, 0.122), Vector3(width, 0.16, 0.06), wood)
    scene._box(trim, Vector3(0, 1.08, 0.120), Vector3(width, 0.09, 0.06), wood)
    scene._box(trim, Vector3(0, 3.37, 0.03), Vector3(width, 0.18, 0.13), wood)
    var bays := maxi(1, roundi(width / 2.7))
    for i in range(bays):
        var x := (float(i) + 0.5) * width / float(bays) - width * 0.5
        var half := width / float(bays) * 0.39
        for side in [-1.0, 1.0]:
            scene._box(trim, Vector3(x + float(side) * half, 2.18, 0.028), Vector3(0.045, 1.76, 0.06), wood)
            scene._box(trim, Vector3(x, 2.18 + float(side) * 0.90, 0.029), Vector3(half * 2.0 + 0.045, 0.04, 0.06), brass)

func _lamp(scene, root: Node3D, at: Vector3) -> void:
    var lamp := OmniLight3D.new()
    lamp.position = at
    lamp.light_color = Color("#ffe1b4")
    lamp.light_energy = 1.55
    lamp.omni_range = 6.0
    root.add_child(lamp)
    scene.dressing.task_fixture(root, at, 0.44)

func build_feed(scene) -> Dictionary:
    var root := Node3D.new()
    root.name = "GravityFeedSystem"
    scene.work.add_child(root)
    var dark: Material = scene._material(Color("#32433f"), 0.42, 0.6)
    var brass: Material = scene.gold
    var intake: StaticBody3D = scene._body(root, Vector3(-12.90, 3.77, 2.15), Vector3(0.95, 1.14, 0.95), 3)
    intake.name = "UpperGravityIntake"
    intake.set_meta("sorting_gravity_feed", true)
    scene._box(intake, Vector3.ZERO, Vector3(0.82, 1.08, 0.82), dark)
    for side in [-1.0, 1.0]:
        scene._box(intake, Vector3(float(side) * 0.42, 0.53, 0), Vector3(0.07, 0.24, 0.94), brass)
        scene._box(intake, Vector3(0, 0.53, float(side) * 0.42), Vector3(0.78, 0.24, 0.07), brass)
    scene._box(intake, Vector3(0, -0.48, 0), Vector3(0.91, 0.10, 0.91), brass)
    scene._box(intake, Vector3(-0.426, -0.12, 0), Vector3(0.030, 0.38, 0.67), brass)
    scene._box(intake, Vector3(-0.448, -0.12, 0), Vector3(0.018, 0.32, 0.60), dark)
    for z in [-0.24, 0.24]:
        scene._box(intake, Vector3(-0.465, -0.12, z), Vector3(0.022, 0.22, 0.03), brass)
    for side in [-1.0, 1.0]:
        _pipe(intake, Vector3(0.28, -0.38, side * 0.44), Vector3(0.28, 0.35, side * 0.44), 0.025, brass)
    var label: Label3D = scene._plate(intake, Loc.t("sorting.upper.chute", scene), Vector3(-0.425, 0.16, 0), -PI / 2.0, Vector2(0.74, 0.18), Color("#75c899"), true)
    var points := [Vector3(-12.90, 3.70, 2.15), Vector3(-12.0, 3.55, 2.15), Vector3(-5.30, 2.12, 1.22), Vector3(-5.10, 1.47, 1.22)]
    for i in range(points.size() - 1):
        _pipe(root, points[i], points[i + 1], 0.16, dark)
        var direction: Vector3 = (points[i + 1] - points[i]).normalized()
        _pipe(root, points[i], points[i] + direction * 0.09, 0.19, brass)
    return {"root":root, "body":intake, "label":label}
