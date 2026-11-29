extends RefCounted
## Shared construction library for the Midnight Pool rebuild.
## The room is generated once into a static .tscn so artists can still edit it.

const RECEPTION_HALF := 3.0
const RECEPTION_Z0 := 12.0
const RECEPTION_Z1 := 17.0
const RECEPTION_H := 3.5
const CORRIDOR_HALF := 1.5
const CORRIDOR_Z0 := 4.0
const CORRIDOR_Z1 := 12.0
const CORRIDOR_H := 3.0
const SHOWER_HALF := 2.0
const SHOWER_Z0 := -1.0
const SHOWER_Z1 := 4.0
const SHOWER_H := 3.25
const HALL_HALF := 7.0
const HALL_Z0 := -25.5
const HALL_Z1 := -1.0
const HALL_H := 5.8
const RELAX_HALF := 3.0
const RELAX_Z0 := -30.5
const RELAX_Z1 := -25.5
const RELAX_H := 3.35
const POOL_HALF := 3.0
const POOL_Z0 := -20.0
const POOL_Z1 := -5.0
const POOL_DEPTH := 1.8
const WALL_T := 0.3

var root: Node3D
var mats: Dictionary = {}
var _mesh_cache: Dictionary = {}

func _init(p_root: Node3D) -> void:
	root = p_root
	_build_materials()

func _build_materials() -> void:
	var trav := {
		"albedo": "res://assets/travertine005/Travertine005_4K-JPG_Color.jpg",
		"normal": "res://assets/travertine005/Travertine005_4K-JPG_NormalGL.jpg",
		"rough": "res://assets/travertine005/Travertine005_4K-JPG_Roughness.jpg"
	}
	var plaster := {
		"albedo": "res://assets/plaster002/Plaster002_4K-JPG_Color.jpg",
		"normal": "res://assets/plaster002/Plaster002_4K-JPG_NormalGL.jpg",
		"rough": "res://assets/plaster002/Plaster002_4K-JPG_Roughness.jpg"
	}
	var stone := {
		"albedo": "res://assets/stone_wall_03/stone_wall_03_diff_4k.jpg",
		"normal": "res://assets/stone_wall_03/stone_wall_03_nor_gl_4k.jpg",
		"rough": "res://assets/stone_wall_03/stone_wall_03_arm_4k.jpg"
	}
	var veneer := {
		"albedo": "res://assets/smoke_speckled_veneer/smoke_speckled_veneer_diff_2k.jpg",
		"normal": "res://assets/smoke_speckled_veneer/smoke_speckled_veneer_nor_gl_2k.jpg",
		"rough": "res://assets/smoke_speckled_veneer/smoke_speckled_veneer_rough_2k.jpg"
	}
	var parquet := {
		"albedo": "res://assets/herringbone_parquet/herringbone_parquet_diff_2k.jpg",
		"normal": "res://assets/herringbone_parquet/herringbone_parquet_nor_gl_2k.jpg",
		"rough": "res://assets/herringbone_parquet/herringbone_parquet_rough_2k.jpg"
	}
	var fabric := {
		"albedo": "res://assets/fabric037/Fabric037_2K-JPG_Color.jpg",
		"normal": "res://assets/fabric037/Fabric037_2K-JPG_NormalGL.jpg",
		"rough": "res://assets/fabric037/Fabric037_2K-JPG_Roughness.jpg"
	}
	var jacquard := {
		"albedo": "res://assets/quatrefoil_jacquard_fabric/quatrefoil_jacquard_fabric_diff_2k.jpg",
		"normal": "res://assets/quatrefoil_jacquard_fabric/quatrefoil_jacquard_fabric_nor_gl_2k.jpg",
		"rough": "res://assets/quatrefoil_jacquard_fabric/quatrefoil_jacquard_fabric_rough_2k.jpg"
	}
	_std("travertine", trav, Color(0.90, 0.84, 0.73), 0.42, 0.0, 0.30, 0.55)
	_std("travertine_dark", trav, Color(0.44, 0.39, 0.32), 0.52, 0.0, 0.36, 0.75)
	_std("travertine_light", trav, Color(0.98, 0.94, 0.84), 0.30, 0.0, 0.42, 0.35)
	_std("plaster", plaster, Color(0.60, 0.54, 0.45), 0.86, 0.0, 0.32, 0.55)
	_std("plaster_petrol", plaster, Color(0.105, 0.22, 0.23), 0.82, 0.0, 0.32, 0.5)
	_std("plaster_emerald", plaster, Color(0.075, 0.23, 0.17), 0.84, 0.0, 0.32, 0.5)
	_std("plaster_cream", plaster, Color(0.82, 0.75, 0.62), 0.80, 0.0, 0.30, 0.45)
	_std("stone_dark", stone, Color(0.18, 0.21, 0.20), 0.55, 0.0, 0.42, 0.7)
	_std("stone_green", stone, Color(0.10, 0.25, 0.21), 0.32, 0.02, 0.55, 0.55)
	_std("wood_dark", veneer, Color(0.24, 0.145, 0.09), 0.40, 0.0, 0.62, 0.65)
	_std("wood_walnut", veneer, Color(0.43, 0.27, 0.16), 0.38, 0.0, 0.55, 0.6)
	_std("wood_teak", parquet, Color(0.50, 0.35, 0.21), 0.55, 0.0, 0.85, 0.7)
	_std("parquet", parquet, Color(0.46, 0.30, 0.19), 0.48, 0.0, 0.55, 0.6)
	_std("fabric_teal", fabric, Color(0.11, 0.30, 0.29), 0.92, 0.0, 0.70, 0.5)
	_std("fabric_cream", jacquard, Color(0.62, 0.56, 0.45), 0.90, 0.0, 0.60, 0.5)
	_std("fabric_red", fabric, Color(0.38, 0.085, 0.065), 0.92, 0.0, 0.70, 0.5)
	_std("runner", jacquard, Color(0.30, 0.19, 0.12), 0.95, 0.0, 0.65, 0.45)
	_std("rug_teal", jacquard, Color(0.18, 0.33, 0.30), 0.96, 0.0, 0.55, 0.45)
	_std("brass", {}, Color(0.78, 0.58, 0.28), 0.22, 0.92)
	_std("brass_dark", {}, Color(0.36, 0.25, 0.12), 0.34, 0.86)
	_std("brass_aged", {}, Color(0.55, 0.42, 0.22), 0.42, 0.80)
	_std("black_metal", {}, Color(0.035, 0.038, 0.035), 0.38, 0.55)
	_std("ivory", {}, Color(0.88, 0.83, 0.70), 0.38, 0.0)
	_std("charcoal", {}, Color(0.05, 0.055, 0.055), 0.65, 0.0)
	_std("slot", {}, Color(0.008, 0.012, 0.014), 0.85, 0.0)
	_std("glass", {}, Color(0.20, 0.34, 0.34, 0.14), 0.05, 0.10)
	var glass: StandardMaterial3D = mats["glass"]
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.roughness = 0.04
	glass.metallic_specular = 0.65
	_std("mirror", {}, Color(0.30, 0.38, 0.38), 0.10, 0.80)
	var mirror: StandardMaterial3D = mats["mirror"]
	mirror.metallic_specular = 1.0
	mirror.emission_enabled = true
	mirror.emission = Color(0.035, 0.055, 0.055)
	mirror.emission_energy_multiplier = 0.7
	_std("emission_warm", {}, Color(0.95, 0.78, 0.52), 0.35, 0.0)
	var ew: StandardMaterial3D = mats["emission_warm"]
	ew.emission_enabled = true
	ew.emission = Color(1.0, 0.72, 0.40)
	ew.emission_energy_multiplier = 2.4
	_std("emission_cove", {}, Color(0.72, 0.54, 0.32), 0.45, 0.0)
	var ecove: StandardMaterial3D = mats["emission_cove"]
	ecove.emission_enabled = true
	ecove.emission = Color(1.0, 0.70, 0.38)
	ecove.emission_energy_multiplier = 1.15
	_std("emission_cool", {}, Color(0.38, 0.78, 0.80), 0.30, 0.0)
	var ec: StandardMaterial3D = mats["emission_cool"]
	ec.emission_enabled = true
	ec.emission = Color(0.32, 0.78, 0.80)
	ec.emission_energy_multiplier = 1.7
	_std("emission_sky", {}, Color(0.08, 0.16, 0.27), 0.55, 0.0)
	var es: StandardMaterial3D = mats["emission_sky"]
	es.emission_enabled = true
	es.emission = Color(0.13, 0.27, 0.44)
	es.emission_energy_multiplier = 0.9
	_std("towel", {}, Color(0.84, 0.80, 0.70), 0.95, 0.0)
	_std("tile_teal", {}, Color(0.10, 0.34, 0.34), 0.28, 0.02)
	_std("plant_leaf", {}, Color(0.10, 0.28, 0.12), 0.72, 0.0)
	_std("soil", {}, Color(0.08, 0.055, 0.035), 0.95, 0.0)

	# Custom pool mosaic and water.
	var tile := ShaderMaterial.new()
	tile.shader = load("res://gameplay/midnight_pool/mosaic_tile.gdshader")
	tile.set_shader_parameter("tile_color", Color(0.055, 0.31, 0.32))
	tile.set_shader_parameter("tile_color_b", Color(0.030, 0.19, 0.22))
	tile.set_shader_parameter("grout_color", Color(0.42, 0.41, 0.35))
	tile.set_shader_parameter("tile_size", Vector2(0.115, 0.115))
	tile.set_shader_parameter("grout_width", 0.008)
	tile.set_shader_parameter("roughness_value", 0.30)
	mats["tile"] = tile

	var tile_light := ShaderMaterial.new()
	tile_light.shader = tile.shader
	tile_light.set_shader_parameter("tile_color", Color(0.19, 0.45, 0.44))
	tile_light.set_shader_parameter("tile_color_b", Color(0.12, 0.32, 0.33))
	tile_light.set_shader_parameter("grout_color", Color(0.55, 0.53, 0.45))
	tile_light.set_shader_parameter("tile_size", Vector2(0.10, 0.10))
	tile_light.set_shader_parameter("grout_width", 0.007)
	tile_light.set_shader_parameter("roughness_value", 0.28)
	mats["tile_light"] = tile_light

	var water := ShaderMaterial.new()
	water.shader = load("res://gameplay/midnight_pool/water.gdshader")
	water.set_shader_parameter("ripple_a", load("res://assets/travertine005/Travertine005_4K-JPG_NormalGL.jpg"))
	water.set_shader_parameter("ripple_b", load("res://assets/plaster002/Plaster002_4K-JPG_NormalGL.jpg"))
	water.set_shader_parameter("pool_center", Vector2(0.0, -12.5))
	water.set_shader_parameter("pool_size", Vector2(6.0, 15.0))
	water.set_shader_parameter("water_depth", 1.8)
	water.set_shader_parameter("shallow_color", Color(0.10, 0.48, 0.50))
	water.set_shader_parameter("deep_color", Color(0.012, 0.14, 0.20))
	water.set_shader_parameter("glint_color", Color(0.68, 0.94, 0.92))
	water.set_shader_parameter("edge_foam_color", Color(0.72, 0.84, 0.78))
	water.set_shader_parameter("surface_alpha", 0.46)
	water.set_shader_parameter("refraction_strength", 0.0075)
	mats["water"] = water

func _std(name: String, tex: Dictionary, color: Color, rough: float, metal: float, tri: float = 0.4, nscale: float = 0.5) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	if tex.has("albedo"):
		m.albedo_texture = load(tex["albedo"])
	if tex.has("normal"):
		m.normal_enabled = true
		m.normal_texture = load(tex["normal"])
		m.normal_scale = nscale
	if tex.has("rough"):
		m.roughness_texture = load(tex["rough"])
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = rough
	m.metallic = metal
	if tri > 0.0:
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(tri, tri, tri)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mats[name] = m

func box(parent: Node, name: String, size: Vector3, pos: Vector3, material: Material, collide := false, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "Mesh" if collide else name
	mi.mesh = _box_mesh(size)
	mi.material_override = material
	if collide:
		var body := StaticBody3D.new()
		body.name = name
		body.position = pos
		body.rotation = rot
		parent.add_child(body)
		body.owner = root
		body.add_child(mi)
		mi.owner = root
		var shape := CollisionShape3D.new()
		shape.name = "CollisionShape3D"
		var bs := BoxShape3D.new()
		bs.size = size
		shape.shape = bs
		body.add_child(shape)
		shape.owner = root
		return mi
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	mi.owner = root
	return mi

func cyl(parent: Node, name: String, top: float, bottom: float, height: float, pos: Vector3, material: Material, segments := 24, collide := false, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "Mesh" if collide else name
	mi.mesh = _cyl_mesh(top, bottom, height, segments)
	mi.material_override = material
	if collide:
		var body := StaticBody3D.new()
		body.name = name
		body.position = pos
		body.rotation = rot
		parent.add_child(body)
		body.owner = root
		body.add_child(mi)
		mi.owner = root
		var shape := CollisionShape3D.new()
		shape.name = "CollisionShape3D"
		var cs := CylinderShape3D.new()
		cs.radius = maxf(top, bottom)
		cs.height = height
		shape.shape = cs
		body.add_child(shape)
		shape.owner = root
		return mi
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	mi.owner = root
	return mi

func sphere(parent: Node, name: String, radius: float, pos: Vector3, material: Material, segments := 20) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = segments
	sm.rings = maxi(6, segments / 2)
	mi.mesh = sm
	mi.material_override = material
	mi.position = pos
	parent.add_child(mi)
	mi.owner = root
	return mi

func torus(parent: Node, name: String, outer: float, inner: float, pos: Vector3, material: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name
	var tm := TorusMesh.new()
	tm.outer_radius = outer
	tm.inner_radius = inner
	tm.rings = 32
	tm.ring_segments = 12
	mi.mesh = tm
	mi.material_override = material
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	mi.owner = root
	return mi

func solid(parent: Node, name: String, size: Vector3, pos: Vector3, rot := Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = name
	body.position = pos
	body.rotation = rot
	parent.add_child(body)
	body.owner = root
	var shape := CollisionShape3D.new()
	shape.name = "CollisionShape3D"
	var bs := BoxShape3D.new()
	bs.size = size
	shape.shape = bs
	body.add_child(shape)
	shape.owner = root
	return body

func node(parent: Node, name: String, pos := Vector3.ZERO, rot := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.name = name
	n.position = pos
	n.rotation = rot
	parent.add_child(n)
	n.owner = root
	return n

func label(parent: Node, name: String, text: String, pos: Vector3, font_size: int, color: Color, pixel := 0.004, outline := 5, rot := Vector3.ZERO, shaded := false) -> Label3D:
	var l := Label3D.new()
	l.name = name
	l.text = text
	l.font_size = font_size
	l.pixel_size = pixel
	l.modulate = color
	l.outline_size = outline
	l.outline_modulate = Color(0.02, 0.015, 0.01, 0.95)
	l.position = pos
	l.rotation = rot
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.shaded = shaded
	l.double_sided = false
	parent.add_child(l)
	l.owner = root
	return l

func omni(parent: Node, name: String, pos: Vector3, color: Color, energy: float, range_m: float, shadow := false, attenuation := 1.15) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = name
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = range_m
	light.omni_attenuation = attenuation
	light.shadow_enabled = shadow
	light.distance_fade_enabled = true
	light.distance_fade_begin = 28.0
	light.distance_fade_length = 8.0
	parent.add_child(light)
	light.owner = root
	return light

func spot(parent: Node, name: String, pos: Vector3, color: Color, energy: float, range_m: float, angle: float, shadow := false, rot := Vector3(-PI / 2.0, 0, 0)) -> SpotLight3D:
	var light := SpotLight3D.new()
	light.name = name
	light.position = pos
	light.rotation = rot
	light.light_color = color
	light.light_energy = energy
	light.spot_range = range_m
	light.spot_angle = angle
	light.spot_attenuation = 1.1
	light.shadow_enabled = shadow
	light.distance_fade_enabled = true
	light.distance_fade_begin = 28.0
	light.distance_fade_length = 8.0
	parent.add_child(light)
	light.owner = root
	return light

func model(parent: Node, name: String, path: String, pos: Vector3, scale_v := Vector3.ONE, rot := Vector3.ZERO) -> Node3D:
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("Missing model " + path)
		return null
	var inst := packed.instantiate() as Node3D
	inst.name = name
	inst.position = pos
	inst.scale = scale_v
	inst.rotation = rot
	parent.add_child(inst)
	inst.owner = root
	return inst

func _box_mesh(size: Vector3) -> BoxMesh:
	var key := "b|%s" % size
	if not _mesh_cache.has(key):
		var m := BoxMesh.new()
		m.size = size
		_mesh_cache[key] = m
	return _mesh_cache[key]

func _cyl_mesh(top: float, bottom: float, height: float, segments: int) -> CylinderMesh:
	var key := "c|%.3f|%.3f|%.3f|%d" % [top, bottom, height, segments]
	if not _mesh_cache.has(key):
		var m := CylinderMesh.new()
		m.top_radius = top
		m.bottom_radius = bottom
		m.height = height
		m.radial_segments = segments
		m.rings = 1
		_mesh_cache[key] = m
	return _mesh_cache[key]

# ---------------------------------------------------------------- wall face
# Builds one decorated face of a wall in local space. Local +Z is the room
# side. core=false adds only the applied decoration, for shared walls.
func wall_face(parent: Node, name: String, width: float, height: float, pos: Vector3, yaw: float, style: Dictionary, core := true) -> Node3D:
	var w := node(parent, name, pos, Vector3(0, yaw, 0))
	var upper: Material = style.get("upper", mats["plaster_petrol"])
	var lower: Material = style.get("lower", mats["wood_dark"])
	var trim: Material = style.get("trim", mats["brass"])
	var base_mat: Material = style.get("base", mats["stone_dark"])
	var panel_mat: Material = style.get("panel", mats["fabric_teal"])
	if core:
		box(w, "Core", Vector3(width, height, WALL_T), Vector3(0, height * 0.5, 0), upper)
		solid(w, "CoreCollision", Vector3(width, height, WALL_T), Vector3(0, height * 0.5, 0))
	# Baseboard
	box(w, "Baseboard", Vector3(width, 0.16, 0.055), Vector3(0, 0.08, WALL_T * 0.5 + 0.027), base_mat)
	box(w, "BaseboardCap", Vector3(width, 0.025, 0.075), Vector3(0, 0.172, WALL_T * 0.5 + 0.037), trim)
	# Wainscot
	var wain_h: float = style.get("wainscot_h", 1.02)
	box(w, "Wainscot", Vector3(width, wain_h, 0.04), Vector3(0, 0.17 + wain_h * 0.5, WALL_T * 0.5 + 0.02), lower)
	box(w, "WainscotRail", Vector3(width, 0.035, 0.075), Vector3(0, 0.17 + wain_h + 0.017, WALL_T * 0.5 + 0.037), trim)
	box(w, "WainscotShadow", Vector3(width, 0.018, 0.058), Vector3(0, 0.17 + wain_h - 0.01, WALL_T * 0.5 + 0.029), mats["charcoal"])
	var stile_step: float = style.get("stile_step", 0.92)
	var stiles := maxi(1, int(round(width / stile_step)))
	var stile_gap := width / float(stiles)
	for i in range(stiles):
		var sx := -width * 0.5 + stile_gap * (i + 0.5)
		box(w, "Stile%d" % i, Vector3(0.032, wain_h, 0.055), Vector3(sx, 0.17 + wain_h * 0.5, WALL_T * 0.5 + 0.027), trim)
	# Pilasters and framed upper panels.
	var spacing: float = style.get("pilaster_step", 3.0)
	var bays := maxi(1, int(round(width / spacing)))
	var bay_w := width / float(bays)
	for i in range(bays + 1):
		var px := -width * 0.5 + bay_w * i
		if i == 0 or i == bays:
			px = clampf(px, -width * 0.5 + 0.12, width * 0.5 - 0.12)
		box(w, "Pilaster%d" % i, Vector3(0.26, height - 0.34, 0.075), Vector3(px, (height - 0.34) * 0.5 + 0.17, WALL_T * 0.5 + 0.037), lower)
		box(w, "PilasterBase%d" % i, Vector3(0.34, 0.10, 0.10), Vector3(px, 0.22, WALL_T * 0.5 + 0.05), trim)
		box(w, "PilasterCap%d" % i, Vector3(0.34, 0.07, 0.10), Vector3(px, height - 0.24, WALL_T * 0.5 + 0.05), trim)
		box(w, "PilasterShaft%d" % i, Vector3(0.045, height - 0.65, 0.085), Vector3(px, (height - 0.65) * 0.5 + 0.34, WALL_T * 0.5 + 0.043), trim)
	if style.get("panels", true) and height > 2.4:
		var top := height - 0.62
		var bottom := maxf(1.45, 0.17 + wain_h + 0.22)
		var panel_h := top - bottom
		if panel_h > 0.35:
			for i in range(bays):
				var cx := -width * 0.5 + bay_w * (i + 0.5)
				var pw := bay_w - 0.62
				if pw < 0.5:
					continue
				box(w, "PanelInset%d" % i, Vector3(pw, panel_h, 0.022), Vector3(cx, bottom + panel_h * 0.5, WALL_T * 0.5 + 0.011), panel_mat)
				box(w, "PanelTop%d" % i, Vector3(pw + 0.09, 0.035, 0.045), Vector3(cx, top + 0.018, WALL_T * 0.5 + 0.022), trim)
				box(w, "PanelBottom%d" % i, Vector3(pw + 0.09, 0.035, 0.045), Vector3(cx, bottom - 0.018, WALL_T * 0.5 + 0.022), trim)
				box(w, "PanelLeft%d" % i, Vector3(0.035, panel_h, 0.045), Vector3(cx - pw * 0.5 - 0.028, bottom + panel_h * 0.5, WALL_T * 0.5 + 0.022), trim)
				box(w, "PanelRight%d" % i, Vector3(0.035, panel_h, 0.045), Vector3(cx + pw * 0.5 + 0.028, bottom + panel_h * 0.5, WALL_T * 0.5 + 0.022), trim)
	# Cornice
	box(w, "CorniceLower", Vector3(width, 0.14, 0.10), Vector3(0, height - 0.16, WALL_T * 0.5 + 0.05), style.get("cornice", mats["plaster_cream"]))
	box(w, "CorniceUpper", Vector3(width, 0.09, 0.16), Vector3(0, height - 0.045, WALL_T * 0.5 + 0.08), style.get("cornice", mats["plaster_cream"]))
	box(w, "CorniceBrass", Vector3(width, 0.022, 0.17), Vector3(0, height - 0.105, WALL_T * 0.5 + 0.085), trim)
	return w
