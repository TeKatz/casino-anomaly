extends RefCounted
## Loose furniture and fitted joinery. Everything is built from multiple
## meshes; repeated props reuse the repository's scanned furniture assets.

static func build_interior(b, root: Node3D) -> void:
	var interior = b.node(root, "Interior")
	_reception(b, interior)
	_corridor(b, interior)
	_showers(b, interior)
	_loungers(b, interior)
	_relax(b, interior)
	_plants(b, interior)

# ------------------------------------------------------------------ reception
static func _reception(b, interior: Node3D) -> void:
	var r = b.node(interior, "Reception")
	# Desk: stone plinth, fluted walnut body, travertine top and brass trim.
	b.box(r, "DeskPlinth", Vector3(0.52, 0.11, 2.92), Vector3(2.35, 0.055, 14.4), b.mats["stone_dark"])
	b.box(r, "DeskBody", Vector3(0.60, 0.90, 3.02), Vector3(2.35, 0.56, 14.4), b.mats["wood_dark"])
	b.box(r, "DeskTop", Vector3(0.82, 0.075, 3.30), Vector3(2.35, 1.055, 14.4), b.mats["travertine_light"])
	b.box(r, "DeskTopEdge", Vector3(0.86, 0.025, 3.34), Vector3(2.35, 1.10, 14.4), b.mats["brass"])
	b.box(r, "DeskKick", Vector3(0.56, 0.045, 2.94), Vector3(2.35, 0.135, 14.4), b.mats["brass_dark"])
	b.box(r, "DeskRail", Vector3(0.03, 0.045, 3.04), Vector3(2.035, 1.005, 14.4), b.mats["brass"])
	for i in range(23):
		var z = 12.98 + i * 0.126
		b.box(r, "Flute%d" % i, Vector3(0.022, 0.74, 0.035), Vector3(2.042, 0.58, z), b.mats["wood_walnut"] if i % 2 == 0 else b.mats["brass_aged"])
	b.solid(r, "DeskCollision", Vector3(0.88, 1.12, 3.4), Vector3(2.35, 0.56, 14.4))
	b.label(r, "DeskSign", "WELLNESS RECEPTION", Vector3(2.028, 0.80, 14.4), 20, Color(0.86, 0.71, 0.44), 0.0017, 2, Vector3(0, -PI * 0.5, 0))
	# Back counter, mirror and key rack.
	b.box(r, "BackCounter", Vector3(0.30, 0.90, 3.10), Vector3(2.70, 0.45, 14.4), b.mats["wood_dark"])
	b.box(r, "BackCounterTop", Vector3(0.38, 0.06, 3.18), Vector3(2.70, 0.93, 14.4), b.mats["travertine"])
	b.box(r, "BackCounterKick", Vector3(0.26, 0.04, 3.04), Vector3(2.70, 0.10, 14.4), b.mats["brass_dark"])
	b.box(r, "BackMirror", Vector3(0.025, 1.55, 2.85), Vector3(2.832, 1.92, 14.4), b.mats["mirror"])
	b.box(r, "BackMirrorFrameT", Vector3(0.05, 0.06, 2.95), Vector3(2.82, 2.72, 14.4), b.mats["brass"])
	b.box(r, "BackMirrorFrameB", Vector3(0.05, 0.06, 2.95), Vector3(2.82, 1.12, 14.4), b.mats["brass"])
	b.box(r, "BackMirrorFrameL", Vector3(0.05, 1.62, 0.05), Vector3(2.82, 1.92, 12.96), b.mats["brass"])
	b.box(r, "BackMirrorFrameR", Vector3(0.05, 1.62, 0.05), Vector3(2.82, 1.92, 15.84), b.mats["brass"])
	b.box(r, "KeyRack", Vector3(0.06, 0.92, 1.35), Vector3(2.818, 2.18, 14.4), b.mats["wood_walnut"])
	for row in range(3):
		for col in range(5):
			var z = 13.86 + col * 0.27
			var y = 2.48 - row * 0.28
			b.box(r, "KeyCubby%d_%d" % [row, col], Vector3(0.05, 0.24, 0.24), Vector3(2.783, y, z), b.mats["charcoal"])
			b.cyl(r, "KeyHook%d_%d" % [row, col], 0.008, 0.008, 0.06, Vector3(2.758, y + 0.06, z), b.mats["brass"], 8, false, Vector3(0, 0, PI * 0.5))
			b.box(r, "Key%d_%d" % [row, col], Vector3(0.012, 0.07, 0.025), Vector3(2.748, y + 0.015, z), b.mats["brass"])
	# Desk props.
	b.model(r, "DeskBell", "res://models/tutorial_user/desk_bell/scene.gltf", Vector3(2.22, 1.095, 14.02), Vector3(0.75, 0.75, 0.75))
	b.model(r, "DeskBooks", "res://models/tutorial_user/books_with_magnifier/scene.gltf", Vector3(2.28, 1.095, 14.78), Vector3(0.62, 0.62, 0.62), Vector3(0, -0.35, 0))
	b.model(r, "DeskLedger", "res://models/brass_vase_03/brass_vase_03_2k.gltf", Vector3(2.46, 1.095, 13.18), Vector3(0.16, 0.16, 0.16))
	b.model(r, "BackVase", "res://models/brass_vase_01/brass_vase_01_2k.gltf", Vector3(2.78, 0.96, 15.35), Vector3(0.70, 0.70, 0.70))
	# Desk lamp: weighted base, brass stem, cream shade.
	b.cyl(r, "DeskLampBase", 0.10, 0.13, 0.035, Vector3(2.40, 1.11, 13.62), b.mats["brass_dark"], 20)
	b.cyl(r, "DeskLampStem", 0.018, 0.018, 0.34, Vector3(2.40, 1.29, 13.62), b.mats["brass"], 10)
	b.cyl(r, "DeskLampShade", 0.10, 0.20, 0.22, Vector3(2.40, 1.50, 13.62), b.mats["emission_warm"], 24)
	b.cyl(r, "DeskLampCap", 0.02, 0.02, 0.03, Vector3(2.40, 1.62, 13.62), b.mats["brass"], 10)
	# Waiting sofa against the west wall, round table and vase.
	var sofa = b.model(r, "WaitingSofa", "res://models/sofa_02/sofa_02_1k.gltf", Vector3(-2.42, 0, 14.72), Vector3.ONE, Vector3(0, PI * 0.5, 0))
	if sofa != null:
		b.solid(r, "WaitingSofaCollision", Vector3(0.86, 0.82, 1.92), Vector3(-2.42, 0.41, 14.72))
	var table = b.model(r, "WaitingTable", "res://models/round_wooden_table_01/round_wooden_table_01_1k.gltf", Vector3(-1.28, 0, 13.95), Vector3(0.64, 0.64, 0.64))
	if table != null:
		b.solid(r, "WaitingTableCollision", Vector3(0.92, 0.70, 0.92), Vector3(-1.28, 0.35, 13.95))
	b.model(r, "TableVase", "res://models/brass_vase_04/brass_vase_04_2k.gltf", Vector3(-1.28, 0.65, 13.95), Vector3(0.62, 0.62, 0.62))
	# Coat stand by the entry.
	b.cyl(r, "CoatBase", 0.24, 0.28, 0.035, Vector3(2.35, 0.018, 16.25), b.mats["brass_dark"], 20)
	b.cyl(r, "CoatPole", 0.022, 0.022, 1.75, Vector3(2.35, 0.90, 16.25), b.mats["brass"], 10)
	for i in range(3):
		var a = i * TAU / 3.0
		b.box(r, "CoatHook%d" % i, Vector3(0.18, 0.022, 0.022), Vector3(2.35 + cos(a) * 0.09, 1.62, 16.25 + sin(a) * 0.09), b.mats["brass"], false, Vector3(0, -a, 0))
	b.solid(r, "CoatCollision", Vector3(0.36, 1.8, 0.36), Vector3(2.35, 0.9, 16.25))

# ------------------------------------------------------------------ corridor
static func _corridor(b, interior: Node3D) -> void:
	var c = b.node(interior, "ChangingCorridor")
	# Locker bank: eight independent doors with frames, vents, handles and numbers.
	b.box(c, "LockerBody", Vector3(0.42, 1.98, 3.44), Vector3(-1.28, 0.99, 8.08), b.mats["wood_dark"])
	b.box(c, "LockerPlinth", Vector3(0.48, 0.12, 3.52), Vector3(-1.28, 0.06, 8.08), b.mats["stone_dark"])
	b.box(c, "LockerCornice", Vector3(0.48, 0.075, 3.52), Vector3(-1.28, 2.01, 8.08), b.mats["brass_dark"])
	for i in range(8):
		var z = 6.56 + i * 0.42
		var door_mat: Material = b.mats["wood_walnut"] if i % 2 == 0 else b.mats["wood_dark"]
		b.box(c, "LockerDoor%d" % i, Vector3(0.032, 1.68, 0.382), Vector3(-1.058, 1.05, z), door_mat)
		b.box(c, "LockerFrameL%d" % i, Vector3(0.045, 1.72, 0.022), Vector3(-1.052, 1.05, z - 0.202), b.mats["brass_aged"])
		b.box(c, "LockerFrameR%d" % i, Vector3(0.045, 1.72, 0.022), Vector3(-1.052, 1.05, z + 0.202), b.mats["brass_aged"])
		b.box(c, "LockerFrameT%d" % i, Vector3(0.045, 0.022, 0.42), Vector3(-1.052, 1.91, z), b.mats["brass_aged"])
		b.box(c, "LockerFrameB%d" % i, Vector3(0.045, 0.022, 0.42), Vector3(-1.052, 0.19, z), b.mats["brass_aged"])
		for v in range(3):
			b.box(c, "Vent%d_%d" % [i, v], Vector3(0.014, 0.014, 0.22), Vector3(-1.040, 1.72 - v * 0.035, z), b.mats["slot"])
		b.cyl(c, "LockerHandle%d" % i, 0.016, 0.016, 0.11, Vector3(-1.032, 1.02, z + 0.13), b.mats["brass"], 8, false, Vector3(0, 0, PI * 0.5))
		b.label(c, "LockerNumber%d" % i, "%02d" % (i + 1), Vector3(-1.036, 1.54, z), 18, Color(0.90, 0.74, 0.46), 0.0015, 2, Vector3(0, PI * 0.5, 0))
	b.solid(c, "LockerCollision", Vector3(0.52, 2.05, 3.55), Vector3(-1.28, 1.02, 8.08))
	b.label(c, "LockerSign", "LOCKERS", Vector3(-1.34, 2.24, 8.08), 24, Color(0.88, 0.72, 0.44), 0.0022, 3, Vector3(0, PI * 0.5, 0))
	# Slatted teak bench on the opposite wall.
	for i in range(3):
		b.box(c, "BenchSlat%d" % i, Vector3(0.13, 0.045, 2.36), Vector3(1.12 + (i - 1) * 0.145, 0.46, 8.35), b.mats["wood_teak"])
	b.box(c, "BenchApron", Vector3(0.44, 0.10, 2.30), Vector3(1.12, 0.38, 8.35), b.mats["wood_dark"])
	for z in [7.28, 9.42]:
		b.box(c, "BenchLeg%d" % int(z * 10.0), Vector3(0.44, 0.36, 0.06), Vector3(1.12, 0.18, z), b.mats["brass_dark"])
	b.box(c, "BenchStretcher", Vector3(0.05, 0.04, 2.1), Vector3(1.12, 0.14, 8.35), b.mats["brass"])
	b.box(c, "BenchCushion", Vector3(0.42, 0.055, 2.24), Vector3(1.12, 0.51, 8.35), b.mats["fabric_teal"])
	b.solid(c, "BenchCollision", Vector3(0.52, 0.58, 2.45), Vector3(1.12, 0.29, 8.35))
	# Vanity mirror and amenity shelf at the far end.
	b.box(c, "VanityFrame", Vector3(0.05, 1.86, 1.06), Vector3(1.322, 1.68, 10.65), b.mats["brass"])
	b.box(c, "VanityMirror", Vector3(0.025, 1.74, 0.94), Vector3(1.295, 1.68, 10.65), b.mats["mirror"])
	b.box(c, "VanityShelf", Vector3(0.28, 0.04, 1.06), Vector3(1.20, 1.02, 10.65), b.mats["travertine_light"])
	b.box(c, "VanityShelfEdge", Vector3(0.30, 0.018, 1.08), Vector3(1.20, 1.045, 10.65), b.mats["brass"])
	for i in range(3):
		b.cyl(c, "Amenity%d" % i, 0.035, 0.045, 0.12, Vector3(1.20, 1.10, 10.32 + i * 0.22), b.mats["ivory"], 12)
	b.solid(c, "VanityCollision", Vector3(0.25, 1.9, 1.1), Vector3(1.27, 0.95, 10.65))

# ------------------------------------------------------------------- showers
static func _showers(b, interior: Node3D) -> void:
	var s = b.node(interior, "Showers")
	_stall(b, s, "StallW1", Vector3(-1.85, 0, 0.40), PI * 0.5)
	_stall(b, s, "StallW2", Vector3(-1.85, 0, 2.40), PI * 0.5)
	_stall(b, s, "StallE1", Vector3(1.85, 0, 1.40), -PI * 0.5)
	# Drying bench and towel hooks on the south wall.
	for i in range(3):
		b.box(s, "DryingSlat%d" % i, Vector3(0.11, 0.04, 1.05), Vector3(1.52 + (i - 1) * 0.13, 0.44, 3.18), b.mats["wood_teak"])
	for z in [2.70, 3.66]:
		b.box(s, "DryingLeg%d" % int(z * 10.0), Vector3(0.38, 0.42, 0.05), Vector3(1.52, 0.21, z), b.mats["brass_dark"])
	b.solid(s, "DryingBenchCollision", Vector3(0.46, 0.52, 1.12), Vector3(1.52, 0.26, 3.18))
	for i in range(3):
		var x = -0.62 + i * 0.62
		b.cyl(s, "HookBase%d" % i, 0.035, 0.035, 0.035, Vector3(x, 1.76, 3.83), b.mats["brass"], 10, false, Vector3(PI * 0.5, 0, 0))
		b.box(s, "Hook%d" % i, Vector3(0.022, 0.12, 0.022), Vector3(x, 1.70, 3.80), b.mats["brass"])
		b.box(s, "Towel%d" % i, Vector3(0.34, 0.52, 0.045), Vector3(x, 1.40, 3.80), b.mats["towel"] if i % 2 == 0 else b.mats["fabric_teal"])
	# Tall mirror and amenity ledge north of the east stall.
	b.box(s, "ShowerMirrorFrame", Vector3(0.05, 1.70, 0.86), Vector3(1.822, 1.68, -0.32), b.mats["brass"])
	b.box(s, "ShowerMirror", Vector3(0.025, 1.58, 0.74), Vector3(1.795, 1.68, -0.32), b.mats["mirror"])
	b.box(s, "ShowerLedge", Vector3(0.24, 0.04, 0.90), Vector3(1.70, 1.04, -0.32), b.mats["travertine_light"])
	b.solid(s, "ShowerMirrorCollision", Vector3(0.22, 1.8, 0.95), Vector3(1.77, 0.9, -0.32))

static func _stall(b, parent: Node3D, name: String, pos: Vector3, yaw: float) -> void:
	var st = b.node(parent, name, pos, Vector3(0, yaw, 0))
	# Partitions, brass caps and glass door.
	for side in [-1.0, 1.0]:
		b.box(st, "Partition%s" % int(side), Vector3(0.06, 2.18, 1.20), Vector3(side * 0.56, 1.09, 0.60), b.mats["tile_light"])
		b.box(st, "PartitionCap%s" % int(side), Vector3(0.08, 0.03, 1.20), Vector3(side * 0.56, 2.19, 0.60), b.mats["brass"])
		b.box(st, "PartitionEdge%s" % int(side), Vector3(0.08, 2.18, 0.03), Vector3(side * 0.56, 1.09, 1.19), b.mats["brass_aged"])
		b.solid(st, "PartitionSolid%s" % int(side), Vector3(0.08, 2.18, 1.20), Vector3(side * 0.56, 1.09, 0.60))
	b.box(st, "DoorGlass", Vector3(0.98, 2.02, 0.028), Vector3(0, 1.03, 1.19), b.mats["glass"])
	b.box(st, "DoorFrameT", Vector3(1.06, 0.05, 0.05), Vector3(0, 2.06, 1.19), b.mats["brass"])
	b.box(st, "DoorFrameB", Vector3(1.06, 0.05, 0.05), Vector3(0, 0.035, 1.19), b.mats["brass"])
	b.box(st, "DoorFrameL", Vector3(0.05, 2.05, 0.05), Vector3(-0.50, 1.03, 1.19), b.mats["brass"])
	b.box(st, "DoorFrameR", Vector3(0.05, 2.05, 0.05), Vector3(0.50, 1.03, 1.19), b.mats["brass"])
	b.cyl(st, "DoorHandle", 0.014, 0.014, 0.34, Vector3(0.40, 1.05, 1.16), b.mats["brass"], 8)
	b.solid(st, "DoorSolid", Vector3(1.06, 2.05, 0.08), Vector3(0, 1.03, 1.19))
	# Recessed niche with brass shelf and bottles.
	b.box(st, "Niche", Vector3(0.54, 0.36, 0.06), Vector3(0, 1.46, 0.03), b.mats["stone_dark"])
	b.box(st, "NicheShelf", Vector3(0.58, 0.025, 0.09), Vector3(0, 1.30, 0.05), b.mats["brass"])
	for i in range(2):
		b.cyl(st, "Bottle%d" % i, 0.030, 0.038, 0.17, Vector3(-0.10 + i * 0.20, 1.39, 0.05), b.mats["ivory"], 10)
	# Rain head, arm and controls.
	b.cyl(st, "ShowerArm", 0.022, 0.022, 0.34, Vector3(0, 2.03, 0.19), b.mats["brass"], 10, false, Vector3(PI * 0.5, 0, 0))
	b.cyl(st, "ShowerHead", 0.16, 0.16, 0.035, Vector3(0, 2.01, 0.38), b.mats["brass"], 24)
	b.cyl(st, "ShowerFace", 0.145, 0.145, 0.012, Vector3(0, 1.99, 0.38), b.mats["brass_dark"], 24)
	for side in [-1.0, 1.0]:
		b.cyl(st, "Valve%s" % int(side), 0.065, 0.065, 0.055, Vector3(side * 0.16, 1.10, 0.045), b.mats["brass"], 18, false, Vector3(PI * 0.5, 0, 0))
		b.box(st, "ValveLever%s" % int(side), Vector3(0.022, 0.14, 0.022), Vector3(side * 0.16, 1.18, 0.07), b.mats["brass_dark"], false, Vector3(0, 0, side * 0.5))
	# Drain and teak duckboard.
	b.box(st, "Drain", Vector3(0.30, 0.02, 0.30), Vector3(0, 0.012, 0.72), b.mats["brass_dark"])
	for i in range(7):
		b.box(st, "DrainBar%d" % i, Vector3(0.26, 0.012, 0.02), Vector3(0, 0.024, 0.60 + i * 0.04), b.mats["slot"])
	for i in range(5):
		b.box(st, "Duckboard%d" % i, Vector3(0.68, 0.028, 0.075), Vector3(0, 0.028, 0.55 + i * 0.095), b.mats["wood_teak"])

# ------------------------------------------------------------------ loungers
static func _loungers(b, interior: Node3D) -> void:
	var l = b.node(interior, "PoolLoungers")
	var east = [-10.0, -15.0, -20.0, -23.4]
	for i in range(east.size()):
		_lounger(b, l, "LoungerE%d" % i, Vector3(4.85, 0, east[i]), PI * 0.5)
	var west = [-10.0, -15.0, -20.0]
	for i in range(west.size()):
		_lounger(b, l, "LoungerW%d" % i, Vector3(-4.85, 0, west[i]), -PI * 0.5)
	# Side tables between the pairs.
	for z in [-11.2, -16.2, -21.2]:
		_side_table(b, l, "SideTableE%d" % int(-z * 10.0), Vector3(4.85, 0, z))
	for z in [-11.2, -16.2]:
		_side_table(b, l, "SideTableW%d" % int(-z * 10.0), Vector3(-4.85, 0, z))
	# Towel carts at both ends of the hall.
	_cart(b, l, "TowelCartE", Vector3(6.25, 0, -5.85))
	_cart(b, l, "TowelCartW", Vector3(-6.25, 0, -21.7))

static func _lounger(b, parent: Node3D, name: String, pos: Vector3, yaw: float) -> void:
	var g = b.node(parent, name, pos, Vector3(0, yaw, 0))
	b.box(g, "Frame", Vector3(0.66, 0.09, 1.46), Vector3(0, 0.30, -0.16), b.mats["wood_teak"])
	for x in [-0.28, 0.28]:
		for z in [-0.78, 0.44]:
			b.cyl(g, "Leg%d_%d" % [int(x * 100), int(z * 100)], 0.026, 0.032, 0.30, Vector3(x, 0.15, z), b.mats["brass"], 8)
	b.box(g, "SeatCushion", Vector3(0.70, 0.10, 1.30), Vector3(0, 0.40, -0.20), b.mats["fabric_cream"])
	b.box(g, "SeatPiping", Vector3(0.72, 0.025, 1.34), Vector3(0, 0.355, -0.20), b.mats["fabric_teal"])
	var back = b.box(g, "BackFrame", Vector3(0.66, 0.08, 0.72), Vector3(0, 0.58, 0.58), b.mats["wood_teak"], false, Vector3(-0.55, 0, 0))
	b.box(g, "BackCushion", Vector3(0.70, 0.10, 0.68), Vector3(0, 0.65, 0.61), b.mats["fabric_cream"], false, Vector3(-0.55, 0, 0))
	b.box(g, "Headrest", Vector3(0.42, 0.08, 0.22), Vector3(0, 0.91, 0.92), b.mats["fabric_teal"], false, Vector3(-0.55, 0, 0))
	b.cyl(g, "TowelRoll", 0.075, 0.075, 0.46, Vector3(0, 0.50, -0.58), b.mats["towel"], 16, false, Vector3(0, 0, PI * 0.5))
	b.cyl(g, "TowelRollCore", 0.028, 0.028, 0.48, Vector3(0, 0.50, -0.58), b.mats["brass_aged"], 8, false, Vector3(0, 0, PI * 0.5))
	b.solid(g, "Collision", Vector3(0.80, 0.58, 1.95), Vector3(0, 0.29, -0.12))

static func _side_table(b, parent: Node3D, name: String, pos: Vector3) -> void:
	var g = b.node(parent, name, pos)
	b.cyl(g, "Base", 0.17, 0.20, 0.035, Vector3(0, 0.018, 0), b.mats["brass_dark"], 20)
	b.cyl(g, "Stem", 0.028, 0.028, 0.47, Vector3(0, 0.25, 0), b.mats["brass"], 10)
	b.cyl(g, "Top", 0.26, 0.26, 0.045, Vector3(0, 0.50, 0), b.mats["travertine_light"], 24)
	b.cyl(g, "TopEdge", 0.27, 0.27, 0.014, Vector3(0, 0.525, 0), b.mats["brass"], 24)
	b.cyl(g, "Glass", 0.040, 0.032, 0.11, Vector3(-0.08, 0.575, 0.05), b.mats["glass"], 12)
	b.box(g, "Book", Vector3(0.20, 0.035, 0.14), Vector3(0.08, 0.545, -0.04), b.mats["fabric_red"], false, Vector3(0, 0.3, 0))
	b.solid(g, "Collision", Vector3(0.54, 0.56, 0.54), Vector3(0, 0.28, 0))

static func _cart(b, parent: Node3D, name: String, pos: Vector3) -> void:
	var g = b.node(parent, name, pos)
	for x in [-0.40, 0.40]:
		for z in [-0.25, 0.25]:
			b.cyl(g, "Post%d_%d" % [int(x * 100), int(z * 100)], 0.022, 0.022, 0.82, Vector3(x, 0.43, z), b.mats["brass"], 8)
			b.sphere(g, "Wheel%d_%d" % [int(x * 100), int(z * 100)], 0.045, Vector3(x, 0.045, z), b.mats["brass_dark"], 10)
	b.box(g, "ShelfLow", Vector3(0.88, 0.035, 0.56), Vector3(0, 0.32, 0), b.mats["wood_teak"])
	b.box(g, "ShelfHigh", Vector3(0.88, 0.035, 0.56), Vector3(0, 0.70, 0), b.mats["wood_teak"])
	b.box(g, "ShelfRailLow", Vector3(0.92, 0.025, 0.60), Vector3(0, 0.345, 0), b.mats["brass"])
	b.box(g, "ShelfRailHigh", Vector3(0.92, 0.025, 0.60), Vector3(0, 0.725, 0), b.mats["brass"])
	for i in range(4):
		b.cyl(g, "RollLow%d" % i, 0.072, 0.072, 0.40, Vector3(-0.30 + i * 0.20, 0.42, 0.05), b.mats["towel"], 12, false, Vector3(PI * 0.5, 0, 0))
	for i in range(3):
		b.box(g, "FoldHigh%d" % i, Vector3(0.24, 0.07, 0.34), Vector3(-0.25 + i * 0.25, 0.76, 0), b.mats["towel"])
	b.solid(g, "Collision", Vector3(0.95, 0.9, 0.64), Vector3(0, 0.45, 0))

# --------------------------------------------------------------------- relax
static func _relax(b, interior: Node3D) -> void:
	var r = b.node(interior, "RelaxRoom")
	var sofa_a = b.model(r, "SofaWest", "res://models/sofa_02/sofa_02_1k.gltf", Vector3(-1.62, 0, -28.0), Vector3.ONE, Vector3(0, PI * 0.5, 0))
	if sofa_a != null:
		b.solid(r, "SofaWestCollision", Vector3(0.86, 0.82, 1.92), Vector3(-1.62, 0.41, -28.0))
	var sofa_b = b.model(r, "SofaEast", "res://models/sofa_02/sofa_02_1k.gltf", Vector3(1.62, 0, -28.0), Vector3.ONE, Vector3(0, -PI * 0.5, 0))
	if sofa_b != null:
		b.solid(r, "SofaEastCollision", Vector3(0.86, 0.82, 1.92), Vector3(1.62, 0.41, -28.0))
	var table = b.model(r, "RelaxTable", "res://models/round_wooden_table_01/round_wooden_table_01_1k.gltf", Vector3(0, 0, -28.1), Vector3(0.62, 0.62, 0.62))
	if table != null:
		b.solid(r, "RelaxTableCollision", Vector3(0.90, 0.68, 0.90), Vector3(0, 0.34, -28.1))
	# Tea service on the table.
	b.cyl(r, "TeaTray", 0.24, 0.24, 0.02, Vector3(0, 0.645, -28.1), b.mats["brass"], 24)
	b.sphere(r, "Teapot", 0.09, Vector3(-0.06, 0.73, -28.1), b.mats["brass"], 16)
	b.cyl(r, "TeapotLid", 0.04, 0.05, 0.035, Vector3(-0.06, 0.82, -28.1), b.mats["brass_dark"], 12)
	b.cyl(r, "TeacupA", 0.035, 0.028, 0.055, Vector3(0.09, 0.69, -28.02), b.mats["ivory"], 12)
	b.cyl(r, "TeacupB", 0.035, 0.028, 0.055, Vector3(0.09, 0.69, -28.20), b.mats["ivory"], 12)
	for side in [-1.0, 1.0]:
		b.box(r, "Pillow%s" % int(side), Vector3(0.42, 0.30, 0.14), Vector3(side * 1.50, 0.55, -28.0), b.mats["fabric_red"] if side < 0 else b.mats["fabric_teal"], false, Vector3(0, side * 0.2, 0))
	# Sideboard beside the exit door.
	b.box(r, "SideboardPlinth", Vector3(1.30, 0.10, 0.40), Vector3(2.05, 0.05, -30.10), b.mats["stone_dark"])
	b.box(r, "SideboardBody", Vector3(1.34, 0.72, 0.42), Vector3(2.05, 0.46, -30.10), b.mats["wood_walnut"])
	b.box(r, "SideboardTop", Vector3(1.44, 0.06, 0.48), Vector3(2.05, 0.85, -30.10), b.mats["travertine_light"])
	b.box(r, "SideboardEdge", Vector3(1.48, 0.02, 0.50), Vector3(2.05, 0.885, -30.10), b.mats["brass"])
	for i in range(2):
		b.box(r, "SideboardDoor%d" % i, Vector3(0.58, 0.56, 0.025), Vector3(1.75 + i * 0.60, 0.46, -29.88), b.mats["wood_dark"])
		b.cyl(r, "SideboardHandle%d" % i, 0.012, 0.012, 0.11, Vector3(1.75 + i * 0.60 + 0.22, 0.46, -29.865), b.mats["brass"], 8)
	b.model(r, "SideboardVase", "res://models/brass_vase_01/brass_vase_01_2k.gltf", Vector3(2.42, 0.89, -30.10), Vector3(0.62, 0.62, 0.62))
	b.model(r, "SideboardBooks", "res://models/tutorial_user/books_with_magnifier/scene.gltf", Vector3(1.82, 0.89, -30.10), Vector3(0.55, 0.55, 0.55), Vector3(0, 0.4, 0))
	b.solid(r, "SideboardCollision", Vector3(1.52, 0.92, 0.52), Vector3(2.05, 0.46, -30.10))
	# Floor lamp in the north-west corner.
	b.cyl(r, "LampBase", 0.20, 0.24, 0.035, Vector3(-2.42, 0.018, -29.62), b.mats["brass_dark"], 20)
	b.cyl(r, "LampStem", 0.020, 0.020, 1.42, Vector3(-2.42, 0.73, -29.62), b.mats["brass"], 10)
	b.cyl(r, "LampShade", 0.20, 0.30, 0.30, Vector3(-2.42, 1.55, -29.62), b.mats["emission_warm"], 24)
	b.cyl(r, "LampCap", 0.03, 0.03, 0.03, Vector3(-2.42, 1.72, -29.62), b.mats["brass"], 10)
	b.solid(r, "LampCollision", Vector3(0.40, 1.7, 0.40), Vector3(-2.42, 0.85, -29.62))

# --------------------------------------------------------------------- plants
static func _plants(b, interior: Node3D) -> void:
	var p = b.node(interior, "Planting")
	var spots = [
		[Vector3(-2.42, 0, 12.95), 1.55],
		[Vector3(-6.25, 0, -2.35), 1.65],
		[Vector3(6.25, 0, -2.35), 1.55],
		[Vector3(-6.25, 0, -24.55), 1.60],
		[Vector3(6.25, 0, -24.55), 1.70],
		[Vector3(-2.42, 0, -26.20), 1.45],
		[Vector3(-1.55, 0, 3.38), 1.05],
	]
	for i in range(spots.size()):
		var pos: Vector3 = spots[i][0]
		var sc: float = spots[i][1]
		b.model(p, "Monstera%d" % i, "res://models/sketchfab_monstera/scene.gltf", pos, Vector3(sc, sc, sc), Vector3(0, i * 1.7, 0))
		b.solid(p, "PlantCollision%d" % i, Vector3(0.55, 1.4, 0.55), pos + Vector3(0, 0.7, 0))
