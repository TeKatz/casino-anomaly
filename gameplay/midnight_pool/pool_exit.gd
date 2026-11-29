extends Node3D
## Decision door for the Midnight Pool loop. Two physical buttons sit beside
## the exit; the panel above the door shows the streak and the verdict.

@onready var left: Node3D = $LeftDoor
@onready var right: Node3D = $RightDoor
@onready var display: Label3D = $LoopPanel/Display
@onready var normal: StaticBody3D = $NormalButton
@onready var anomaly: StaticBody3D = $AnomalyButton

var openness := 0.0
var target := 0.0
var selectable := false
var focused := -1
var selected := -1
var _buttons: Array[StaticBody3D] = []
var _rings: Array[StandardMaterial3D] = []
var _faces: Array[StandardMaterial3D] = []

func _ready() -> void:
	_buttons = [normal, anomaly]
	for button in _buttons:
		var ring := button.get_node("FocusRing") as MeshInstance3D
		var face := button.get_node("Face") as MeshInstance3D
		var ring_mat := ring.material_override.duplicate() as StandardMaterial3D
		var face_mat := face.material_override.duplicate() as StandardMaterial3D
		ring.material_override = ring_mat
		face.material_override = face_mat
		_rings.append(ring_mat)
		_faces.append(face_mat)
	openness = 0.0
	target = 0.0
	_apply_doors()
	_refresh()

func _process(delta: float) -> void:
	if not is_equal_approx(openness, target):
		openness = move_toward(openness, target, delta / 0.65)
		_apply_doors()

func _apply_doors() -> void:
	left.position.x = -0.55 - openness * 0.92
	right.position.x = 0.55 + openness * 0.92

func open(value: bool) -> void:
	target = 1.0 if value else 0.0

func set_panel(text: String) -> void:
	display.text = text
	display.pixel_size = 0.0030 if text.length() <= 7 else 0.0023 if text.length() <= 10 else 0.0018

func set_selectable(value: bool) -> void:
	selectable = value
	focused = -1
	if not value:
		selected = -1
	_refresh()

func set_focus(index: int) -> void:
	var next := index if selectable and index in [0, 1] else -1
	if focused == next:
		return
	focused = next
	_refresh()

func confirm_choice(index: int) -> void:
	selectable = false
	focused = -1
	selected = index if index in [0, 1] else -1
	_refresh()

func reset_buttons() -> void:
	selected = -1
	focused = -1
	selectable = true
	_refresh()

func choice(collider: Object) -> int:
	if not selectable:
		return -1
	if collider == normal:
		return 0
	if collider == anomaly:
		return 1
	return -1

func _refresh() -> void:
	if _buttons.is_empty():
		return
	for i in range(_buttons.size()):
		var button := _buttons[i]
		var active := selected == i or (selectable and focused == i)
		var ring := _rings[i]
		var face := _faces[i]
		ring.albedo_color = Color("#e9bd72") if active else Color("#55432b") if selectable else Color("#322b21")
		ring.emission_enabled = true
		ring.emission = Color("#ffc26b") if active else Color("#6a461f")
		ring.emission_energy_multiplier = 1.8 if active else 0.10 if selectable else 0.0
		face.albedo_color = Color("#5b472a") if active else Color("#2d281f") if selectable else Color("#1b1916")
		face.emission_enabled = true
		face.emission = Color("#a16b2e") if active else Color("#231a10")
		face.emission_energy_multiplier = 0.55 if active else 0.0
		var underline := button.get_node("FocusUnderline") as MeshInstance3D
		underline.visible = active
		var caption := button.get_node("Caption") as Label3D
		caption.modulate = Color("#fff1cc") if active else Color("#d9c7a2") if selectable else Color("#7d7362")
		var cap := button.get_node("Face") as MeshInstance3D
		cap.position.z = -0.024 if selected == i else 0.0
