extends RefCounted
## Hotel-only test progression. Never binds or writes the Casino profile/run.
const REQUIRED := 12
const TEST_ID := "hotel_wrong_room_number"
const ENTRIES: Array[Dictionary] = [{
    "id": TEST_ID,
    "title_en": "Wrong room number", "title_de": "Falsche Zimmernummer",
    "category_en": "Hotel Wing", "category_de": "Hoteltrakt",
    "description_en": "Room 206 displays 606 instead.", "description_de": "Zimmer 206 zeigt stattdessen 606."
}]

var streak := 0
var mistakes := 0
var completed := false
var anomaly_id := ""
var queued := false
var queued_id := ""
var rng := RandomNumberGenerator.new()

func _init() -> void:
    rng.randomize()

func next_id() -> String:
    if queued:
        var id := queued_id
        queued = false
        queued_id = ""
        return id
    return TEST_ID if rng.randf() < 0.5 else ""

func force_next(id: String) -> bool:
    if completed or (not id.is_empty() and id != TEST_ID):
        return false
    queued = true
    queued_id = id
    return true

func decide(is_anomaly: bool) -> Dictionary:
    if completed:
        return {}
    var correct := is_anomaly == (not anomaly_id.is_empty())
    if correct:
        streak += 1
    else:
        streak = 0
        mistakes += 1
    completed = streak >= REQUIRED
    return {"correct": correct, "completed": completed, "streak": streak}

func panel_text() -> String:
    return "12 / 12" if completed else "%02d / 12" % (streak + 1)

func apply(room: Node3D, id: String) -> void:
    var plaque := room.get_node("UpperFloor/EastDoor3/Joinery/RoomNumber") as Label3D
    plaque.text = "606" if id == TEST_ID else "206"
