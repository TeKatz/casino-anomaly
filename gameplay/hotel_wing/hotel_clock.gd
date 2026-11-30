extends Node3D
## Real local system time, independent of the hotel loop.
var _last_stamp := -1

func _ready() -> void:
    _refresh()

func _process(_delta: float) -> void:
    _refresh()

static func hand_angles(hour: int, minute: int, second: int) -> Vector3:
    var mins := float(minute) + float(second) / 60.0
    return Vector3(-TAU * (float(hour % 12) + mins / 60.0) / 12.0, -TAU * mins / 60.0, -TAU * float(second) / 60.0)

func _refresh() -> void:
    var now := Time.get_datetime_dict_from_system()
    var stamp: int = int(now["hour"]) * 3600 + int(now["minute"]) * 60 + int(now["second"])
    if stamp == _last_stamp:
        return
    _last_stamp = stamp
    var angles := hand_angles(now["hour"], now["minute"], now["second"])
    $HourHand.rotation.z = angles.x
    $MinuteHand.rotation.z = angles.y
    $SecondHand.rotation.z = angles.z
