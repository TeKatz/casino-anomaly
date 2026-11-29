extends Node3D
## Midnight Pool: third playable loop area. Mirrors Hotel Wing conventions.
const Controls = preload("res://gameplay/input_bindings.gd")
const Loc = preload("res://gameplay/localization.gd")
const DoorPrompt = preload("res://ui/door_prompt.gd")
const DevMenu = preload("res://ui/anomaly_dev_menu.gd")
const State = preload("res://gameplay/midnight_pool/midnight_pool_loop_state.gd")
const ROOM = preload("res://gameplay/midnight_pool/room.tscn")
const LOBBY := "res://gameplay/tutorial.tscn"

enum Phase { WALK, TRANSITION, COMPLETE, LEAVING }

@onready var player: CharacterBody3D = $Player
@onready var camera: Camera3D = $Player/Camera3D
@onready var room: Node3D = $Room
@onready var exit_door: Node3D = $Room/Doors/PoolExit

var state := State.new()
var prompt: CanvasLayer
var phase := Phase.WALK
var last_verdict: Dictionary = {}
var last_choice := 0
var won := false
var finishing := false
var choice_taken := false
var _return_requested := false
var fade_rect: ColorRect
var _transitioning := false
var debug_visit := false

func _ready() -> void:
	var loader := get_node_or_null("/root/SceneLoader")
	debug_visit = loader != null and bool(loader.get("debug_visit")) and str(loader.get("target_path")) == scene_file_path
	prompt = DoorPrompt.new()
	add_child(prompt)
	var dev := DevMenu.new()
	dev.name = "AnomalyDevMenu"
	player.add_child(dev)
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		settings.options_changed.connect(_on_settings_changed)
	_build_fade()
	_configure_room(room, true)
	_fade_to(0.0, 0.9)

func _build_fade() -> void:
	var layer := CanvasLayer.new()
	layer.name = "LoopFade"
	layer.layer = 90
	add_child(layer)
	fade_rect = ColorRect.new()
	fade_rect.name = "Black"
	fade_rect.color = Color(0, 0, 0, 1)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fade_rect)
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _configure_room(target: Node3D, first: bool) -> void:
	state.anomaly_id = state.next_id() if not first else ""
	_apply_anomaly(target, state.anomaly_id)
	_sync_exit()

func _sync_exit() -> void:
	if exit_door == null:
		return
	exit_door.call("set_panel", state.panel_text())
	exit_door.call("set_selectable", phase == Phase.WALK)
	exit_door.call("open", false)

func _apply_anomaly(target: Node3D, id: String) -> void:
	state.apply(target, id)

func _on_settings_changed(_key: String) -> void:
	pass

func _loader_active() -> bool:
	var loader := get_node_or_null("/root/SceneLoader")
	return loader != null and bool(loader.get("active"))

func _process(_delta: float) -> void:
	if _loader_active() or get_tree().paused:
		return
	if phase == Phase.WALK:
		var choice := _choice_under_crosshair()
		if exit_door != null:
			exit_door.call("set_focus", choice)
		_update_prompt(choice)
	elif phase == Phase.COMPLETE:
		_update_prompt(-1)

func _update_prompt(choice: int) -> void:
	var show_hint := bool(Controls.pref(self, "hud_visible", true)) and bool(Controls.pref(self, "interaction_hints", true))
	if phase == Phase.COMPLETE:
		prompt.call("set_prompt_text", Loc.t("pool.complete_return", self))
		prompt.call("set_prompt_visible", show_hint)
		return
	if choice >= 0:
		prompt.call("set_prompt_text", Loc.t("world.anomaly" if choice == 1 else "world.normal", self))
	prompt.call("set_prompt_visible", show_hint and choice >= 0)

func _inside_exit_zone() -> bool:
	if exit_door == null:
		return false
	var local := exit_door.to_local(player.global_position)
	return local.length() < 3.6 and player.global_position.y > 0.0 and player.global_position.y < 2.4

func _choice_under_crosshair() -> int:
	if phase != Phase.WALK or not _inside_exit_zone():
		return -1
	var exclude: Array[RID] = [player.get_rid()]
	var ray := PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_basis.z * 3.0, 1, exclude)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		return -1
	return int(exit_door.call("choice", hit.get("collider")))

func _unhandled_input(event: InputEvent) -> void:
	if _loader_active() or get_tree().paused or not Controls.pressed(event, "interact"):
		return
	if phase == Phase.COMPLETE:
		get_viewport().set_input_as_handled()
		_leave_to_lobby()
		return
	if phase != Phase.WALK:
		return
	var choice := _choice_under_crosshair()
	if choice < 0:
		return
	get_viewport().set_input_as_handled()
	_commit_choice(choice == 1)

func _commit_choice(is_anomaly: bool) -> bool:
	if phase != Phase.WALK or not _inside_exit_zone():
		return false
	last_verdict = state.decide(is_anomaly)
	if last_verdict.is_empty():
		return false
	finishing = state.completed
	last_choice = 1 if is_anomaly else 0
	choice_taken = true
	phase = Phase.TRANSITION
	_transitioning = true
	player.call("interaction_vibration")
	player.call("set_interaction_locked", true)
	prompt.call("set_prompt_visible", false)
	exit_door.call("set_selectable", false)
	exit_door.call("confirm_choice", 1 if is_anomaly else 0)
	exit_door.call("open", true)
	var result := Loc.t("hotel.correct" if bool(last_verdict["correct"]) else "hotel.reset", self)
	if finishing:
		result = Loc.t("pool.complete", self)
	exit_door.call("set_panel", result)
	if finishing:
		_finish_loop()
	else:
		_next_round()
	return true

func _finish_loop() -> void:
	won = true
	_record_completion()
	await get_tree().create_timer(1.35).timeout
	await _fade_to(1.0, 0.55)
	_return_to_lobby()

func _next_round() -> void:
	await get_tree().create_timer(1.05).timeout
	await _fade_to(1.0, 0.45)
	_reset_round()
	await _fade_to(0.0, 0.70)
	phase = Phase.WALK
	_transitioning = false
	player.call("set_interaction_locked", false)

func _reset_round() -> void:
	var spawn := room.get_node_or_null("SpawnPoint") as Marker3D
	if spawn != null:
		player.global_position = spawn.global_position + Vector3(0, 1.02, 0)
	player.velocity = Vector3.ZERO
	player.rotation = Vector3.ZERO
	camera.rotation = Vector3.ZERO
	camera.position = Vector3(0, 0.55, 0)
	if player.has_method("reset_physics_interpolation"):
		player.call("reset_physics_interpolation")
	state.anomaly_id = state.next_id()
	state.apply(room, state.anomaly_id)
	if exit_door != null:
		exit_door.call("open", false)
		exit_door.call("reset_buttons")
		exit_door.call("set_panel", state.panel_text())
	choice_taken = false

func _fade_to(alpha: float, duration: float) -> void:
	if fade_rect == null:
		return
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", alpha, duration)
	await tween.finished

func _leave_to_lobby() -> void:
	if _return_requested:
		return
	_return_requested = true
	phase = Phase.LEAVING
	player.call("set_interaction_locked", true)
	prompt.call("set_prompt_visible", false)
	await _fade_to(1.0, 0.55)
	_return_to_lobby()

func _return_to_lobby() -> void:
	var loader := get_node_or_null("/root/SceneLoader")
	if loader != null and loader.travel_to(LOBBY):
		phase = Phase.LEAVING
		player.call("set_interaction_locked", true)
		prompt.call("set_prompt_visible", false)
	else:
		phase = Phase.COMPLETE
		_return_requested = false
		player.call("set_interaction_locked", false)
		_fade_to(0.0, 0.35)

func _record_completion() -> void:
	if debug_visit:
		return
	var profiles := get_node_or_null("/root/ProfileManager")
	if profiles == null or int(profiles.get("active_slot")) <= 0:
		return
	var stats: Dictionary = profiles.call("get_stats")
	stats["midnight_pool_completions"] = int(stats.get("midnight_pool_completions", 0)) + 1
	profiles.set("stats", stats)
	if profiles.has_method("_save_progress"):
		profiles.call("_save_progress")

func debug_catalog_entries() -> Array[Dictionary]:
	return State.ENTRIES.duplicate(true)

func debug_available_ids() -> Array[String]:
	var ids: Array[String] = [State.TEST_ID]
	return ids

func debug_select_next_anomaly(id: String) -> bool:
	if phase != Phase.WALK:
		return false
	if not state.force_next(id):
		return false
	debug_visit = true
	return true

func debug_restore_random() -> bool:
	if phase != Phase.WALK:
		return false
	state.queued = false
	state.queued_id = ""
	return true

func debug_status() -> Dictionary:
	return {"queued": state.queued, "id": state.queued_id}

func get_phase() -> int:
	return phase

func pool_restart() -> void:
	get_tree().paused = false
	var loader := get_node_or_null("/root/SceneLoader")
	if loader != null and loader.travel_to("res://gameplay/midnight_pool/main.tscn", false, debug_visit):
		phase = Phase.LEAVING
		player.call("set_interaction_locked", true)

func _exit_tree() -> void:
	pass
