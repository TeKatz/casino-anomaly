extends RefCounted
## Separate save namespace, independent of anomaly profiles.
const PATH := "user://casino_sorting_v1.json"
const State = preload("res://gameplay/sorting/state.gd")

static func _read(path: String) -> Variant:
    if not FileAccess.file_exists(path):
        return null
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return null
    var size := file.get_length()
    if size <= 0 or size > 200000:
        file.close()
        return null
    var parser := JSON.new()
    var error := parser.parse(file.get_as_text())
    file.close()
    return parser.data if error == OK else null

static func load_state(state: RefCounted, path: String = PATH) -> bool:
    for candidate in [path, path + ".bak"]:
        if state.call("restore", _read(candidate)):
            return true
    return false

static func save_state(state: RefCounted, path: String = PATH) -> bool:
    var temporary := path + ".tmp"
    var file := FileAccess.open(temporary, FileAccess.WRITE)
    if file == null:
        return false
    file.store_string(JSON.stringify(state.call("snapshot")))
    file.flush()
    var error := file.get_error()
    file.close()
    if error != OK:
        return false
    var target := ProjectSettings.globalize_path(path)
    var backup := target + ".bak"
    var temp := ProjectSettings.globalize_path(temporary)
    # Do not replace a good backup with a corrupt primary save.
    if FileAccess.file_exists(path):
        var validator := State.new()
        if validator.restore(_read(path)):
            if FileAccess.file_exists(path + ".bak") and DirAccess.remove_absolute(backup) != OK:
                return false
            if DirAccess.rename_absolute(target, backup) != OK:
                return false
        elif DirAccess.remove_absolute(target) != OK:
            return false
    if DirAccess.rename_absolute(temp, target) != OK:
        if FileAccess.file_exists(path + ".bak") and not FileAccess.file_exists(path):
            DirAccess.copy_absolute(backup, target)
        return false
    return true
