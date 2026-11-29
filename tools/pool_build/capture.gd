extends SceneTree
## Temporary Forward+ capture harness for the Midnight Pool rebuild.
## Run with: Godot --path . --script res://tools/pool_build/capture.gd
## Writes review images outside the project; deleted after the rebuild.

const OUT := "C:/Users/timos/AppData/Local/Temp/opencode/pool_shots"
const SHOTS := [
	{"name": "01_reception", "pos": Vector3(-1.4, 1.65, 16.7), "yaw": -58.0, "pitch": -4.0},
	{"name": "02_reception_to_corridor", "pos": Vector3(0, 1.65, 16.9), "yaw": 0.0, "pitch": -1.0},
	{"name": "03_corridor", "pos": Vector3(0, 1.65, 9.6), "yaw": 0.0, "pitch": 0.0},
	{"name": "04_shower", "pos": Vector3(0, 1.65, 2.6), "yaw": 0.0, "pitch": 0.0},
	{"name": "05_pool_entry", "pos": Vector3(0, 1.65, -2.0), "yaw": 0.0, "pitch": -4.0},
	{"name": "06_pool_west", "pos": Vector3(-4.6, 1.65, -5.0), "yaw": -39.0, "pitch": -6.0},
	{"name": "07_pool_north_return", "pos": Vector3(0, 1.65, -23.2), "yaw": 180.0, "pitch": -3.0},
	{"name": "08_relax", "pos": Vector3(0, 1.65, -26.6), "yaw": 0.0, "pitch": -2.0},
	{"name": "09_pool_water_detail", "pos": Vector3(-2.0, 1.55, -6.0), "yaw": -25.0, "pitch": -18.0},
	{"name": "10_basin_anomaly", "pos": Vector3(0, 1.65, -3.9), "yaw": 0.0, "pitch": -22.0},
]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var window := root
	window.size = Vector2i(1600, 900)
	var packed: PackedScene = load("res://gameplay/midnight_pool/room.tscn")
	var room: Node3D = packed.instantiate()
	root.add_child(room)
	var camera := Camera3D.new()
	camera.fov = 68.0
	camera.near = 0.05
	camera.far = 120.0
	camera.current = true
	root.add_child(camera)
	var water := room.get_node_or_null("PoolWater") as MeshInstance3D
	for shot in SHOTS:
		var anomaly: bool = shot["name"] == "10_basin_anomaly"
		if water != null:
			if anomaly:
				water.position.y = -1.2
				water.scale.y = 0.05
			else:
				water.position.y = 0.0
				water.scale.y = 1.0
		camera.position = shot["pos"]
		camera.rotation_degrees = Vector3(shot["pitch"], shot["yaw"], 0.0)
		for i in range(24):
			await process_frame
		var image := root.get_texture().get_image()
		var path := OUT.path_join(shot["name"] + ".png")
		var result := image.save_png(path)
		print("CAPTURE %s -> %s (%s)" % [shot["name"], path, result])
	quit()
