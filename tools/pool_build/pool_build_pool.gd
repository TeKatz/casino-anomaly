extends RefCounted
## Pool basin, coping, columns and the architectural focal details.

static func build_pool(b, root: Node3D) -> void:
	var pool = b.node(root, "Pool")
	# Tiled basin: floor and four walls leave a fully finished void when drained.
	b.box(pool, "BasinFloor", Vector3(6.0, 0.2, 15.0), Vector3(0, -1.9, -12.5), b.mats["tile"], true)
	b.box(pool, "BasinWallS", Vector3(6.2, 1.8, 0.2), Vector3(0, -0.9, -5.1), b.mats["tile"], true)
	b.box(pool, "BasinWallN", Vector3(6.2, 1.8, 0.2), Vector3(0, -0.9, -19.9), b.mats["tile"], true)
	b.box(pool, "BasinWallW", Vector3(0.2, 1.8, 15.0), Vector3(-3.1, -0.9, -12.5), b.mats["tile"], true)
	b.box(pool, "BasinWallE", Vector3(0.2, 1.8, 15.0), Vector3(3.1, -0.9, -12.5), b.mats["tile"], true)
	# Dark waterline band reads through the surface and follows the anomaly.
	var waterline = b.node(pool, "Waterline")
	b.box(waterline, "WaterlineS", Vector3(5.98, 0.20, 0.025), Vector3(0, -0.12, -4.985), b.mats["stone_green"])
	b.box(waterline, "WaterlineN", Vector3(5.98, 0.20, 0.025), Vector3(0, -0.12, -20.015), b.mats["stone_green"])
	b.box(waterline, "WaterlineW", Vector3(0.025, 0.20, 15.0), Vector3(-2.985, -0.12, -12.5), b.mats["stone_green"])
	b.box(waterline, "WaterlineE", Vector3(0.025, 0.20, 15.0), Vector3(2.985, -0.12, -12.5), b.mats["stone_green"])
	# Four broad steps descend from the south deck.
	for i in range(4):
		var top = -0.18 - i * 0.40
		var zc = -5.24 - i * 0.42
		var h = top + 1.8
		b.box(pool, "Step%d" % i, Vector3(2.3, h, 0.42), Vector3(0, -1.8 + h * 0.5, zc), b.mats["tile"])
		b.box(pool, "StepNose%d" % i, Vector3(2.34, 0.025, 0.055), Vector3(0, top + 0.012, zc + 0.19), b.mats["brass"])
	# Submerged bench along the west wall.
	b.box(pool, "BasinBench", Vector3(0.55, 0.44, 5.4), Vector3(-2.66, -1.48, -12.6), b.mats["tile"])
	b.box(pool, "BasinBenchEdge", Vector3(0.58, 0.03, 5.42), Vector3(-2.66, -1.25, -12.6), b.mats["brass"])
	# Main drain and two wall grates.
	b.box(pool, "FloorDrain", Vector3(0.55, 0.025, 0.55), Vector3(0, -1.787, -12.5), b.mats["brass_dark"])
	for i in range(7):
		b.box(pool, "FloorDrainBar%d" % i, Vector3(0.47, 0.018, 0.028), Vector3(0, -1.77, -12.71 + i * 0.07), b.mats["slot"])
	for side in [-1.0, 1.0]:
		b.box(pool, "WallGrate%d" % int(side), Vector3(0.32, 0.26, 0.025), Vector3(side * 1.8, -1.25, -4.985), b.mats["brass_dark"])
	# Coping: stone field, brass lip and a recessed overflow slot.
	var cope_y = 0.035
	b.box(pool, "CopingS", Vector3(7.10, 0.07, 0.55), Vector3(0, cope_y, -4.725), b.mats["travertine_light"])
	b.box(pool, "CopingN", Vector3(7.10, 0.07, 0.55), Vector3(0, cope_y, -20.275), b.mats["travertine_light"])
	b.box(pool, "CopingW", Vector3(0.55, 0.07, 15.0), Vector3(-3.275, cope_y, -12.5), b.mats["travertine_light"])
	b.box(pool, "CopingE", Vector3(0.55, 0.07, 15.0), Vector3(3.275, cope_y, -12.5), b.mats["travertine_light"])
	b.box(pool, "CopingLipS", Vector3(6.04, 0.018, 0.05), Vector3(0, 0.072, -4.99), b.mats["brass"])
	b.box(pool, "CopingLipN", Vector3(6.04, 0.018, 0.05), Vector3(0, 0.072, -20.01), b.mats["brass"])
	b.box(pool, "CopingLipW", Vector3(0.05, 0.018, 15.0), Vector3(-2.99, 0.072, -12.5), b.mats["brass"])
	b.box(pool, "CopingLipE", Vector3(0.05, 0.018, 15.0), Vector3(2.99, 0.072, -12.5), b.mats["brass"])
	b.box(pool, "OverflowS", Vector3(6.0, 0.014, 0.06), Vector3(0, 0.008, -5.03), b.mats["slot"])
	b.box(pool, "OverflowN", Vector3(6.0, 0.014, 0.06), Vector3(0, 0.008, -19.97), b.mats["slot"])
	b.box(pool, "OverflowW", Vector3(0.06, 0.014, 15.0), Vector3(-3.03, 0.008, -12.5), b.mats["slot"])
	b.box(pool, "OverflowE", Vector3(0.06, 0.014, 15.0), Vector3(3.03, 0.008, -12.5), b.mats["slot"])
	# Dark stone perimeter band outside the coping.
	b.box(pool, "PoolBandS", Vector3(7.7, 0.012, 0.28), Vector3(0, 0.006, -4.31), b.mats["stone_dark"])
	b.box(pool, "PoolBandN", Vector3(7.7, 0.012, 0.28), Vector3(0, 0.006, -20.69), b.mats["stone_dark"])
	b.box(pool, "PoolBandW", Vector3(0.28, 0.012, 15.6), Vector3(-3.69, 0.006, -12.5), b.mats["stone_dark"])
	b.box(pool, "PoolBandE", Vector3(0.28, 0.012, 15.6), Vector3(3.69, 0.006, -12.5), b.mats["stone_dark"])
	# Water surface: a subdivided plane with the custom shader.
	var water = MeshInstance3D.new()
	water.name = "PoolWater"
	var plane = PlaneMesh.new()
	plane.size = Vector2(6.0, 15.0)
	plane.subdivide_width = 24
	plane.subdivide_depth = 60
	water.mesh = plane
	water.material_override = b.mats["water"]
	water.position = Vector3(0, 0, -12.5)
	b.root.add_child(water)
	water.owner = b.root
	# Invisible safety wall at the inner coping line: the player can stand at
	# the edge and look down, but can never step or fall into the water.
	var barrier = StaticBody3D.new()
	barrier.name = "PoolBarrier"
	pool.add_child(barrier)
	barrier.owner = b.root
	for i in range(4):
		var shape = CollisionShape3D.new()
		shape.name = "Barrier%d" % i
		var bs = BoxShape3D.new()
		bs.size = Vector3(6.0, 1.0, 0.10) if i < 2 else Vector3(0.10, 1.0, 15.0)
		shape.shape = bs
		shape.position = [Vector3(0, 0.5, -4.98), Vector3(0, 0.5, -20.02), Vector3(-2.98, 0.5, -12.5), Vector3(2.98, 0.5, -12.5)][i]
		barrier.add_child(shape)
		shape.owner = b.root
	# Depth markers, visible both above and below the surface.
	b.label(pool, "DepthSouth", "1.8 m", Vector3(0, -0.52, -4.965), 44, Color(0.86, 0.84, 0.72), 0.0028, 4, Vector3(0, PI, 0))
	b.label(pool, "DepthNorth", "1.8 m", Vector3(0, -0.52, -20.035), 44, Color(0.86, 0.84, 0.72), 0.0028, 4)
	b.box(pool, "DepthPlaqueS", Vector3(0.62, 0.02, 0.24), Vector3(2.35, 0.076, -4.72), b.mats["brass"])
	b.label(pool, "DepthPlaqueLabel", "1.8 m DEEP", Vector3(2.35, 0.089, -4.72), 28, Color(0.10, 0.075, 0.035), 0.0022, 0, Vector3(-PI * 0.5, 0, 0), true)
	# Two multi-part brass ladders on the east wall.
	for z in [-9.0, -16.0]:
		_ladder(b, pool, z)
	# Underwater niche lights.
	for i in range(6):
		var side = -1.0 if i % 2 == 0 else 1.0
		var z = -8.0 - (i / 2) * 4.0
		var x = side * 2.955
		b.cyl(pool, "NicheLight%d" % i, 0.12, 0.12, 0.035, Vector3(x, -0.95, z), b.mats["emission_cool"], 20, false, Vector3(0, 0, PI * 0.5))
		b.cyl(pool, "NicheRing%d" % i, 0.155, 0.155, 0.02, Vector3(x - side * 0.012, -0.95, z), b.mats["brass"], 20, false, Vector3(0, 0, PI * 0.5))

static func _ladder(b, pool: Node3D, z: float) -> void:
	var x = 2.93
	for dz in [-0.26, 0.26]:
		b.cyl(pool, "LadderRail%d" % int((z + dz) * 10.0), 0.035, 0.035, 1.55, Vector3(x, 0.12, z + dz), b.mats["brass"], 12)
		b.cyl(pool, "LadderFlange%d" % int((z + dz) * 10.0), 0.075, 0.075, 0.035, Vector3(x + 0.05, 0.90, z + dz), b.mats["brass_dark"], 14, false, Vector3(0, 0, PI * 0.5))
	for i in range(4):
		b.cyl(pool, "LadderRung%d_%d" % [int(z), i], 0.026, 0.026, 0.52, Vector3(x, -0.42 + i * 0.40, z), b.mats["brass"], 10, false, Vector3(PI * 0.5, 0, 0))
	b.cyl(pool, "LadderHandleL%d" % int(z), 0.035, 0.035, 0.24, Vector3(x, 0.98, z - 0.26), b.mats["brass"], 12, false, Vector3(PI * 0.5, 0, 0))
	b.cyl(pool, "LadderHandleR%d" % int(z), 0.035, 0.035, 0.24, Vector3(x, 0.98, z + 0.26), b.mats["brass"], 12, false, Vector3(PI * 0.5, 0, 0))

static func build_columns(b, root: Node3D) -> void:
	var columns = b.node(root, "Columns")
	for side in [-1.0, 1.0]:
		for z in [-7.5, -12.5, -17.5]:
			_column(b, columns, "Column%s%d" % ["W" if side < 0 else "E", int(-z * 10.0)], Vector3(side * 5.35, 0, z))

static func _column(b, parent: Node3D, name: String, pos: Vector3) -> void:
	var col = b.node(parent, name, pos)
	# Plinth and base.
	b.box(col, "Plinth", Vector3(0.98, 0.18, 0.98), Vector3(0, 0.09, 0), b.mats["stone_dark"])
	b.box(col, "PlinthCap", Vector3(1.02, 0.035, 1.02), Vector3(0, 0.195, 0), b.mats["brass"])
	b.cyl(col, "BaseTorus", 0.47, 0.50, 0.14, Vector3(0, 0.28, 0), b.mats["stone_green"], 16)
	b.cyl(col, "BaseCollar", 0.36, 0.42, 0.10, Vector3(0, 0.39, 0), b.mats["brass_dark"], 16)
	# Faceted shaft with brass inlays and three collars.
	b.cyl(col, "Shaft", 0.27, 0.31, 4.0, Vector3(0, 2.44, 0), b.mats["stone_green"], 12)
	for i in range(4):
		var a = i * PI * 0.5
		b.box(col, "Inlay%d" % i, Vector3(0.028, 3.86, 0.025), Vector3(sin(a) * 0.285, 2.44, cos(a) * 0.285), b.mats["brass"], false, Vector3(0, a, 0))
	for y in [1.15, 2.45, 3.75]:
		b.cyl(col, "ShaftRing%d" % int(y * 10.0), 0.325, 0.325, 0.035, Vector3(0, y, 0), b.mats["brass"], 16)
	# Capital, abacus and entablature meeting the coffer beams.
	b.cyl(col, "CapitalBell", 0.30, 0.44, 0.34, Vector3(0, 4.61, 0), b.mats["stone_green"], 16)
	b.cyl(col, "CapitalRing", 0.46, 0.46, 0.045, Vector3(0, 4.80, 0), b.mats["brass"], 16)
	b.box(col, "Abacus", Vector3(0.82, 0.12, 0.82), Vector3(0, 4.88, 0), b.mats["brass_dark"])
	b.box(col, "Entablature", Vector3(0.74, 0.44, 0.74), Vector3(0, 5.16, 0), b.mats["wood_dark"])
	b.box(col, "EntablatureCap", Vector3(0.86, 0.05, 0.86), Vector3(0, 5.40, 0), b.mats["brass"])
	# One collision cylinder keeps the walkway clear around the base.
	var body = StaticBody3D.new()
	body.name = "Collision"
	col.add_child(body)
	body.owner = b.root
	var cs = CollisionShape3D.new()
	var shape = CylinderShape3D.new()
	shape.radius = 0.52
	shape.height = 5.3
	cs.shape = shape
	cs.position = Vector3(0, 2.65, 0)
	body.add_child(cs)
	cs.owner = b.root
	# Brass uplight on the plinth.
	b.cyl(col, "UplightBody", 0.075, 0.09, 0.10, Vector3(0, 0.26, 0.40), b.mats["brass_dark"], 12)
	b.cyl(col, "UplightLens", 0.055, 0.055, 0.015, Vector3(0, 0.315, 0.40), b.mats["emission_warm"], 12)

static func build_focal(b, root: Node3D) -> void:
	var focal = b.node(root, "FocalDetails")
	# Art-deco sunburst over the relax portal on the north wall.
	var center = Vector3(0, 3.02, -25.32)
	for i in range(13):
		var a = PI * (0.12 + 0.76 * float(i) / 12.0)
		var dir = Vector3(cos(a), sin(a), 0)
		b.box(focal, "SunRay%d" % i, Vector3(0.045, 1.18, 0.035), center + dir * 0.72, b.mats["brass"], false, Vector3(0, 0, a - PI * 0.5))
	b.cyl(focal, "SunDisc", 0.31, 0.31, 0.055, center, b.mats["brass"], 32, false, Vector3(PI * 0.5, 0, 0))
	b.cyl(focal, "SunDiscInset", 0.23, 0.23, 0.062, center + Vector3(0, 0, 0.006), b.mats["brass_dark"], 32, false, Vector3(PI * 0.5, 0, 0))
	b.torus(focal, "SunArc", 1.32, 1.28, center + Vector3(0, 0, -0.01), b.mats["brass"], Vector3(PI * 0.5, 0, 0))
	# Hall name board above the shower portal.
	b.box(focal, "NameBoard", Vector3(4.7, 0.82, 0.07), Vector3(0, 3.95, -0.83), b.mats["wood_dark"])
	b.box(focal, "NameBoardTop", Vector3(4.82, 0.035, 0.09), Vector3(0, 4.38, -0.82), b.mats["brass"])
	b.box(focal, "NameBoardBottom", Vector3(4.82, 0.035, 0.09), Vector3(0, 3.52, -0.82), b.mats["brass"])
	b.label(focal, "HallName", "MIDNIGHT POOL", Vector3(0, 4.02, -0.785), 78, Color(0.93, 0.76, 0.45), 0.0054, 7, Vector3(0, PI, 0))
	b.label(focal, "HallSubName", "WELLNESS  •  LEVEL B1", Vector3(0, 3.66, -0.785), 26, Color(0.80, 0.68, 0.48), 0.0032, 4, Vector3(0, PI, 0))
	# Reception portal sign.
	b.label(focal, "ReceptionSign", "WELLNESS", Vector3(0, 3.06, 12.17), 54, Color(0.92, 0.75, 0.45), 0.0044, 5)
	b.label(focal, "ReceptionSubSign", "MIDNIGHT POOL  →", Vector3(0, 2.78, 12.17), 24, Color(0.80, 0.66, 0.44), 0.0028, 3)
	# Corridor and shower signs.
	b.label(focal, "ShowerSign", "SHOWERS", Vector3(0, 2.74, 4.17), 38, Color(0.90, 0.73, 0.44), 0.0034, 4)
	b.label(focal, "RelaxSign", "RELAX", Vector3(0, 3.10, -25.34), 42, Color(0.90, 0.73, 0.44), 0.0034, 4)
	# Life ring on a brass stand beside the east walkway.
	var ring = b.node(focal, "LifeRing", Vector3(6.30, 0, -12.5))
	b.cyl(ring, "PostL", 0.035, 0.045, 1.55, Vector3(-0.34, 0.775, -0.06), b.mats["brass"], 12)
	b.cyl(ring, "PostR", 0.035, 0.045, 1.55, Vector3(0.34, 0.775, -0.06), b.mats["brass"], 12)
	b.cyl(ring, "CrossBar", 0.035, 0.035, 0.72, Vector3(0, 1.52, -0.06), b.mats["brass"], 12, false, Vector3(0, 0, PI * 0.5))
	b.torus(ring, "Ring", 0.38, 0.235, Vector3(0, 1.13, 0.03), b.mats["fabric_red"], Vector3(PI * 0.5, 0, 0))
	for i in range(4):
		var a = i * PI * 0.5 + PI * 0.25
		b.box(ring, "Band%d" % i, Vector3(0.11, 0.13, 0.075), Vector3(cos(a) * 0.31, 1.13 + sin(a) * 0.31, 0.04), b.mats["towel"], false, Vector3(0, 0, a))
