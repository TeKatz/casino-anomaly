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

# Dense spills need more than independent random darts: a relaxed packing
# retains clearance while removing obvious straight rows. Every point is
# moved against a spatial hash, including in the bounded fallback.
static func _relaxed_spill(bounds: Rect2, amount: int, rng: RandomNumberGenerator, carpet: bool = false) -> Array[Vector3]:
    var candidates: Array[Vector3] = []
    var weights: Dictionary = {}
    var pools: Array[Vector2] = []
    for i in range(5):
        pools.append(bounds.position + Vector2(rng.randf(), rng.randf()) * bounds.size)
    var spacing := 0.151
    var pitch := spacing * 0.8660254
    var rows := floori(bounds.size.y / pitch) + 1
    var cols := floori(bounds.size.x / spacing) + 1
    for row in range(rows):
        for col in range(cols):
            var p := bounds.position + Vector2((float(col) + 0.5 * float(row % 2)) * spacing, float(row) * pitch)
            if not bounds.has_point(p) or (carpet and absf(absf(p.x) - 1.57) < 0.08):
                continue
            var point := Vector3(p.x, _floor_y(p.x) if carpet else 3.225, p.y)
            var density := 0.0
            for center in pools:
                density = maxf(density, exp(-p.distance_squared_to(center) / 1.3))
            weights[point] = rng.randf() / (0.25 + 0.75 * density)
            candidates.append(point)
    candidates.sort_custom(func(a: Vector3, b: Vector3) -> bool: return float(weights[a]) < float(weights[b]))
    assert(candidates.size() >= amount)
    candidates.resize(amount)
    _shuffle(candidates, rng)
    var cells: Dictionary = {}
    var clearance := 0.141
    var cell_size := clearance * 0.70
    for i in range(candidates.size()):
        var p := candidates[i]
        var key := Vector2i(floori(p.x / cell_size), floori(p.z / cell_size))
        cells[key] = i
    for iteration in range(5):
        for i in range(candidates.size()):
            var old := candidates[i]
            var old_key := Vector2i(floori(old.x / cell_size), floori(old.z / cell_size))
            var p := Vector2(old.x, old.z) + Vector2(rng.randf_range(-0.09, 0.09), rng.randf_range(-0.09, 0.09))
            if not bounds.has_point(p) or (carpet and absf(absf(p.x) - 1.57) < 0.08):
                continue
            var key := Vector2i(floori(p.x / cell_size), floori(p.y / cell_size))
            var clear := true
            for x in range(-2, 3):
                for z in range(-2, 3):
                    var other: int = cells.get(key + Vector2i(x, z), -1)
                    if other >= 0 and other != i:
                        var previous := candidates[other]
                        if Vector2(previous.x, previous.z).distance_squared_to(p) < clearance * clearance or key == Vector2i(floori(previous.x / cell_size), floori(previous.z / cell_size)):
                            clear = false
            if clear:
                cells.erase(old_key)
                cells[key] = i
                candidates[i] = Vector3(p.x, _floor_y(p.x) if carpet else 3.225, p.y)
    return candidates

static func floor_points(rng: RandomNumberGenerator) -> Array[Vector3]:
    # Vector2/3 coordinates use float32; an exact decimal border such as
    # -2.20 can round outside the strict work-area limits. Keep both the
    # initial lattice and relaxation inside a small physical safety margin.
    return _relaxed_spill(Rect2(-2.19, 1.63, 4.38, 9.91), 840, rng, true)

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
        for bay in [Vector2(-20.9, 4.0), Vector2(-32.8, 2.2), Vector2(-32.8, 14.0)]:
            var points := _relaxed_spill(Rect2(bay, Vector2(6.63, 4.93)), 1200, rng)
            for point in points:
                output.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-PI, PI)), point))
    return output
