extends SceneTree
## Optional rendered review of the authored pool scene; never runs in CI.
## Run with: Godot --path . --script res://tools/capture_midnight_pool.gd
## Output lives under Godot user data, not in the repository.

const OUT := "user://midnight_pool_review"
const EmptyBasin = preload("res://gameplay/midnight_pool/empty_basin_anomaly.gd")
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
	call_deferred("_run")


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Midnight Pool capture needs a real renderer, not --headless.")
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT)) != OK:
		push_error("Could not create screenshot directory: " + OUT)
		quit(1)
		return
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
	var handler := EmptyBasin.new()
	for shot in SHOTS:
		if shot["name"] == "10_basin_anomaly":
			handler.apply(room, {})
		else:
			handler.revert(room, {})
		camera.position = shot["pos"]
		camera.rotation_degrees = Vector3(shot["pitch"], shot["yaw"], 0.0)
		for i in range(24):
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image == null or image.is_empty():
			push_error("No rendered image for " + str(shot["name"]))
			quit(1)
			return
		var path := OUT.path_join(str(shot["name"]) + ".png")
		var result := image.save_png(path)
		if result != OK:
			push_error("Screenshot save failed: " + path + " (" + str(result) + ")")
			quit(1)
			return
		print("CAPTURE %s -> %s" % [shot["name"], ProjectSettings.globalize_path(path)])
	room.queue_free()
	camera.queue_free()
	await process_frame
	quit()
