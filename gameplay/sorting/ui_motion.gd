extends RefCounted
## Cancellable, independent tween channels. Never delay simulation or input.
const Controls = preload("res://gameplay/input_bindings.gd")

static func enabled(node: Node) -> bool:
    if not node.is_inside_tree():
        return false
    if DisplayServer.get_name() == "headless":
        return bool(node.get_meta("test_motion", false))
    return not bool(Controls.pref(node, "reduced_menu_motion", false))

static func cancel(node: Node, channel: String) -> void:
    var key := "_sorting_motion_" + channel
    if not node.has_meta(key):
        return
    var old: Tween = node.get_meta(key)
    if old != null and old.is_valid():
        old.kill()
    node.remove_meta(key)

static func start(node: Node, channel: String) -> Tween:
    cancel(node, channel)
    var tween := node.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
    node.set_meta("_sorting_motion_" + channel, tween)
    return tween

static func fade(node: Control, shown: bool, duration: float = 0.18, restart: bool = false) -> void:
    var previous: Variant = node.get_meta("_sorting_fade_target", not shown)
    if not restart and previous == shown and node.visible == shown:
        return
    if not restart and previous == shown and enabled(node) and node.has_meta("_sorting_motion_fade"):
        var running: Tween = node.get_meta("_sorting_motion_fade")
        if running != null and running.is_running():
            return
    node.set_meta("_sorting_fade_target", shown)
    cancel(node, "fade")
    if not enabled(node) or duration <= 0.0:
        node.modulate.a = 1.0
        node.visible = shown
        return
    if shown:
        if not node.visible or restart:
            node.modulate.a = 0.0
        node.show()
    elif not node.visible:
        node.modulate.a = 1.0
        return
    var tween := start(node, "fade")
    tween.tween_property(node, "modulate:a", 1.0 if shown else 0.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    if not shown:
        tween.tween_callback(func() -> void:
            if node.get_meta("_sorting_fade_target", true) == false:
                node.hide()
                node.modulate.a = 1.0)

static func reveal(node: Control, duration: float = 0.24) -> void:
    fade(node, true, duration, true)

static func pulse(node: CanvasItem, tint: Color, duration: float = 0.45) -> void:
    cancel(node, "pulse")
    node.self_modulate = Color.WHITE
    if not enabled(node):
        return
    node.self_modulate = tint
    var tween := start(node, "pulse")
    tween.tween_property(node, "self_modulate", Color.WHITE, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

static func range_to(bar: Range, maximum: float, target: float, snap: bool = false) -> void:
    var goal := clampf(target, 0.0, maximum)
    var changed := not is_equal_approx(bar.max_value, maximum)
    if not snap and not changed and bar.get_meta("_sorting_range_target", -1.0) == goal and enabled(bar):
        return
    bar.set_meta("_sorting_range_target", goal)
    cancel(bar, "range")
    bar.max_value = maximum
    if snap or changed or not enabled(bar):
        bar.value = goal
        return
    if is_equal_approx(bar.value, goal):
        return
    var tween := start(bar, "range")
    tween.tween_property(bar, "value", goal, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

static func counter(label: Label, target: int, snap: bool = false, format: String = "%d CR") -> void:
    var previous := int(label.get_meta("_sorting_counter_target", target))
    if not snap and previous == target and label.has_meta("_sorting_counter_target") and enabled(label):
        return
    label.set_meta("_sorting_counter_target", target)
    cancel(label, "counter")
    var current := int(label.get_meta("_sorting_counter_value", target))
    if snap or not enabled(label) or current == target:
        label.set_meta("_sorting_counter_value", target)
        label.text = format % target
        return
    var tween := start(label, "counter")
    tween.tween_method(func(value: float) -> void:
        var amount := roundi(value)
        label.set_meta("_sorting_counter_value", amount)
        label.text = format % amount, float(current), float(target), 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

## FitCenteredPanel owns the actual panel scale. Move the surrounding fit
## layer instead, so motion never competes with responsive layout.
static func modal(overlay: Control, shown: bool) -> void:
    var fit := overlay.get_child(0) as Control
    if fit == null:
        fade(overlay, shown)
        return
    var fresh := not overlay.visible
    fade(overlay, shown, 0.24 if shown else 0.18)
    cancel(fit, "slide")
    if not enabled(overlay):
        fit.position.y = 0.0
        return
    if shown and fresh:
        fit.position.y = 10.0
    var tween := start(fit, "slide")
    tween.tween_property(fit, "position:y", 0.0 if shown else 6.0, 0.24 if shown else 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    if not shown:
        tween.tween_callback(func() -> void:
            if not overlay.visible:
                fit.position.y = 0.0)
