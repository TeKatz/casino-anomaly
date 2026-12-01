extends RefCounted
## Independent sorting economy. Stable chip IDs within each shift.
const VALUES := ["1", "5", "10", "25", "100", "500", "1000", "5000"]
const PER_KIND := 200
const TOTAL := 1200
const EXPANDED_BATCH := 2400
const MAX_BATCH := 4800
const LEGACY_SCHEDULE := 100000
const CAPACITY := 5
const BATCH_SEED := 270219
const PAY := 2
const SHIFT_BONUS := 40
# Verified face identities from the existing extracted card manifest.
# Original sixteen IDs stay stable for v1 saves; numbered cards use procedural faces.
const CARD_IDS := [24, 1, 2, 12, 13, 16, 19, 37, 14, 17, 20, 33, 15, 18, 21, 42, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1]
const CARD_SUITS := ["♦", "♥", "♠", "♣"]
const CARD_RANKS := ["K", "Q", "J", "A"]
const LEGACY_PRICES := {"pouch":18,"basket":45,"cart":85,"scoop":30,"wide_scoop":55,"sorter":90,"turbo":65,"industrial_cart":950,"vacuum":620,"industrial_sorter":750}
const UPGRADES := {
    "pouch": {"cost":60,"requires":"","shift":1,"category":"Transport","name":"Pouch","desc":"Carry 10 chips"},
    "basket": {"cost":180,"requires":"pouch","shift":1,"category":"Transport","name":"Basket","desc":"Carry 20 chips"},
    "large_basket": {"cost":320,"requires":"basket","shift":1,"category":"Transport","name":"Large Basket","desc":"Carry 28 chips"},
    "cart": {"cost":550,"requires":"basket","shift":1,"category":"Transport","name":"Cart","desc":"Carry 35 chips"},
    "heavy_cart": {"cost":1600,"requires":"cart","shift":3,"category":"Transport","name":"Heavy Cart","desc":"Carry 65 chips"},
    "industrial_cart": {"cost":4500,"requires":"cart","shift":5,"category":"Transport","name":"Industrial Cart","desc":"Carry 100 chips"},
    "container_cart": {"cost":10000,"requires":"industrial_cart","shift":9,"category":"Transport","name":"Container Cart","desc":"Carry 180 chips"},
    "freight_cart": {"cost":18000,"requires":"container_cart","shift":14,"category":"Transport","name":"Freight Cart","desc":"Carry 300 chips"},
    "scoop": {"cost":120,"requires":"","shift":1,"category":"Collection","name":"Scoop","desc":"Collect within 0.30 m"},
    "wide_scoop": {"cost":450,"requires":"scoop","shift":2,"category":"Collection","name":"Wide Scoop","desc":"Collect within 0.50 m"},
    "precision_grabber": {"cost":900,"requires":"wide_scoop","shift":3,"category":"Collection","name":"Precision Grabber","desc":"Collect within 0.65 m"},
    "vacuum": {"cost":3500,"requires":"wide_scoop","shift":5,"category":"Collection","name":"Vacuum","desc":"Collect within 0.85 m"},
    "vacuum_plus": {"cost":5500,"requires":"vacuum","shift":7,"category":"Collection","name":"Vacuum Plus","desc":"Collect within 1.05 m"},
    "industrial_vacuum": {"cost":10000,"requires":"vacuum_plus","shift":10,"category":"Collection","name":"Industrial Vacuum","desc":"Collect within 1.30 m"},
    "auto_collector": {"cost":18000,"requires":"industrial_vacuum","shift":15,"category":"Collection","name":"Auto Collector","desc":"Collect within 1.65 m"},
    "collector_max": {"cost":26000,"requires":"auto_collector","shift":20,"category":"Collection","name":"Collector XL","desc":"Collect within 2.00 m"},
    "sorter": {"cost":2500,"requires":"cart","shift":2,"category":"Automation","name":"Basic Sorter","desc":"20-chip buffer; 1 chip/sec"},
    "turbo": {"cost":3000,"requires":"sorter","shift":4,"category":"Automation","name":"Commercial Sorter","desc":"60-chip buffer; 2.5 chips/sec"},
    "industrial_sorter": {"cost":9000,"requires":"turbo","shift":7,"category":"Automation","name":"Industrial Sorter","desc":"240-chip buffer; 9 chips/sec"},
    "hopper_1": {"cost":600,"requires":"sorter","shift":3,"category":"Automation","name":"Hopper Capacity 1","desc":"+20 buffer slots"},
    "hopper_2": {"cost":1100,"requires":"hopper_1","shift":5,"category":"Automation","name":"Hopper Capacity 2","desc":"+20 buffer slots"},
    "hopper_3": {"cost":2000,"requires":"hopper_2","shift":7,"category":"Automation","name":"Hopper Capacity 3","desc":"+20 buffer slots"},
    "hopper_4": {"cost":3500,"requires":"hopper_3","shift":9,"category":"Automation","name":"Hopper Capacity 4","desc":"+50 buffer slots"},
    "hopper_5": {"cost":6000,"requires":"hopper_4","shift":11,"category":"Automation","name":"Hopper Capacity 5","desc":"+50 buffer slots"},
    "motor_1": {"cost":800,"requires":"sorter","shift":3,"category":"Automation","name":"Motor Speed 1","desc":"+0.35 chips/sec"},
    "motor_2": {"cost":1500,"requires":"motor_1","shift":5,"category":"Automation","name":"Motor Speed 2","desc":"+0.35 chips/sec"},
    "motor_3": {"cost":2600,"requires":"motor_2","shift":7,"category":"Automation","name":"Motor Speed 3","desc":"+0.35 chips/sec"},
    "motor_4": {"cost":4200,"requires":"motor_3","shift":9,"category":"Automation","name":"Motor Speed 4","desc":"+0.9 chips/sec"},
    "motor_5": {"cost":7000,"requires":"motor_4","shift":11,"category":"Automation","name":"Motor Speed 5","desc":"+0.9 chips/sec"},
    "dual_channel": {"cost":12000,"requires":"industrial_sorter","shift":10,"category":"Automation","name":"Dual Channel","desc":"+5 chips/sec"},
    "auto_feed": {"cost":7000,"requires":"turbo","shift":8,"category":"Automation","name":"Auto Feed","desc":"Top up sorter automatically while nearby"},
    "precision_scanner": {"cost":6000,"requires":"turbo","shift":6,"category":"Automation","name":"Precision Scanner","desc":"Automatically treats suspect chips"},
    "cleaner": {"cost":800,"requires":"","shift":3,"category":"Services","name":"Chip Cleaning Kit","desc":"Clean up to 20 chips; +2 CR per cleaned chip"},
    "cleaner_plus": {"cost":2400,"requires":"cleaner","shift":5,"category":"Services","name":"Cleaning Plus","desc":"Clean entire hand; +2 CR per cleaned chip"},
    "inspection": {"cost":900,"requires":"","shift":3,"category":"Services","name":"Inspection Kit","desc":"Inspect up to 20 chips; +2 CR per inspected chip"},
    "inspection_plus": {"cost":2800,"requires":"inspection","shift":6,"category":"Services","name":"Inspection Plus","desc":"Inspect entire hand; +3 CR per inspected chip"},
    "packaging": {"cost":1500,"requires":"","shift":4,"category":"Services","name":"Packaging Rack","desc":"Pack 3 racks per use; +20 CR per rack"},
    "packaging_plus": {"cost":4000,"requires":"packaging","shift":7,"category":"Services","name":"Packaging Line","desc":"Pack all ready racks; +30 CR per rack"},
    "card_kit": {"cost":400,"requires":"","shift":2,"category":"Services","name":"Card Kit","desc":"+2 CR per sorted card"},
    "card_kit_plus": {"cost":1800,"requires":"card_kit","shift":5,"category":"Services","name":"Card Workshop","desc":"+3 CR per sorted card"},
    "contract_bonus": {"cost":2200,"requires":"","shift":5,"category":"Services","name":"Contract License","desc":"+50 CR per claimed contract"},
    "contract_bonus_plus": {"cost":6000,"requires":"contract_bonus","shift":9,"category":"Services","name":"Premium Contract License","desc":"+100 CR per claimed contract"},
    "work_lighting": {"cost":500,"requires":"","shift":2,"category":"Cosmetics","name":"Work Lighting","desc":"Brighter task lights"},
    "luxury_lighting": {"cost":1800,"requires":"work_lighting","shift":5,"category":"Cosmetics","name":"Luxury Lighting","desc":"Warm gold task lights"},
    "tray_trim": {"cost":700,"requires":"","shift":2,"category":"Cosmetics","name":"Tray Trim","desc":"Gold status lighting on trays"},
    "premium_trim": {"cost":2300,"requires":"tray_trim","shift":6,"category":"Cosmetics","name":"Premium Trim","desc":"Turquoise status lighting on trays"},
    "dice_station": {"cost":1500,"requires":"","shift":4,"category":"Workspace","name":"Dice Workshop","desc":"Open a physical dice sorting station"},
    "dice_batch": {"cost":2800,"requires":"dice_station","shift":6,"category":"Services","name":"Dice Handling Kit","desc":"Carry up to 5 dice at once"},
    "cash_station": {"cost":4000,"requires":"","shift":7,"category":"Workspace","name":"Cash Processing","desc":"Open a physical banknote sorting station"},
    "cash_batch": {"cost":7500,"requires":"cash_station","shift":10,"category":"Services","name":"Banknote Carrier","desc":"Carry up to 8 notes at once"},
    "freight_cart_xl": {"cost":42000,"requires":"freight_cart","shift":24,"category":"Transport","name":"Freight Cart XL","desc":"Carry 600 chips"},
    "collector_pro": {"cost":48000,"requires":"collector_max","shift":28,"category":"Collection","name":"Collector Pro","desc":"Collect within 2.80 m"},
    "hopper_6": {"cost":14000,"requires":"hopper_5","shift":16,"category":"Automation","name":"Hopper Capacity 6","desc":"+50 buffer slots"},
    "hopper_7": {"cost":24000,"requires":"hopper_6","shift":23,"category":"Automation","name":"Hopper Capacity 7","desc":"+50 buffer slots"},
    "motor_6": {"cost":16000,"requires":"motor_5","shift":18,"category":"Automation","name":"Motor Speed 6","desc":"+0.9 chips/sec"},
    "motor_7": {"cost":28000,"requires":"motor_6","shift":25,"category":"Automation","name":"Motor Speed 7","desc":"+0.9 chips/sec"},
    "sorter_pro": {"cost":55000,"requires":"dual_channel","shift":30,"category":"Automation","name":"Executive Sorter","desc":"+220 buffer slots; +8 chips/sec"},
    "gravity_feed": {"cost":16000,"requires":"turbo","shift":3,"category":"Automation","name":"Gravity Feed","desc":"Feed the existing sorter from the upper floor"},
    "freight_cart_max": {"cost":62000,"requires":"freight_cart_xl","shift":1,"work":115000,"category":"Transport","name":"Freight Carrier","desc":"Carry 800 chips"},
    "collector_elite": {"cost":65000,"requires":"collector_pro","shift":1,"work":120000,"category":"Collection","name":"Collector Elite","desc":"Collect within 3.40 m"},
    "hopper_8": {"cost":22000,"requires":"hopper_7","shift":1,"work":85000,"category":"Automation","name":"Reinforced Hopper","desc":"+120 buffer slots"},
    "hopper_9": {"cost":38000,"requires":"hopper_8","shift":1,"work":135000,"category":"Automation","name":"Bulk Hopper","desc":"+180 buffer slots"},
    "motor_8": {"cost":26000,"requires":"motor_7","shift":1,"work":90000,"category":"Automation","name":"High-Torque Drive","desc":"+4 chips/sec"},
    "motor_9": {"cost":42000,"requires":"motor_8","shift":1,"work":140000,"category":"Automation","name":"Precision Drive","desc":"+6 chips/sec"},
    "sorter_elite": {"cost":80000,"requires":"sorter_pro","shift":1,"work":160000,"category":"Automation","name":"Elite Sorter","desc":"+300 buffer slots; +10 chips/sec"},
    "cleaner_pro": {"cost":12500,"requires":"cleaner_plus","shift":1,"work":24000,"category":"Services","name":"Ultrasonic Retrofit","desc":"Clean full hand much faster; +3 CR per dirty chip"},
    "inspection_pro": {"cost":14500,"requires":"inspection_plus","shift":1,"work":30000,"category":"Services","name":"Optical Scan Array","desc":"Inspect full hand much faster; +3 CR per suspect chip"},
    "returns_pro": {"cost":11000,"requires":"inspection_pro","shift":1,"work":40000,"category":"Services","name":"Bulk Returns","desc":"Process full hand; +4 CR per damaged or foreign chip"},
    "packaging_pro": {"cost":12000,"requires":"packaging_plus","shift":1,"work":28000,"category":"Services","name":"Rack Press","desc":"Pack every ready rack; +20 CR per rack"},
    "selective_collector": {"cost":90000,"requires":"collector_elite","shift":1,"work":200000,"category":"Collection","name":"Selective Collection","desc":"Switch between bulk pickup and matching denomination / service pickup."},
    "prewash_module": {"cost":120000,"requires":"sorter_pro","shift":1,"work":320000,"category":"Automation","name":"Inline Prewash","desc":"Clean dirty chips during sorting; no separate cleaning trip."},
    "audit_module": {"cost":160000,"requires":"precision_scanner","shift":1,"work":480000,"category":"Automation","name":"Authentication Gate","desc":"Authenticate unknown chips and eject counterfeits automatically."},
    "reclaim_module": {"cost":225000,"requires":"sorter_elite","shift":1,"work":750000,"category":"Automation","name":"Rejection Chute","desc":"Process damaged and foreign chips through the sorter."},
    "cleaner_lab": {"cost":95000,"requires":"cleaner_pro","shift":1,"work":185000,"mastery":"quality","mastery_target":3000,"category":"Cleaning","name":"Adaptive Wash","desc":"Heavy cleaning loads process in half the time."},
    "inspection_lab": {"cost":110000,"requires":"inspection_pro","shift":1,"work":225000,"mastery":"quality","mastery_target":6000,"category":"Inspection","name":"Spectral Analysis","desc":"Inspection cycles are twice as fast; premium audit pay."},
    "dispatch_line": {"cost":180000,"requires":"packaging_pro","shift":1,"work":400000,"mastery":"pack","mastery_target":500,"category":"Packaging","name":"Dispatch Conveyor","desc":"Automatically packs ready racks during ongoing sorting."},
    "crate_seal": {"cost":260000,"requires":"dispatch_line","shift":1,"work":900000,"mastery":"pack","mastery_target":5000,"category":"Packaging","name":"Certified Crates","desc":"Every ten packed racks earn an additional 200 CR."},
    "premium_service": {"cost":300000,"requires":"contract_bonus_plus","shift":1,"work":600000,"mastery":"machine","mastery_target":150000,"category":"Services","name":"Executive Contract","desc":"Specialized shift contracts pay an additional 1,000 CR."},
    "showroom_finish": {"cost":350000,"requires":"premium_trim","shift":1,"work":1000000,"mastery":"archive","mastery_target":6,"category":"Cosmetics","name":"Signature Workshop","desc":"Cool showroom lighting and platinum tray accents."},
    "production_profile": {"cost":350000,"requires":"reclaim_module","shift":1,"work":1050000,"mastery":"machine","mastery_target":250000,"category":"Automation","name":"Production Controller","desc":"Choose integrated quality work or a 30% faster clean-chip express lane."},
    "heritage_finish": {"cost":850000,"requires":"showroom_finish","shift":1,"work":1600000,"mastery":"archive","mastery_target":12,"category":"Cosmetics","name":"Heritage Workshop","desc":"Warm museum lighting and royal violet tray accents."}
}
const RANKS := ["Trainee", "Casino Attendant", "Sorting Specialist", "Floor Supervisor", "Operations Manager", "Casino Director", "Senior Director", "Casino Executive", "Legend"]
const CONTRACT_TARGETS := [200, 150, 16, 10, 3, 24, 600, 300, 24, 30, 1, 500, 6, 40]
const CONTRACT_REWARDS := [120, 100, 160, 180, 100, 180, 220, 260, 180, 240, 450, 300, 280, 320]
const SIDE_COUNTS := [24, 30]
const SIDE_NAMES := ["Dice", "Banknotes"]
const SIDE_LICENSES := ["dice_station", "cash_station"]
const SIDE_UPGRADES := ["dice_batch", "cash_batch"]
# Reserved schema-6 IDs: keep decoding historical purchases and earned credits.
# Never introduced, purchasable or playable in the chip-only career.
const RETIRED_UPGRADES := ["card_kit", "card_kit_plus", "dice_station", "dice_batch", "cash_station", "cash_batch"]
const RETIRED_CONTRACTS := [2, 5, 8, 9]

# Depth additions are opt-in per delivery schedule; migration never rewrites an active shift.
const ARCHIVE_NAMES := ["Founders", "Ruby Gala", "Midnight", "Golden Crown", "Jade Club", "Silver Jubilee", "Royal Flush", "Blue Moon", "Grand Prix", "Ivory Reserve", "Black Diamond", "Centenary"]
const AWARDS := [
    {"metric":"work","target":20000,"reward":2500},
    {"metric":"quality","target":3000,"reward":4000},
    {"metric":"pack","target":500,"reward":7500},
    {"metric":"archive","target":6,"reward":12000},
    {"metric":"machine","target":150000,"reward":15000},
    {"metric":"work","target":500000,"reward":25000},
    {"metric":"pack","target":5000,"reward":35000},
    {"metric":"archive","target":12,"reward":50000},
    {"metric":"work","target":1000000,"reward":50000},
    {"metric":"work","target":2000000,"reward":100000}
]
var depth_after := LEGACY_SCHEDULE
var archive: Dictionary = {}
var depth_awards: Dictionary = {}
var selective_pickup := false
var express_mode := false

func depth_active() -> bool:
    return shift > depth_after

func archive_variant(id: int) -> int:
    return (id * 17 + shift * 7 + wave * 5 + kind(id) * 3) % ARCHIVE_NAMES.size()

func mastery_value(metric: String) -> int:
    match metric:
        "work": return manual_total + machine_total
        "machine": return machine_total
        "quality": return career_quality
        "pack": return packed_total
        "archive": return archive.size()
    return 0

func award_progress(index: int) -> int:
    return mastery_value(str(AWARDS[index]["metric"]))

func grant_mastery() -> int:
    if depth_after == LEGACY_SCHEDULE:
        return 0
    var reward := 0
    for i in range(AWARDS.size()):
        if not depth_awards.has(i) and award_progress(i) >= int(AWARDS[i]["target"]):
            depth_awards[i] = true
            reward += int(AWARDS[i]["reward"])
    if reward > 0:
        _bonus(reward)
    return reward

func matches_pickup(anchor: int, candidate: int) -> bool:
    if not selective_pickup or not upgrades.has("selective_collector"):
        return true
    var service := service_category(anchor)
    return service_category(candidate) == service and (not service.is_empty() or kind(anchor) == kind(candidate))

func machine_accepts(id: int) -> bool:
    if not needs_service(id):
        return true
    if express_mode and upgrades.has("production_profile"):
        return false
    match condition(id):
        "Dirty": return upgrades.has("prewash_module")
        "Suspect": return upgrades.has("precision_scanner") or upgrades.has("audit_module")
        "Counterfeit": return upgrades.has("audit_module")
        "Damaged", "Foreign": return upgrades.has("reclaim_module")
    return false

func machine_eligible_count() -> int:
    var count := 0
    for id in held:
        if machine_accepts(id):
            count += 1
    return count

func shift_focus() -> String:
    if not depth_active() or content_tier() < 3:
        return "standard"
    match shift_type():
        "Weekend Rush": return "bulk"
        "Tournament Cleanup": return "low"
        "VIP Night": return "vip"
        "Maintenance Shift": return "wash"
        "Grand Casino Event": return "audit"
        "Jackpot Aftermath": return "rare"
    return "standard"

var kinds: Array[int] = []
var held: Array[int] = []
var queued: Array[int] = []
var sorted: Dictionary = {}
var counts: Array[int] = []
var target_counts: Array[int] = []
var upgrades: Dictionary = {}
var wallet := 0
var lifetime_earned := 0
var shift := 1
var wave := 1
var legacy_until := 0
# Preserve every existing delivery and its deterministic chip IDs on migration.
var expansion_after := 12
var large_schedule_after := LEGACY_SCHEDULE
var mega_schedule_after := LEGACY_SCHEDULE
var long_schedule_after := LEGACY_SCHEDULE
# Completed but unpacked racks survive automatic deliveries and shift changes.
var rack_backlog := 0
var value25_shift := 0
var packed_counts: Array[int] = []
var packed_total := 0
var pack_shift := 0
var quality_shift := 0
var career_quality := 0
var rejected: Dictionary = {}
var rejected_total := 0
var collectibles_total := 0
var vip_total := 0
var deck_packed := false
var decks_total := 0
var side_sorted: Array[Dictionary] = [{}, {}]
var side_held: Array[int] = []
var side_held_job := -1
var side_totals: Array[int] = [0, 0]
var completed_shifts := 0
var spent := 0
var extra_earned := 0
var manual_total := 0
var machine_total := 0
var cards_total := 0
var manual_shift := 0
var treated: Dictionary = {}
var claimed: Dictionary = {}
var legacy_batch := false
var card_held := -1
var card_sorted: Dictionary = {}

func _init() -> void:
    reset()

func kind(id: int) -> int:
    return kinds[id] if id >= 0 and id < kinds.size() else -1

func capacity() -> int:
    for pair in [["freight_cart_max", 800], ["freight_cart_xl", 600], ["freight_cart", 300], ["container_cart", 180], ["industrial_cart", 100], ["heavy_cart", 65], ["cart", 35], ["large_basket", 28], ["basket", 20], ["pouch", 10]]:
        if upgrades.has(pair[0]):
            return int(pair[1])
    return CAPACITY

func scoop_radius() -> float:
    for pair in [["collector_elite", 3.4], ["collector_pro", 2.8], ["collector_max", 2.0], ["auto_collector", 1.65], ["industrial_vacuum", 1.30], ["vacuum_plus", 1.05], ["vacuum", 0.85], ["precision_grabber", 0.65], ["wide_scoop", 0.50], ["scoop", 0.30]]:
        if upgrades.has(pair[0]):
            return float(pair[1])
    return 0.0

func sorter_capacity() -> int:
    if not upgrades.has("sorter"):
        return 0
    var limit := 240 if upgrades.has("industrial_sorter") else (60 if upgrades.has("turbo") else 20)
    for i in range(1, 10):
        if upgrades.has("hopper_%d" % i):
            limit += 20 if i <= 3 else (50 if i <= 7 else (120 if i == 8 else 180))
    if upgrades.has("sorter_pro"):
        limit += 220
    if upgrades.has("sorter_elite"):
        limit += 300
    return limit

func sorter_interval() -> float:
    var rate := 9.0 if upgrades.has("industrial_sorter") else (2.5 if upgrades.has("turbo") else 1.0)
    for i in range(1, 10):
        if upgrades.has("motor_%d" % i):
            rate += 0.35 if i <= 3 else (0.9 if i <= 7 else (4.0 if i == 8 else 6.0))
    if upgrades.has("dual_channel"):
        rate += 5.0
    if upgrades.has("sorter_pro"):
        rate += 8.0
    if upgrades.has("sorter_elite"):
        rate += 10.0
    if not queued.is_empty() and needs_service(queued[0]):
        # Integrated processing consumes throughput; the express lane is a
        # real alternative rather than a second unconditional speed bonus.
        rate *= 0.60
    elif upgrades.has("production_profile") and express_mode:
        rate *= 1.30
    return 1.0 / rate

func staff_level() -> int:
    var xp := manual_total * 2 + machine_total + cards_total * 5 + packed_total * 10 + (side_totals[0] + side_totals[1]) * 3
    return 1 + floori(sqrt(float(xp) / 120.0))

func staff_rank() -> String:
    var level := staff_level()
    var index := 0
    for threshold in [5, 10, 20, 30, 50, 75, 100, 150]:
        if level >= threshold:
            index += 1
    return RANKS[index]

static func _job_type(number: int, cutoff: int) -> String:
    if number < 3:
        return "Regular Shift"
    if number > cutoff and number >= 12 and (number - 12) % 6 == 0:
        return "Jackpot Aftermath"
    return ["Weekend Rush", "Tournament Cleanup", "VIP Night", "Maintenance Shift", "Grand Casino Event"][(number - 3) % 5]

static func _job_total(number: int, cutoff: int, expansion: int = 12, large_after: int = LEGACY_SCHEDULE, mega_after: int = LEGACY_SCHEDULE, long_after: int = LEGACY_SCHEDULE) -> int:
    if number > mega_after:
        if number > long_after:
            # The first two shifts retain the established introduction.
            # Later shifts grow in total workload, never in live physics proxies.
            var long_sizes := [4800, 10000, 24000, 48000, 72000, 96000, 120000, 144000]
            return int(long_sizes[number - 1]) if number <= long_sizes.size() else (192000 if number >= 12 else 144000)
        var mega_sizes := [4800, 10000, 18000, 26000, 36000, 48000]
        return int(mega_sizes[number - 1]) if number <= mega_sizes.size() else 60000
    if number > large_after:
        var sizes := [2400, 6000, 10000, 15000, 20000, 25000]
        return int(sizes[number - 1]) if number <= sizes.size() else 30000
    var base := _base_job_total(number, cutoff)
    if number <= maxi(expansion, 12) or number <= cutoff:
        return base
    # Add deliveries gradually, not physics bodies. Cap individual shifts.
    var tier := mini(8, 1 + floori(float(number - 13) / 5.0))
    return mini(20000, base + tier * TOTAL)

static func _base_job_total(number: int, cutoff: int) -> int:
    if number <= cutoff:
        return TOTAL
    match _job_type(number, cutoff):
        "Weekend Rush": return 2000
        "Tournament Cleanup": return 3500
        "VIP Night": return 1500
        "Maintenance Shift": return 2500
        "Grand Casino Event": return 5000
        "Jackpot Aftermath": return 10000
    return TOTAL

func shift_type() -> String:
    return "Regular Shift" if legacy_batch else _job_type(shift, legacy_until)

func shift_total() -> int:
    return _job_total(shift, legacy_until, expansion_after, large_schedule_after, mega_schedule_after, long_schedule_after)

func batch_limit() -> int:
    return MAX_BATCH if shift > mega_schedule_after else (EXPANDED_BATCH if shift > large_schedule_after else TOTAL)

func start_expanded_career() -> void:
    reset()
    large_schedule_after = 0
    mega_schedule_after = 0
    long_schedule_after = 0
    depth_after = 0
    _reset_batch()

func wave_count() -> int:
    return ceili(float(shift_total()) / batch_limit())

func batch_size() -> int:
    return mini(batch_limit(), shift_total() - (wave - 1) * batch_limit())

func shift_done() -> int:
    return (wave - 1) * batch_limit() + sorted.size()

func is_shift_complete() -> bool:
    return wave == wave_count() and is_complete()

static func _previous_work(number: int, cutoff: int, expansion: int = 12, large_after: int = LEGACY_SCHEDULE, mega_after: int = LEGACY_SCHEDULE, long_after: int = LEGACY_SCHEDULE) -> int:
    var amount := 0
    for previous in range(1, number):
        amount += _job_total(previous, cutoff, expansion, large_after, mega_after, long_after)
    return amount

static func _content_tier(number: int, large_after: int) -> int:
    return number * 2 - 1 if number > large_after else number

func content_tier() -> int:
    return _content_tier(shift, large_schedule_after)

func quota(k: int) -> int:
    return target_counts[k] if k >= 0 and k < target_counts.size() else 0

func _build_quotas() -> void:
    target_counts.assign([200, 200, 200, 200, 200, 200, 0, 0])
    if content_tier() < 3 or legacy_batch:
        _scale_quotas()
        return
    match shift_type():
        "Weekend Rush": target_counts.assign([220, 220, 220, 200, 180, 160, 0, 0])
        "Tournament Cleanup": target_counts.assign([280, 260, 220, 180, 140, 120, 0, 0])
        "VIP Night": target_counts.assign([120, 140, 160, 180, 280, 320, 0, 0])
        "Maintenance Shift": target_counts.assign([190, 190, 190, 210, 210, 210, 0, 0])
        "Grand Casino Event": target_counts.assign([150, 150, 180, 220, 240, 260, 0, 0])
        "Jackpot Aftermath": target_counts.assign([160, 180, 200, 220, 220, 220, 0, 0])
    if content_tier() >= 5:
        target_counts[4] -= 50
        target_counts[5] -= 50
        target_counts[6] = 100
    if content_tier() >= 8:
        target_counts[4] -= 40
        target_counts[5] -= 40
        target_counts[7] = 80
    # Late-career waves alternate between high-denomination and bulk deliveries.
    if shift > maxi(expansion_after, 12) and not legacy_batch:
        var source := 0 if wave % 2 == 0 else 5
        var destination := 7 if wave % 2 == 0 else 1
        var transfer := mini(45, target_counts[source])
        target_counts[source] -= transfer
        target_counts[destination] += transfer
    if depth_active() and content_tier() >= 5:
        # Distinct loads within a shift, without changing its total or active body count.
        var from_kind := 5 if wave % 2 == 0 else 0
        var to_kind := 0 if wave % 2 == 0 else 6
        if shift_focus() == "low":
            from_kind = 4
            to_kind = 1
        elif shift_focus() in ["vip", "rare"]:
            from_kind = 1
            to_kind = 7 if content_tier() >= 8 else 6
        var transfer := mini(80, target_counts[from_kind])
        target_counts[from_kind] -= transfer
        target_counts[to_kind] += transfer
    _scale_quotas()

func _scale_quotas() -> void:
    if batch_size() != TOTAL:
        var remaining := batch_size()
        var eligible: Array[int] = []
        for k in range(target_counts.size()):
            if target_counts[k] > 0:
                eligible.append(k)
            target_counts[k] = floori(float(target_counts[k] * batch_size()) / TOTAL)
            remaining -= target_counts[k]
        for i in range(remaining):
            target_counts[eligible[i % eligible.size()]] += 1

func card_count() -> int:
    return 16 if content_tier() < 3 or legacy_batch else CARD_IDS.size()

func ready_racks() -> int:
    return rack_backlog + _local_ready_racks()

func _local_ready_racks() -> int:
    var amount := 0
    for k in range(VALUES.size()):
        amount += maxi(0, floori(float(counts[k] - rejected_by_kind(k)) / 100.0) - packed_counts[k])
    return amount

func package_racks() -> int:
    if not station_open("pack"):
        return 0
    var remaining := ready_racks() if upgrades.has("packaging_plus") else (3 if upgrades.has("packaging") else 1)
    var packed := mini(rack_backlog, remaining)
    rack_backlog -= packed
    remaining -= packed
    for k in range(VALUES.size()):
        var available := maxi(0, floori(float(counts[k] - rejected_by_kind(k)) / 100.0) - packed_counts[k])
        var amount := mini(available, remaining)
        packed_counts[k] += amount
        packed += amount
        remaining -= amount
    if packed > 0:
        var previous_crates := floori(float(packed_total) / 10.0)
        packed_total += packed
        pack_shift += packed
        if upgrades.has("crate_seal"):
            _bonus((floori(float(packed_total) / 10.0) - previous_crates) * 200)
        _bonus(packed * (10 + (20 if upgrades.has("packaging") else 0) + (30 if upgrades.has("packaging_plus") else 0) + (20 if upgrades.has("packaging_pro") else 0)))
    if packed > 0:
        grant_mastery()
    return packed

var rejected_kind_cache: Array[int] = []
var rejected_cache_size := -1

func rejected_by_kind(k: int) -> int:
    if rejected_cache_size != rejected.size() or rejected_kind_cache.size() != VALUES.size():
        rejected_kind_cache.resize(VALUES.size())
        rejected_kind_cache.fill(0)
        for id in rejected:
            var denomination := kind(int(id))
            if denomination >= 0:
                rejected_kind_cache[denomination] += 1
        rejected_cache_size = rejected.size()
    return rejected_kind_cache[k] if k >= 0 and k < VALUES.size() else 0

func _record_rejection(id: int) -> void:
    if rejected.has(id):
        return
    rejected_by_kind(0)
    rejected[id] = true
    rejected_kind_cache[kind(id)] += 1
    rejected_cache_size = rejected.size()

func can_package_deck() -> bool:
    return station_open("pack") and station_open("cards") and not deck_packed and card_sorted.size() == card_count()

func package_deck() -> bool:
    if not can_package_deck():
        return false
    deck_packed = true
    decks_total += 1
    _bonus(80 if card_count() == 52 else 30)
    return true

func side_unlocked(_job: int) -> bool:
    # Historical licences are retained in saves, not active gameplay.
    return false

func side_kind(job: int, id: int) -> int:
    if job < 0 or job >= SIDE_COUNTS.size() or id < 0 or id >= SIDE_COUNTS[job]:
        return -1
    return (id * 7 + shift * 5 + job) % 3

func side_capacity(job: int) -> int:
    if not side_unlocked(job):
        return 0
    return (5 if job == 0 else 8) if upgrades.has(SIDE_UPGRADES[job]) else 1

func side_pick(job: int, id: int) -> bool:
    if not side_unlocked(job) or side_kind(job, id) < 0 or side_sorted[job].has(id) or side_held.has(id) or (side_held_job >= 0 and side_held_job != job) or side_held.size() >= side_capacity(job):
        return false
    side_held_job = job
    side_held.append(id)
    return true

func side_deposit(job: int, kind_index: int) -> int:
    if job != side_held_job or not side_unlocked(job) or kind_index < 0 or kind_index > 2:
        return 0
    var remaining: Array[int] = []
    var amount := 0
    for id in side_held:
        if side_kind(job, id) == kind_index:
            side_sorted[job][id] = true
            side_totals[job] += 1
            _bonus(3 if job == 0 else 4)
            amount += 1
        else:
            remaining.append(id)
    side_held = remaining
    if side_held.is_empty():
        side_held_job = -1
    return amount

func side_return() -> bool:
    if side_held.is_empty():
        return false
    side_held.clear()
    side_held_job = -1
    return true

func condition(id: int) -> String:
    if content_tier() < 3 or legacy_batch or kind(id) < 0:
        return ""
    var roll := (id * 73 + shift * 31 + (wave - 1) * 17) % 100
    var threshold := 18 if shift_type() == "Maintenance Shift" else 8
    var suspects := 6
    var damage := 4
    var foreign := 3
    var rare_period := 997
    var vip_threshold := 96 if shift_type() == "VIP Night" else 99
    if depth_active():
        match shift_focus():
            "bulk":
                threshold = 3
                suspects = 3
            "low":
                threshold = 5
                damage = 8
            "vip":
                threshold = 4
                vip_threshold = 88
                rare_period = 383
            "wash":
                threshold = 30 if wave % 2 == 1 else 22
                suspects = 4
            "audit":
                suspects = 15
                foreign = 8
            "rare":
                rare_period = 173
                suspects = 10
        # The archive has priority over ordinary quality outcomes. It remains rare.
        if content_tier() >= 5 and (id * 193 + shift * 137 + wave * 31) % rare_period == 0:
            return "Commemorative"
    if roll < threshold:
        return "Dirty"
    if roll < threshold + suspects:
        return "Counterfeit" if content_tier() >= 5 and (roll == threshold + 1 or (depth_active() and shift_focus() == "audit" and roll == threshold + 4)) else "Suspect"
    if content_tier() >= 4 and roll < threshold + suspects + damage:
        return "Damaged"
    if content_tier() >= 6 and roll < threshold + suspects + damage + foreign:
        return "Foreign"
    if not depth_active() and content_tier() >= 5 and (id * 193 + shift * 137 + wave * 31) % 997 == 0:
        return "Commemorative"
    if roll >= vip_threshold:
        return "VIP"
    return ""

func condition_hint(id: int) -> String:
    var condition_name := condition(id)
    return "Suspect" if condition_name == "Counterfeit" else condition_name

func needs_service(id: int) -> bool:
    return condition(id) in ["Dirty", "Suspect", "Counterfeit", "Damaged", "Foreign"] and not treated.has(id)

## Expose only actionable categories, never the hidden counterfeit result.
func service_category(id: int) -> String:
    if not needs_service(id):
        return ""
    match condition_hint(id):
        "Dirty": return "Dirty"
        "Suspect": return "Suspect"
        "Damaged", "Foreign": return "Reject"
    return ""

func held_service_count(service: String) -> int:
    var amount := 0
    for id in held:
        if service_category(id) == service:
            amount += 1
    return amount

func service_limit(service: String) -> int:
    if service == "Reject" and upgrades.has("returns_pro"):
        return capacity()
    var kit := "cleaner" if service == "Dirty" else "inspection"
    return capacity() if upgrades.has(kit + "_plus") else (20 if upgrades.has(kit) else 5)

func service_held(service: String = "", eligible: Array[int] = []) -> int:
    var count := 0
    var limit := service_limit(service)
    var remaining: Array[int] = []
    for id in held:
        var condition_name := condition(id)
        var matches_service := service.is_empty() or condition_name == service or (service == "Suspect" and condition_name == "Counterfeit") or (service == "Reject" and condition_name in ["Damaged", "Foreign"])
        if count >= limit or not needs_service(id) or not matches_service or (not eligible.is_empty() and not eligible.has(id)):
            remaining.append(id)
            continue
        treated[id] = true
        count += 1
        quality_shift += 1
        career_quality += 1
        if condition_name in ["Counterfeit", "Damaged", "Foreign"]:
            _record_rejection(id)
            rejected_total += 1
            _mark_sorted(id)
        else:
            remaining.append(id)
    held = remaining
    grant_mastery()
    return count

func ready_matching(target_kind: int) -> int:
    var count := 0
    for id in held:
        if kind(id) == target_kind and not needs_service(id):
            count += 1
    return count

func contract_target(index: int) -> int:
    if depth_active():
        match index:
            1:
                if shift_focus() == "low":
                    return mini(2400, maxi(150, floori(float(shift_total()) * 0.02)))
            3:
                if shift_focus() in ["wash", "audit"]:
                    return mini(900, maxi(10, floori(float(shift_total()) * 0.018)))
            4:
                if shift_focus() == "bulk":
                    return mini(60, maxi(3, floori(float(shift_total()) / 1800.0)))
    match index:
        2: return card_count()
        6: return mini(12000 if shift > long_schedule_after else 6000, maxi(600, floori(shift_total() * 0.35)))
        7: return mini(10000 if shift > long_schedule_after else 3000, maxi(300, floori(shift_total() * 0.20)))
        10: return shift_total()
        11: return mini(3000, maxi(500, floori(shift_total() * 0.25)))
        12: return mini(20, maxi(6, floori(shift_total() / 500.0)))
        13: return mini(180, maxi(40, floori(shift_total() * 0.035)))
    return CONTRACT_TARGETS[index]

func contract_progress(index: int) -> int:
    match index:
        0: return manual_shift
        1: return value25_shift
        2: return card_sorted.size()
        3: return quality_shift
        4: return pack_shift
        5: return side_sorted[0].size() + side_sorted[1].size()
        6, 10: return shift_done()
        7: return shift_done() - manual_shift
        8: return side_sorted[0].size()
        9: return side_sorted[1].size()
        11: return manual_shift
        12: return pack_shift
        13: return quality_shift
    return 0

func contract_reward(index: int) -> int:
    var scale_bonus := maxi(0, contract_target(index) - CONTRACT_TARGETS[index]) if index in [6, 7, 11, 12, 13] else 0
    if index == 10:
        scale_bonus = floori(float(shift_total()) * 0.12)
    var specialty_bonus := 0
    if depth_active():
        var focus := shift_focus()
        if (index in [3, 13] and focus in ["wash", "audit"]) or (index in [4, 12] and focus == "bulk") or (index == 1 and focus == "low") or (index in [6, 7] and focus in ["vip", "rare"]):
            specialty_bonus = 500 + maxi(0, contract_target(index) - CONTRACT_TARGETS[index]) * (10 if index in [4, 12] else 2) + (1000 if upgrades.has("premium_service") else 0)
    return CONTRACT_REWARDS[index] + specialty_bonus + scale_bonus + (140 if index == 2 and card_count() > 16 else 0) + (50 if upgrades.has("contract_bonus") else 0) + (100 if upgrades.has("contract_bonus_plus") else 0)

func contract_available(index: int) -> bool:
    if index < 0 or index >= CONTRACT_TARGETS.size() or index in RETIRED_CONTRACTS:
        return false
    match index:
        6: return shift >= 2
        7: return content_tier() >= 3 and upgrades.has("sorter")
        8: return side_unlocked(0)
        9: return side_unlocked(1)
        10: return content_tier() >= 5
        11: return content_tier() >= 5
        12: return content_tier() >= 7 and station_open("pack")
        13: return content_tier() >= 6 and not legacy_batch
    if index == 2:
        return station_open("cards")
    if index == 4:
        return station_open("pack")
    if index == 3:
        return content_tier() >= 3 and not legacy_batch
    if index == 5:
        return side_unlocked(0) or side_unlocked(1)
    return index >= 0 and index < CONTRACT_TARGETS.size()

func claim_contract(index: int) -> bool:
    if not contract_available(index) or claimed.has(index) or contract_progress(index) < contract_target(index):
        return false
    claimed[index] = true
    _bonus(contract_reward(index))
    return true

func _bonus(amount: int) -> void:
    extra_earned += amount
    _credit(amount)

# A station needed by the current shift must always be available, even
# if a player skipped the optional introduction or migrated an old save.
func station_open(station: String) -> bool:
    match station:
        "pack": return manual_total + machine_total >= 150 or shift >= 2 or packed_total > 0
        "cards", "dice", "cash": return false
        "sorter": return upgrades.has("sorter")
        "quality": return content_tier() >= 3 or career_quality > 0
        "returns": return content_tier() >= 4 or rejected_total > 0
        "collection": return content_tier() >= 5 or collectibles_total > 0
    return false

func unlock_work(id: String) -> int:
    if id == "gravity_feed":
        return 6000
    if not UPGRADES.has(id):
        return 0
    if UPGRADES[id].has("work"):
        return int(UPGRADES[id]["work"])
    var tier := int(UPGRADES[id]["shift"])
    var goals := [0, 0, 500, 1400, 2400, 3500, 5000, 7000, 8500, 10000, 12000, 14000, 16000, 18000, 20000, 23000, 26000, 29000, 32000, 35000, 38000, 41000, 44000, 47000, 50000, 54000, 58000, 62000, 66000, 70000, 75000]
    return int(goals[mini(tier, goals.size() - 1)])

func upgrade_mastery_met(id: String) -> bool:
    if not UPGRADES.has(id):
        return false
    var spec: Dictionary = UPGRADES[id]
    return not spec.has("mastery") or mastery_value(str(spec["mastery"])) >= int(spec["mastery_target"])

func upgrade_milestone_met(id: String) -> bool:
    if not UPGRADES.has(id):
        return false
    var spec: Dictionary = UPGRADES[id]
    if not upgrade_mastery_met(id):
        return false
    if id == "gravity_feed" or spec.has("work"):
        return manual_total + machine_total >= unlock_work(id)
    if shift >= int(spec["shift"]):
        return true
    return large_schedule_after != LEGACY_SCHEDULE and manual_total + machine_total >= unlock_work(id)

func ready_contract_count() -> int:
    var amount := 0
    for index in range(CONTRACT_TARGETS.size()):
        if contract_available(index) and not claimed.has(index) and contract_progress(index) >= contract_target(index):
            amount += 1
    return amount

func upgrade_introduced(id: String) -> bool:
    if id in RETIRED_UPGRADES or not UPGRADES.has(id):
        return false
    if upgrades.has(id):
        return true
    if not upgrade_milestone_met(id):
        return false
    var spec: Dictionary = UPGRADES[id]
    var requirement: String = spec["requires"]
    if not requirement.is_empty() and not upgrades.has(requirement):
        return false
    match id:
        "pouch": return true
        "scoop", "basket": return upgrades.has("pouch") or shift >= 2
        "large_basket", "cart": return manual_total + machine_total >= 150 or shift >= 2
        "cleaner", "inspection", "cleaner_plus", "inspection_plus", "cleaner_pro", "inspection_pro": return station_open("quality")
        "returns_pro": return station_open("returns")
        "packaging", "packaging_plus", "packaging_pro": return station_open("pack")
    return true

func can_buy(id: String) -> bool:
    if not UPGRADES.has(id) or upgrades.has(id) or not upgrade_introduced(id):
        return false
    var spec: Dictionary = UPGRADES[id]
    var requirement: String = spec["requires"]
    return upgrade_milestone_met(id) and wallet >= int(spec["cost"]) and (requirement.is_empty() or upgrades.has(requirement))

func buy(id: String) -> bool:
    if not can_buy(id):
        return false
    wallet -= int(UPGRADES[id]["cost"])
    spent += int(UPGRADES[id]["cost"])
    upgrades[id] = true
    grant_mastery()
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

func _mark_sorted(id: int, by_machine: bool = false) -> void:
    if sorted.has(id):
        return
    sorted[id] = true
    counts[kind(id)] += 1
    if kind(id) == 3 and not rejected.has(id):
        value25_shift += 1
    _credit(PAY)
    if by_machine:
        machine_total += 1
    else:
        manual_total += 1
        manual_shift += 1
    match condition(id):
        "Dirty": _bonus((2 if upgrades.has("cleaner") else 0) + (2 if upgrades.has("cleaner_plus") else 0) + (3 if upgrades.has("cleaner_pro") else 0))
        "Suspect", "Counterfeit", "Damaged", "Foreign":
            _bonus((2 if upgrades.has("inspection") else 0) + (3 if upgrades.has("inspection_plus") else 0) + (3 if upgrades.has("inspection_pro") else 0) + (2 if upgrades.has("inspection_lab") else 0) + (4 if upgrades.has("returns_pro") and condition(id) in ["Damaged", "Foreign"] else 0))
        "VIP":
            vip_total += 1
            _bonus(5)
        "Commemorative":
            collectibles_total += 1
            var variant := archive_variant(id)
            if depth_active():
                if not archive.has(variant):
                    _bonus(250)
                archive[variant] = int(archive.get(variant, 0)) + 1
            _bonus(20)
    if is_shift_complete():
        completed_shifts += 1
        _credit(SHIFT_BONUS)
        if depth_active():
            _bonus(maxi(40, floori(float(shift_total()) * 0.025)))
    if upgrades.has("dispatch_line") and (sorted.size() % 100 == 0 or is_complete()):
        package_racks()
    grant_mastery()

func deposit(target_kind: int) -> Array[int]:
    var moved: Array[int] = []
    if target_kind < 0 or target_kind >= VALUES.size():
        return moved
    var remaining: Array[int] = []
    for id in held:
        if kind(id) == target_kind and not needs_service(id):
            _mark_sorted(id)
            moved.append(id)
        else:
            remaining.append(id)
    held = remaining
    return moved

func enqueue() -> int:
    if not upgrades.has("sorter"):
        return 0
    var amount := 0
    var remaining: Array[int] = []
    for id in held:
        if queued.size() >= sorter_capacity() or not machine_accepts(id):
            remaining.append(id)
            continue
        # Old precision scanner keeps its immediate treatment; new modules
        # resolve their work when the chip is actually processed.
        if needs_service(id) and condition(id) == "Suspect" and upgrades.has("precision_scanner") and not upgrades.has("audit_module"):
            treated[id] = true
            quality_shift += 1
            career_quality += 1
        queued.append(id)
        amount += 1
    held = remaining
    return amount

func process_one() -> int:
    if queued.is_empty() or not upgrades.has("sorter"):
        return -1
    var id: int = queued.pop_front()
    if needs_service(id):
        treated[id] = true
        quality_shift += 1
        career_quality += 1
        if condition(id) in ["Counterfeit", "Damaged", "Foreign"]:
            _record_rejection(id)
            rejected_total += 1
    _mark_sorted(id, true)
    return id

func return_held() -> Array[int]:
    var ids: Array[int] = held.duplicate()
    held.clear()
    return ids

func is_complete() -> bool:
    return sorted.size() == batch_size()

func next_shift() -> bool:
    if not is_complete() or not held.is_empty() or not queued.is_empty():
        return false
    rack_backlog += _local_ready_racks()
    if wave < wave_count():
        wave += 1
        _reset_batch(false)
        return true
    shift += 1
    wave = 1
    legacy_batch = false
    _reset_batch()
    return true

func reset() -> void:
    wallet = 0
    lifetime_earned = 0
    shift = 1
    wave = 1
    legacy_until = 0
    expansion_after = 12
    large_schedule_after = LEGACY_SCHEDULE
    mega_schedule_after = LEGACY_SCHEDULE
    long_schedule_after = LEGACY_SCHEDULE
    depth_after = LEGACY_SCHEDULE
    archive.clear()
    depth_awards.clear()
    selective_pickup = false
    express_mode = false
    rack_backlog = 0
    packed_total = 0
    career_quality = 0
    rejected_total = 0
    collectibles_total = 0
    vip_total = 0
    decks_total = 0
    side_totals.assign([0, 0])
    completed_shifts = 0
    spent = 0
    extra_earned = 0
    manual_total = 0
    machine_total = 0
    cards_total = 0
    legacy_batch = false
    upgrades.clear()
    _reset_batch()

func _reset_batch(new_shift: bool = true) -> void:
    if new_shift:
        manual_shift = 0
        value25_shift = 0
        quality_shift = 0
        pack_shift = 0
        deck_packed = false
        claimed.clear()
        card_held = -1
        card_sorted.clear()
        side_sorted = [{}, {}]
        side_held.clear()
        side_held_job = -1
    packed_counts.resize(VALUES.size())
    packed_counts.fill(0)
    rejected.clear()
    rejected_cache_size = -1
    treated.clear()
    held.clear()
    queued.clear()
    sorted.clear()
    counts.clear()
    kinds.clear()
    _build_quotas()
    for k in range(VALUES.size()):
        counts.append(0)
        for i in range(quota(k)):
            kinds.append(k)
    var rng := RandomNumberGenerator.new()
    rng.seed = BATCH_SEED + shift - 1 + (wave - 1) * 100003
    for i in range(kinds.size() - 1, 0, -1):
        var j := rng.randi_range(0, i)
        var old := kinds[i]
        kinds[i] = kinds[j]
        kinds[j] = old

## JSON-safe snapshot. Economy is derived from completed work and purchases
## on restore, so a partially written or inconsistent save cannot double-pay.
func snapshot() -> Dictionary:
    return {"schema": 7, "depth_after": depth_after, "archive": archive.duplicate(), "depth_awards": depth_awards.keys(), "selective_pickup": selective_pickup, "express_mode": express_mode, "long_schedule_after": long_schedule_after, "rack_backlog": rack_backlog, "total": TOTAL, "shift": shift, "wave": wave, "legacy_until": legacy_until, "expansion_after": expansion_after, "large_schedule_after": large_schedule_after, "mega_schedule_after": mega_schedule_after, "value25_shift": value25_shift, "packed_counts": packed_counts.duplicate(), "packed_total": packed_total, "pack_shift": pack_shift, "quality_shift": quality_shift, "career_quality": career_quality, "rejected": rejected.keys(), "rejected_total": rejected_total, "collectibles_total": collectibles_total, "vip_total": vip_total, "deck_packed": deck_packed, "decks_total": decks_total,
        "side_held": side_held.duplicate(), "side_held_job": side_held_job, "side_sorted": [side_sorted[0].keys(), side_sorted[1].keys()], "side_totals": side_totals.duplicate(), "spent": spent, "extra_earned": extra_earned,
        "manual_total": manual_total, "machine_total": machine_total, "cards_total": cards_total, "manual_shift": manual_shift,
        "treated": treated.keys(), "claimed": claimed.keys(), "legacy_batch": legacy_batch,
        "upgrades": upgrades.keys(), "held": held.duplicate(),
        "queued": queued.duplicate(), "sorted": sorted.keys(),
        "card_held": card_held, "card_sorted": card_sorted.keys()}

func _integer(value: Variant, low: int, high: int) -> bool:
    return (value is int or value is float) and value >= low and value <= high and float(value) == floorf(float(value))

func restore(data: Variant) -> bool:
    if not data is Dictionary:
        return false
    # Godot JSON decodes numbers as floats; normalize only after checking
    # integrality. Array membership on Variant values is type-sensitive.
    if not _integer(data.get("schema"), 1, 7) or not _integer(data.get("total"), TOTAL, TOTAL) or not _integer(data.get("shift"), 1, 100000):
        return false
    var schema_version := int(data["schema"])
    var next_upgrades: Dictionary = {}
    var saved_upgrades: Variant = data.get("upgrades")
    if not saved_upgrades is Array or saved_upgrades.size() > UPGRADES.size():
        return false
    var legacy := schema_version == 1
    var old_schedule := schema_version < 3
    var next_shift_number := int(data["shift"])
    var cutoff: Variant = next_shift_number if old_schedule else data.get("legacy_until")
    if not _integer(cutoff, 0, next_shift_number):
        return false
    var expansion: Variant = data.get("expansion_after") if schema_version >= 4 else maxi(12, next_shift_number)
    if not _integer(expansion, 12, maxi(12, next_shift_number)):
        return false
    var large_after: Variant = data.get("large_schedule_after") if schema_version >= 5 else next_shift_number
    if not _integer(large_after, 0, LEGACY_SCHEDULE) or (int(large_after) > next_shift_number and int(large_after) != LEGACY_SCHEDULE):
        return false
    var mega_after: Variant = data.get("mega_schedule_after") if schema_version >= 6 else next_shift_number
    if not _integer(mega_after, 0, LEGACY_SCHEDULE) or (int(mega_after) > next_shift_number and int(mega_after) != LEGACY_SCHEDULE):
        return false
    # Schema 6 and earlier keep every historical shift and the current
    # delivery exactly as it was. The new schedule starts on the next shift.
    var long_after: Variant = data.get("long_schedule_after") if schema_version >= 7 else (next_shift_number if int(mega_after) != LEGACY_SCHEDULE else LEGACY_SCHEDULE)
    if not _integer(long_after, 0, LEGACY_SCHEDULE) or (int(long_after) > next_shift_number and int(long_after) != LEGACY_SCHEDULE):
        return false
    var delivery_limit := MAX_BATCH if next_shift_number > int(mega_after) else (EXPANDED_BATCH if next_shift_number > int(large_after) else TOTAL)
    var job_total := _job_total(next_shift_number, int(cutoff), int(expansion), int(large_after), int(mega_after), int(long_after))
    var next_wave: Variant = 1 if old_schedule else data.get("wave")
    if not _integer(next_wave, 1, ceili(float(job_total) / delivery_limit)):
        return false
    var active_size := mini(delivery_limit, job_total - (int(next_wave) - 1) * delivery_limit)
    var calculated_spent := 0
    for id in saved_upgrades:
        if not id is String or not UPGRADES.has(id) or next_upgrades.has(id):
            return false
        next_upgrades[id] = true
        if legacy and not LEGACY_PRICES.has(id):
            return false
        calculated_spent += int(LEGACY_PRICES[id] if legacy else UPGRADES[id]["cost"])
    for id in next_upgrades:
        var requirement: String = UPGRADES[id]["requires"]
        if not requirement.is_empty() and not next_upgrades.has(requirement) and id != "sorter":
            return false
    var seen: Dictionary = {}
    var lists: Dictionary = {}
    for key in ["held", "queued", "sorted"]:
        var raw: Variant = data.get(key)
        if not raw is Array or raw.size() > active_size:
            return false
        var clean: Array[int] = []
        for value in raw:
            if not _integer(value, 0, active_size - 1) or seen.has(int(value)):
                return false
            seen[int(value)] = true
            clean.append(int(value))
        lists[key] = clean
    var limit := CAPACITY
    for pair in [["pouch", 10], ["basket", 20], ["large_basket", 28], ["cart", 35], ["heavy_cart", 65], ["industrial_cart", 100], ["container_cart", 180], ["freight_cart", 300], ["freight_cart_xl", 600], ["freight_cart_max", 800]]:
        if next_upgrades.has(pair[0]):
            limit = maxi(limit, int(pair[1]))
    if lists["held"].size() > limit or (not lists["queued"].is_empty() and not next_upgrades.has("sorter")):
        return false
    var saved_card_limit: int = 16 if legacy or _content_tier(next_shift_number, int(large_after)) < 3 or bool(data.get("legacy_batch", false)) else CARD_IDS.size()
    var next_card_held: Variant = data.get("card_held", -1)
    var next_card_sorted: Variant = data.get("card_sorted", [])
    if not _integer(next_card_held, -1, saved_card_limit - 1) or not next_card_sorted is Array or next_card_sorted.size() > saved_card_limit:
        return false
    var clean_cards: Dictionary = {}
    for value in next_card_sorted:
        if not _integer(value, 0, saved_card_limit - 1) or int(value) == int(next_card_held) or clean_cards.has(int(value)):
            return false
        clean_cards[int(value)] = true
    var finished_count: int = lists["sorted"].size()
    var shift_work := (int(next_wave) - 1) * delivery_limit + finished_count
    var finished := shift_work == job_total
    var total_sorted := _previous_work(next_shift_number, int(cutoff), int(expansion), int(large_after), int(mega_after), int(long_after)) + shift_work
    var earned := total_sorted * PAY + (next_shift_number - 1 + (1 if finished else 0)) * SHIFT_BONUS
    var next_spent: Variant = calculated_spent if legacy else data.get("spent")
    var next_extra: Variant = 0 if legacy else data.get("extra_earned")
    var next_manual: Variant = total_sorted if legacy else data.get("manual_total")
    var next_machine: Variant = 0 if legacy else data.get("machine_total")
    var next_manual_shift: Variant = finished_count if legacy else data.get("manual_shift")
    var next_cards: Variant = clean_cards.size() if legacy else data.get("cards_total")
    if not _integer(next_extra, 0, 1000000000) or not _integer(next_spent, 0, earned + int(next_extra)):
        return false
    if not _integer(next_manual, 0, total_sorted) or not _integer(next_machine, 0, total_sorted) or int(next_manual) + int(next_machine) != total_sorted or not _integer(next_manual_shift, 0, shift_work) or not _integer(next_cards, clean_cards.size(), next_shift_number * CARD_IDS.size()):
        return false
    var extra_lists: Dictionary = {}
    for key in ["treated", "claimed"]:
        var raw: Variant = [] if legacy else data.get(key)
        var upper := active_size - 1 if key == "treated" else CONTRACT_TARGETS.size() - 1
        if not raw is Array or raw.size() > upper + 1:
            return false
        var clean: Dictionary = {}
        for value in raw:
            if not _integer(value, 0, upper) or clean.has(int(value)):
                return false
            clean[int(value)] = true
        extra_lists[key] = clean
    if not legacy and not data.get("legacy_batch") is bool:
        return false
    if not old_schedule and not _integer(data.get("value25_shift"), 0, shift_work):
        return false
    var next_packed: Variant = data.get("packed_counts", [])
    var next_packed_total: Variant = data.get("packed_total", 0)
    if not next_packed is Array or (not next_packed.is_empty() and next_packed.size() != VALUES.size()) or not _integer(next_packed_total, 0, floori(float(total_sorted) / 100.0)):
        return false
    var next_backlog: Variant = data.get("rack_backlog", 0)
    if not _integer(next_backlog, 0, floori(float(total_sorted) / 100.0) - int(next_packed_total)):
        return false
    for amount in next_packed:
        if not _integer(amount, 0, floori(float(active_size) / 100.0)):
            return false
    var next_side_sorted: Variant = data.get("side_sorted", [[], []])
    var next_side_totals: Variant = data.get("side_totals", [0, 0])
    var next_side_held: Variant = data.get("side_held", [])
    var next_side_job: Variant = data.get("side_held_job", -1)
    if not next_side_sorted is Array or next_side_sorted.size() != SIDE_COUNTS.size() or not next_side_totals is Array or next_side_totals.size() != SIDE_COUNTS.size() or not next_side_held is Array or not _integer(next_side_job, -1, 1):
        return false
    var clean_side: Array[Dictionary] = [{}, {}]
    for job in range(SIDE_COUNTS.size()):
        var raw: Variant = next_side_sorted[job]
        if not raw is Array or raw.size() > SIDE_COUNTS[job] or not _integer(next_side_totals[job], raw.size(), next_shift_number * SIDE_COUNTS[job]):
            return false
        if not raw.is_empty() and not next_upgrades.has(SIDE_LICENSES[job]):
            return false
        for id in raw:
            if not _integer(id, 0, SIDE_COUNTS[job] - 1) or clean_side[job].has(int(id)):
                return false
            clean_side[job][int(id)] = true
    if next_side_held.is_empty() != (int(next_side_job) == -1):
        return false
    var clean_side_held: Array[int] = []
    if int(next_side_job) >= 0:
        var job := int(next_side_job)
        var carry_limit := (5 if job == 0 else 8) if next_upgrades.has(SIDE_UPGRADES[job]) else 1
        if not next_upgrades.has(SIDE_LICENSES[job]) or next_side_held.size() > carry_limit:
            return false
        for id in next_side_held:
            if not _integer(id, 0, SIDE_COUNTS[job] - 1) or clean_side[job].has(int(id)) or clean_side_held.has(int(id)):
                return false
            clean_side_held.append(int(id))
    var next_rejected: Variant = data.get("rejected", [])
    var clean_rejected: Dictionary = {}
    if not next_rejected is Array or next_rejected.size() > finished_count:
        return false
    for id in next_rejected:
        if not _integer(id, 0, active_size - 1) or not lists["sorted"].has(int(id)) or clean_rejected.has(int(id)):
            return false
        clean_rejected[int(id)] = true
    var next_rejected_total: Variant = data.get("rejected_total", clean_rejected.size())
    var next_collectibles: Variant = data.get("collectibles_total", 0)
    var next_vip: Variant = data.get("vip_total", 0)
    var next_quality: Variant = data.get("quality_shift", 0)
    var next_career_quality: Variant = data.get("career_quality", next_quality)
    if not _integer(next_career_quality, 0, total_sorted + active_size):
        return false
    var next_pack_shift: Variant = data.get("pack_shift", 0)
    var next_deck_packed: Variant = data.get("deck_packed", false)
    var next_decks: Variant = data.get("decks_total", 0)
    if not _integer(next_rejected_total, clean_rejected.size(), total_sorted) or not _integer(next_collectibles, 0, total_sorted) or not _integer(next_vip, 0, total_sorted) or not _integer(next_quality, 0, job_total) or not _integer(next_pack_shift, 0, int(next_packed_total)) or not next_deck_packed is bool or not _integer(next_decks, 1 if next_deck_packed else 0, next_shift_number):
        return false
    if next_deck_packed and clean_cards.size() != saved_card_limit:
        return false
    var next_depth: Variant = data.get("depth_after", next_shift_number)
    if not _integer(next_depth, 0, LEGACY_SCHEDULE) or (int(next_depth) > next_shift_number and int(next_depth) != LEGACY_SCHEDULE):
        return false
    var raw_archive: Variant = data.get("archive", {})
    var raw_awards: Variant = data.get("depth_awards", [])
    var next_selective: Variant = data.get("selective_pickup", false)
    var next_express: Variant = data.get("express_mode", false)
    if not next_express is bool:
        return false
    if not raw_archive is Dictionary or raw_archive.size() > ARCHIVE_NAMES.size() or not raw_awards is Array or raw_awards.size() > AWARDS.size() or not next_selective is bool:
        return false
    var clean_archive: Dictionary = {}
    var archive_total := 0
    for key in raw_archive:
        var variant := str(key)
        if not variant.is_valid_int() or not _integer(int(variant), 0, ARCHIVE_NAMES.size() - 1) or clean_archive.has(int(variant)) or not _integer(raw_archive[key], 1, int(next_collectibles)):
            return false
        clean_archive[int(variant)] = int(raw_archive[key])
        archive_total += int(raw_archive[key])
    if archive_total > int(next_collectibles):
        return false
    var clean_awards: Dictionary = {}
    for value in raw_awards:
        if not _integer(value, 0, AWARDS.size() - 1) or clean_awards.has(int(value)):
            return false
        clean_awards[int(value)] = true
    # Validation is complete. Only now replace the live state.
    depth_after = int(next_depth)
    archive = clean_archive
    depth_awards = clean_awards
    selective_pickup = bool(next_selective) and next_upgrades.has("selective_collector")
    express_mode = bool(next_express) and next_upgrades.has("production_profile")
    shift = next_shift_number
    wave = int(next_wave)
    legacy_until = int(cutoff)
    expansion_after = int(expansion)
    large_schedule_after = int(large_after)
    mega_schedule_after = int(mega_after)
    rack_backlog = int(next_backlog)
    long_schedule_after = int(long_after)
    upgrades = next_upgrades
    legacy_batch = legacy or bool(data.get("legacy_batch", false))
    _reset_batch()
    held.assign(lists["held"])
    queued.assign(lists["queued"])
    for id in lists["sorted"]:
        sorted[id] = true
        counts[kind(id)] += 1
    value25_shift = counts[3] if old_schedule else int(data["value25_shift"])
    rejected = clean_rejected
    rejected_cache_size = -1
    rejected_total = int(next_rejected_total)
    collectibles_total = int(next_collectibles)
    vip_total = int(next_vip)
    quality_shift = int(next_quality)
    career_quality = int(next_career_quality)
    pack_shift = int(next_pack_shift)
    deck_packed = bool(next_deck_packed)
    decks_total = int(next_decks)
    packed_total = int(next_packed_total)
    for k in range(VALUES.size()):
        var already := floori(float(counts[k] - rejected_by_kind(k)) / 100.0)
        # Prior versions paid packaging automatically; never pay those racks twice.
        packed_counts[k] = mini(already, int(next_packed[k])) if not next_packed.is_empty() else (already if next_upgrades.has("packaging") else 0)
    side_sorted = clean_side
    side_held = clean_side_held
    side_held_job = int(next_side_job)
    side_totals.assign(next_side_totals)
    card_held = int(next_card_held)
    card_sorted = clean_cards
    spent = int(next_spent)
    extra_earned = int(next_extra)
    manual_total = int(next_manual)
    machine_total = int(next_machine)
    manual_shift = int(next_manual_shift)
    cards_total = int(next_cards)
    treated = extra_lists["treated"]
    claimed = extra_lists["claimed"]
    legacy_batch = legacy or bool(data.get("legacy_batch", false))
    lifetime_earned = earned + extra_earned
    wallet = lifetime_earned - spent
    completed_shifts = shift - 1 + (1 if finished else 0)
    return true

func card_kind(id: int) -> int:
    if id < 0 or id >= CARD_IDS.size():
        return -1
    return floori(float(id) / 4.0) if id < 16 else floori(float(id - 16) / 9.0)

func card_name(id: int) -> String:
    if card_kind(id) < 0:
        return ""
    var rank: String = CARD_RANKS[id % 4] if id < 16 else str(2 + (id - 16) % 9)
    return rank + CARD_SUITS[card_kind(id)]

func card_rank_index(id: int) -> int:
    if id < 16:
        return [11, 10, 9, 12][id % 4]
    return (id - 16) % 9

func card_pick(id: int) -> bool:
    if not station_open("cards") or card_held >= 0 or id >= card_count() or card_kind(id) < 0 or card_sorted.has(id):
        return false
    card_held = id
    return true

func card_deposit(suit: int) -> int:
    if not station_open("cards") or card_held < 0 or card_kind(card_held) != suit:
        return -1
    var id := card_held
    card_sorted[id] = true
    cards_total += 1
    _bonus(1 + (2 if upgrades.has("card_kit") else 0) + (3 if upgrades.has("card_kit_plus") else 0))
    card_held = -1
    return id

func card_return() -> int:
    var id := card_held
    card_held = -1
    return id
