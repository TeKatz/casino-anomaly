extends Node
## Short original procedural ceramic/plastic clacks. Uses shared SFX bus.
var player: AudioStreamPlayer
var sounds: Dictionary = {}
var rng := RandomNumberGenerator.new()
var last_machine_msec := -1000

func _ready() -> void:
    rng.randomize()
    player = AudioStreamPlayer.new()
    player.bus = "SFX"
    player.max_polyphony = 4
    player.volume_db = -12.0
    add_child(player)
    sounds["pick"] = _make(0.085, 1700.0, 0.32, 1)
    sounds["deposit"] = _make(0.13, 1150.0, 0.42, 3)
    sounds["buy"] = _make(0.19, 840.0, 0.12, 2)
    sounds["return"] = _make(0.11, 940.0, 0.28, 2)

func _make(duration: float, frequency: float, noise: float, taps: int) -> AudioStreamWAV:
    const RATE := 22050
    var count := int(duration * RATE)
    var data := PackedByteArray()
    data.resize(count * 2)
    for i in range(count):
        var t := float(i) / RATE
        var sample := 0.0
        for tap in range(taps):
            var age := t - float(tap) * 0.024
            if age >= 0.0:
                var env := exp(-age * 65.0) * minf(age * 1800.0, 1.0)
                sample += env * (sin(TAU * frequency * age) * 0.47 + sin(TAU * frequency * 1.79 * age) * 0.18 + rng.randf_range(-noise, noise))
        data.encode_s16(i * 2, int(clampf(sample * 0.62, -1.0, 1.0) * 32767))
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = RATE
    stream.data = data
    return stream

func play_event(id: String, machine: bool = false) -> void:
    if DisplayServer.get_name() == "headless" or not sounds.has(id):
        return
    if machine:
        var now := Time.get_ticks_msec()
        if now - last_machine_msec < 155:
            return
        last_machine_msec = now
    player.stream = sounds[id]
    player.pitch_scale = rng.randf_range(0.92, 1.10)
    player.play()
