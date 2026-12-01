extends Control
## A scrolling, dependency-linked tech canvas. Hidden future nodes do not
## consume scroll space or reveal their names. Draw only actual prerequisites.
const State = preload("res://gameplay/sorting/state.gd")
const MenuSkin = preload("res://ui/menu_style.gd")
const Motion = preload("res://gameplay/sorting/ui_motion.gd")
const NODE_SIZE := Vector2(214, 172)
const STEP := Vector2(238, 186)
const PAD := Vector2(18, 18)
const LAYOUT := {"Transport":{"pouch":[0,0],"basket":[1,0],"large_basket":[2,1],"cart":[2,0],"heavy_cart":[3,1],"industrial_cart":[3,0],"container_cart":[4,0],"freight_cart":[5,0],"freight_cart_xl":[6,0],"freight_cart_max":[7,0]},"Collection":{"scoop":[0,0],"wide_scoop":[1,0],"precision_grabber":[2,1],"vacuum":[2,0],"vacuum_plus":[3,0],"industrial_vacuum":[4,0],"auto_collector":[5,0],"collector_max":[6,0],"collector_pro":[7,0],"collector_elite":[8,0],"selective_collector":[9,0]},"Automation":{"sorter":[0,0],"turbo":[1,0],"industrial_sorter":[2,0],"dual_channel":[3,0],"sorter_pro":[4,0],"sorter_elite":[5,0],"auto_feed":[2,3],"precision_scanner":[2,4],"gravity_feed":[2,5],"hopper_1":[1,1],"motor_1":[1,2],"hopper_2":[2,1],"motor_2":[2,2],"hopper_3":[3,1],"motor_3":[3,2],"hopper_4":[4,1],"motor_4":[4,2],"hopper_5":[5,1],"motor_5":[5,2],"hopper_6":[6,1],"motor_6":[6,2],"hopper_7":[7,1],"motor_7":[7,2],"hopper_8":[8,1],"motor_8":[8,2],"hopper_9":[9,1],"motor_9":[9,2],"prewash_module":[6,3],"audit_module":[6,4],"reclaim_module":[7,0],"production_profile":[8,0]},"Cleaning":{"cleaner":[0,0],"cleaner_plus":[1,0],"cleaner_pro":[2,0],"cleaner_lab":[3,0]},"Inspection":{"inspection":[0,0],"inspection_plus":[1,0],"inspection_pro":[2,0],"returns_pro":[3,0],"inspection_lab":[3,1]},"Packaging":{"packaging":[0,0],"packaging_plus":[1,0],"packaging_pro":[2,0],"dispatch_line":[3,0],"crate_seal":[4,0]},"Services":{"contract_bonus":[0,0],"contract_bonus_plus":[1,0],"premium_service":[2,0]},"Cosmetics":{"work_lighting":[0,0],"luxury_lighting":[1,0],"tray_trim":[0,1],"premium_trim":[1,1],"showroom_finish":[2,1],"heritage_finish":[3,1]}}
var zoom := 0.8
var cards: Dictionary = {}
var installed: Dictionary = {}
var shown: Dictionary = {}
var styles: Dictionary = {}

static func category_for(id: String) -> String:
    for category in LAYOUT:
        if LAYOUT[category].has(id):
            return str(category)
    return ""

func setup(category: String) -> void:
    name = "TechTree_" + category
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    size_flags_horizontal = Control.SIZE_EXPAND_FILL
    set_meta("tech_category", category)

func add_node(id: String, card: Control) -> void:
    var category: String = get_meta("tech_category")
    var coordinate: Array = LAYOUT[category][id]
    cards[id] = card
    card.position = PAD + Vector2(float(coordinate[0]), float(coordinate[1])) * STEP
    card.custom_minimum_size = NODE_SIZE
    card.size = NODE_SIZE
    card.scale = Vector2.ONE * zoom
    card.hide()

func set_zoom(value: float) -> void:
    zoom = value
    refresh(installed)

func refresh(owned: Dictionary) -> void:
    installed = owned
    var minimum := Vector2(260, 100) * zoom
    for id in cards:
        var card: Control = cards[id]
        var coordinate: Array = LAYOUT[get_meta("tech_category")][id]
        card.position = (PAD + Vector2(float(coordinate[0]), float(coordinate[1])) * STEP) * zoom
        card.scale = Vector2.ONE * zoom
        if card.visible:
            minimum.x = maxf(minimum.x, card.position.x + (card.size.x + PAD.x) * zoom)
            minimum.y = maxf(minimum.y, card.position.y + (card.size.y + PAD.y) * zoom)
            var owned_now := owned.has(id)
            if not styles.has(id) or bool(styles[id]) != owned_now:
                var bg := Color("#172822") if owned_now else Color("#211e19")
                var edge := Color("#559e7d") if owned_now else Color("#b38e50")
                var style := MenuSkin.flat_surface(bg, edge, 8, 2)
                style.content_margin_left = 9
                style.content_margin_right = 9
                style.content_margin_top = 9
                style.content_margin_bottom = 9
                card.add_theme_stylebox_override("panel", style)
                styles[id] = owned_now
            if not bool(shown.get(id, false)) and is_visible_in_tree():
                Motion.reveal(card, 0.25)
        shown[id] = card.visible
    custom_minimum_size = minimum
    queue_redraw()

func _draw() -> void:
    for id in cards:
        var card: Control = cards[id]
        var requirement: String = State.UPGRADES[id]["requires"]
        if not card.visible or not cards.has(requirement):
            continue
        var parent_card: Control = cards[requirement]
        if not parent_card.visible:
            continue
        var a := parent_card.position + Vector2(parent_card.size.x, parent_card.size.y * 0.5) * zoom
        var b := card.position + Vector2(0, card.size.y * 0.5) * zoom
        var middle := (a.x + b.x) * 0.5
        var path := PackedVector2Array([a, Vector2(middle, a.y), Vector2(middle, b.y), b])
        var tint := Color("#83d5a5") if installed.has(id) else Color("#bc9a64")
        draw_polyline(path, Color("#101319"), maxf(2.0, 7.0 * zoom), true)
        draw_polyline(path, tint, maxf(1.0, 2.5 * zoom), true)
        draw_circle(a, maxf(1.5, 4.0 * zoom), tint)
        draw_circle(b, maxf(1.5, 4.0 * zoom), tint)
