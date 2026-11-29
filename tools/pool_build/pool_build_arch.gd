extends RefCounted
## Architectural shell for the Midnight Pool: floors, layered walls, ceilings.

const Lib = preload("res://tools/pool_build/pool_build_lib.gd")

static func build_shell(b, root: Node3D) -> void:
	var arch = b.node(root, "Architecture")
	_build_floors(b, arch)
	_build_walls(b, arch)
	_build_ceilings(b, arch)

static func _build_floors(b, arch: Node3D) -> void:
	var floors = b.node(arch, "Floors")
	# Reception: honed travertine with a brass perimeter inlay.
	b.box(floors, "ReceptionFloor", Vector3(6, 0.2, 5), Vector3(0, -0.1, 14.5), b.mats["travertine"], true)
	for x in [-2.62, 2.62]:
		b.box(floors, "ReceptionInlayX", Vector3(0.035, 0.008, 4.1), Vector3(x, 0.004, 14.5), b.mats["brass"])
	for z in [12.38, 16.62]:
		b.box(floors, "ReceptionInlayZ", Vector3(4.2, 0.008, 0.035), Vector3(0, 0.004, z), b.mats["brass"])
	b.cyl(floors, "ReceptionMedallion", 0.86, 0.86, 0.012, Vector3(0, 0.006, 14.5), b.mats["travertine_dark"], 48)
	b.cyl(floors, "ReceptionMedallionRing", 0.72, 0.72, 0.016, Vector3(0, 0.012, 14.5), b.mats["brass"], 48)
	b.cyl(floors, "ReceptionMedallionInner", 0.64, 0.64, 0.018, Vector3(0, 0.014, 14.5), b.mats["travertine"], 48)
	# Corridor: herringbone parquet under a woven runner.
	b.box(floors, "CorridorFloor", Vector3(3, 0.2, 8), Vector3(0, -0.1, 8), b.mats["parquet"], true)
	b.box(floors, "CorridorRunner", Vector3(1.72, 0.018, 7.4), Vector3(0, 0.009, 8), b.mats["runner"])
	b.box(floors, "RunnerEdgeW", Vector3(0.035, 0.026, 7.4), Vector3(-0.88, 0.013, 8), b.mats["brass_aged"])
	b.box(floors, "RunnerEdgeE", Vector3(0.035, 0.026, 7.4), Vector3(0.88, 0.013, 8), b.mats["brass_aged"])
	# Shower: mosaic floor with a central channel drain.
	b.box(floors, "ShowerFloor", Vector3(4, 0.2, 5), Vector3(0, -0.1, 1.5), b.mats["tile_light"], true)
	b.box(floors, "ShowerDrainSlot", Vector3(0.16, 0.014, 2.1), Vector3(0, 0.008, 1.5), b.mats["slot"])
	for i in range(9):
		b.box(floors, "DrainBar%d" % i, Vector3(0.13, 0.018, 0.035), Vector3(0, 0.016, 0.55 + i * 0.235), b.mats["brass_dark"])
	# Pool hall: four slabs leave a real basin opening.
	var y = -0.1
	b.box(floors, "HallFloorSouth", Vector3(14, 0.2, 4.0), Vector3(0, y, -3.0), b.mats["travertine"], true)
	b.box(floors, "HallFloorNorth", Vector3(14, 0.2, 5.5), Vector3(0, y, -22.75), b.mats["travertine"], true)
	b.box(floors, "HallFloorWest", Vector3(4, 0.2, 15), Vector3(-5, y, -12.5), b.mats["travertine"], true)
	b.box(floors, "HallFloorEast", Vector3(4, 0.2, 15), Vector3(5, y, -12.5), b.mats["travertine"], true)
	# Expansion joints and a dark stone perimeter band around the coping.
	for z in [-9.5, -14.0, -18.5]:
		b.box(floors, "HallJointW%d" % int(-z), Vector3(4.0, 0.006, 0.025), Vector3(-5, 0.003, z), b.mats["charcoal"])
		b.box(floors, "HallJointE%d" % int(-z), Vector3(4.0, 0.006, 0.025), Vector3(5, 0.003, z), b.mats["charcoal"])
	for x in [-5.0, 5.0]:
		b.box(floors, "HallJointZ%d" % int(x * 10.0), Vector3(0.025, 0.006, 15.0), Vector3(x, 0.003, -12.5), b.mats["charcoal"])
	# Relax room: parquet and a deep teal rug.
	b.box(floors, "RelaxFloor", Vector3(6, 0.2, 5), Vector3(0, -0.1, -28), b.mats["parquet"], true)
	b.box(floors, "RelaxRug", Vector3(4.2, 0.016, 3.3), Vector3(0, 0.008, -28.1), b.mats["rug_teal"])
	b.box(floors, "RelaxRugBorder", Vector3(4.34, 0.010, 3.44), Vector3(0, 0.004, -28.1), b.mats["fabric_cream"])
	b.box(floors, "RelaxRugField", Vector3(4.16, 0.018, 3.26), Vector3(0, 0.010, -28.1), b.mats["rug_teal"])

static func _build_walls(b, arch: Node3D) -> void:
	var walls = b.node(arch, "Walls")
	var recv = {
		"upper": b.mats["plaster_emerald"], "lower": b.mats["wood_dark"],
		"panel": b.mats["fabric_red"], "trim": b.mats["brass"],
		"base": b.mats["stone_dark"], "cornice": b.mats["plaster_cream"],
		"wainscot_h": 1.05, "pilaster_step": 2.6, "stile_step": 0.88
	}
	var corridor = {
		"upper": b.mats["plaster_petrol"], "lower": b.mats["wood_walnut"],
		"panel": b.mats["fabric_teal"], "trim": b.mats["brass_aged"],
		"base": b.mats["stone_dark"], "cornice": b.mats["plaster_cream"],
		"wainscot_h": 1.0, "pilaster_step": 2.7, "stile_step": 0.78
	}
	var shower = {
		"upper": b.mats["plaster_petrol"], "lower": b.mats["tile_light"],
		"panel": b.mats["tile"], "trim": b.mats["brass_aged"],
		"base": b.mats["stone_dark"], "cornice": b.mats["plaster_cream"],
		"wainscot_h": 2.05, "pilaster_step": 2.4, "stile_step": 1.0, "panels": false
	}
	var hall = {
		"upper": b.mats["plaster_petrol"], "lower": b.mats["wood_dark"],
		"panel": b.mats["fabric_teal"], "trim": b.mats["brass"],
		"base": b.mats["stone_dark"], "cornice": b.mats["plaster_cream"],
		"wainscot_h": 1.18, "pilaster_step": 3.05, "stile_step": 1.02
	}
	var relax = {
		"upper": b.mats["plaster_emerald"], "lower": b.mats["wood_walnut"],
		"panel": b.mats["fabric_red"], "trim": b.mats["brass"],
		"base": b.mats["stone_dark"], "cornice": b.mats["plaster_cream"],
		"wainscot_h": 1.0, "pilaster_step": 2.0, "stile_step": 0.92
	}

	# ---- Reception (6 x 5 m)
	b.wall_face(walls, "ReceptionSouth", 6, Lib.RECEPTION_H, Vector3(0, 0, 17), PI, recv)
	b.wall_face(walls, "ReceptionWest", 5, Lib.RECEPTION_H, Vector3(-3, 0, 14.5), PI * 0.5, recv)
	b.wall_face(walls, "ReceptionEast", 5, Lib.RECEPTION_H, Vector3(3, 0, 14.5), -PI * 0.5, recv)
	b.wall_face(walls, "ReceptionNorthW", 1.5, Lib.RECEPTION_H, Vector3(-2.25, 0, 12), 0, recv)
	b.wall_face(walls, "ReceptionNorthE", 1.5, Lib.RECEPTION_H, Vector3(2.25, 0, 12), 0, recv)
	b.box(walls, "ReceptionLintel", Vector3(3, 0.9, Lib.WALL_T), Vector3(0, 3.05, 12), b.mats["plaster_emerald"])
	b.box(walls, "ReceptionLintelTrim", Vector3(3.1, 0.035, 0.05), Vector3(0, 2.62, 12.16), b.mats["brass"])

	# ---- Changing corridor (3 x 8 m)
	b.wall_face(walls, "CorridorWest", 8, Lib.CORRIDOR_H, Vector3(-1.5, 0, 8), PI * 0.5, corridor)
	b.wall_face(walls, "CorridorEast", 8, Lib.CORRIDOR_H, Vector3(1.5, 0, 8), -PI * 0.5, corridor)
	b.wall_face(walls, "CorridorNorthL", 0.5, Lib.SHOWER_H, Vector3(-1.75, 0, 4), 0, shower)
	b.wall_face(walls, "CorridorNorthR", 0.5, Lib.SHOWER_H, Vector3(1.75, 0, 4), 0, shower)
	b.box(walls, "CorridorNorthLintel", Vector3(3, 0.75, Lib.WALL_T), Vector3(0, 2.875, 4), b.mats["plaster_petrol"])
	b.box(walls, "CorridorNorthLintelTrim", Vector3(3.1, 0.035, 0.05), Vector3(0, 2.52, 4.16), b.mats["brass"])

	# ---- Shower anteroom (4 x 5 m)
	b.wall_face(walls, "ShowerWest", 5, Lib.SHOWER_H, Vector3(-2, 0, 1.5), PI * 0.5, shower)
	b.wall_face(walls, "ShowerEast", 5, Lib.SHOWER_H, Vector3(2, 0, 1.5), -PI * 0.5, shower)
	b.wall_face(walls, "ShowerNorthL", 0.5, Lib.SHOWER_H, Vector3(-1.75, 0, -1), 0, shower, false)
	b.wall_face(walls, "ShowerNorthR", 0.5, Lib.SHOWER_H, Vector3(1.75, 0, -1), 0, shower, false)
	b.wall_face(walls, "ShowerSouthL", 0.5, Lib.SHOWER_H, Vector3(-1.75, 0, 4), PI, shower, false)
	b.wall_face(walls, "ShowerSouthR", 0.5, Lib.SHOWER_H, Vector3(1.75, 0, 4), PI, shower, false)

	# ---- Pool hall (14 x 24.5 m, 5.8 m ceiling)
	b.wall_face(walls, "HallSouthW", 5.5, Lib.HALL_H, Vector3(-4.25, 0, -1), PI, hall)
	b.wall_face(walls, "HallSouthE", 5.5, Lib.HALL_H, Vector3(4.25, 0, -1), PI, hall)
	b.box(walls, "HallSouthLintel", Vector3(3, 3.2, Lib.WALL_T), Vector3(0, 4.2, -1), b.mats["plaster_petrol"])
	b.box(walls, "HallSouthTransom", Vector3(2.8, 0.42, 0.035), Vector3(0, 2.95, -1.16), b.mats["glass"])
	b.box(walls, "HallSouthTransomTop", Vector3(3.0, 0.05, 0.06), Vector3(0, 3.18, -1.15), b.mats["brass"])
	b.box(walls, "HallSouthTransomBottom", Vector3(3.0, 0.05, 0.06), Vector3(0, 2.72, -1.15), b.mats["brass"])
	b.box(walls, "ShowerNorthLintel", Vector3(3.0, 0.65, 0.05), Vector3(0, 2.925, -0.845), b.mats["plaster_petrol"])
	b.box(walls, "ShowerNorthLintelTrim", Vector3(3.0, 0.03, 0.05), Vector3(0, 2.62, -0.82), b.mats["brass"])
	b.wall_face(walls, "HallNorthW", 5.2, Lib.HALL_H, Vector3(-4.4, 0, -25.5), 0, hall)
	b.wall_face(walls, "HallNorthE", 5.2, Lib.HALL_H, Vector3(4.4, 0, -25.5), 0, hall)
	b.box(walls, "HallNorthLintel", Vector3(3.6, 3.0, Lib.WALL_T), Vector3(0, 4.3, -25.5), b.mats["plaster_petrol"])
	b.wall_face(walls, "RelaxSouthSkinW", 1.2, Lib.RELAX_H, Vector3(-2.4, 0, -25.5), PI, relax, false)
	b.wall_face(walls, "RelaxSouthSkinE", 1.2, Lib.RELAX_H, Vector3(2.4, 0, -25.5), PI, relax, false)
	b.box(walls, "RelaxSouthLintel", Vector3(3.6, 0.55, 0.05), Vector3(0, 3.075, -25.655), b.mats["plaster_emerald"])
	b.box(walls, "RelaxSouthLintelTrim", Vector3(3.6, 0.03, 0.05), Vector3(0, 2.82, -25.68), b.mats["brass"])
	b.wall_face(walls, "HallWest", 24.5, Lib.HALL_H, Vector3(-7, 0, -13.25), PI * 0.5, hall)
	b.wall_face(walls, "HallEast", 24.5, Lib.HALL_H, Vector3(7, 0, -13.25), -PI * 0.5, hall)

	# ---- Relax room (6 x 5 m)
	b.wall_face(walls, "RelaxWest", 5, Lib.RELAX_H, Vector3(-3, 0, -28), PI * 0.5, relax)
	b.wall_face(walls, "RelaxEast", 5, Lib.RELAX_H, Vector3(3, 0, -28), -PI * 0.5, relax)
	b.wall_face(walls, "RelaxNorthW", 1.9, Lib.RELAX_H, Vector3(-2.05, 0, -30.5), 0, relax)
	b.wall_face(walls, "RelaxNorthE", 1.9, Lib.RELAX_H, Vector3(2.05, 0, -30.5), 0, relax)
	b.box(walls, "RelaxNorthLintel", Vector3(2.2, 0.85, Lib.WALL_T), Vector3(0, 2.925, -30.5), b.mats["plaster_emerald"])

static func _build_ceilings(b, arch: Node3D) -> void:
	var ceil = b.node(arch, "Ceilings")
	# Reception: coffered plaster with brass edging.
	b.box(ceil, "ReceptionSlab", Vector3(6, 0.2, 5), Vector3(0, Lib.RECEPTION_H + 0.1, 14.5), b.mats["plaster_cream"])
	for x in [-2.35, 2.35]:
		b.box(ceil, "ReceptionBeamZ%d" % int(x * 10.0), Vector3(0.22, 0.16, 5), Vector3(x, Lib.RECEPTION_H - 0.08, 14.5), b.mats["wood_dark"])
	for z in [13.0, 16.0]:
		b.box(ceil, "ReceptionBeamX%d" % int(z), Vector3(6, 0.16, 0.22), Vector3(0, Lib.RECEPTION_H - 0.08, z), b.mats["wood_dark"])
	b.box(ceil, "ReceptionCofferInset", Vector3(4.3, 0.02, 2.6), Vector3(0, Lib.RECEPTION_H - 0.005, 14.5), b.mats["plaster"])
	b.box(ceil, "ReceptionCofferBrass", Vector3(4.44, 0.018, 0.025), Vector3(0, Lib.RECEPTION_H - 0.016, 13.21), b.mats["brass"])
	b.box(ceil, "ReceptionCofferBrass2", Vector3(4.44, 0.018, 0.025), Vector3(0, Lib.RECEPTION_H - 0.016, 15.79), b.mats["brass"])
	# Corridor: transverse beams and a continuous brass spine.
	b.box(ceil, "CorridorSlab", Vector3(3, 0.2, 8), Vector3(0, Lib.CORRIDOR_H + 0.1, 8), b.mats["plaster_cream"])
	for i in range(6):
		var z = 4.4 + i * 1.35
		b.box(ceil, "CorridorBeam%d" % i, Vector3(3, 0.13, 0.14), Vector3(0, Lib.CORRIDOR_H - 0.065, z), b.mats["wood_dark"])
	b.box(ceil, "CorridorSpine", Vector3(0.035, 0.025, 7.7), Vector3(0, Lib.CORRIDOR_H - 0.02, 8), b.mats["brass"])
	# Shower: slab, ventilation grille and a mosaic ceiling border.
	b.box(ceil, "ShowerSlab", Vector3(4, 0.2, 5), Vector3(0, Lib.SHOWER_H + 0.1, 1.5), b.mats["plaster_cream"])
	b.box(ceil, "ShowerVent", Vector3(0.9, 0.03, 0.55), Vector3(0, Lib.SHOWER_H - 0.015, 1.5), b.mats["brass_dark"])
	for i in range(7):
		b.box(ceil, "ShowerVentBar%d" % i, Vector3(0.86, 0.012, 0.035), Vector3(0, Lib.SHOWER_H - 0.032, 1.28 + i * 0.075), b.mats["slot"])
	# Pool hall: 5.8 m coffered ceiling with a glazed laylight over the water.
	b.box(ceil, "HallSlabW", Vector3(5, 0.2, 24.5), Vector3(-4.5, Lib.HALL_H + 0.1, -13.25), b.mats["plaster_cream"])
	b.box(ceil, "HallSlabE", Vector3(5, 0.2, 24.5), Vector3(4.5, Lib.HALL_H + 0.1, -13.25), b.mats["plaster_cream"])
	b.box(ceil, "HallSlabS", Vector3(4, 0.2, 4.0), Vector3(0, Lib.HALL_H + 0.1, -3.0), b.mats["plaster_cream"])
	b.box(ceil, "HallSlabN", Vector3(4, 0.2, 4.5), Vector3(0, Lib.HALL_H + 0.1, -23.25), b.mats["plaster_cream"])
	for i in range(9):
		var z = -2.5 - i * 2.8
		b.box(ceil, "HallBeam%d" % i, Vector3(14, 0.35, 0.30), Vector3(0, Lib.HALL_H - 0.175, z), b.mats["wood_dark"])
	for x in [-2.1, 2.1]:
		b.box(ceil, "HallLongBeam%d" % int(x * 10.0), Vector3(0.26, 0.32, 24.5), Vector3(x, Lib.HALL_H - 0.16, -13.25), b.mats["wood_dark"])
	for x in [-5.6, 5.6]:
		b.box(ceil, "HallCofferBeam%d" % int(x * 10.0), Vector3(0.22, 0.26, 24.5), Vector3(x, Lib.HALL_H - 0.13, -13.25), b.mats["wood_dark"])
	# Laylight glass and brass ribs.
	b.box(ceil, "Laylight", Vector3(4.0, 0.03, 15.5), Vector3(0, Lib.HALL_H + 0.015, -13.25), b.mats["emission_sky"])
	for i in range(8):
		var z = -5.8 - i * 1.9
		b.box(ceil, "LaylightRib%d" % i, Vector3(4.1, 0.07, 0.055), Vector3(0, Lib.HALL_H - 0.035, z), b.mats["brass_dark"])
	for x in [-2.02, 2.02]:
		b.box(ceil, "LaylightFrame%d" % int(x * 10.0), Vector3(0.10, 0.09, 15.6), Vector3(x, Lib.HALL_H - 0.045, -13.25), b.mats["brass"])
	# Cove strips wash the coffer panels.
	for x in [-6.55, 6.55]:
		b.box(ceil, "HallCove%d" % int(x * 10.0), Vector3(0.09, 0.05, 23.0), Vector3(x, Lib.HALL_H - 0.36, -13.25), b.mats["emission_cove"])
	for z in [-24.7, -1.8]:
		b.box(ceil, "HallCoveZ%d" % int(z), Vector3(12.0, 0.05, 0.09), Vector3(0, Lib.HALL_H - 0.36, z), b.mats["emission_cove"])
	# Relax: intimate coffer with a pendant rose.
	b.box(ceil, "RelaxSlab", Vector3(6, 0.2, 5), Vector3(0, Lib.RELAX_H + 0.1, -28), b.mats["plaster_cream"])
	for x in [-1.6, 1.6]:
		b.box(ceil, "RelaxBeamZ%d" % int(x * 10.0), Vector3(0.18, 0.12, 5), Vector3(x, Lib.RELAX_H - 0.06, -28), b.mats["wood_dark"])
	b.box(ceil, "RelaxCoffer", Vector3(2.7, 0.02, 3.4), Vector3(0, Lib.RELAX_H - 0.006, -28), b.mats["plaster"])
	b.box(ceil, "RelaxCofferRing", Vector3(2.85, 0.018, 0.03), Vector3(0, Lib.RELAX_H - 0.014, -29.68), b.mats["brass"])
	b.box(ceil, "RelaxCofferRing2", Vector3(2.85, 0.018, 0.03), Vector3(0, Lib.RELAX_H - 0.014, -26.32), b.mats["brass"])
