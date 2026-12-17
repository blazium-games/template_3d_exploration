extends CanvasLayer

# On-screen text and the pack: a title panel, four pack slots with item icons,
# a notice line for each rule, and the pause veil. No rules live here.
# Colours follow the Blazium Hub: base #231C37, accent #AD41DE.

const FONT := preload("res://assets/font_m5x7/m5x7.ttf")
const BASE := Color("#231C37")
const ACCENT := Color("#AD41DE")
const ICONS := {
	"token": preload("res://assets/icons/pack_token.png"),
	"grove_token": preload("res://assets/icons/pack_crystal.png"),
}
const SLOT_COUNT := 4
const SLOT_PX := 64

@export var title := "Exploration"
@export var hint := "WASD walk  -  Space leap  -  F take  -  Esc pause"

var notice: Label
var notice_tween: Tween
var veil: ColorRect
var pack_label: Label
var slot_boxes: Array[Panel] = []
var slot_icons: Array[TextureRect] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5
	_build_title()
	_build_pack()
	notice = _label("", 48, Vector2(0, 520))
	notice.size = Vector2(1280, 60)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.modulate.a = 0.0
	var stamp := _label("Made with Blazium", 32, Vector2(1050, 676))
	stamp.modulate = Color(1, 1, 1, 0.7)
	_build_veil()

func _label(text: String, font_size: int, at: Vector2) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_outline_color", BASE)
	label.add_theme_constant_override("outline_size", 10)
	add_child(label)
	return label

func _panel(at: Vector2, extent: Vector2) -> void:
	var back := ColorRect.new()
	back.color = Color(BASE, 0.85)
	back.position = at
	back.size = extent
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var bar := ColorRect.new()
	bar.color = ACCENT
	bar.position = at
	bar.size = Vector2(8, extent.y)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)

func _build_title() -> void:
	_panel(Vector2(20, 20), Vector2(600, 84))
	_label(title, 48, Vector2(42, 18))
	_label(hint, 32, Vector2(42, 64)).modulate = Color(0.85, 0.8, 0.95)

func _build_pack() -> void:
	# Four slots in a row, top right. Empty slots are dim outlines.
	var left := 1260 - SLOT_COUNT * (SLOT_PX + 8) - 24
	_panel(Vector2(left, 20), Vector2(1260 - left, 124))
	pack_label = _label("Pack 0 / %d" % SLOT_COUNT, 32, Vector2(left + 22, 18))
	for i in SLOT_COUNT:
		var box := Panel.new()
		box.position = Vector2(left + 22 + i * (SLOT_PX + 8), 62)
		box.size = Vector2(SLOT_PX, SLOT_PX)
		box.pivot_offset = box.size / 2.0
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_theme_stylebox_override("panel", _slot_look(false))
		add_child(box)
		var icon := TextureRect.new()
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.position = Vector2(8, 8)
		icon.size = Vector2(SLOT_PX - 16, SLOT_PX - 16)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(icon)
		slot_boxes.append(box)
		slot_icons.append(icon)

func _slot_look(filled: bool) -> StyleBoxFlat:
	var look := StyleBoxFlat.new()
	look.bg_color = Color(ACCENT, 0.35) if filled else Color(0, 0, 0, 0.25)
	look.border_color = ACCENT if filled else Color(1, 1, 1, 0.25)
	look.set_border_width_all(3)
	look.set_corner_radius_all(6)
	return look

func _build_veil() -> void:
	veil = ColorRect.new()
	veil.color = Color(BASE, 0.7)
	veil.size = Vector2(1280, 720)
	veil.visible = false
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	var paused := Label.new()
	paused.text = "Paused\nEsc to resume"
	paused.size = Vector2(1280, 720)
	paused.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	paused.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	paused.add_theme_font_override("font", FONT)
	paused.add_theme_font_size_override("font_size", 64)
	paused.add_theme_color_override("font_color", Color.WHITE)
	veil.add_child(paused)

func _process(_delta: float) -> void:
	veil.visible = get_tree().paused

# Redraws the slots from the pack. `fresh` is the item that just went in; its slot pops.
func show_pack(slots: Array[String], fresh := "") -> void:
	pack_label.text = "Pack %d / %d" % [slots.size(), SLOT_COUNT]
	for i in SLOT_COUNT:
		var item: String = slots[i] if i < slots.size() else ""
		slot_icons[i].texture = ICONS.get(item, null)
		slot_boxes[i].add_theme_stylebox_override("panel", _slot_look(item != ""))
		if item != "" and item == fresh:
			_pop(slot_boxes[i])

func _pop(box: Control) -> void:
	box.scale = Vector2(1.5, 1.5)
	var pop := create_tween()
	pop.tween_property(box, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# Shakes the pack row sideways, for a rejected item.
func shake_pack() -> void:
	var left := 1260 - SLOT_COUNT * (SLOT_PX + 8) - 24
	for i in SLOT_COUNT:
		var box := slot_boxes[i]
		var home := float(left + 22 + i * (SLOT_PX + 8))
		var wobble := create_tween()
		for offset in [-8.0, 8.0, -5.0, 0.0]:
			wobble.tween_property(box, "position:x", home + offset, 0.05)

# Shows one line near the bottom, then fades it out.
func say(text: String, tint := Color.WHITE) -> void:
	notice.text = text
	notice.modulate = Color(tint, 1.0)
	if notice_tween:
		notice_tween.kill()
	notice_tween = create_tween()
	notice_tween.tween_interval(2.0)
	notice_tween.tween_property(notice, "modulate:a", 0.0, 0.5)
