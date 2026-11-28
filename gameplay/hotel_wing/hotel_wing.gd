extends Node3D
## Standalone layout preview. No Casino LoopState, verdicts or XP are changed.
const Controls = preload("res://gameplay/input_bindings.gd")
const Loc = preload("res://gameplay/localization.gd")
const DoorPrompt = preload("res://ui/door_prompt.gd")
const RuntimeCache = preload("res://gameplay/runtime_asset_cache.gd")
const LOBBY := "res://gameplay/tutorial.tscn"

@onready var player: CharacterBody3D = $Player
@onready var camera: Camera3D = $Player/Camera3D
@onready var entry: StaticBody3D = $GroundFloor/LobbyDoor
@onready var exit: StaticBody3D = $UpperFloor/LobbyDoor
@onready var probe: VoxelGI = $HotelVoxelGI

var prompt: CanvasLayer
var changing := false

func _ready() -> void:
    prompt = DoorPrompt.new()
    add_child(prompt)
    _refresh_locale()
    _sync_gi()
    var settings := get_node_or_null("/root/GameSettings")
    if settings != null:
        settings.options_changed.connect(_on_settings_changed)

func _refresh_locale() -> void:
    prompt.call("set_prompt_text", Loc.t("hotel.return", self))

func _sync_gi() -> void:
    # Bake this authored volume in the editor once the layout is approved.
    # An empty probe never runs in game, and no runtime bake is attempted.
    probe.visible = RuntimeCache.valid_gi(probe.data) and bool(Controls.pref(self, "voxel_gi", true))

func _on_settings_changed(key: String) -> void:
    if key == "language":
        _refresh_locale()
    elif key == "voxel_gi":
        _sync_gi()

func _loader_active() -> bool:
    var loader := get_node_or_null("/root/SceneLoader")
    return loader != null and bool(loader.get("active"))

func _looking_at_exit() -> bool:
    var exclude: Array[RID] = [player.get_rid()]
    var ray := PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_basis.z * 3.2, 1, exclude)
    var hit := get_world_3d().direct_space_state.intersect_ray(ray)
    return not hit.is_empty() and (hit.get("collider") == entry or hit.get("collider") == exit)

func _process(_delta: float) -> void:
    if changing and not _loader_active():
        changing = false
        player.call("set_interaction_locked", false)
    var show_hint := not changing and not _loader_active() and not get_tree().paused and bool(Controls.pref(self, "hud_visible", true)) and bool(Controls.pref(self, "interaction_hints", true))
    prompt.call("set_prompt_visible", show_hint and _looking_at_exit())

func _unhandled_input(event: InputEvent) -> void:
    if changing or _loader_active() or get_tree().paused or not Controls.pressed(event, "interact"):
        return
    if not _looking_at_exit():
        return
    get_viewport().set_input_as_handled()
    var loader := get_node_or_null("/root/SceneLoader")
    if loader == null or not loader.travel_to(LOBBY):
        return
    changing = true
    player.call("interaction_vibration")
    player.call("set_interaction_locked", true)
    prompt.call("set_prompt_visible", false)
