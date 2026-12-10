extends Control

## The weapon row in the room's bag: one icon slot per weapon the seat may take, the chosen one
## ringed in orange and wearing its rank border. Replaces the old dropdown of weapon names.
const Kit = preload("res://ui/room_kit.gd")
const Bag = preload("res://ui/equipment.gd")
const Catalog = preload("res://equipment/catalog.gd")
const GearRank = preload("res://equipment/gear_rank.gd")

signal chosen(id: String)

const SLOT := Vector2(62, 46)
const GAP := 6.0

var ids: PackedStringArray = []
var selected := ""
var disabled := false:
	set(value):
		disabled = value
		for button in _buttons:
			button.disabled = value
			button.queue_redraw()
var _tiers := {}
var _buttons: Array[Button] = []


## `options` are weapon ids in display order; `tiers` maps an id to its rank tier (0 for none).
func set_options(options: PackedStringArray, current: String, tiers := {}) -> void:
	ids = options
	selected = current
	_tiers = tiers
	for button in _buttons:
		button.queue_free()
	_buttons.clear()
	for index in ids.size():
		var id := ids[index]
		var button := Kit.button(self, Rect2(index * (SLOT.x + GAP), 0, SLOT.x, SLOT.y), "", "slot", 13)
		button.tooltip_text = Catalog.item(id).name
		button.set("accessibility_name", "Vũ khí %s" % Catalog.item(id).name)
		button.disabled = disabled
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.texture = Catalog.icon(id)
		icon.position = Vector2(11, 3)
		icon.size = Vector2(40, 40)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(icon)
		button.draw.connect(_draw_slot.bind(button, id))
		button.pressed.connect(choose.bind(id))
		_buttons.append(button)
	size = Vector2(maxf(0.0, ids.size() * (SLOT.x + GAP) - GAP), SLOT.y)


## Picks `id` and tells the room. Does nothing for a weapon that is not offered.
func choose(id: String) -> void:
	if id not in ids:
		return
	selected = id
	for button in _buttons:
		button.queue_redraw()
	chosen.emit(id)


func _draw_slot(button: Button, id: String) -> void:
	var tier: int = _tiers.get(id, 0)
	if tier > 0:
		GearRank.slot_border(button, tier)
	if id == selected:
		button.draw_style_box(Kit.box(Color.TRANSPARENT, Bag.BAG_ORANGE, 8, 3), Rect2(Vector2.ZERO, button.size))
