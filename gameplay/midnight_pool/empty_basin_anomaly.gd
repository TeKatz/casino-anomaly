extends RefCounted
## Anomaly handler for "The Empty Basin" (Midnight Pool).
## Lowers the pool water level dramatically and carries the waterline band
## down with the surface so the exposed basin stays credible.

const LEVEL := -1.2

func can_apply(room: Node3D, entry: Dictionary) -> bool:
	return room != null and room.has_node("PoolWater")

func apply(room: Node3D, entry: Dictionary) -> void:
	var water := room.get_node_or_null("PoolWater") as MeshInstance3D
	if water != null:
		water.position.y = LEVEL
		water.scale.y = 0.05
	var waterline := room.get_node_or_null("Pool/Waterline") as Node3D
	if waterline != null:
		waterline.position.y = LEVEL

func revert(room: Node3D, entry: Dictionary) -> void:
	var water := room.get_node_or_null("PoolWater") as MeshInstance3D
	if water != null:
		water.position.y = 0.0
		water.scale.y = 1.0
	var waterline := room.get_node_or_null("Pool/Waterline") as Node3D
	if waterline != null:
		waterline.position.y = 0.0
