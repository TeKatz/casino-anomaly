extends RefCounted
## Session-only inventory. No anomaly profile, run mode or autoload dependency.
const VALUES := ["1", "5", "25", "100"]
const START_KINDS := [2, 0, 3, 1, 1, 3, 2, 0, 0, 2, 1, 3, 3, 1, 0, 2, 2, 3, 0, 1]
const TOTAL := 20

var held := -1
var sorted: Dictionary = {}
var counts: Array[int] = [0, 0, 0, 0]

func kind(id: int) -> int:
    return int(START_KINDS[id]) if id >= 0 and id < TOTAL else -1

func pick(id: int) -> bool:
    if held != -1 or kind(id) < 0 or sorted.has(id):
        return false
    held = id
    return true

func deposit(target_kind: int) -> bool:
    if held < 0 or target_kind < 0 or target_kind >= VALUES.size() or kind(held) != target_kind:
        return false
    sorted[held] = true
    counts[target_kind] += 1
    held = -1
    return true

func return_held() -> int:
    var id := held
    held = -1
    return id

func is_complete() -> bool:
    return sorted.size() == TOTAL

func reset() -> void:
    held = -1
    sorted.clear()
    counts.assign([0, 0, 0, 0])
