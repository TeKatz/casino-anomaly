extends RefCounted
## Independent sorting economy. Stable chip IDs within each shift.
const VALUES := ["1", "5", "10", "25", "100", "500"]
const PER_KIND := 200
const TOTAL := PER_KIND * 6
const CAPACITY := 5
const BATCH_SEED := 270219
const PAY := 2
const SHIFT_BONUS := 40
# Verified face identities from the existing extracted card manifest.
const CARD_IDS := [24, 1, 2, 12, 13, 16, 19, 37, 14, 17, 20, 33, 15, 18, 21, 42]
const CARD_SUITS := ["♦", "♥", "♠", "♣"]
const CARD_RANKS := ["K", "Q", "J", "A"]
const UPGRADES := {
    "pouch": {"cost": 18, "requires": ""},
    "basket": {"cost": 45, "requires": "pouch"},
    "cart": {"cost": 85, "requires": "basket"},
    "scoop": {"cost": 30, "requires": ""},
    "wide_scoop": {"cost": 55, "requires": "scoop"},
    "sorter": {"cost": 90, "requires": ""},
    "turbo": {"cost": 65, "requires": "sorter"},
    "industrial_cart": {"cost": 950, "requires": "cart"},
    "vacuum": {"cost": 620, "requires": "wide_scoop"},
    "industrial_sorter": {"cost": 750, "requires": "turbo"}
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
var card_held := -1
var card_sorted: Dictionary = {}

func _init() -> void:
    reset()

func kind(id: int) -> int:
    return kinds[id] if id >= 0 and id < TOTAL else -1

func capacity() -> int:
    if upgrades.has("industrial_cart"):
        return 100
    if upgrades.has("cart"):
        return 35
    if upgrades.has("basket"):
        return 20
    if upgrades.has("pouch"):
        return 10
    return CAPACITY

func scoop_radius() -> float:
    if upgrades.has("vacuum"):
        return 1.25
    return 0.72 if upgrades.has("wide_scoop") else (0.42 if upgrades.has("scoop") else 0.0)

func sorter_interval() -> float:
    if upgrades.has("industrial_sorter"):
        return 0.065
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
    card_held = -1
    card_sorted.clear()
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

## JSON-safe snapshot. Economy is derived from completed work and purchases
## on restore, so a partially written or inconsistent save cannot double-pay.
func snapshot() -> Dictionary:
    return {"schema": 1, "total": TOTAL, "shift": shift,
        "upgrades": upgrades.keys(), "held": held.duplicate(),
        "queued": queued.duplicate(), "sorted": sorted.keys(),
        "card_held": card_held, "card_sorted": card_sorted.keys()}

func _integer(value: Variant, low: int, high: int) -> bool:
    return (value is int or value is float) and value >= low and value <= high and float(value) == floorf(float(value))

func restore(data: Variant) -> bool:
    if not data is Dictionary:
        return false
    if data.get("schema") != 1 or data.get("total") != TOTAL or not _integer(data.get("shift"), 1, 100000):
        return false
    var next_upgrades: Dictionary = {}
    var saved_upgrades: Variant = data.get("upgrades")
    if not saved_upgrades is Array or saved_upgrades.size() > UPGRADES.size():
        return false
    var spent := 0
    for id in saved_upgrades:
        if not id is String or not UPGRADES.has(id) or next_upgrades.has(id):
            return false
        next_upgrades[id] = true
        spent += int(UPGRADES[id]["cost"])
    for id in next_upgrades:
        var requirement: String = UPGRADES[id]["requires"]
        if not requirement.is_empty() and not next_upgrades.has(requirement):
            return false
    var seen: Dictionary = {}
    var lists: Dictionary = {}
    for key in ["held", "queued", "sorted"]:
        var raw: Variant = data.get(key)
        if not raw is Array or raw.size() > TOTAL:
            return false
        var clean: Array[int] = []
        for value in raw:
            if not _integer(value, 0, TOTAL - 1) or seen.has(int(value)):
                return false
            seen[int(value)] = true
            clean.append(int(value))
        lists[key] = clean
    var limit := CAPACITY
    for pair in [["pouch", 10], ["basket", 20], ["cart", 35], ["industrial_cart", 100]]:
        if next_upgrades.has(pair[0]):
            limit = int(pair[1])
    if lists["held"].size() > limit or (not lists["queued"].is_empty() and not next_upgrades.has("sorter")):
        return false
    var next_card_held: Variant = data.get("card_held", -1)
    var next_card_sorted: Variant = data.get("card_sorted", [])
    if not _integer(next_card_held, -1, CARD_IDS.size() - 1) or not next_card_sorted is Array or next_card_sorted.size() > CARD_IDS.size():
        return false
    var clean_cards: Dictionary = {}
    for value in next_card_sorted:
        if not _integer(value, 0, CARD_IDS.size() - 1) or int(value) == int(next_card_held) or clean_cards.has(int(value)):
            return false
        clean_cards[int(value)] = true
    var next_shift_number := int(data["shift"])
    var finished_count: int = lists["sorted"].size()
    var finished := finished_count == TOTAL
    var earned := (next_shift_number - 1) * (TOTAL * PAY + SHIFT_BONUS) + finished_count * PAY + (SHIFT_BONUS if finished else 0)
    if spent > earned:
        return false
    # Validation is complete. Only now replace the live state.
    shift = next_shift_number
    upgrades = next_upgrades
    _reset_batch()
    held.assign(lists["held"])
    queued.assign(lists["queued"])
    for id in lists["sorted"]:
        sorted[id] = true
        counts[kind(id)] += 1
    card_held = int(next_card_held)
    card_sorted = clean_cards
    lifetime_earned = earned
    wallet = earned - spent
    completed_shifts = shift - 1 + (1 if finished else 0)
    return true

func card_kind(id: int) -> int:
    return floori(float(id) / 4.0) if id >= 0 and id < CARD_IDS.size() else -1

func card_name(id: int) -> String:
    if card_kind(id) < 0:
        return ""
    return CARD_RANKS[id % 4] + CARD_SUITS[card_kind(id)]

func card_pick(id: int) -> bool:
    if card_held >= 0 or card_kind(id) < 0 or card_sorted.has(id):
        return false
    card_held = id
    return true

func card_deposit(suit: int) -> int:
    if card_held < 0 or card_kind(card_held) != suit:
        return -1
    var id := card_held
    card_sorted[id] = true
    card_held = -1
    return id

func card_return() -> int:
    var id := card_held
    card_held = -1
    return id
