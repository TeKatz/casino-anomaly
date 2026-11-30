@tool
extends Node3D
## Fit imported meshes to the authored mount using real local bounds.
@export var wall_mount := true
@export var fit_size := Vector3(0.9, 0.7, 0.10)

func _ready() -> void:
    var model := get_node_or_null("Model") as Node3D
    if model == null:
        return
    model.position = Vector3.ZERO
    model.scale = Vector3.ONE
    var bounds := AABB()
    var found := false
    for candidate in model.find_children("*", "MeshInstance3D", true, false):
        var mesh := candidate as MeshInstance3D
        if mesh.mesh == null:
            continue
        var local_bounds: AABB = (global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
        bounds = bounds.merge(local_bounds) if found else local_bounds
        found = true
    if not found or bounds.size.x <= 0.0001 or bounds.size.y <= 0.0001 or bounds.size.z <= 0.0001:
        return
    var ratio := minf(fit_size.x / bounds.size.x, minf(fit_size.y / bounds.size.y, fit_size.z / bounds.size.z))
    model.scale = Vector3.ONE * ratio
    var center := bounds.get_center() * ratio
    if wall_mount:
        model.position = Vector3(-center.x, -center.y, -bounds.position.z * ratio)
    else:
        model.position = Vector3(-center.x, -bounds.position.y * ratio, -center.z)
