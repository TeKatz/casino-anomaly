extends RefCounted
## Independent sorting economy. Stable chip IDs within each shift.
const VALUES := ["1", "5", "10", "25", "100", "500"]
const PER_KIND := 20
const TOTAL := PER_KIND * 6
const CAPACITY := 5
const BATCH_SEED := 270219
const PAY := 2
const SHIFT_BONUS := 40
const UPGRADES := {
    "pouch": {"cost": 18, "requires": ""},
    "basket": {"cost": 45, "requires": "pouch"},
    "cart": {"cost": 85, "requires": "basket"},
    "scoop": {"cost": 30, "requires": ""},
    "wide_scoop": {"cost": 55, "requires": "scoop"},
    "sorter": {"cost": 90, "requires": ""},
    "turbo": {"cost": 65, "requires": "sorter"}
}

var kinds: Array[int] = []
var held: Array[int] = []
var queued: Array[int] = []
var sorted: Dictionary = {}
var counts: Array[int] = []
var upgrades: Dictionary = {}
var wallet := 0
var lifetime_earned := 0
var shift := 1
var completed_shifts := 0

func _init() -> void:
    reset()

func kind(id: int) -> int:
    return kinds[id] if id >= 0 and id < TOTAL else -1

func capacity() -> int:
    if upgrades.has("cart"):
        return 35
    if upgrades.has("basket"):
        return 20
    if upgrades.has("pouch"):
        return 10
    return CAPACITY

func scoop_radius() -> float:
    return 0.72 if upgrades.has("wide_scoop") else (0.42 if upgrades.has("scoop") else 0.0)

func sorter_interval() -> float:
    return 0.16 if upgrades.has("turbo") else 0.48

func can_buy(id: String) -> bool:
    if not UPGRADES.has(id) or upgrades.has(id):
        return false
    var spec: Dictionary = UPGRADES[id]
    var requirement: String = spec["requires"]
    return wallet >= int(spec["cost"]) and (requirement.is_empty() or upgrades.has(requirement))

func buy(id: String) -> bool:
    if not can_buy(id):
        return false
    wallet -= int(UPGRADES[id]["cost"])
    upgrades[id] = true
    return true

func pick(id: int) -> bool:
    if held.size() >= capacity() or kind(id) < 0 or sorted.has(id) or held.has(id) or queued.has(id):
        return false
    held.append(id)
    return true

func matching(target_kind: int) -> int:
    var count := 0
    for id in held:
        if kind(id) == target_kind:
            count += 1
    return count

func _credit(amount: int) -> void:
    wallet += amount
    lifetime_earned += amount

func _mark_sorted(id: int) -> void:
    if sorted.has(id):
        return
    sorted[id] = true
    counts[kind(id)] += 1
    _credit(PAY)
    if is_complete():
        completed_shifts += 1
        _credit(SHIFT_BONUS)

func deposit(target_kind: int) -> Array[int]:
    var moved: Array[int] = []
    if target_kind < 0 or target_kind >= VALUES.size():
        return moved
    var remaining: Array[int] = []
    for id in held:
        if kind(id) == target_kind:
            _mark_sorted(id)
            moved.append(id)
        else:
            remaining.append(id)
    held = remaining
    return moved

func enqueue() -> int:
    if not upgrades.has("sorter"):
        return 0
    var amount := held.size()
    queued.append_array(held)
    held.clear()
    return amount

func process_one() -> int:
    if queued.is_empty() or not upgrades.has("sorter"):
        return -1
    var id: int = queued.pop_front()
    _mark_sorted(id)
    return id

func return_held() -> Array[int]:
    var ids: Array[int] = held.duplicate()
    held.clear()
    return ids

func is_complete() -> bool:
    return sorted.size() == TOTAL

func next_shift() -> bool:
    if not is_complete() or not held.is_empty() or not queued.is_empty():
        return false
    shift += 1
    _reset_batch()
    return true

func reset() -> void:
    wallet = 0
    lifetime_earned = 0
    shift = 1
    completed_shifts = 0
    upgrades.clear()
    _reset_batch()

func _reset_batch() -> void:
    held.clear()
    queued.clear()
    sorted.clear()
    counts.clear()
    kinds.clear()
    for k in range(VALUES.size()):
        counts.append(0)
        for i in range(PER_KIND):
            kinds.append(k)
    var rng := RandomNumberGenerator.new()
    rng.seed = BATCH_SEED + shift - 1
    for i in range(kinds.size() - 1, 0, -1):
        var j := rng.randi_range(0, i)
        var old := kinds[i]
        kinds[i] = kinds[j]
        kinds[j] = old
