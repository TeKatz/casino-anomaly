extends RefCounted
## Midnight Pool loop state. Mirrors the Hotel Wing simplified progression
## so the new area reuses established conventions without binding Casino saves.
const REQUIRED := 12
const TEST_ID := "midnight_pool_empty_basin"
const EmptyBasin = preload("res://gameplay/midnight_pool/empty_basin_anomaly.gd")
const ENTRIES: Array[Dictionary] = [{
	"id": TEST_ID,
	"title_en": "The Empty Basin", "title_de": "Das leere Becken",
	"category_en": "Midnight Pool", "category_de": "Mitternachtspool",
	"description_en": "The swimming pool has lost most of its water.", "description_de": "Das Schwimmbecken hat den Großteil seines Wassers verloren."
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
	# The pool's own anomaly definition drives the water level, keeping the
	# area-local effect out of the casino hall's global catalog.
	var handler = EmptyBasin.new()
	if id == TEST_ID:
		handler.apply(room, {})
	else:
		handler.revert(room, {})