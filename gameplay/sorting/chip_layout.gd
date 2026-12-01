extends RefCounted
## Deterministic placements change with deliveries, not with reloads.
## Chips stay flat, separated, and individually selectable.
const State = preload("res://gameplay/sorting/state.gd")
const GAP := 0.145
# Shared by the visual benches and deterministic chip layout.
# Each centre is the floor position; the last two are in separate upper bays.
const INTAKE_TABLES := [Vector3(0, 0, 12.60), Vector3(-19.0, 3.20, 2.40), Vector3(-28.9, 3.20, 8.85)]

static func _shuffle(points: Array[Vector3], rng: RandomNumberGenerator) -> void:
    for i in range(points.size() - 1, 0, -1):
        var j := rng.randi_range(0, i)
        var old := points[i]
        points[i] = points[j]
        points[j] = old

static func table_points(center: float, rng: RandomNumberGenerator) -> Array[Vector3]:
    var points: Array[Vector3] = []
    # Offset rows with ten irregular holes, varied orientation and small drift.
    for row in range(20):
        var count := 7 if row % 2 == 0 else 6
        for col in range(count):
            var x := -3.55 + (float(col) - float(count - 1) * 0.5) * 0.145 + rng.randf_range(-0.002, 0.002)
            var z := center + (float(row) - 9.5) * 0.143 + rng.randf_range(-0.004, 0.004)
            points.append(Vector3(x, 0.970, z))
    _shuffle(points, rng)
    points.resize(120)
    return points

static func _floor_y(x: float) -> float:
    return 0.047 if absf(x) <= 1.57 else 0.019

static func floor_points(rng: RandomNumberGenerator) -> Array[Vector3]:
    var points: Array[Vector3] = []
    var cells: Dictionary = {}
    var pools: Array[Vector2] = []
    for i in range(7):
        pools.append(Vector2(rng.randf_range(-1.6, 1.6), 2.2 + float(i) * 1.35 + rng.randf_range(-0.45, 0.45)))
    for attempt in range(65000):
        if points.size() == 840:
            return points
        var p := Vector2(rng.randf_range(-2.20, 2.20), rng.randf_range(1.62, 11.55))
        if absf(absf(p.x) - 1.57) < 0.08:
            continue
        # Some chips form loose spill clusters while the outer areas stay sparse.
        var density := 0.0
        for center in pools:
            density = maxf(density, exp(-p.distance_squared_to(center) / 1.6))
        if rng.randf() > 0.27 + density * 0.73:
            continue
        var cell := Vector2i(floori(p.x / GAP), floori(p.y / GAP))
        var clear := true
        for x in range(-1, 2):
            for z in range(-1, 2):
                var neighbor := cell + Vector2i(x, z)
                if cells.has(neighbor):
                    var previous: Vector2 = cells[neighbor]
                    if previous.distance_squared_to(p) < GAP * GAP:
                        clear = false
        if not clear or cells.has(cell):
            continue
        cells[cell] = p
        points.append(Vector3(p.x, _floor_y(p.x), p.y))
    # Guaranteed bounded fallback: enough hex cells even without the carpet seam.
    points.clear()
    for row in range(65):
        for col in range(29):
            var x := -2.17 + float(col) * 0.152 + float(row % 2) * 0.076
            if x > 2.20 or absf(absf(x) - 1.57) < 0.08:
                continue
            var z := 1.65 + float(row) * 0.153
            points.append(Vector3(x, _floor_y(x), z))
    _shuffle(points, rng)
    points.resize(840)
    return points

static func poses(shift: int, wave: int, source_z: Array, expanded: bool = false) -> Array[Transform3D]:
    var rng := RandomNumberGenerator.new()
    rng.seed = State.BATCH_SEED + 9137 + shift * 7919 + wave * 104729
    var output: Array[Transform3D] = []
    for station in range(source_z.size()):
        var center := float(source_z[station])
        for point in table_points(center, rng):
            var at := point
            if expanded:
                var table: Vector3 = INTAKE_TABLES[station]
                at = table + Vector3(point.z - center, point.y, -(point.x + 3.55))
            output.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-PI, PI)), at))
    for point in floor_points(rng):
        output.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-PI, PI)), point))
    if expanded:
        var upper: Array[Vector3] = []
        for row in range(30):
            for col in range(40):
                upper.append(Vector3(-20.9 + float(col) * 0.17 + rng.randf_range(-0.012, 0.012), 3.225, 4.0 + float(row) * 0.17 + rng.randf_range(-0.012, 0.012)))
        _shuffle(upper, rng)
        for point in upper:
            output.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-PI, PI)), point))
        # Two separate spill bays. Keep their access aisles clear and preserve
        # the previous 2400 IDs for migrated deliveries.
        for bay in [Vector2(-32.8, 2.2), Vector2(-32.8, 14.0)]:
            var points: Array[Vector3] = []
            for row in range(30):
                for col in range(40):
                    points.append(Vector3(bay.x + float(col) * 0.17 + rng.randf_range(-0.012, 0.012), 3.225, bay.y + float(row) * 0.17 + rng.randf_range(-0.012, 0.012)))
            _shuffle(points, rng)
            for point in points:
                output.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-PI, PI)), point))
    return output
