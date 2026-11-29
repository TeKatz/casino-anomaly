extends RefCounted
## Doorways, the decision exit and wall art.

static func build_doors(b, root: Node3D) -> void:
	var doors = b.node(root, "Doors")
	_reception_entry(b, doors)
	_portal(b, doors, "CorridorPortal", 3.0, 2.62, 12.0, 0.16)
	_portal(b, doors, "ShowerPortal", 3.0, 2.50, 4.0, 0.16)
	_portal(b, doors, "HallPortal", 3.0, 2.60, -1.0, -0.16)
	_portal(b, doors, "RelaxPortal", 3.6, 2.80, -25.5, 0.16)
	_exit_door(b, doors)
	_art(b, doors)

static func _reception_entry(b, parent: Node3D) -> void:
	var g = b.node(parent, "ReceptionEntry", Vector3(0, 0, 16.82))
	b.box(g, "FrameL", Vector3(0.11, 2.86, 0.14), Vector3(-1.32, 1.43, 0), b.mats["brass"])
	b.box(g, "FrameR", Vector3(0.11, 2.86, 0.14), Vector3(1.32, 1.43, 0), b.mats["brass"])
	b.box(g, "FrameHead", Vector3(2.75, 0.13, 0.14), Vector3(0, 2.82, 0), b.mats["brass"])
	for side in [-1.0, 1.0]:
		var x = side * 0.64
		b.box(g, "Leaf%s" % int(side), Vector3(1.18, 2.62, 0.075), Vector3(x, 1.31, 0.02), b.mats["wood_dark"])
		b.box(g, "Inset%s" % int(side), Vector3(0.78, 1.30, 0.02), Vector3(x, 1.58, -0.025), b.mats["glass"])
		b.box(g, "InsetTop%s" % int(side), Vector3(0.86, 0.05, 0.035), Vector3(x, 2.26, -0.015), b.mats["brass"])
		b.box(g, "InsetBottom%s" % int(side), Vector3(0.86, 0.05, 0.035), Vector3(x, 0.90, -0.015), b.mats["brass"])
		b.box(g, "Kick%s" % int(side), Vector3(1.18, 0.22, 0.08), Vector3(x, 0.12, 0.02), b.mats["brass_dark"])
		b.cyl(g, "Handle%s" % int(side), 0.022, 0.022, 0.30, Vector3(x - side * 0.44, 1.18, -0.05), b.mats["brass"], 10, false, Vector3(PI * 0.5, 0, 0))
	b.label(g, "EntryLabel", "MIDNIGHT POOL", Vector3(0, 2.48, -0.05), 30, Color(0.92, 0.76, 0.46), 0.0024, 3, Vector3(0, PI, 0))

static func _portal(b, parent: Node3D, name: String, width: float, height: float, z: float, depth: float) -> void:
	var g = b.node(parent, name, Vector3(0, 0, z))
	var x = width * 0.5
	b.box(g, "JambL", Vector3(0.11, height, 0.16), Vector3(-x - 0.055, height * 0.5, depth), b.mats["brass"])
	b.box(g, "JambR", Vector3(0.11, height, 0.16), Vector3(x + 0.055, height * 0.5, depth), b.mats["brass"])
	b.box(g, "Head", Vector3(width + 0.22, 0.12, 0.16), Vector3(0, height + 0.06, depth), b.mats["brass"])
	b.box(g, "HeadShadow", Vector3(width + 0.34, 0.035, 0.19), Vector3(0, height - 0.02, depth), b.mats["brass_dark"])
	# Recessed brass threshold protects the floor transition.
	b.box(g, "Threshold", Vector3(width, 0.012, 0.22), Vector3(0, 0.006, depth), b.mats["brass_aged"])
	for side in [-1.0, 1.0]:
		b.cyl(g, "Plinth%s" % int(side), 0.085, 0.10, 0.32, Vector3(side * (x + 0.055), 0.16, depth), b.mats["brass_dark"], 12)

static func _exit_door(b, parent: Node3D) -> void:
	var exit = b.node(parent, "PoolExit", Vector3(0, 0, -30.34))
	exit.set_script(load("res://gameplay/midnight_pool/pool_exit.gd"))
	b.box(exit, "FrameL", Vector3(0.12, 2.82, 0.16), Vector3(-1.20, 1.41, 0), b.mats["brass"])
	b.box(exit, "FrameR", Vector3(0.12, 2.82, 0.16), Vector3(1.20, 1.41, 0), b.mats["brass"])
	b.box(exit, "FrameHead", Vector3(2.52, 0.14, 0.16), Vector3(0, 2.76, 0), b.mats["brass"])
	var left = b.node(exit, "LeftDoor", Vector3(-0.55, 0, 0.02))
	b.box(left, "Panel", Vector3(1.04, 2.56, 0.075), Vector3(0, 1.28, 0), b.mats["wood_walnut"])
	b.box(left, "Inset", Vector3(0.68, 1.34, 0.025), Vector3(0, 1.56, 0.05), b.mats["wood_dark"])
	b.box(left, "InsetTrimT", Vector3(0.76, 0.035, 0.035), Vector3(0, 2.25, 0.06), b.mats["brass"])
	b.box(left, "InsetTrimB", Vector3(0.76, 0.035, 0.035), Vector3(0, 0.87, 0.06), b.mats["brass"])
	b.box(left, "Kick", Vector3(1.04, 0.20, 0.08), Vector3(0, 0.11, 0.01), b.mats["brass_dark"])
	b.cyl(left, "Handle", 0.024, 0.024, 0.34, Vector3(0.40, 1.16, 0.09), b.mats["brass"], 10, false, Vector3(PI * 0.5, 0, 0))
	b.solid(left, "DoorCollision", Vector3(1.04, 2.56, 0.12), Vector3(0, 1.28, 0.02))
	var right = b.node(exit, "RightDoor", Vector3(0.55, 0, 0.02))
	b.box(right, "Panel", Vector3(1.04, 2.56, 0.075), Vector3(0, 1.28, 0), b.mats["wood_walnut"])
	b.box(right, "Inset", Vector3(0.68, 1.34, 0.025), Vector3(0, 1.56, 0.05), b.mats["wood_dark"])
	b.box(right, "InsetTrimT", Vector3(0.76, 0.035, 0.035), Vector3(0, 2.25, 0.06), b.mats["brass"])
	b.box(right, "InsetTrimB", Vector3(0.76, 0.035, 0.035), Vector3(0, 0.87, 0.06), b.mats["brass"])
	b.box(right, "Kick", Vector3(1.04, 0.20, 0.08), Vector3(0, 0.11, 0.01), b.mats["brass_dark"])
	b.cyl(right, "Handle", 0.024, 0.024, 0.34, Vector3(-0.40, 1.16, 0.09), b.mats["brass"], 10, false, Vector3(PI * 0.5, 0, 0))
	b.solid(right, "DoorCollision", Vector3(1.04, 2.56, 0.12), Vector3(0, 1.28, 0.02))
	# Loop panel above the door.
	var panel = b.node(exit, "LoopPanel", Vector3(0, 3.02, 0.05))
	b.box(panel, "Back", Vector3(1.86, 0.56, 0.08), Vector3.ZERO, b.mats["charcoal"])
	b.box(panel, "Top", Vector3(1.98, 0.035, 0.10), Vector3(0, 0.30, 0), b.mats["brass"])
	b.box(panel, "Bottom", Vector3(1.98, 0.035, 0.10), Vector3(0, -0.30, 0), b.mats["brass"])
	b.label(panel, "Display", "01 / 12", Vector3(0, 0, 0.055), 46, Color(0.94, 0.77, 0.45), 0.0030, 4)
	# Decision buttons on the wall to the right of the door.
	b.box(exit, "ButtonPlate", Vector3(1.18, 0.64, 0.035), Vector3(1.92, 1.34, 0.04), b.mats["brass_dark"])
	for i in range(2):
		var x = 1.64 + i * 0.56
		var body = StaticBody3D.new()
		body.name = "NormalButton" if i == 0 else "AnomalyButton"
		body.position = Vector3(x, 1.34, 0.08)
		exit.add_child(body)
		body.owner = b.root
		var face = b.box(body, "Face", Vector3(0.44, 0.20, 0.045), Vector3(0, 0, 0), b.mats["brass_dark"])
		var ring = b.torus(body, "FocusRing", 0.27, 0.245, Vector3(0, 0, 0.035), b.mats["brass_aged"], Vector3(PI * 0.5, 0, 0))
		var underline = b.box(body, "FocusUnderline", Vector3(0.38, 0.018, 0.02), Vector3(0, -0.16, 0.04), b.mats["brass"])
		var caption = b.label(body, "Caption", "NORMAL" if i == 0 else "ANOMALY", Vector3(0, 0, 0.062), 26, Color(0.94, 0.82, 0.60), 0.0022, 3)
		caption.name = "Caption"
		var cs = CollisionShape3D.new()
		cs.name = "CollisionShape3D"
		var shape = BoxShape3D.new()
		shape.size = Vector3(0.52, 0.56, 0.16)
		cs.shape = shape
		cs.position = Vector3(0, 0, 0.02)
		body.add_child(cs)
		cs.owner = b.root
		# Focus materials are duplicated by pool_exit.gd at runtime.
		if ring != null:
			ring.material_override = b.mats["brass_aged"]
		if face != null:
			face.material_override = b.mats["brass_dark"]
	b.label(exit, "ExitSign", "EXIT", Vector3(0, 3.44, 0.05), 30, Color(0.88, 0.72, 0.44), 0.0024, 3)

static func _art(b, parent: Node3D) -> void:
	var art = b.node(parent, "Art")
	# Reception: one framed landscape over the waiting sofa.
	b.model(art, "ReceptionPainting", "res://models/fancy_picture_frame_02/fancy_picture_frame_02_2k.gltf", Vector3(-2.80, 2.05, 14.5), Vector3(1.55, 1.55, 1.55), Vector3(0, PI * 0.5, 0))
	# Pool hall: four tall framed works between the pilasters.
	var hall_art = [
		[Vector3(-6.79, 2.55, -8.66), PI * 0.5],
		[Vector3(-6.79, 2.55, -17.84), PI * 0.5],
		[Vector3(6.79, 2.55, -5.59), -PI * 0.5],
		[Vector3(6.79, 2.55, -20.90), -PI * 0.5],
	]
	for i in range(hall_art.size()):
		var p: Vector3 = hall_art[i][0]
		var yaw: float = hall_art[i][1]
		b.model(art, "HallPainting%d" % i, "res://models/fancy_picture_frame_02/fancy_picture_frame_02_2k.gltf", p, Vector3(1.9, 1.9, 1.9), Vector3(0, yaw, 0))
	# Relax: a smaller work on the east wall.
	b.model(art, "RelaxPainting", "res://models/fancy_picture_frame_01/fancy_picture_frame_01_1k.gltf", Vector3(2.80, 1.95, -28.0), Vector3(1.5, 1.5, 1.5), Vector3(0, -PI * 0.5, 0))
