extends SceneTree
## One-shot generator for gameplay/midnight_pool/room.tscn.

const Lib = preload("res://tools/pool_build/pool_build_lib.gd")
const Arch = preload("res://tools/pool_build/pool_build_arch.gd")
const Pool = preload("res://tools/pool_build/pool_build_pool.gd")
const Doors = preload("res://tools/pool_build/pool_build_doors.gd")
const Interior = preload("res://tools/pool_build/pool_build_interior.gd")
const Lighting = preload("res://tools/pool_build/pool_build_lighting.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("BUILD stage 0: materials")
	var root := Node3D.new()
	root.name = "Room"
	var b = Lib.new(root)
	print("BUILD stage 1: shell")
	Arch.build_shell(b, root)
	print("BUILD stage 2: pool")
	Pool.build_pool(b, root)
	print("BUILD stage 3: columns")
	Pool.build_columns(b, root)
	print("BUILD stage 4: focal")
	Pool.build_focal(b, root)
	print("BUILD stage 5: doors")
	Doors.build_doors(b, root)
	print("BUILD stage 6: interior")
	Interior.build_interior(b, root)
	print("BUILD stage 7: lighting")
	Lighting.build_lighting(b, root)
	print("BUILD stage 8: marker")
	var marker := Marker3D.new()
	marker.name = "SpawnPoint"
	marker.position = Vector3(0, 0, 15.55)
	root.add_child(marker)
	marker.owner = root
	var packed := PackedScene.new()
	print("BUILD stage 9: pack")
	var err := packed.pack(root)
	print("BUILD stage 10: packed")
	if err != OK:
		push_error("PACK FAILED %d" % err)
		quit(1)
		return
	err = ResourceSaver.save(packed, "res://gameplay/midnight_pool/room.tscn")
	print("BUILD stage 11: saved")
	if err != OK:
		push_error("SAVE FAILED %d" % err)
		quit(1)
		return
	print("ROOM BUILD OK nodes=", _count(root))
	root.free()
	quit()

func _count(n: Node) -> int:
	var total := 1
	for c in n.get_children():
		total += _count(c)
	return total
