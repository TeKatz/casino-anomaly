extends Node
## Original procedural sounds, generated once. Separate voices prevent the
## sorter from cutting off card, chip and UI feedback.
const RATE := 22050
var voices: Dictionary = {}
var sounds: Dictionary = {}
var rng := RandomNumberGenerator.new()
var machine: AudioStreamPlayer3D
var last_machine_msec := -1000

func _ready() -> void:
    rng.randomize()
    var specs := {
        "pick":[0.075, 2100.0, 0.35, 1, 86.0], "deposit":[0.16, 1050.0, 0.40, 4, 55.0],
        "return":[0.14, 700.0, 0.42, 3, 52.0], "buy":[0.22, 660.0, 0.05, 2, 24.0],
        "contract":[0.30, 990.0, 0.03, 3, 20.0], "card_pick":[0.12, 420.0, 0.66, 1, 38.0],
        "card_place":[0.10, 280.0, 0.50, 1, 45.0], "dice":[0.18, 780.0, 0.42, 5, 65.0],
        "cash":[0.19, 230.0, 0.52, 2, 30.0], "pack":[0.24, 450.0, 0.25, 4, 30.0],
        "feed":[0.22, 570.0, 0.45, 5, 35.0], "chute":[0.36, 380.0, 0.46, 7, 27.0],
        "machine_tick":[0.065, 410.0, 0.18, 1, 105.0], "reject":[0.19, 240.0, 0.25, 2, 36.0],
        "clean_start":[0.30, 145.0, 0.30, 2, 13.0], "clean_done":[0.20, 1180.0, 0.04, 2, 24.0],
        "scan_start":[0.24, 1550.0, 0.03, 2, 17.0], "scan_done":[0.19, 880.0, 0.04, 2, 25.0]
    }
    for id in specs:
        var spec: Array = specs[id]
        var voice := AudioStreamPlayer.new()
        voice.bus = "SFX"
        voice.max_polyphony = 2
        voice.volume_db = -23.0 if id == "machine_tick" else -12.0
        add_child(voice)
        voices[id] = voice
        var variants: Array[AudioStreamWAV] = []
        for i in range(3):
            variants.append(_make(float(spec[0]), float(spec[1]) * rng.randf_range(0.88, 1.12), float(spec[2]), int(spec[3]), float(spec[4])))
        sounds[id] = variants
    machine = AudioStreamPlayer3D.new()
    machine.bus = "SFX"
    machine.volume_db = -25.0
    machine.unit_size = 2.0
    machine.max_distance = 15.0
    machine.stream = _motor_loop()
    add_child(machine)

func _make(duration: float, frequency: float, noise: float, taps: int, decay: float) -> AudioStreamWAV:
    var count := int(duration * RATE)
    var data := PackedByteArray()
    data.resize(count * 2)
    var filtered := 0.0
    for i in range(count):
        var t := float(i) / RATE
        var sample := 0.0
        filtered = lerpf(filtered, rng.randf_range(-1.0, 1.0), 0.38)
        for tap in range(taps):
            var age := t - float(tap) * (duration * 0.65 / maxi(1, taps))
            if age >= 0.0:
                var env := exp(-age * decay) * minf(age * 1800.0, 1.0)
                sample += env * (sin(TAU * frequency * age) * 0.40 + sin(TAU * frequency * 1.79 * age) * 0.13 + filtered * noise)
        var tail := minf(1.0, (duration - t) * 150.0)
        data.encode_s16(i * 2, int(clampf(sample * 0.55 * tail, -1.0, 1.0) * 32767))
    return _stream(data)

func _stream(data: PackedByteArray) -> AudioStreamWAV:
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = RATE
    stream.data = data
    return stream

func _motor_loop() -> AudioStreamWAV:
    var data := PackedByteArray()
    data.resize(RATE * 2)
    for i in range(RATE):
        var t := float(i) / RATE
        var pulse := 0.65 + 0.35 * sin(TAU * 12.0 * t)
        var sample := (sin(TAU * 84.0 * t) * 0.38 + sin(TAU * 168.0 * t) * 0.12 + sin(TAU * 336.0 * t) * 0.04) * pulse
        data.encode_s16(i * 2, int(sample * 18000.0))
    var stream := _stream(data)
    stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    stream.loop_begin = 0
    stream.loop_end = RATE
    return stream

func set_machine(active: bool, at: Vector3, rate: float) -> void:
    if DisplayServer.get_name() == "headless" or machine == null:
        return
    machine.global_position = at
    machine.pitch_scale = clampf(0.75 + rate * 0.055, 0.75, 1.6)
    if active and not machine.playing:
        machine.play()
    elif not active and machine.playing:
        machine.stop()

func play_event(id: String, machine_event: bool = false) -> void:
    if DisplayServer.get_name() == "headless" or not sounds.has(id):
        return
    if machine_event:
        var now := Time.get_ticks_msec()
        if now - last_machine_msec < 210:
            return
        last_machine_msec = now
    var voice: AudioStreamPlayer = voices[id]
    var variants: Array = sounds[id]
    voice.stream = variants[rng.randi_range(0, variants.size() - 1)]
    voice.pitch_scale = rng.randf_range(0.94, 1.06)
    voice.play()
