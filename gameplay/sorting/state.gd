extends RefCounted
## Session-only inventory. Stable item IDs and a deterministic mixed batch.
const VALUES := ["1", "5", "10", "25", "100", "500"]
const PER_KIND := 20
const TOTAL := PER_KIND * 6
const CAPACITY := 5
const BATCH_SEED := 270219

var kinds: Array[int] = []
var held: Array[int] = []
var sorted: Dictionary = {}
var counts: Array[int] = []

func _init() -> void:
    reset()

func kind(id: int) -> int:
    return kinds[id] if id >= 0 and id < TOTAL else -1

func pick(id: int) -> bool:
    if held.size() >= CAPACITY or kind(id) < 0 or sorted.has(id) or held.has(id):
        return false
    held.append(id)
    return true

func matching(target_kind: int) -> int:
    var count := 0
    for id in held:
        if kind(id) == target_kind:
            count += 1
    return count

## Return the actual deposited IDs so visuals cannot diverge from inventory.
func deposit(target_kind: int) -> Array[int]:
    var moved: Array[int] = []
    if target_kind < 0 or target_kind >= VALUES.size():
        return moved
    var remaining: Array[int] = []
    for id in held:
        if kind(id) == target_kind:
            sorted[id] = true
            counts[target_kind] += 1
            moved.append(id)
        else:
            remaining.append(id)
    held = remaining
    return moved

func return_held() -> Array[int]:
    var ids: Array[int] = held.duplicate()
    held.clear()
    return ids

func is_complete() -> bool:
    return sorted.size() == TOTAL

func reset() -> void:
    held.clear()
    sorted.clear()
    counts.clear()
    kinds.clear()
    for k in range(VALUES.size()):
        counts.append(0)
        for i in range(PER_KIND):
            kinds.append(k)
    var rng := RandomNumberGenerator.new()
    rng.seed = BATCH_SEED
    for i in range(kinds.size() - 1, 0, -1):
        var j := rng.randi_range(0, i)
        var old := kinds[i]
        kinds[i] = kinds[j]
        kinds[j] = old
