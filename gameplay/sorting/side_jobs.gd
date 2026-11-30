extends RefCounted
## Physical optional workstations. All rewards, inventory and save rules live in State.
const State = preload("res://gameplay/sorting/state.gd")
const Loc = preload("res://gameplay/localization.gd")
const WOOD = preload("res://assets/materials/bar_top_material.tres")
const PANEL = preload("res://assets/materials/lower_wall_material.tres")
const DICE_COLORS := [Color("#a92d3b"), Color("#ece3d1"), Color("#246d75")]
const CASH_COLORS := [Color("#a9c5a5"), Color("#8ab2ce"), Color("#d4ae8c")]
const KIND_NAMES := [["Ruby", "Ivory", "Jade"], ["10", "50", "100"]]
var stations: Array[Node3D] = []
var tables: Array[StaticBody3D] = []
var items: Array = []
var sources: Array = []
var trays: Array = []
var labels: Array = []
var materials: Array = []

func build(scene) -> void:
    for job in range(State.SIDE_COUNTS.size()):
        var root := Node3D.new()
        root.name = "DiceWorkshop" if job == 0 else "CashWorkshop"
        root.position = Vector3(-27.0 if job == 0 else -30.5, 0, -6.5)
        scene.work.add_child(root)
        stations.append(root)
        var table: StaticBody3D = scene.call("_body", root, Vector3(0, 0.47, 0), Vector3(2.12, 0.94, 1.48), 1)
        table.name = "WorkshopDesk"
        tables.append(table)
        scene.call("_box", table, Vector3.ZERO, Vector3(2.12, 0.94, 1.48), PANEL)
        scene.call("_box", table, Vector3(0, 0.47, 0), Vector3(2.20, 0.07, 1.52), WOOD)
        scene.call("_box", table, Vector3(-0.49, 0.518, 0), Vector3(0.98, 0.015, 1.32), scene.felt)
        scene.call("_box", table, Vector3(0.03, 0.54, 0), Vector3(0.025, 0.04, 1.34), scene.gold)
        scene.call("_plate", table, Loc.t("sorting.plate.dice" if job == 0 else "sorting.plate.cash", scene), Vector3(0, 0.32, 0.744), 0.0, Vector2(1.75, 0.22))
        var job_items: Array[StaticBody3D] = []
        var job_sources: Array[Vector3] = []
        var job_trays: Array[StaticBody3D] = []
        var job_labels: Array[Label3D] = []
        var job_materials: Array[Material] = []
        var colors: Array = DICE_COLORS if job == 0 else CASH_COLORS
        for kind in range(3):
            var tray: StaticBody3D = scene.call("_body", root, Vector3(0.55, 1.04, (float(kind) - 1.0) * 0.42), Vector3(0.89, 0.16, 0.38), 2)
            tray.name = "Output_%d" % kind
            tray.set_meta("sorting_side_job", job)
            tray.set_meta("sorting_side_bin", kind)
            var colored: Material = scene.call("_material", colors[kind], 0.45)
            job_materials.append(colored)
            scene.call("_box", tray, Vector3(0, -0.065, 0), Vector3(0.89, 0.04, 0.38), scene.gold)
            scene.call("_box", tray, Vector3(0, -0.035, 0), Vector3(0.83, 0.015, 0.32), colored)
            for edge in [-1.0, 1.0]:
                scene.call("_box", tray, Vector3(edge * 0.43, 0.015, 0), Vector3(0.025, 0.12, 0.38), WOOD)
                scene.call("_box", tray, Vector3(0, 0.015, edge * 0.18), Vector3(0.83, 0.12, 0.025), WOOD)
            var label: Label3D = scene.call("_plate", tray, KIND_NAMES[job][kind], Vector3(0.446, 0.012, 0), PI / 2.0, Vector2(0.34, 0.11), colors[kind], true)
            job_labels.append(label)
            job_trays.append(tray)
        for id in range(State.SIDE_COUNTS[job]):
            var at := Vector3(-0.93 + float(id % 5) * 0.18, 1.055 if job == 0 else 1.012, -0.49 + floorf(float(id) / 5.0) * 0.19)
            var size := Vector3(0.125, 0.125, 0.125) if job == 0 else Vector3(0.14, 0.035, 0.17)
            var item: StaticBody3D = scene.call("_body", root, at, size, 2)
            item.name = "Item_%02d" % id
            item.set_meta("sorting_side_job", job)
            item.set_meta("sorting_side_item", id)
            var face: MeshInstance3D = scene.call("_box", item, Vector3.ZERO, size if job == 0 else Vector3(0.14, 0.008, 0.17), scene.gold)
            face.name = "ItemFace"
            if job == 0:
                var pip_mat: Material = scene.call("_material", Color("#16171b"), 0.8)
                for offset in [Vector3(-0.030, 0.064, -0.030), Vector3(0.030, 0.064, 0.030), Vector3(0, 0.064, 0)]:
                    scene.call("_box", item, offset, Vector3(0.016, 0.002, 0.016), pip_mat)
            else:
                var number: Label3D = scene.call("_sign", item, "", Vector3(0, 0.006, 0), 0.0, 0.0012)
                number.name = "NoteValue"
                number.rotation.x = -PI / 2.0
                number.modulate = Color("#18322e")
                scene.call("_box", item, Vector3(0, 0.005, -0.066), Vector3(0.115, 0.002, 0.012), scene.gold)
                scene.call("_box", item, Vector3(0, 0.005, 0.066), Vector3(0.115, 0.002, 0.012), scene.gold)
            job_items.append(item)
            job_sources.append(at)
        items.append(job_items)
        sources.append(job_sources)
        trays.append(job_trays)
        labels.append(job_labels)
        materials.append(job_materials)

func sync(scene) -> void:
    var state: State = scene.state
    for job in range(stations.size()):
        var enabled := state.side_unlocked(job)
        stations[job].visible = enabled
        tables[job].collision_layer = 1 if enabled else 0
        var counts: Array[int] = [0, 0, 0]
        for kind in range(3):
            trays[job][kind].collision_layer = 2 if enabled else 0
        for id in range(items[job].size()):
            var item: StaticBody3D = items[job][id]
            var kind := state.side_kind(job, id)
            var face := item.get_node("ItemFace") as MeshInstance3D
            face.material_override = materials[job][kind]
            if job == 1:
                (item.get_node("NoteValue") as Label3D).text = KIND_NAMES[job][kind]
            var in_hand: bool = state.side_held_job == job and state.side_held.has(id)
            var sorted: bool = state.side_sorted[job].has(id)
            item.position = sources[job][id]
            item.visible = enabled and not in_hand
            item.collision_layer = 2 if enabled and not in_hand and not sorted else 0
            if sorted:
                var index := counts[kind]
                counts[kind] += 1
                var tray: StaticBody3D = trays[job][kind]
                item.position = tray.position + (Vector3((float(index % 4) - 1.5) * 0.16, 0.035 + floorf(float(index) / 8.0) * 0.13, (float(floori(float(index) / 4.0) % 2) - 0.5) * 0.15) if job == 0 else Vector3(0, 0.005 + float(index) * 0.010, 0))
        for kind in range(3):
            labels[job][kind].text = "%s  %d" % [KIND_NAMES[job][kind], counts[kind]]
