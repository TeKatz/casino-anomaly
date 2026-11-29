extends RefCounted
## Lighting and visible fixtures. Every light source is physically motivated:
## chandeliers, sconces, downlights, coves, column uplights and underwater niches.

static func build_lighting(b, root: Node3D) -> void:
	_environment(b, root)
	var lights = b.node(root, "Lighting")
	var fixtures = b.node(root, "Fixtures")
	_reception(b, lights, fixtures)
	_corridor(b, lights, fixtures)
	_showers(b, lights, fixtures)
	_hall(b, lights, fixtures)
	_relax(b, lights, fixtures)

static func _environment(b, root: Node3D) -> void:
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.008, 0.016, 0.024)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.26, 0.36, 0.44)
	env.ambient_light_energy = 0.30
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.12
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	env.ssao_radius = 1.1
	env.ssao_intensity = 2.2
	env.ssao_power = 1.6
	env.ssao_detail = 0.6
	env.glow_enabled = true
	env.glow_intensity = 0.30
	env.glow_bloom = 0.02
	env.glow_hdr_threshold = 1.10
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.fog_enabled = true
	env.fog_light_color = Color(0.035, 0.075, 0.10)
	env.fog_light_energy = 0.45
	env.fog_density = 0.004
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.03
	env.adjustment_saturation = 1.04
	var world = WorldEnvironment.new()
	world.name = "WorldEnvironment"
	world.environment = env
	root.add_child(world)
	world.owner = b.root

static func _reception(b, lights: Node3D, fixtures: Node3D) -> void:
	var zone = b.node(fixtures, "ReceptionFixtures")
	# Chandelier over the arrival table.
	var ch = b.node(zone, "ReceptionChandelier", Vector3(0, 3.06, 14.5))
	b.cyl(ch, "Canopy", 0.20, 0.24, 0.035, Vector3(0, 0.42, 0), b.mats["brass"], 20)
	b.cyl(ch, "Chain", 0.012, 0.012, 0.42, Vector3(0, 0.21, 0), b.mats["brass_dark"], 8)
	b.model(ch, "Chandelier", "res://models/Chandelier_01/Chandelier_01_1k.gltf", Vector3.ZERO, Vector3(0.95, 0.95, 0.95))
	b.omni(lights, "ReceptionChandelierLight", Vector3(0, 2.72, 14.5), Color(1.0, 0.78, 0.48), 3.4, 8.0, false, 1.25)
	# Four recessed downlights around the ceiling coffer.
	for x in [-2.15, 2.15]:
		for z in [13.1, 15.9]:
			_downlight(b, lights, fixtures, "ReceptionDown%d_%d" % [int(x * 10), int(z * 10)], Vector3(x, 3.48, z), Color(1.0, 0.84, 0.62), 2.0, 5.0, false)
	# Sconces on both side walls.
	_sconce(b, lights, fixtures, "ReceptionSconceW1", Vector3(-2.82, 2.48, 13.2), PI * 0.5)
	_sconce(b, lights, fixtures, "ReceptionSconceW2", Vector3(-2.82, 2.48, 15.8), PI * 0.5)
	_sconce(b, lights, fixtures, "ReceptionSconceE1", Vector3(2.82, 2.48, 13.2), -PI * 0.5)
	_sconce(b, lights, fixtures, "ReceptionSconceE2", Vector3(2.82, 2.48, 15.8), -PI * 0.5)
	b.omni(lights, "DeskLampLight", Vector3(2.40, 1.48, 13.62), Color(1.0, 0.72, 0.40), 1.25, 3.4, false, 1.3)
	# Cove wash above the reception cornice.
	b.omni(lights, "ReceptionCove", Vector3(0, 3.30, 14.5), Color(1.0, 0.76, 0.48), 0.85, 4.8, false, 1.4)

static func _corridor(b, lights: Node3D, fixtures: Node3D) -> void:
	for i in range(3):
		var z = 5.1 + i * 2.85
		_downlight(b, lights, fixtures, "CorridorDown%d" % i, Vector3(0, 2.98, z), Color(1.0, 0.82, 0.58), 2.3, 4.8, false)
	_sconce(b, lights, fixtures, "CorridorSconce1", Vector3(1.32, 2.38, 6.0), -PI * 0.5)
	_sconce(b, lights, fixtures, "CorridorSconce2", Vector3(1.32, 2.38, 10.2), -PI * 0.5)
	b.omni(lights, "CorridorCove", Vector3(0, 2.92, 8.0), Color(1.0, 0.74, 0.44), 0.70, 4.0, false, 1.5)
	b.omni(lights, "CorridorFill1", Vector3(0, 2.30, 6.2), Color(1.0, 0.82, 0.60), 0.80, 4.5, false, 1.4)
	b.omni(lights, "CorridorFill2", Vector3(0, 2.30, 9.8), Color(1.0, 0.82, 0.60), 0.80, 4.5, false, 1.4)
	b.omni(lights, "VanityGlow", Vector3(1.12, 1.55, 10.65), Color(1.0, 0.78, 0.52), 0.85, 3.0, false, 1.4)

static func _showers(b, lights: Node3D, fixtures: Node3D) -> void:
	# Cool, bright wet zone with two warm vanity accents.
	for x in [-1.05, 1.05]:
		for z in [0.55, 2.65]:
			_downlight(b, lights, fixtures, "ShowerDown%d_%d" % [int(x * 10), int(z * 10)], Vector3(x, 3.23, z), Color(0.78, 0.91, 0.98), 2.2, 4.4, false)
	_downlight(b, lights, fixtures, "ShowerDrainDown", Vector3(0, 3.23, 1.5), Color(0.80, 0.92, 0.98), 1.7, 3.6, false)
	_sconce(b, lights, fixtures, "ShowerSconceE", Vector3(1.80, 2.24, -0.32), -PI * 0.5)
	_sconce(b, lights, fixtures, "ShowerSconceW", Vector3(-1.80, 2.24, 3.38), PI * 0.5)
	b.omni(lights, "ShowerMirrorGlow", Vector3(1.58, 1.58, -0.32), Color(1.0, 0.82, 0.60), 0.80, 2.6, false, 1.4)

static func _hall(b, lights: Node3D, fixtures: Node3D) -> void:
	var zone = b.node(fixtures, "HallFixtures")
	# Two chandeliers mark the ends of the pool axis.
	for z in [-6.1, -20.9]:
		var ch = b.node(zone, "HallChandelier%d" % int(-z * 10.0), Vector3(0, 5.16, z))
		b.cyl(ch, "Canopy", 0.24, 0.28, 0.04, Vector3(0, 0.62, 0), b.mats["brass"], 20)
		b.cyl(ch, "Chain", 0.014, 0.014, 0.62, Vector3(0, 0.31, 0), b.mats["brass_dark"], 8)
		b.model(ch, "Chandelier", "res://models/Chandelier_01/Chandelier_01_1k.gltf", Vector3.ZERO, Vector3(1.55, 1.55, 1.55))
		b.omni(lights, "HallChandelierLight%d" % int(-z * 10.0), Vector3(0, 4.76, z), Color(1.0, 0.77, 0.47), 4.8, 12.0, false, 1.25)
	# Warm wall sconces at regular bays on both long walls.
	for z in [-4.4, -9.7, -15.2, -20.6]:
		_sconce(b, lights, fixtures, "HallSconceW%d" % int(-z * 10.0), Vector3(-6.82, 2.92, z), PI * 0.5)
		_sconce(b, lights, fixtures, "HallSconceE%d" % int(-z * 10.0), Vector3(6.82, 2.92, z), -PI * 0.5)
	# Broad wall washes lift the panelling and the framed works.
	for side in [-1.0, 1.0]:
		for z in [-8.0, -18.5]:
			b.omni(lights, "HallWallWash%s%d" % ["W" if side < 0 else "E", int(-z * 10.0)], Vector3(side * 6.05, 4.0, z), Color(1.0, 0.78, 0.52), 0.75, 8.5, false, 1.4)
	# Column uplights wash the faceted shafts.
	for side in [-1.0, 1.0]:
		for z in [-7.5, -12.5, -17.5]:
			var pos = Vector3(side * 5.35, 0.22, z + 0.78)
			b.spot(lights, "ColumnUplight%s%d" % ["W" if side < 0 else "E", int(-z * 10.0)], pos, Color(1.0, 0.72, 0.38), 3.2, 6.5, 30.0, false, Vector3(PI * 0.5, 0, 0))
	# Cove warmth at the cornice, opposite the cool laylight.
	for x in [-6.45, 6.45]:
		b.omni(lights, "HallCoveW%d" % int(x * 10.0), Vector3(x, 5.30, -13.25), Color(1.0, 0.70, 0.38), 0.95, 6.5, false, 1.5)
	for z in [-2.4, -24.2]:
		b.omni(lights, "HallCoveZ%d" % int(z), Vector3(0, 5.30, z), Color(1.0, 0.70, 0.38), 0.95, 6.0, false, 1.5)
	# The laylight supplies a cool counter-key over the water.
	for z in [-8.6, -13.25, -17.9]:
		b.omni(lights, "LaylightFill%d" % int(-z * 10.0), Vector3(0, 5.24, z), Color(0.52, 0.76, 0.96), 1.9, 9.0, false, 1.35)
	b.spot(lights, "LaylightPoolKey", Vector3(0, 5.38, -12.5), Color(0.62, 0.82, 0.98), 3.8, 11.0, 52.0, true, Vector3(-PI * 0.5, 0, 0))
	# Underwater niche light: turquoise, low, and fully enclosed in the basin.
	for i in range(6):
		var side = -1.0 if i % 2 == 0 else 1.0
		var z = -8.0 - (i / 2) * 4.0
		b.omni(lights, "UnderwaterLight%d" % i, Vector3(side * 2.65, -0.98, z), Color(0.20, 0.82, 0.84), 2.2, 5.5, false, 1.3)
	# A soft pool-edge wash keeps the coping readable from the walkway.
	for z in [-6.0, -19.0]:
		b.omni(lights, "PoolEdgeWash%d" % int(-z * 10.0), Vector3(0, 0.40, z), Color(0.42, 0.72, 0.82), 0.85, 4.4, false, 1.4)

static func _relax(b, lights: Node3D, fixtures: Node3D) -> void:
	var zone = b.node(fixtures, "RelaxFixtures")
	var pendant = b.node(zone, "RelaxPendant", Vector3(0, 3.30, -28.0))
	b.cyl(pendant, "Canopy", 0.16, 0.20, 0.035, Vector3(0, 0.02, 0), b.mats["brass"], 20)
	b.cyl(pendant, "Stem", 0.012, 0.012, 0.52, Vector3(0, -0.26, 0), b.mats["brass_dark"], 8)
	b.cyl(pendant, "Shade", 0.12, 0.34, 0.30, Vector3(0, -0.67, 0), b.mats["emission_warm"], 24)
	b.cyl(pendant, "ShadeRing", 0.35, 0.35, 0.022, Vector3(0, -0.82, 0), b.mats["brass"], 24)
	b.omni(lights, "RelaxPendantLight", Vector3(0, 2.36, -28.0), Color(1.0, 0.72, 0.42), 3.0, 6.0, true, 1.3)
	_sconce(b, lights, fixtures, "RelaxSconceW", Vector3(-2.82, 2.18, -27.1), PI * 0.5)
	_sconce(b, lights, fixtures, "RelaxSconceE", Vector3(2.82, 2.18, -27.1), -PI * 0.5)
	b.omni(lights, "RelaxFloorLamp", Vector3(-2.42, 1.52, -29.62), Color(1.0, 0.68, 0.38), 2.0, 4.8, false, 1.35)
	b.omni(lights, "RelaxCove", Vector3(0, 3.22, -28.0), Color(1.0, 0.72, 0.42), 0.75, 5.0, false, 1.5)
	# Two small downlights make the decision door and its buttons legible.
	_downlight(b, lights, fixtures, "RelaxDecisionDownW", Vector3(-1.85, 3.18, -29.35), Color(1.0, 0.84, 0.62), 1.8, 4.2, false)
	_downlight(b, lights, fixtures, "RelaxDecisionDownE", Vector3(1.85, 3.18, -29.35), Color(1.0, 0.84, 0.62), 1.8, 4.2, false)

static func _sconce(b, lights: Node3D, fixtures: Node3D, name: String, pos: Vector3, yaw: float) -> void:
	var g = b.node(fixtures, name, pos, Vector3(0, yaw, 0))
	var fixture = b.model(g, "Fixture", "res://models/tutorial_user/wall_light/scene.gltf", Vector3(0, -0.202, 0.004), Vector3(0.00545, 0.00545, 0.00545))
	if fixture == null:
		return
	b.omni(lights, name + "Glow", g.position + Vector3(sin(yaw) * 0.40, 0.025, cos(yaw) * 0.40), Color(1.0, 0.80, 0.52), 1.35, 5.2, false, 1.3)

static func _downlight(b, lights: Node3D, fixtures: Node3D, name: String, pos: Vector3, color: Color, energy: float, range_m: float, shadow: bool) -> void:
	b.cyl(fixtures, name + "Trim", 0.115, 0.115, 0.026, pos, b.mats["brass_dark"], 20)
	b.cyl(fixtures, name + "Lens", 0.082, 0.082, 0.014, pos + Vector3(0, -0.016, 0), b.mats["emission_warm"] if color.r > color.b else b.mats["emission_cool"], 20)
	b.spot(lights, name + "Light", pos + Vector3(0, -0.05, 0), color, energy, range_m, 48.0, shadow, Vector3(-PI * 0.5, 0, 0))
