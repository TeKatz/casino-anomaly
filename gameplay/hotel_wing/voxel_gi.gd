@tool
extends VoxelGI
## Optional editor preview of the same offline resource used by the hotel
## controller. No runtime baking and no preview load on staged rooms.
const BAKE_PATH := "res://lighting/hotel_wing.res"

func _ready() -> void:
    if Engine.is_editor_hint():
        reload_baked_data()

func reload_baked_data() -> bool:
    if not Engine.is_editor_hint() or not ResourceLoader.exists(BAKE_PATH, "VoxelGIData"):
        return false
    var baked := ResourceLoader.load(BAKE_PATH, "VoxelGIData", ResourceLoader.CACHE_MODE_IGNORE) as VoxelGIData
    if baked == null or baked.get_bounds().size.length_squared() <= 0.0:
        return false
    if DisplayServer.get_name() == "headless" or baked.get_data_cells().is_empty() or baked.get_octree_cells().is_empty():
        return false
    baked.take_over_path(BAKE_PATH)
    data = baked
    visible = true
    return true
