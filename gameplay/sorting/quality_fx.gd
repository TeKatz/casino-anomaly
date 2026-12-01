extends RefCounted
## Pure presentation: one short animation for each successful service call.
## Presentation follows the service timer; FX never owns or changes inventory.
const DURATION := 1.45
var stations: Dictionary = {}

func register_station(service: String, body: StaticBody3D, parts: Dictionary, label: Label3D, samples: Array[Node3D]) -> void:
    parts["body"] = body
    parts["label"] = label
    parts["samples"] = samples
    var origins: Array[Vector3] = []
    for sample in samples:
        origins.append(sample.position)
    parts["sample_origins"] = origins
    parts["remaining"] = 0.0
    parts["rejected"] = 0
    parts["amount"] = 0
    parts["pending"] = 0
    parts["speed"] = 0.0
    stations[service] = parts

func set_pending(service: String, count: int) -> void:
    if stations.has(service):
        stations[service]["pending"] = count

func activate(service: String, kinds: Array[int], rejected: int, duration: float = DURATION) -> void:
    if not stations.has(service) or kinds.is_empty():
        return
    var entry: Dictionary = stations[service]
    entry["completed"] = false
    entry["duration"] = duration
    entry["remaining"] = duration
    entry["rejected"] = rejected
    entry["amount"] = kinds.size()
    var samples: Array = entry["samples"]
    for i in range(samples.size()):
        var sample: Node3D = samples[i]
        # Samples are representative visuals, not new collectible proxies.
        sample.visible = i < kinds.size()
        if sample.visible:
            var body_mesh := sample.get_child(0) as MeshInstance3D
            if body_mesh != null:
                body_mesh.material_override = entry["chip_colors"][kinds[i]]

func complete(service: String, rejected: int) -> void:
    if stations.has(service):
        var entry: Dictionary = stations[service]
        entry["completed"] = true
        entry["duration"] = DURATION
        entry["remaining"] = DURATION * 0.22
        entry["rejected"] = rejected

func update(delta: float, reduced: bool = false) -> void:
    var blend := 1.0 if reduced else 1.0 - exp(-delta * 10.0)
    for service in stations:
        var entry: Dictionary = stations[service]
        var root: Node3D = entry["root"]
        if not root.is_visible_in_tree():
            _clear(entry)
            continue
        entry["remaining"] = maxf(0.0, float(entry["remaining"]) - delta)
        var remaining := float(entry["remaining"])
        var active: bool = remaining > 0.0
        var progress := 1.0 - remaining / maxf(0.01, float(entry.get("duration", DURATION)))
        var processing := active and progress < 0.98 and not bool(entry.get("completed", false))
        var speed := lerpf(float(entry["speed"]), 9.0 if processing else 0.0, blend)
        entry["speed"] = speed
        for part in entry["moving"]:
            if not reduced:
                part.rotate_x(speed * delta)
        var sweep: Node3D = entry["sweep"]
        sweep.visible = processing and not reduced
        if sweep.visible:
            var position := sweep.position
            position.z = lerpf(-0.23, 0.26, smoothstep(0.0, 1.0, fposmod(progress * 2.4, 1.0)))
            sweep.position = position
        var samples: Array = entry["samples"]
        for i in range(samples.size()):
            var sample: Node3D = samples[i]
            var origin: Vector3 = entry["sample_origins"][i]
            if not processing:
                sample.hide()
                sample.position = origin
                sample.rotation.y = 0.0
            elif sample.visible and not reduced:
                var phase := clampf(progress / 0.72, 0.0, 1.0)
                sample.position = origin + Vector3(0, sin(phase * PI) * 0.035, (phase - 0.5) * 0.09)
                sample.rotation.y = phase * TAU * 0.35
            elif reduced:
                sample.position = origin
                sample.rotation.y = 0.0
        var status: StandardMaterial3D = entry["status"]
        var lamp: StandardMaterial3D = entry["active"]
        var accent: Color = entry["accent"]
        var pending := int(entry["pending"])
        var goal := Color("#d98272") if active and not processing and int(entry["rejected"]) > 0 else (Color("#75c899") if active and not processing else accent)
        var energy := 1.25 if active else (0.75 if pending > 0 else 0.20)
        status.emission = status.emission.lerp(goal, blend)
        status.emission_energy_multiplier = lerpf(status.emission_energy_multiplier, energy, blend)
        lamp.emission_energy_multiplier = lerpf(lamp.emission_energy_multiplier, 1.2 if processing else 0.12, blend)

func reset() -> void:
    for entry in stations.values():
        _clear(entry)

func _clear(entry: Dictionary) -> void:
    entry["remaining"] = 0.0
    entry["completed"] = false
    entry["speed"] = 0.0
    entry["pending"] = 0
    entry["rejected"] = 0
    entry["amount"] = 0
    var sweep: Node3D = entry["sweep"]
    sweep.hide()
    for sample in entry["samples"]:
        sample.hide()
