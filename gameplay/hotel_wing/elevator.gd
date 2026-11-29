extends Node3D
## Both identical cabins have native sliding door meshes and colliders.
@onready var left: AnimatableBody3D = $LeftDoor
@onready var right: AnimatableBody3D = $RightDoor
@onready var normal: StaticBody3D = $NormalButton
@onready var anomaly: StaticBody3D = $AnomalyButton
@onready var display: Label3D = $LoopPanel/Display
@onready var hall_display: Label3D = $HallPanel/Display
var openness := 1.0
var target := 1.0
var selectable := false

func _ready() -> void:
    set_open_immediate(true)

func set_open_immediate(value: bool) -> void:
    target = 1.0 if value else 0.0
    openness = target
    _apply_doors()

func open(value: bool) -> void:
    target = 1.0 if value else 0.0

func settled() -> bool:
    return is_equal_approx(openness, target)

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

func set_selectable(value: bool) -> void:
    selectable = value
    normal.get_node("Caption").modulate = Color("#f0dfb0") if value else Color("#8a8171")
    anomaly.get_node("Caption").modulate = Color("#f0dfb0") if value else Color("#8a8171")

func choice(collider: Object) -> int:
    if not selectable:
        return -1
    if collider == normal:
        return 0
    if collider == anomaly:
        return 1
    return -1
