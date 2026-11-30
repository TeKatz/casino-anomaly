extends Node3D
## Persistent hotel player/controller with independently staged room geometry.
const Controls = preload("res://gameplay/input_bindings.gd")
const Loc = preload("res://gameplay/localization.gd")
const DoorPrompt = preload("res://ui/door_prompt.gd")
const DevMenu = preload("res://ui/anomaly_dev_menu.gd")
const RuntimeCache = preload("res://gameplay/runtime_asset_cache.gd")
const RoomAssembly = preload("res://gameplay/room_assembly.gd")
const RoomDisposal = preload("res://gameplay/room_disposal.gd")
const State = preload("res://gameplay/hotel_wing/hotel_loop_state.gd")
const ROOM = preload("res://gameplay/hotel_wing/room.tscn")
const HOTEL_GI_PATH := "res://lighting/hotel_wing.res"
const LOBBY := "res://gameplay/tutorial.tscn"
const GRAMOPHONE_TRACK := "res://audio/night_in_venice_gramophone.ogg"
const GRAMOPHONE_ANCHOR := "UpperFloor/WestAlcove/ReadingFurnishings/ReadingTable/Gramophone/SoundOrigin"
const GRAMOPHONE_VOLUME_DB := -9.0
const STAGE_SECTIONS := ["GroundFloor", "UpperFloor", "Stairwell", "CityExterior",
    "GroundFloor/ArchitecturalDetails", "UpperFloor/ArchitecturalDetails",
    "Stairwell/ArchitecturalDetails",
    "GroundFloor/ArchitecturalDetails/WallJoinery", "GroundFloor/ArchitecturalDetails/CeilingJoinery",
    "GroundFloor/ArchitecturalDetails/AlcoveJoinery", "GroundFloor/ArchitecturalDetails/FloorTrim",
    "UpperFloor/ArchitecturalDetails/WallJoinery", "UpperFloor/ArchitecturalDetails/CeilingJoinery",
    "UpperFloor/ArchitecturalDetails/AlcoveJoinery", "UpperFloor/ArchitecturalDetails/FloorTrim"]
enum Phase { WALK, CLOSING, RIDING, OPENING, COMPLETE, LEAVING }

@onready var player: CharacterBody3D = $Player
@onready var camera: Camera3D = $Player/Camera3D
@onready var room: Node3D = $Room
var staged: Node3D
var pending: Node3D
var assembly: RefCounted
var disposal := RoomDisposal.new()
var state := State.new()
var prompt: CanvasLayer
var phase := Phase.WALK
var entry_departed := false
var ride_time := 0.0
var settle_frames := 0
var last_verdict: Dictionary = {}
var last_choice := 0
var won := false
var finishing := false
var backrooms_active := false
var choice_taken := false
var _return_requested := false
var _stage_requested := false
var gramophone_player: AudioStreamPlayer3D
var hotel_gi_data: VoxelGIData

func _ready() -> void:
    prompt = DoorPrompt.new()
    add_child(prompt)
    var dev := DevMenu.new()
    dev.name = "AnomalyDevMenu"
    player.add_child(dev)
    if ResourceLoader.exists(HOTEL_GI_PATH, "VoxelGIData"):
        var baked := load(HOTEL_GI_PATH) as VoxelGIData
        if RuntimeCache.valid_gi(baked):
            hotel_gi_data = baked
    _configure_room(room, true)
    _setup_gramophone()
    var settings := get_node_or_null("/root/GameSettings")
    if settings != null:
        settings.options_changed.connect(_on_settings_changed)

func _setup_gramophone() -> void:
    # One voice belongs to the persistent hotel controller, not to streamed
    # rooms. Staged and retired rooms cannot start a second record.
    gramophone_player = AudioStreamPlayer3D.new()
    gramophone_player.name = "GramophoneMusic"
    gramophone_player.bus = "AMBIENCE"
    gramophone_player.volume_db = GRAMOPHONE_VOLUME_DB - 15.0
    gramophone_player.unit_size = 1.8
    gramophone_player.max_distance = 13.0
    gramophone_player.max_db = -3.0
    gramophone_player.panning_strength = 1.0
    add_child(gramophone_player)
    _sync_gramophone(room)
    if not ResourceLoader.exists(GRAMOPHONE_TRACK, "AudioStreamOggVorbis"):
        push_warning("Hotel gramophone audio missing; run tools/import_audio.py.")
        return
    var track := ResourceLoader.load(GRAMOPHONE_TRACK) as AudioStreamOggVorbis
    if track == null:
        push_warning("Hotel gramophone audio is not Ogg Vorbis.")
        return
    track.loop = true
    track.loop_offset = 0.0
    gramophone_player.stream = track
    gramophone_player.play()


func _sync_gramophone(target: Node3D) -> void:
    if gramophone_player == null:
        return
    var anchor := target.get_node(GRAMOPHONE_ANCHOR) as Marker3D
    gramophone_player.global_position = anchor.global_position
    gramophone_player.reset_physics_interpolation()


func _update_gramophone_level(delta: float) -> void:
    # The upper-floor record is muffled on the floor below. Smooth the
    # change while climbing the stairs; never seek or restart the decoder.
    if gramophone_player == null:
        return
    var local_y := room.to_local(player.global_position).y
    var open_floor := smoothstep(1.7, 3.2, local_y)
    var target := GRAMOPHONE_VOLUME_DB - (1.0 - open_floor) * 15.0
    gramophone_player.volume_db = lerpf(gramophone_player.volume_db, target, 1.0 - exp(-5.0 * delta))


func _entry(target: Node3D) -> Node3D:
    return target.get_node("GroundFloor/Elevator")

func _exit_lift(target: Node3D) -> Node3D:
    return target.get_node("UpperFloor/Elevator")

func _configure_room(target: Node3D, first: bool) -> void:
    _entry(target).call("set_open_immediate", first)
    _entry(target).call("set_transit_guard", not first)
    _exit_lift(target).call("set_open_immediate", true)
    _exit_lift(target).call("set_transit_guard", false)
    _entry(target).call("set_selectable", false)
    _exit_lift(target).call("set_selectable", true)
    for lift in [_entry(target), _exit_lift(target)]:
        lift.call("set_panel", state.panel_text())
    _sync_gi(target)

func _sync_gi(target: Node3D) -> void:
    var probe := target.get_node("HotelVoxelGI") as VoxelGI
    # Only the active streamed room owns a live probe; share the offline
    # binary across handoffs without baking or allocating standby volumes.
    probe.visible = false
    if target != room:
        probe.data = null
        return
    if probe.data != hotel_gi_data:
        probe.data = hotel_gi_data
    probe.visible = RuntimeCache.valid_gi(hotel_gi_data) and bool(Controls.pref(self, "voxel_gi", true))

func _on_settings_changed(key: String) -> void:
    if key == "voxel_gi":
        _sync_gi(room)

func _loader_active() -> bool:
    var loader := get_node_or_null("/root/SceneLoader")
    return loader != null and bool(loader.get("active"))

func _process(delta: float) -> void:
    disposal.advance()
    if _stage_requested and staged == null and not state.completed:
        _advance_stage()
    if phase == Phase.LEAVING:
        if not _loader_active():
            phase = Phase.COMPLETE
            player.call("set_interaction_locked", false)
        return
    if _loader_active() or get_tree().paused:
        return
    var local := room.to_local(player.global_position)
    _update_gramophone_level(delta)
    if phase == Phase.WALK:
        var entry := _entry(room)
        if local.y < 2.1:
            if not entry_departed and local.z < 23.0:
                entry_departed = true
                entry.call("open", false)
            elif entry_departed and not bool(entry.call("settled")) and local.z > 23.0:
                # A player turning back during closure must never be trapped
                # inside the arrival cabin or pinched by the sliding doors.
                entry_departed = false
                entry.call("open", true)
        if entry_departed:
            _stage_requested = true
        _update_prompt()
    elif phase == Phase.CLOSING:
        if bool(_exit_lift(room).call("settled")):
            phase = Phase.RIDING
            ride_time = 0.0
    elif phase == Phase.RIDING:
        ride_time += delta
        if ride_time >= 1.25:
            if state.completed:
                phase = Phase.COMPLETE
                won = true
                finishing = false
                _record_hotel_completion()
            elif staged != null:
                _handoff()
    elif phase == Phase.OPENING:
        if settle_frames > 0:
            return
        if not bool(_entry(room).call("settled")):
            return
        _entry(room).call("set_transit_guard", false)
        _entry(room).call("set_selectable", false)
        phase = Phase.WALK
        choice_taken = false
        player.call("restore_streaming_view")
    elif phase == Phase.COMPLETE:
        _update_prompt()

func _physics_process(_delta: float) -> void:
    if phase == Phase.OPENING and settle_frames > 0:
        settle_frames -= 1
        if settle_frames == 0:
            _entry(room).call("open", true)

func _advance_stage() -> void:
    if pending == null:
        pending = ROOM.instantiate() as Node3D
        if pending == null:
            return
        pending.name = "NextHotelRoom"
        pending.position.x = 80.0 if room.position.x < 40.0 else 0.0
        pending.hide()
        pending.process_mode = Node.PROCESS_MODE_DISABLED
        assembly = RoomAssembly.new()
        assembly.call("begin", pending, STAGE_SECTIONS)
        return
    if not bool(assembly.call("advance", self)):
        return
    assembly = null
    pending.remove_meta("_streaming_assembly")
    _configure_room(pending, false)
    staged = pending
    pending = null

func _inside_exit_cabin() -> bool:
    var local := _exit_lift(room).to_local(player.global_position)
    return local.y >= 0.0 and local.y < 2.4 and local.z >= 0.85 and local.z <= 3.1 and absf(local.x) <= 1.4

func _choice_under_crosshair() -> int:
    if not _inside_exit_cabin():
        return -1
    var exclude: Array[RID] = [player.get_rid()]
    var ray := PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_basis.z * 2.8, 1, exclude)
    var hit := get_world_3d().direct_space_state.intersect_ray(ray)
    if hit.is_empty():
        return -1
    return int(_exit_lift(room).call("choice", hit.get("collider")))

func _update_prompt() -> void:
    var choice := _choice_under_crosshair() if phase == Phase.WALK else -1
    # The same ray determines the physical hover highlight and the action.
    # This is intentionally independent of the HUD accessibility toggle.
    if phase == Phase.WALK:
        _exit_lift(room).call("set_focus", choice)
    var show_hint := bool(Controls.pref(self, "hud_visible", true)) and bool(Controls.pref(self, "interaction_hints", true))
    if phase == Phase.COMPLETE:
        prompt.call("set_prompt_text", Loc.t("hotel.complete_return", self))
        prompt.call("set_prompt_visible", show_hint)
    else:
        if choice >= 0:
            prompt.call("set_prompt_text", Loc.t("world.anomaly" if choice == 1 else "world.normal", self))
        prompt.call("set_prompt_visible", show_hint and choice >= 0)

func _unhandled_input(event: InputEvent) -> void:
    if _loader_active() or get_tree().paused or not Controls.pressed(event, "interact"):
        return
    if phase == Phase.COMPLETE:
        get_viewport().set_input_as_handled()
        _return_to_lobby()
        return
    if phase != Phase.WALK:
        return
    var choice := _choice_under_crosshair()
    if choice < 0:
        return
    get_viewport().set_input_as_handled()
    _commit_choice(choice == 1)

func _commit_choice(is_anomaly: bool) -> bool:
    if phase != Phase.WALK or not _inside_exit_cabin():
        return false
    last_verdict = state.decide(is_anomaly)
    if last_verdict.is_empty():
        return false
    finishing = state.completed
    last_choice = 1 if is_anomaly else 0
    choice_taken = true
    phase = Phase.CLOSING
    _stage_requested = true
    player.call("interaction_vibration")
    # Keep normal look and movement. Phase rejects repeated input, while the
    # temporary threshold closes the cabin before the sliding leaves meet.
    _exit_lift(room).call("set_transit_guard", true)
    prompt.call("set_prompt_visible", false)
    _exit_lift(room).call("confirm_choice", 1 if is_anomaly else 0)
    var result := Loc.t("hotel.correct" if bool(last_verdict["correct"]) else "hotel.reset", self)
    if finishing:
        result = Loc.t("hotel.complete", self)
    _exit_lift(room).call("set_panel", result)
    _exit_lift(room).call("open", false)
    return true

func _handoff() -> void:
    if staged == null:
        return
    var previous := room
    var relative := _exit_lift(previous).to_local(player.global_position)
    state.anomaly_id = state.next_id()
    state.apply(staged, state.anomaly_id)
    room = staged
    staged = null
    _stage_requested = false
    # Both cabins have identical local geometry. Preserve camera/body rotation
    # and relative position; only the enclosed cabin's world origin changes.
    previous.hide()
    previous.process_mode = Node.PROCESS_MODE_DISABLED
    _sync_gi(previous)
    room.process_mode = Node.PROCESS_MODE_INHERIT
    room.show()
    _sync_gi(room)
    _configure_room(room, false)
    _sync_gramophone(room)
    # Preserve the chosen visual state across the enclosed cabin swap.
    _entry(room).call("confirm_choice", last_choice)
    player.call("begin_streaming_handoff")
    player.global_position = _entry(room).to_global(relative)
    # Cabin axes are identical; preserve horizontal motion and camera angles.
    player.reset_physics_interpolation()
    player.call("end_streaming_handoff")
    disposal.enqueue(previous)
    entry_departed = false
    phase = Phase.OPENING
    settle_frames = 2

func _return_to_lobby() -> void:
    var loader := get_node_or_null("/root/SceneLoader")
    if loader != null and loader.travel_to(LOBBY):
        phase = Phase.LEAVING
        player.call("set_interaction_locked", true)
        prompt.call("set_prompt_visible", false)

func debug_catalog_entries() -> Array[Dictionary]:
    return State.ENTRIES.duplicate(true)

func debug_available_ids() -> Array[String]:
    var ids: Array[String] = [State.TEST_ID]
    return ids

func debug_select_next_anomaly(id: String) -> bool:
    return phase == Phase.WALK and state.force_next(id)

func debug_restore_random() -> bool:
    if phase != Phase.WALK:
        return false
    state.queued = false
    state.queued_id = ""
    return true

func debug_status() -> Dictionary:
    return {"queued": state.queued, "id": state.queued_id}

func hotel_restart() -> void:
    get_tree().paused = false
    get_tree().change_scene_to_file("res://gameplay/hotel_wing/main.tscn")

func _record_hotel_completion() -> void:
    var profiles := get_node_or_null("/root/ProfileManager")
    if profiles == null or int(profiles.get("active_slot")) <= 0:
        return
    var stats: Dictionary = profiles.call("get_stats")
    stats["hotel_wing_completions"] = int(stats.get("hotel_wing_completions", 0)) + 1
    profiles.set("stats", stats)
    if profiles.has_method("_save_progress"):
        profiles.call("_save_progress")

func _exit_tree() -> void:
    if is_instance_valid(gramophone_player):
        gramophone_player.stop()
        gramophone_player.stream = null
    if assembly != null:
        assembly.call("cancel")
    if is_instance_valid(pending) and pending.get_parent() == null:
        pending.free()
    disposal.clear()
