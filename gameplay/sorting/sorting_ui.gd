extends RefCounted
## Sorting-only UI composition using the shared Kenney and Nieobie adapters.
const MenuSkin = preload("res://ui/menu_style.gd")
const Icons = preload("res://ui/menu_icons.gd")
const ButtonSkin = preload("res://ui/luminous_button.gd")
const Fit = preload("res://ui/fit_centered_panel.gd")
const GOLD := Color("#dabd84")
const PALE := Color("#f5e9dc")
const MUTED := Color("#b2adab")

static func panel(parent: Control, strong: bool = false, inset: int = 14) -> PanelContainer:
    var node := PanelContainer.new()
    var style: StyleBox = MenuSkin.panel() if strong else MenuSkin.button_skin("normal").duplicate()
    if style is StyleBoxFlat:
        style.shadow_size = 12
    style.content_margin_left = inset
    style.content_margin_right = inset
    style.content_margin_top = inset
    style.content_margin_bottom = inset
    node.add_theme_stylebox_override("panel", style)
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(node)
    return node

## Quiet, translucent HUD surface. Keep heavy nine-slice skins in menus.
static func hud_panel(parent: Control, inset: int = 8) -> PanelContainer:
    var node := PanelContainer.new()
    var style := MenuSkin.flat_surface(Color("#17181d", 0.79), Color("#9d8050", 0.55), 5, 1)
    style.content_margin_left = inset
    style.content_margin_right = inset
    style.content_margin_top = inset
    style.content_margin_bottom = inset
    node.add_theme_stylebox_override("panel", style)
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(node)
    return node

static func column(parent: Control, separation: int = 8) -> VBoxContainer:
    var node := VBoxContainer.new()
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    node.add_theme_constant_override("separation", separation)
    parent.add_child(node)
    return node

static func row(parent: Control, separation: int = 8) -> HBoxContainer:
    var node := HBoxContainer.new()
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    node.add_theme_constant_override("separation", separation)
    parent.add_child(node)
    return node

static func label(parent: Control, text: String, font_size: int = 16, color: Color = PALE) -> Label:
    var node := Label.new()
    node.text = text
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    node.add_theme_font_size_override("font_size", font_size)
    node.add_theme_color_override("font_color", color)
    parent.add_child(node)
    return node

static func icon(parent: Control, name: String, color: Color = GOLD, size_px: int = 22) -> TextureRect:
    var node := TextureRect.new()
    node.texture = Icons.texture(name)
    node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    node.custom_minimum_size = Vector2.ONE * size_px
    node.modulate = color
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(node)
    return node

static func icon_label(parent: Control, name: String, text: String, font_size: int = 16, color: Color = PALE) -> Label:
    var line := row(parent, 9)
    icon(line, name, GOLD, 22)
    return label(line, text, font_size, color)

static func divider(parent: Control) -> void:
    var line := ColorRect.new()
    line.color = Color("#68543b", 0.8)
    line.custom_minimum_size.y = 1
    line.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(line)

static func progress(parent: Control, maximum: int, color: Color = GOLD) -> ProgressBar:
    var bar := ProgressBar.new()
    bar.max_value = maximum
    bar.show_percentage = false
    bar.custom_minimum_size.y = 9
    bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    bar.add_theme_stylebox_override("background", MenuSkin.flat_surface(Color("#111216"), Color("#514633"), 4))
    bar.add_theme_stylebox_override("fill", MenuSkin.flat_surface(color, color.lightened(0.12), 4, 1))
    parent.add_child(bar)
    return bar

static func button(parent: Control, text: String, icon_name: String, action: Callable, accent: String = "gold", featured: bool = false) -> Button:
    var node := ButtonSkin.new()
    node.text = text
    node.symbol = icon_name
    node.accent = accent
    node.featured = featured
    node.custom_minimum_size.y = 44
    parent.add_child(node)
    node.pressed.connect(action)
    return node

static func overlay(parent: Control, tint: Color) -> ColorRect:
    var node := ColorRect.new()
    node.color = tint
    node.mouse_filter = Control.MOUSE_FILTER_STOP
    parent.add_child(node)
    node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return node

static func fitted(parent: Control) -> Control:
    var node := Control.new()
    node.set_script(Fit)
    parent.add_child(node)
    node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    return node
