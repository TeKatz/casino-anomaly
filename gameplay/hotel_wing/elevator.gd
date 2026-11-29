extends Node3D
## Native sliding doors, physical transit safety and independent per-cabin feedback.
@onready var left: AnimatableBody3D = $LeftDoor
@onready var right: AnimatableBody3D = $RightDoor
@onready var normal: StaticBody3D = $NormalButton
@onready var anomaly: StaticBody3D = $AnomalyButton
@onready var display: Label3D = $LoopPanel/Display
@onready var hall_display: Label3D = $HallPanel/Display
@onready var threshold: StaticBody3D = $TransitThreshold
var openness := 1.0
var target := 1.0
var selectable := false
var focused := -1
var selected := -1
var _rings: Array[StandardMaterial3D] = []
var _faces: Array[StandardMaterial3D] = []
var _buttons: Array[StaticBody3D] = []
var _feedback: Tween

func _ready() -> void:
    _buttons = [normal, anomaly]
    for button in _buttons:
        # Never mutate a shared PackedScene material: the other cabin and
        # the staged hotel must retain their own independent appearance.
        var ring := button.get_node("FocusRing") as MeshInstance3D
        var face := button.get_node("Face") as MeshInstance3D
        var ring_mat := ring.material_override.duplicate() as StandardMaterial3D
        var face_mat := face.material_override.duplicate() as StandardMaterial3D
        ring.material_override = ring_mat
        face.material_override = face_mat
        _rings.append(ring_mat)
        _faces.append(face_mat)
    set_open_immediate(true)
    _refresh_buttons(false)

func set_open_immediate(value: bool) -> void:
    target = 1.0 if value else 0.0
    openness = target
    _apply_doors()

func open(value: bool) -> void:
    target = 1.0 if value else 0.0

func settled() -> bool:
    return is_equal_approx(openness, target)

func set_transit_guard(active: bool) -> void:
    threshold.collision_layer = 1 if active else 0

func _physics_process(delta: float) -> void:
    if not settled():
        openness = move_toward(openness, target, delta / 0.8)
        _apply_doors()

func _apply_doors() -> void:
    left.position.x = -0.475 - openness * 1.0
    right.position.x = 0.475 + openness * 1.0

func set_panel(text: String) -> void:
    display.text = text
    hall_display.text = text
    # Longer localized verdicts must fit the same physical screen.
    display.pixel_size = 0.0038 if text.length() <= 7 else 0.0026 if text.length() <= 10 else 0.0019
    hall_display.pixel_size = 0.0030 if text.length() <= 7 else 0.0023 if text.length() <= 10 else 0.0017

func set_selectable(value: bool) -> void:
    selectable = value
    focused = -1
    selected = -1
    _refresh_buttons(false)

func set_focus(index: int) -> void:
    var next := index if selectable and index in [0, 1] else -1
    if focused == next:
        return
    focused = next
    _refresh_buttons(true)

func confirm_choice(index: int) -> void:
    selectable = false
    focused = -1
    selected = index if index in [0, 1] else -1
    _refresh_buttons(true)

func _refresh_buttons(animated: bool) -> void:
    if _buttons.is_empty():
        return
    if _feedback != null and _feedback.is_running():
        _feedback.kill()
    # Instant focus changes, small eased mechanical press. No flashing or
    # reliance on bloom, color coding, HUD visibility, or screen-space effects.
    var reduced := false
    var settings := get_node_or_null("/root/GameSettings")
    if settings != null:
        reduced = bool(settings.get_option("reduced_motion"))
    var tween: Tween
    if animated and not reduced:
        tween = create_tween().set_parallel(true)
        _feedback = tween
    for i in range(_buttons.size()):
        var button := _buttons[i]
        var active := selected == i or (selectable and focused == i)
        var pressed := selected == i
        var ring := _rings[i]
        var face := _faces[i]
        ring.albedo_color = Color("#e9bd72") if active else Color("#55432b") if selectable else Color("#322b21")
        ring.emission = Color("#ffc26b") if active else Color("#6a461f")
        ring.emission_energy_multiplier = 2.0 if active else 0.12 if selectable else 0.0
        face.albedo_color = Color("#5b472a") if active else Color("#2d281f") if selectable else Color("#1b1916")
        face.emission = Color("#a16b2e") if active else Color("#231a10")
        face.emission_energy_multiplier = 0.65 if active else 0.0
        var underline := button.get_node("FocusUnderline") as MeshInstance3D
        underline.visible = active
        var caption := button.get_node("Caption") as Label3D
        caption.modulate = Color("#fff1cc") if active else Color("#d9c7a2") if selectable else Color("#7d7362")
        var cap := button.get_node("Face") as MeshInstance3D
        var travel := 0.024 if pressed else 0.0
        if tween != null:
            tween.tween_property(cap, "position:z", -0.086 + travel, 0.13).set_trans(Tween.TRANS_CUBIC)
            tween.tween_property(caption, "position:z", -0.117 + travel, 0.13).set_trans(Tween.TRANS_CUBIC)
            tween.tween_property(underline, "position:z", -0.113 + travel, 0.13).set_trans(Tween.TRANS_CUBIC)
        else:
            cap.position.z = -0.086 + travel
            caption.position.z = -0.117 + travel
            underline.position.z = -0.113 + travel

func choice(collider: Object) -> int:
    if not selectable:
        return -1
    if collider == normal:
        return 0
    if collider == anomaly:
        return 1
    return -1
