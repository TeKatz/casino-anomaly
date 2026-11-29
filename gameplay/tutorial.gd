extends Node3D
## Main lobby: existing dialogue and casino handoff, plus the unlocked hotel wing.
const HOTEL_SCENE := "res://gameplay/hotel_wing/main.tscn"
const POOL_SCENE := "res://gameplay/midnight_pool/main.tscn"
const DevMenu = preload("res://ui/anomaly_dev_menu.gd")
const Controls = preload("res://gameplay/input_bindings.gd")
const Loc = preload("res://gameplay/localization.gd")
const Conversation = preload("res://gameplay/croupier_dialogue.gd")
const DialogueCatalog = preload("res://gameplay/dialogue_catalog.gd")
const DoorPrompt = preload("res://ui/door_prompt.gd")
const ObjectiveHUD = preload("res://ui/objective_hud.gd")

@onready var player: CharacterBody3D = $Player
@onready var camera: Camera3D = $Player/Camera3D
@onready var door: Node3D = $SideGalleries/EastGallery/AccessBays/MainCasinoEntrance
@onready var hotel_door: Node3D = $SideGalleries/EastGallery/AccessBays/ReservedAccess_3
@onready var midnight_pool_door: Node3D = $SideGalleries/WestGallery/AccessBays/ReservedAccess_1
@onready var croupier: Node3D = $CroupierStation
@onready var door_leaf: StaticBody3D = door.get_node("ClosedLeaf")
@onready var door_shape: CollisionShape3D = door_leaf.get_node("CollisionShape3D")
@onready var npc_body: StaticBody3D = croupier.get_node("CroupierCollision")
@onready var model_anchor: Node3D = croupier.get_node("CharacterPivot/ModelAnchor")
@onready var destination_marker: Node3D = door.get_node("DestinationMarker")
@onready var marker_home: Vector3 = destination_marker.position

var door_prompt: CanvasLayer
var conversation: CanvasLayer
var objective_hud: CanvasLayer
var _pending_objectives: Dictionary = {}
var changing := false
# Guidance is local to this entrance visit, not a progression requirement.
var has_spoken := false
var marker_phase := 0.0

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    door_prompt = DoorPrompt.new()
    door_prompt.name = "DoorInteractionHUD"
    add_child(door_prompt)
    conversation = Conversation.new()
    conversation.name = "CroupierDialogue"
    var state := get_node_or_null("/root/LoopState")
    var returning := state != null and bool(state.get("returning_guest"))
    conversation.call("configure", DialogueCatalog.entrance(returning))
    add_child(conversation)
    conversation.closed.connect(_on_conversation_closed)
    conversation.objective_discovered.connect(_on_objective_discovered)
    objective_hud = ObjectiveHUD.new()
    objective_hud.name = "ObjectiveHUD"
    player.add_child(objective_hud)
    var dev := DevMenu.new()
    dev.name = "AnomalyDevMenu"
    player.add_child(dev)
    var settings = get_node_or_null("/root/GameSettings")
    if settings != null:
        settings.options_changed.connect(_on_settings_changed)
    var profiles := get_node_or_null("/root/ProfileManager")
    if profiles != null:
        profiles.profile_changed.connect(_refresh_hint)
        profiles.progress_changed.connect(_refresh_hint)
    _refresh_hint()

func _exit_tree() -> void:
    # This marks the old scene leaving the SceneTree, not completion of
    # native renderer resource destruction (which can be deferred).
    if changing:
        var journal := get_node_or_null("/root/CrashJournal")
        if journal != null:
            journal.call("record", "tutorial_tree_exit", {"path": scene_file_path})


func _refresh_hint() -> void:
    door_prompt.call("set_prompt_text", Loc.t("tutorial.enter", self))
    for gallery in $SideGalleries.get_children():
        for bay in gallery.get_node("AccessBays").get_children():
            var sign := bay.get_node("TemporarySign") as Label3D
            var key := "tutorial.under_construction"
            if bay == door:
                key = "tutorial.main_casino"
            elif bay == hotel_door:
                key = "tutorial.hotel_wing" if _hotel_unlocked() else "tutorial.hotel_locked"
            elif bay == midnight_pool_door and _midnight_pool_public():
                key = "tutorial.midnight_pool" if _midnight_pool_unlocked() else "tutorial.midnight_pool_locked"
            sign.text = Loc.t(key, self)

func _hotel_unlocked() -> bool:
    var profiles := get_node_or_null("/root/ProfileManager")
    if profiles == null or int(profiles.get("active_slot")) <= 0:
        return false
    var stats: Dictionary = profiles.call("get_stats")
    return int(stats.get("classic_completions", 0)) > 0

func _midnight_pool_public() -> bool:
    var loader := get_node_or_null("/root/SceneLoader")
    return loader != null and bool(loader.call("pool_public_access_enabled"))


func _midnight_pool_unlocked() -> bool:
    if not _midnight_pool_public():
        return false
    var profiles := get_node_or_null("/root/ProfileManager")
    if profiles == null or int(profiles.get("active_slot")) <= 0:
        return false
    var stats: Dictionary = profiles.call("get_stats")
    return int(stats.get("hotel_wing_completions", 0)) > 0

func _on_settings_changed(key: String) -> void:
    if key == "language":
        _refresh_hint()
    if key in ["hud_visible", "interaction_hints", "tutorial_hints", "reduced_motion"]:
        _update_destination_marker(0.0)

func _loader_active() -> bool:
    var loader := get_node_or_null("/root/SceneLoader")
    return loader != null and bool(loader.get("active"))

func _process(delta: float) -> void:
    # A failed load keeps the retry/cancel overlay open; do not unlock
    # until it is dismissed. A successful handoff frees this scene.
    if changing and not _loader_active():
        changing = false
        player.call("set_interaction_locked", false)
    var can_interact := not changing and not _loader_active() and not is_dialogue_open() and not get_tree().paused and bool(Controls.pref(self, "hud_visible", true)) and bool(Controls.pref(self, "interaction_hints", true)) and bool(Controls.pref(self, "tutorial_hints", true))
    croupier.call("set_hint_visible", can_interact and _is_looking_at_croupier())
    var looking_casino := can_interact and _is_looking_at_door()
    var looking_hotel := can_interact and _hotel_unlocked() and _is_looking_at_access(hotel_door)
    var looking_midnight := can_interact and _midnight_pool_unlocked() and _is_looking_at_access(midnight_pool_door)
    if looking_casino or looking_hotel or looking_midnight:
        door_prompt.call("set_prompt_text", Loc.t("tutorial.midnight_pool_enter" if looking_midnight else ("tutorial.hotel_enter" if looking_hotel else "tutorial.enter"), self))
    door_prompt.call("set_prompt_visible", looking_casino or looking_hotel or looking_midnight)
    _update_destination_marker(delta)

func _update_destination_marker(delta: float) -> void:
    var show_marker := has_spoken and not changing and not _loader_active() and not is_dialogue_open() and not get_tree().paused and bool(Controls.pref(self, "hud_visible", true)) and bool(Controls.pref(self, "interaction_hints", true)) and bool(Controls.pref(self, "tutorial_hints", true))
    destination_marker.visible = show_marker
    if objective_hud != null:
        objective_hud.call("set_context_visible",show_marker)
    if not show_marker or bool(Controls.pref(self, "reduced_motion", false)):
        marker_phase = 0.0
        destination_marker.position = marker_home
        return
    marker_phase = fposmod(marker_phase + delta * TAU / 2.8, TAU)
    destination_marker.position = marker_home + Vector3.UP * (sin(marker_phase) * 0.12)

func _ray_to(target: Vector3) -> Dictionary:
    var exclude: Array[RID] = [player.get_rid()]
    var query := PhysicsRayQueryParameters3D.create(camera.global_position, target, 1, exclude)
    return get_world_3d().direct_space_state.intersect_ray(query)

func _is_looking_at_door() -> bool:
    return _is_looking_at_access(door)

func _is_looking_at_access(access: Node3D) -> bool:
    # Use the actual rotated leaf and its collision dimensions.
    var leaf := access.get_node("ClosedLeaf") as StaticBody3D
    var shape := leaf.get_node("CollisionShape3D") as CollisionShape3D
    var eye := access.to_local(camera.global_position)
    var face := access.to_local(shape.global_position)
    var half := (shape.shape as BoxShape3D).size * 0.5
    var surface_z := face.z + half.z
    if eye.z < surface_z + 0.04 or eye.z > 3.8:
        return false
    var forward := access.to_local(camera.global_position - camera.global_basis.z) - eye
    if forward.z >= -0.10:
        return false
    var hit := eye + forward * ((surface_z-eye.z)/forward.z)
    if absf(hit.x-face.x)>half.x-0.01 or hit.y<face.y-half.y+0.04 or hit.y>face.y+half.y-0.02:
        return false
    var ray := _ray_to(access.to_global(hit+forward*0.08))
    return not ray.is_empty() and ray.get("collider") == leaf

func _is_looking_at_croupier() -> bool:
    var center := model_anchor.to_global(Vector3(0,1.53,0))
    var towards := center-camera.global_position
    var distance := towards.length()
    var local_eye := croupier.to_local(camera.global_position)
    if distance<0.2 or distance>3.35 or local_eye.z<1.17 or absf(local_eye.x)>3.20:
        return false
    if (-camera.global_basis.z).dot(towards/distance)<0.925:
        return false
    var hit := _ray_to(center)
    return hit.is_empty() or hit.get("collider")==npc_body

func is_dialogue_open() -> bool:
    return conversation != null and bool(conversation.get("active"))

func _open_conversation() -> void:
    if changing or _loader_active() or is_dialogue_open():
        return
    player.call("interaction_vibration")
    player.call("set_interaction_locked", true)
    croupier.call("set_hint_visible", false)
    door_prompt.call("set_prompt_visible", false)
    croupier.call("set_talking", true)
    var journal := get_node_or_null("/root/CrashJournal")
    if journal != null:
        journal.call("record", "croupier_conversation_opened")
    conversation.call("show_conversation")
    _update_destination_marker(0.0)

func _on_objective_discovered(id: String, text_key: String) -> void:
    # Receiving a page is not the same as closing the conversation.
    # Defer the objective announcement until the player returns to gameplay.
    _pending_objectives[id] = text_key


func _on_conversation_closed() -> void:
    if changing:
        return
    croupier.call("set_talking", false)
    player.call("set_interaction_locked", false)
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if _pending_objectives.has("enter_main_casino"):
        has_spoken = true
        objective_hud.call("set_objective","enter_main_casino",str(_pending_objectives["enter_main_casino"]))
    _pending_objectives.clear()
    var journal := get_node_or_null("/root/CrashJournal")
    if journal != null:
        journal.call("record", "croupier_conversation_closed", {"objective_unlocked": has_spoken})
    _update_destination_marker(0.0)

func _unhandled_input(event: InputEvent) -> void:
    if changing or _loader_active() or is_dialogue_open() or get_tree().paused:
        return
    if not Controls.pressed(event, "interact"):
        return
    if _is_looking_at_croupier():
        get_viewport().set_input_as_handled()
        _open_conversation()
        return
    var enter_casino := _is_looking_at_door()
    var enter_hotel := not enter_casino and _hotel_unlocked() and _is_looking_at_access(hotel_door)
    var enter_midnight := not enter_casino and not enter_hotel and _midnight_pool_unlocked() and _is_looking_at_access(midnight_pool_door)
    if not enter_casino and not enter_hotel and not enter_midnight:
        return
    get_viewport().set_input_as_handled()
    var target := POOL_SCENE if enter_midnight else (HOTEL_SCENE if enter_hotel else "res://gameplay/casino/main.tscn")
    _travel_to_access(target, enter_casino)


# Developer-only path, without changing the regular profile unlock.
func debug_enter_midnight_pool() -> bool:
    if changing or _loader_active() or is_dialogue_open() or get_tree().paused:
        return false
    return _travel_to_access(POOL_SCENE, false, true)


func _travel_to_access(target: String, enter_casino: bool, test_visit: bool = false) -> bool:
    var journal := get_node_or_null("/root/CrashJournal")
    if journal != null:
        var event_name := "midnight_pool_door_interacted" if target == POOL_SCENE else ("hotel_door_interacted" if target == HOTEL_SCENE else "casino_door_interacted")
        journal.call("record", event_name, {"conversation_completed": has_spoken, "test_visit": test_visit})
    var loader := get_node_or_null("/root/SceneLoader")
    if loader == null or not loader.travel_to(target, enter_casino, test_visit):
        push_warning("Could not show the destination loading screen.")
        return false
    player.call("interaction_vibration")
    changing = true
    _update_destination_marker(0.0)
    player.call("set_interaction_locked", true)
    door_prompt.call("set_prompt_visible", false)
    croupier.call("set_hint_visible", false)
    return true
