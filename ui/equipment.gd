extends Control

const S = preload("res://ui/player_ui.gd")
const UI = preload("res://ui/duel_ui.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Wardrobe = preload("res://equipment/wardrobe_art.gd")

signal close_requested
signal profile_changed(profile: Dictionary)
signal workshop_requested(item_id: String)
signal bag_requested(item_id: String)

const MATERIAL := "glass_shard"
const SHOP_FILTERS := [["all", "Tất cả", 63], ["apparel", "Trang phục", 90], ["glasses", "Kính", 55],
	["hair", "Tóc", 53], ["weapon", "Vũ khí", 65]]
const SLOT_NAMES := {"hat": "Mũ", "shirt": "Áo", "glasses": "Kính", "hair": "Tóc", "weapon": "Vũ khí", "outfit": "Set", "kit": "Bộ mặc"}
const STAT_NAMES := {"attack": "Công", "defence": "Thủ", "agility": "Nhanh", "luck": "May mắn", "max_hp": "HP"}

var is_shop := false
var profile: Dictionary
var committed: Dictionary
var draft: Dictionary
var selected_id := ""
var page := 0
var category := "all"
var visible_ids := PackedStringArray()
var query := ""
var rig: Rig

var panel: Panel
var cards: Array[Button] = []
var filters: Array[Button] = []
var search: LineEdit
var detail_name: Label
var detail_type: Label
var detail_value: Label
var detail_note: Label
var detail_icon: TextureRect
var detail_stage: Panel
var detail_panel: Panel
var status: Label
var detail_action: Button
var secondary_action: Button
var save_button: Button
var cancel_button: Button
var close_button: Button
var preview: Panel
var slots: Array[TextureRect] = []
var previous_page: Button
var next_page: Button
var page_label: Label
var confirmation: ConfirmationDialog
var pending_action: Economy.Action
var pending_item := ""



const Stones = preload("res://equipment/forge_stones.gd")
const BAG_BACKGROUND = preload("res://art/wardrobe_hangar.webp")
const BAG_NAVY := Color("#152b45")
const BAG_GOLD := Color("#eeb65e")
const BAG_PAPER := Color("#fbefdc")
const BAG_EDGE := Color("#cfb893")
const PROP_FILTERS := [["all", "Tất cả", 63], ["stones", "Cường hóa", 87],
	["quest", "Nhiệm vụ", 82], ["materials", "Nguyên liệu", 93]]
const CLOTHING_FILTERS := [["all", "Tất cả", 48], ["hat", "Mũ", 37], ["hair", "Tóc", 37],
	["glasses", "Kính", 44], ["kit", "Bộ mặc", 69], ["outfit", "Set", 48]]
const FIT_SLOTS := ["hat", "hair", "glasses", "kit"]
const BAG_TABS := [["clothes", "Trang phục"], ["weapons", "Vũ khí"], ["props", "Đạo cụ"]]
const TILE := Vector2(62, 52)
const TILE_GAP := 4


var bag_tab := "clothes"
var bag_tabs := {}
var bag_selections := {}
var bag_columns := 0
var scroller: ScrollContainer
var grid: GridContainer
var front_view := true
var angle_buttons: Array[Button] = []
var weapon_filter := "basic"


func _build_bag() -> void:
	panel.draw.connect(_draw_hangar)
	S.heading(panel, Rect2(23, 8, 146, 49), "Skyline Duel", 20).add_theme_color_override("font_color", S.WHITE)
	panel.draw.connect(S.icon.bind(panel, "bag", Vector2(177, 32), BAG_GOLD))
	S.heading(panel, Rect2(195, 6, 126, 52), "Túi đồ", 30).add_theme_color_override("font_color", S.WHITE)
	var tabs := ButtonGroup.new()
	bag_tabs.clear()
	for index in range(BAG_TABS.size()):
		var entry: Array = BAG_TABS[index]
		var button := _bag_button(panel, Rect2(326 + index * 165, 15, 158, 38), entry[1], 19)
		button.toggle_mode = true
		button.button_group = tabs
		button.set_pressed_no_signal(entry[0] == bag_tab)
		button.pressed.connect(_set_bag_tab.bind(entry[0]))
		bag_tabs[entry[0]] = button

	var cloth := bag_tab == "clothes"
	var left := 320.0 if cloth else 18.0
	var wide := 703.0 - left
	_bag_plate(Rect2(left, 66, wide, 415))
	_add_search(Rect2(left + 12, 104 if cloth else 80, wide - 24 if cloth else (292 if bag_tab == "props" else 315), 27),
		{"clothes": "Tìm trang phục", "weapons": "Tìm vũ khí", "props": "Tìm vật phẩm"}[bag_tab])
	if cloth:
		_build_filters(CLOTHING_FILTERS, Vector2(left + 10, 75))
		_build_fitting()
	elif bag_tab == "weapons":
		var group := ButtonGroup.new()
		for index in range(2):
			var kind := "basic" if index == 0 else "tube"
			var filter := _bag_button(panel, Rect2(428 + index * 111, 80, 106, 27),
				"Cơ bản" if index == 0 else "Ống gió", 14)
			filter.toggle_mode = true
			filter.button_group = group
			filter.set_pressed_no_signal(weapon_filter == kind)
			filter.pressed.connect(_set_weapon_filter.bind(kind))
	else:
		_build_filters(PROP_FILTERS, Vector2(340, 82))

	var grid_top := 140 if cloth else 124
	bag_columns = 5 if cloth else _wide_columns()
	var tile_size := _bag_tile_size()
	var grid_width := bag_columns * (tile_size.x + TILE_GAP) - TILE_GAP
	scroller = ScrollContainer.new()
	scroller.position = Vector2(left + floorf((wide - grid_width - 8) * 0.5), grid_top)
	scroller.size = Vector2(grid_width + 12, 474 - grid_top)
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroller.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroller.follow_focus = true
	panel.add_child(scroller)
	grid = GridContainer.new()
	grid.columns = bag_columns
	grid.add_theme_constant_override("h_separation", TILE_GAP)
	grid.add_theme_constant_override("v_separation", TILE_GAP)
	scroller.add_child(grid)

	var detail := _bag_plate(Rect2(708, 66, 237, 415))
	detail_panel = detail
	detail.draw.connect(_draw_detail_frame.bind(detail))
	detail_stage = S.panel(detail, Rect2(12, 19, 213, 174), BAG_PAPER, BAG_PAPER)
	detail_stage.draw.connect(_draw_detail_stage)
	detail_icon = S.item_image(detail_stage, Rect2(24, 16, 165, 141))
	detail_name = S.heading(detail, Rect2(8, 198, 221, 40), "", 23)
	detail_type = S.label(detail, Rect2(15, 238, 207, 26), "", 15, S.TEAL)
	detail_value = S.label(detail, Rect2(15, 267, 207, 25), "", 15)
	for label in [detail_name, detail_type, detail_value]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail_note = S.label(detail, Rect2(16, 291, 205, 65), "", 12, S.MUTED)
	detail_note.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	detail_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail_action = _bag_button(detail, Rect2(18, 361, 201, 34), "", 17, true)
	detail_action.pressed.connect(_activate)
	secondary_action = _bag_button(detail, Rect2(18, 395, 201, 20), "", 12)
	secondary_action.pressed.connect(_secondary)

	var footer := S.panel(panel, Rect2(0, 490, 960, 50), BAG_NAVY, BAG_GOLD, 13)
	close_button = _bag_button(footer, Rect2(19, 9, 109, 31), "Về sảnh", 15)
	close_button.pressed.connect(close_requested.emit)
	status = S.label(footer, Rect2(147, 9, 384, 31), "", 14, S.WHITE)
	cancel_button = _bag_button(footer, Rect2(585, 9, 151, 31), "Hoàn tác", 15)
	cancel_button.pressed.connect(_cancel)
	save_button = _bag_button(footer, Rect2(748, 9, 190, 31), "Lưu bộ phối", 17, true)
	save_button.pressed.connect(_save)


func _wide_columns() -> int:
	var width := get_window().size.x
	if width < 800:
		return 6
	if width < 1280:
		return 8
	return 10


func _bag_tile_size() -> Vector2:
	if bag_tab == "clothes" and category == "outfit":
		return Vector2(TILE.x, 105)
	if bag_tab != "clothes" and bag_columns < 10:
		return Vector2(floorf(654.0 / bag_columns) - TILE_GAP, 68 if bag_columns == 6 else 57)
	return TILE


func _bag_plate(bounds: Rect2) -> Panel:
	var plate := S.panel(panel, bounds, BAG_PAPER, Color("#fff8e9"), 14)
	var style := UI.panel_style(BAG_PAPER, Color("#fff8e9"), 14)
	style.set_border_width_all(3)
	style.shadow_color = Color("#101b2b88")
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 2)
	plate.add_theme_stylebox_override("panel", style)
	return plate


func _bag_button(parent: Control, bounds: Rect2, title: String, points: int, primary := false) -> Button:
	var button := S.button(parent, bounds, title, Color("#ffcb66") if primary else BAG_PAPER, S.INK, BAG_EDGE)
	button.add_theme_font_size_override("font_size", points)
	if points >= 17:
		button.add_theme_font_override("font", S.SERIF)
	var active := UI.panel_style(Color("#145f61"), BAG_GOLD, 10)
	active.set_border_width_all(2)
	button.add_theme_stylebox_override("pressed", active)
	button.add_theme_stylebox_override("hover_pressed", active)
	button.add_theme_color_override("font_pressed_color", S.WHITE)
	button.add_theme_color_override("font_hover_pressed_color", S.WHITE)
	return button


func _build_fitting() -> void:
	preview = S.panel(panel, Rect2(8, 66, 308, 291), Color.TRANSPARENT, Color.TRANSPARENT)
	preview.clip_contents = true
	preview.draw.connect(_draw_preview)
	var fitting := _bag_plate(Rect2(13, 359, 303, 122))
	for index in range(FIT_SLOTS.size()):
		var slot: String = FIT_SLOTS[index]
		var tile := _bag_button(fitting, Rect2(15 + index * 70, 10, 62, 43), "", 12)
		tile.tooltip_text = SLOT_NAMES[slot]
		tile.set("accessibility_name", SLOT_NAMES[slot])
		tile.pressed.connect(_filter_fit_slot.bind(slot))
		slots.append(S.item_image(tile, Rect2(6, 2, 50, 38)))
		if slot == "kit":
			tile.draw.connect(_draw_worn_kit.bind(tile))
		var label := S.label(fitting, Rect2(15 + index * 70, 56, 62, 18), SLOT_NAMES[slot], 13)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var angles := ButtonGroup.new()
	for index in range(2):
		var view := _bag_button(fitting, Rect2(40 + index * 112, 83, 109, 28),
			"Chính diện" if index == 0 else "Góc ¾", 14)
		view.toggle_mode = true
		view.button_group = angles
		view.set_pressed_no_signal(front_view == (index == 0))
		view.pressed.connect(_rotate_preview.bind(index == 0))
		angle_buttons.append(view)


func _filter_fit_slot(slot: String) -> void:
	search.clear()
	_set_filter(slot)
	for index in range(CLOTHING_FILTERS.size()):
		filters[index].set_pressed_no_signal(CLOTHING_FILTERS[index][0] == slot)


func _rotate_preview(front: bool) -> void:
	front_view = front
	for index in range(angle_buttons.size()):
		angle_buttons[index].set_pressed_no_signal(front == (index == 0))
	preview.queue_redraw()


func _set_weapon_filter(kind: String) -> void:
	weapon_filter = kind
	scroller.scroll_vertical = 0
	_refresh()


func _set_bag_tab(tab: String) -> void:
	if bag_tab == tab:
		return
	bag_selections[bag_tab] = selected_id
	bag_tab = tab
	category = "all"
	query = ""
	selected_id = bag_selections.get(tab, "")
	_build()
	if bag_tabs.has(tab):
		bag_tabs[tab].grab_focus()
	else:
		search.grab_focus()


func _draw_hangar() -> void:
	panel.draw_texture_rect(BAG_BACKGROUND, Rect2(Vector2.ZERO, panel.size), false)
	panel.draw_rect(Rect2(0, 0, 960, 59), Color("#132a44da"))
	panel.draw_line(Vector2(0, 59), Vector2(960, 59), Color("#d0974d"), 1.2, true)


func _draw_detail_frame(detail: Panel) -> void:
	detail.draw_line(Vector2(10, 354), Vector2(227, 354), Color("#dac6a7"), 1, true)
	for corner in [Vector2(10, 10), Vector2(227, 10), Vector2(10, 405), Vector2(227, 405)]:
		detail.draw_circle(corner, 3.5, Color("#a97035"), true, -1, true)
		detail.draw_circle(corner - Vector2(0.5, 0.7), 2.6, Color("#efbf6c"), true, -1, true)
	if bag_tab == "weapons" and not Catalog.item(selected_id).get("combat", {}).is_empty():
		var chip := UI.panel_style(Color("#d9ebdc"), Color("#d9ebdc"), 12)
		detail.draw_style_box(chip, Rect2(23, 239, 191, 24))
		detail.draw_style_box(chip, Rect2(23, 268, 191, 24))


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	profile = Profile.load_profile()
	committed = Profile.loadout(profile)
	draft = committed.duplicate()
	rig = Rig.new(draft, UI.P1)
	if get_parent() == get_tree().root:
		close_requested.connect(func() -> void: get_tree().change_scene_to_file("res://ui/lobby.tscn"))
	_build()
	get_window().size_changed.connect(_resize_bag)


func _resize_bag() -> void:
	if visible and not is_shop and bag_tab != "clothes" and bag_columns != _wide_columns():
		_build.call_deferred()


func show_page(shop: bool, data: Dictionary) -> void:
	var edited := draft != committed
	profile = data
	committed = Profile.loadout(profile)
	if not edited:
		draft = committed.duplicate()
	else:
		for slot in draft.keys():
			if slot != "frame" and not Profile.is_active(Profile.item_record(profile, draft[slot])):
				draft.erase(slot)
	var changed_page := is_shop != shop
	is_shop = shop
	show()
	if changed_page:
		category = "all"
		query = ""
		page = 0
		selected_id = ""
		_build()
	elif not shop and bag_tab != "clothes" and bag_columns != _wide_columns():
		_build()
	else:
		_refresh()
	if shop:
		close_button.grab_focus()
	else:
		bag_tabs.get(bag_tab, close_button).grab_focus()


func show_owned(item_id: String) -> void:
	var item := _definition(item_id)
	var tab := "clothes"
	var filter_changed := false
	match item.get("slot_type"):
		"weapon":
			tab = "weapons"
			var kind := "basic" if item.has("combat") else "tube"
			filter_changed = kind != weapon_filter
			weapon_filter = kind
		"material": tab = "props"
	category = "all"
	query = ""
	if tab != bag_tab:
		_set_bag_tab(tab)
	elif filter_changed:
		_build()
	if not filters.is_empty():
		filters[0].set_pressed_no_signal(true)
	search.clear()
	selected_id = item_id
	_refresh()
	var index := visible_ids.find(item_id)
	if index >= 0:
		cards[index].grab_focus()


func _build() -> void:
	if is_instance_valid(panel):
		remove_child(panel)
		panel.queue_free()
	if is_instance_valid(confirmation):
		remove_child(confirmation)
		confirmation.queue_free()
	cards.clear()
	filters.clear()
	slots.clear()
	angle_buttons.clear()
	preview = null

	if not is_shop:
		panel = S.panel(self, Rect2(0, 0, 960, 540), BAG_NAVY, BAG_NAVY, 0)
		panel.mouse_filter = Control.MOUSE_FILTER_STOP
		_build_bag()
		_build_confirmation()
		_refresh()
		return

	panel = S.panel(self, Rect2(16, 14, 928, 447), S.PAPER, Color("#f5e6c7"), 14)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	S.heading(panel, Rect2(17, 7, 370, 34), "Cửa hàng" if is_shop else "Túi đồ", 26)
	S.label(panel, Rect2(18, 39, 470, 21), "Thử ngoại hình trước khi mua" if is_shop else "Vật phẩm của Khách P1", 13, S.MUTED)
	close_button = S.button(panel, Rect2(882, 11, 32, 34), "×")
	close_button.set("accessibility_name", "Đóng")
	close_button.pressed.connect(close_requested.emit)

	_build_shop()
	_build_confirmation()
	_refresh()


func _build_confirmation() -> void:
	confirmation = ConfirmationDialog.new()
	confirmation.title = "Xác nhận giao dịch"
	confirmation.get_ok_button().text = "Xác nhận"
	confirmation.get_cancel_button().text = "Hủy"
	confirmation.confirmed.connect(_complete_purchase)
	add_child(confirmation)


func _build_shop() -> void:
	_build_filters(SHOP_FILTERS, Vector2(16, 71))
	_add_search(Rect2(436, 71, 196, 33), "Tìm vật phẩm")
	for index in range(6):
		_add_card(Rect2(16 + (index % 3) * 208, 113 + floori(index / 3.0) * 133, 199, 124))
	_add_pages(16, 632, 387)

	var detail := S.panel(panel, Rect2(648, 71, 264, 359), S.SAND)
	S.label(detail, Rect2(12, 5, 238, 27), "Thử trên nhân vật", 15)
	preview = S.panel(detail, Rect2(12, 34, 240, 174), S.MINT)
	preview.clip_contents = true
	preview.draw.connect(_draw_preview)
	detail_name = S.heading(detail, Rect2(12, 212, 242, 35), "", 21)
	detail_type = S.label(detail, Rect2(12, 247, 242, 23), "", 13, S.MUTED)
	detail_note = S.label(detail, Rect2(12, 270, 242, 25), "", 13, S.MUTED)
	detail_action = S.button(detail, Rect2(12, 297, 240, 35), "", S.GOLD)
	detail_action.pressed.connect(_activate)
	status = S.label(detail, Rect2(12, 333, 240, 23), "", 12, S.MUTED)


func _build_filters(definitions: Array, at: Vector2) -> void:
	var x := at.x
	var group := ButtonGroup.new()
	for item in definitions:
		var tab := S.button(panel, Rect2(x, at.y, item[2], 33 if is_shop else 23), item[1])
		tab.toggle_mode = true
		tab.button_group = group
		tab.add_theme_stylebox_override("pressed", UI.panel_style(S.MINT, S.TEAL, 8))
		tab.add_theme_stylebox_override("hover_pressed", UI.panel_style(S.MINT, S.TEAL, 8))
		tab.set_pressed_no_signal(item[0] == category)
		tab.set_meta("filter", item[0])
		tab.pressed.connect(_set_filter.bind(item[0]))
		filters.append(tab)
		x += item[2] + 6


func _add_search(bounds: Rect2, hint: String) -> void:
	search = S.search_field(panel, bounds, hint)
	search.text = query
	search.text_changed.connect(_set_query)


func _add_pages(left: float, right: float, y: float) -> void:
	page_label = S.label(panel, Rect2(left, y, right - left - 80, 32), "", 13, S.MUTED)
	previous_page = S.button(panel, Rect2(right - 74, y, 32, 32), "‹")
	next_page = S.button(panel, Rect2(right - 32, y, 32, 32), "›")
	previous_page.set("accessibility_name", "Trang trước")
	next_page.set("accessibility_name", "Trang sau")
	previous_page.pressed.connect(_change_page.bind(-1))
	next_page.pressed.connect(_change_page.bind(1))


func _add_card(bounds: Rect2) -> void:
	var card := S.button(panel, bounds, "", S.CARD)
	var index := cards.size()
	card.draw.connect(_draw_card.bind(card, index))
	card.pressed.connect(_choose.bind(index))
	cards.append(card)


func _set_filter(value: String) -> void:
	category = value
	for tab in filters:
		tab.set_pressed_no_signal(tab.get_meta("filter") == value)
	page = 0
	if not is_shop:
		scroller.scroll_vertical = 0
	_refresh()


func _set_query(value: String) -> void:
	query = value.strip_edges().to_lower()
	page = 0
	if not is_shop:
		scroller.scroll_vertical = 0
	_refresh()


func _change_page(offset: int) -> void:
	page += offset
	selected_id = ""
	_refresh()
	cards[0].grab_focus()


func _choose(index: int) -> void:
	var offset := page * cards.size() + index if is_shop else index
	if offset >= visible_ids.size():
		return
	selected_id = visible_ids[offset]
	if is_shop:
		_refresh()
	else:
		_refresh_tiles()
		_refresh_bag()


func _matches(definition: Dictionary) -> bool:
	var name: String = definition.name
	if not query.is_empty() and not name.to_lower().contains(query):
		return false
	if not is_shop:
		match bag_tab:
			"clothes":
				if definition.kind in ["weapon", "material", "quest"]:
					return false
			"weapons": return definition.kind == "weapon" and definition.has("combat") == (weapon_filter == "basic")
			"props": return category == "all" or definition.get("group") == category
	match category:
		"all": return true
		"apparel": return definition.slot_type in ["hat", "shirt"]
	return definition.slot_type == category


func _results() -> PackedStringArray:
	var ids := PackedStringArray()
	if is_shop:
		for offer in Catalog.offers():
			if _matches(Catalog.item(offer.item_id)):
				ids.append(offer.item_id)
	elif bag_tab == "props":
		for family: String in Stones.FAMILIES:
			for tier in range(1, Stones.MAX_TIER + 1):
				var id := Stones.key(family, tier)
				if Stones.count(profile, id) > 0 and _matches(_definition(id)):
					ids.append(id)
		if int(profile.glass_shards) > 0 and _matches(_definition(MATERIAL)):
			ids.append(MATERIAL)
		for id: String in Catalog.QUEST_ITEMS:
			if Profile.owned_count(profile, id) > 0 and _matches(_definition(id)):
				ids.append(id)
	elif bag_tab == "weapons":
		for definition in Catalog.options("weapon"):
			if not Profile.item_record(profile, definition.item_id).is_empty() and _matches(definition):
				ids.append(definition.item_id)
	else:
		for index in range(profile.items.size() - 1, -1, -1):
			var record: Variant = profile.items[index]
			if record is not Dictionary:
				continue
			var item_id: String = record.get("item_id", "")
			var definition := _definition(item_id)
			if not definition.is_empty() and definition.slot_type not in ["pants", "boots"] \
					and not ids.has(item_id) and _matches(definition):
				ids.append(item_id)
		if bag_tab == "clothes" and category == "all":
			var ordered := PackedStringArray()
			for slot: String in FIT_SLOTS + ["outfit"]:
				for id in ids:
					if _definition(id).slot_type == slot:
						ordered.append(id)
			ids = ordered
	return ids


func _definition(item_id: String) -> Dictionary:
	if item_id == MATERIAL:
		return {"name": "Mảnh kính", "kind": "material", "slot_type": "material", "group": "materials"}
	var stone := Stones.item(item_id)
	if not stone.is_empty():
		stone.group = "stones"
		return stone
	var definition := Catalog.item(item_id)
	if is_shop or definition.is_empty():
		return definition
	if definition.slot_type == "shirt":
		definition = definition.duplicate()
		definition.slot_type = "kit"
		definition.name = "Bộ mặc " + String(definition.name).trim_prefix("Áo ")
	elif definition.slot_type == "outfit":
		definition = definition.duplicate()
		definition.name = "Set " + definition.name
	return definition


func _refresh() -> void:
	visible_ids = _results()
	if not is_shop:
		if not visible_ids.has(selected_id):
			selected_id = visible_ids[0] if not visible_ids.is_empty() else ""
		_refresh_tiles()
		_refresh_bag()
		return
	var count := visible_ids.size()
	var pages := maxi(1, ceili(float(count) / cards.size()))
	page = clampi(page, 0, pages - 1)
	var offset := page * cards.size()
	var selected_index := visible_ids.find(selected_id)
	if selected_index < offset or selected_index >= offset + cards.size():
		selected_id = visible_ids[offset] if count > 0 else ""
	for index in range(cards.size()):
		var card := cards[index]
		var active := offset + index < count
		card.visible = active or not is_shop
		card.disabled = not active
		if active:
			var item_id := visible_ids[offset + index]
			var definition := _definition(item_id)
			card.set("accessibility_name", definition.name)
			card.tooltip_text = definition.name
			var style := UI.panel_style(S.MINT if item_id == selected_id else S.CARD,
				S.TEAL if item_id == selected_id else S.EDGE, 8)
			style.set_border_width_all(2 if item_id == selected_id else 1)
			card.add_theme_stylebox_override("normal", style)
			card.add_theme_stylebox_override("hover", style)
		card.queue_redraw()
	previous_page.disabled = page == 0
	next_page.disabled = page >= pages - 1
	page_label.text = "%d món   ·   Trang %d / %d" % [count, page + 1, pages]
	_refresh_shop()
	preview.queue_redraw()


func _refresh_tiles() -> void:
	var rows := floori((scroller.size.y + TILE_GAP) / (_bag_tile_size().y + TILE_GAP))
	var count := maxi(bag_columns * rows, ceili(float(visible_ids.size()) / bag_columns) * bag_columns)
	while cards.size() > count:
		var card: Button = cards.pop_back()
		grid.remove_child(card)
		card.queue_free()
	while cards.size() < count:
		var index := cards.size()
		var card := S.button(grid, Rect2(Vector2.ZERO, _bag_tile_size()), "", BAG_PAPER)
		card.custom_minimum_size = _bag_tile_size()
		card.draw.connect(_draw_card.bind(card, index))
		card.pressed.connect(_choose.bind(index))
		cards.append(card)
	for index in range(cards.size()):
		var card := cards[index]
		card.custom_minimum_size = _bag_tile_size()
		var item_id := visible_ids[index] if index < visible_ids.size() else ""
		var active := not item_id.is_empty()
		card.disabled = not active
		card.focus_mode = Control.FOCUS_ALL if active else Control.FOCUS_NONE
		card.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE
		var definition := _definition(item_id)
		var title: String = definition.get("name", "")
		card.tooltip_text = title
		card.set("accessibility_name", title)
		var chosen := active and selected_id == item_id
		var fill := Color("#d4ece1") if chosen else (Color("#fff5e5") if active else BAG_PAPER)
		var edge := Color("#168777") if chosen else BAG_EDGE
		var style := UI.panel_style(fill, edge, 8)
		style.set_border_width_all(2 if chosen else 1)
		card.add_theme_stylebox_override("normal", style)
		card.add_theme_stylebox_override("hover", UI.panel_style(fill.lightened(0.06), edge, 8))
		card.add_theme_stylebox_override("disabled", style)
		card.queue_redraw()


func _refresh_shop() -> void:
	var definition := _definition(selected_id)
	var offer := Catalog.offer(selected_id)
	rig.loadout = committed.duplicate()
	if not definition.is_empty():
		rig.loadout[definition.slot_type] = selected_id
		if definition.slot_type != "weapon":
			rig.loadout.erase("outfit")
			rig.loadout = Catalog.fitting_look(rig.loadout)
	detail_name.text = definition.get("name", "Không tìm thấy vật phẩm")
	var days := int(offer.get("days", 0))
	detail_type.text = "" if offer.is_empty() else ("Hiệu lực %d ngày" % days if days > 0 else "Sở hữu vĩnh viễn")
	var issue := Economy.problem(profile, Economy.Action.BUY, selected_id)
	var owned := not Profile.item_record(profile, selected_id).is_empty()
	detail_note.text = "Xem và gia hạn trong Túi." if owned and days > 0 else ""
	if issue == "Thiếu Xu khóa":
		detail_note.text = "Thiếu Xu khóa"
	detail_action.visible = not offer.is_empty()
	detail_action.disabled = not issue.is_empty() and not owned
	detail_action.text = "Mở Túi" if owned else "Mua · %d Xu khóa" % int(offer.get("price", 0))


func _refresh_bag() -> void:
	detail_panel.queue_redraw()
	rig.loadout = Catalog.fitting_look(draft)
	for index in range(slots.size()):
		var slot: String = FIT_SLOTS[index]
		if slot == "kit":
			slots[index].get_parent().queue_redraw()
		else:
			S.show_item(slots[index], Catalog.item(draft.get(slot, "")))
	if not angle_buttons.is_empty():
		var supported := rig.has_three_quarter()
		angle_buttons[1].disabled = not supported
		angle_buttons[1].tooltip_text = "" if supported else "Mẫu này đang có góc chính diện"
		if not supported:
			front_view = true
			angle_buttons[0].set_pressed_no_signal(true)
	var edited := committed != draft
	save_button.disabled = not edited
	cancel_button.disabled = not edited
	status.text = "Thay đổi chưa lưu" if edited else "Bộ đã lưu"
	if is_instance_valid(preview):
		preview.queue_redraw()
	if bag_tab == "props":
		_refresh_prop()
		return
	var definition := _definition(selected_id)
	var record := Profile.item_record(profile, selected_id)
	var material := selected_id == MATERIAL
	var slot: String = definition.get("slot_type", "")
	var worn: bool = draft.get("shirt" if slot == "kit" else slot) == selected_id
	if slot == "outfit":
		worn = Catalog.matches_outfit(draft, selected_id)
	var level := int(record.get("enhance_level", 0))
	var name: String = definition.get("name", "Không tìm thấy vật phẩm")
	var gender := ""
	if definition.has("wardrobe_set") or slot == "outfit":
		gender = name.get_slice(" · ", 1)
		name = name.get_slice(" · ", 0)
	detail_name.text = name
	detail_name.add_theme_font_size_override("font_size", 18 if name.length() >= 14 else 23)
	if level > 0:
		detail_name.text += " +%d" % level
	S.show_item(detail_icon, {} if slot == "kit" else definition)
	detail_stage.queue_redraw()
	detail_type.text = "" if definition.is_empty() else ("Nguyên liệu" if material else "%s · %s" % [SLOT_NAMES[slot], _duration(record)])
	detail_value.text = "Số lượng  %d" % int(profile.glass_shards) if material else _stats_text(definition)
	detail_note.text = "Dùng để ghép Kính Lam" if material else _compare(definition)
	var expired := not Profile.is_active(record)
	if worn and not expired:
		detail_type.text = "Đang thử" if draft != committed else "Đang trang bị"
	if not gender.is_empty():
		detail_type.text += " · %s" % gender
	var weapon: Dictionary = definition.get("combat", {})
	if not weapon.is_empty():
		detail_type.text = "Góc bắn %d–%d°" % [weapon.angles[0], weapon.angles[1]]
		detail_value.text = "Sát thương %d" % weapon.damage
		if worn:
			detail_note.text += "\n" + ("Đang thử" if draft.weapon != committed.get("weapon") else "Đang trang bị")
	detail_value.tooltip_text = "" if weapon.is_empty() else (
		"Bán kính hố %d · Giảm sát thương %d%% · Nhanh %d · Chí mạng %d%% · Pow ×%.2f" % [
			weapon.crater, roundi(weapon.armor * 100), weapon.agi, roundi(weapon.crit * 100), weapon.pow])
	detail_action.visible = not definition.is_empty() and not material
	var renewable := record.has("expires_at") and Economy.price(Economy.Action.RENEW, selected_id) > 0
	detail_action.disabled = expired and (not renewable or not Economy.problem(profile, Economy.Action.RENEW, selected_id).is_empty())
	var wear := "Trang bị" if slot == "weapon" else ("Mặc Set" if slot == "outfit" else "Mặc")
	var remove := "Tháo Set" if slot == "outfit" else "Tháo"
	detail_action.text = ("Gia hạn · %d Xu khóa" % Economy.price(Economy.Action.RENEW, selected_id)) if expired else (remove if worn else wear)
	secondary_action.visible = (Economy.can_forge(Catalog.item(selected_id)) and not expired) or (renewable and not expired)
	secondary_action.disabled = renewable and not Economy.problem(profile, Economy.Action.RENEW, selected_id).is_empty()
	secondary_action.text = "Gia hạn · %d Xu khóa" % Economy.price(Economy.Action.RENEW, selected_id) if renewable else "Mở Xưởng"
	if renewable and Economy.problem(profile, Economy.Action.RENEW, selected_id) == "Thiếu Xu khóa":
		detail_note.text = "Thiếu Xu khóa"


func _refresh_prop() -> void:
	var definition := _definition(selected_id)
	var material := selected_id == MATERIAL
	detail_name.text = definition.get("name", "Kho đạo cụ trống")
	detail_name.add_theme_font_size_override("font_size", 18)
	detail_icon.texture = null
	detail_stage.queue_redraw()
	var quest: bool = definition.get("kind") == "quest"
	var category_label := "Nguyên liệu" if material else "Nhiệm vụ" if quest else (
		"Cường hóa" if definition.get("family") == "enhance" else "Hợp thành")
	detail_type.text = category_label if not definition.is_empty() else ""
	detail_value.text = "Số lượng %d" % _supply_count(selected_id) if not definition.is_empty() else ""
	detail_value.tooltip_text = ""
	detail_note.text = "Dùng để ghép Kính Lam." if material else definition.get("effect", "")
	detail_action.visible = not definition.is_empty() and not quest
	detail_action.disabled = false
	detail_action.text = "Mở Xưởng"
	secondary_action.hide()


func _stats_text(definition: Dictionary) -> String:
	if definition.is_empty() or definition.get("kind") == "cosmetic":
		return ""
	if definition.has("combat"):
		return ""
	var stats := Economy.gear_stats(profile, {("shirt" if definition.slot_type == "kit" else definition.slot_type): selected_id})
	var parts := PackedStringArray()
	for key in STAT_NAMES:
		if stats[key] != 0:
			parts.append("%s +%d" % [STAT_NAMES[key], stats[key]])
	return "  ·  ".join(parts) if not parts.is_empty() else "Thông số vũ khí chuẩn"


func _compare(definition: Dictionary) -> String:
	if definition.is_empty():
		return ""
	if definition.has("combat"):
		return definition.description
	if definition.slot_type == "outfit":
		return "Đổi toàn bộ ngoại hình."
	if definition.kind == "cosmetic":
		return "Trang trí"
	var changed := draft.duplicate()
	changed["shirt" if definition.slot_type == "kit" else definition.slot_type] = selected_id
	var current := Economy.gear_stats(profile, draft)
	var next := Economy.gear_stats(profile, changed)
	var parts := PackedStringArray()
	for key in STAT_NAMES:
		if current[key] != next[key]:
			parts.append("%+d %s" % [next[key] - current[key], STAT_NAMES[key]])
	return "Nếu mặc: %s" % " · ".join(parts) if not parts.is_empty() else ""


func _duration(record: Dictionary) -> String:
	if not record.has("expires_at"):
		return "Vĩnh viễn"
	var left := int(record.expires_at) - int(Time.get_unix_time_from_system())
	if left <= 0:
		return "Hết hạn"
	if left < 86400:
		return "Còn %d giờ" % maxi(1, ceili(float(left) / 3600))
	return "Còn %d ngày" % ceili(float(left) / 86400)


func _activate() -> void:
	if is_shop:
		if not Profile.item_record(profile, selected_id).is_empty():
			bag_requested.emit(selected_id)
		elif not selected_id.is_empty():
			_confirm(Economy.Action.BUY)
		return
	if bag_tab == "props":
		if _definition(selected_id).get("kind") == "material":
			workshop_requested.emit(selected_id)
		return
	var record := Profile.item_record(profile, selected_id)
	if record.is_empty():
		return
	if not Profile.is_active(record):
		_confirm(Economy.Action.RENEW)
		return
	var slot: String = _definition(selected_id).slot_type
	if slot == "kit":
		var worn: bool = draft.get("shirt") == selected_id
		var kit := Catalog.clothing_parts(selected_id)
		for part in kit:
			if not worn and not Profile.is_active(Profile.item_record(profile, kit[part])):
				status.text = "Bộ mặc thiếu món đang có hiệu lực."
				return
		for part in ["shirt", "pants", "boots"]:
			draft.erase(part)
		if not worn:
			draft.merge(kit)
		if not draft.has("frame"):
			draft.frame = Wardrobe.model(Catalog.item(selected_id).get("wardrobe_set", ""))
	elif draft.get(slot) == selected_id:
		draft.erase(slot)
	else:
		draft[slot] = selected_id
	_refresh()


func _secondary() -> void:
	if Profile.item_record(profile, selected_id).has("expires_at"):
		_confirm(Economy.Action.RENEW)
	else:
		workshop_requested.emit(selected_id)


func _confirm(action: Economy.Action) -> void:
	if not Economy.problem(profile, action, selected_id).is_empty():
		return
	pending_action = action
	pending_item = selected_id
	var verb := "Gia hạn" if action == Economy.Action.RENEW else "Mua"
	var days := int(Catalog.offer(selected_id).get("days", 0))
	var duration := "%d ngày" % days if days > 0 else "vĩnh viễn"
	confirmation.dialog_text = "%s %s (%s) với %d Xu khóa?" % [
		verb, Catalog.item(selected_id).name, duration, Economy.price(action, selected_id)]
	confirmation.popup_centered(Vector2i(440, 148))


func _complete_purchase() -> void:
	var result := Economy.transact(pending_action, pending_item)
	profile = Profile.load_profile()
	if draft == committed:
		committed = Profile.loadout(profile)
		draft = committed.duplicate()
	_refresh()
	profile_changed.emit(profile)
	if result == OK:
		status.text = "Đã gia hạn." if pending_action == Economy.Action.RENEW else "Đã mua. Xem món trong Túi."
	else:
		var issue := Economy.problem(profile, pending_action, pending_item)
		status.text = "Giao dịch chưa được lưu." if issue.is_empty() else issue


func _cancel() -> void:
	draft = committed.duplicate()
	_refresh()


func _save() -> void:
	var result := Profile.save_loadout(profile, draft)
	if result != OK:
		status.text = "Không lưu được bộ đồ."
		return
	profile = Profile.load_profile()
	committed = Profile.loadout(profile)
	draft = committed.duplicate()
	_refresh()
	status.text = "Đã lưu bộ đồ."
	profile_changed.emit(profile)


func _process(delta: float) -> void:
	if is_visible_in_tree() and is_instance_valid(preview):
		rig.advance(delta)
		preview.queue_redraw()


func _draw_preview() -> void:
	var center := preview.size * 0.5
	if is_shop:
		S.stage(preview, center, 63)
		rig.draw(preview, Vector2(center.x, preview.size.y - 19), 1.0, 26.0, 2.43)
	else:
		var foot := Vector2(167, 257)
		preview.draw_set_transform(foot, 0.0, Vector2(1.0, 0.22))
		preview.draw_circle(Vector2.ZERO, 49.0, Color("#2c233458"), true, -1.0, true)
		preview.draw_set_transform_matrix(Transform2D.IDENTITY)
		rig.draw(preview, foot, 1.0, 26.0, 4.34, {"front": front_view, "fitting": true, "hide_shadow": true})


func _draw_detail_stage() -> void:
	var center := detail_stage.size * 0.5
	detail_stage.draw_circle(center, 77, Color("#f1dfc5"), true, -1, true)
	detail_stage.draw_arc(center, 82, 0, TAU, 64, BAG_EDGE, 1, true)
	detail_stage.draw_arc(center, 76, 0, TAU, 64, Color("#dec9aa"), 1, true)
	var definition := _definition(selected_id)
	if definition.get("slot_type") == "kit":
		_draw_kit(detail_stage, Catalog.clothing_parts(selected_id), center, Vector2(145, 136))
	elif selected_id == MATERIAL:
		S.shard(detail_stage, center)
	elif definition.has("tier"):
		S.stone(detail_stage, center, 56, definition.color)
	elif definition.get("kind") == "quest":
		S.quest_letter(detail_stage, center, 52)


func _draw_card(card: Button, index: int) -> void:
	var offset := page * cards.size() + index if is_shop else index
	if offset >= visible_ids.size():
		return
	var item_id := visible_ids[offset]
	var definition := _definition(item_id)
	var color := S.INK
	if is_shop:
		var fills := [Color("#dbece1"), Color("#f1dfbd"), Color("#ecd7cb"), Color("#cfe4e5"),
			Color("#edddc0"), Color("#f0d6d7")]
		var plate := Rect2(6, 6, card.size.x - 12, 69)
		card.draw_style_box(UI.panel_style(fills[index], fills[index], 8), plate)
		card.draw_arc(plate.get_center(), 30, 0, TAU, 32, S.CARD, 1, true)
		_draw_item(card, definition, plate.get_center(), Vector2(103, 60))
		var typeface := ThemeDB.fallback_font
		card.draw_string(typeface, Vector2(10, 94), definition.name, HORIZONTAL_ALIGNMENT_LEFT, 180, 15, color)
		var days := int(Catalog.offer(item_id).get("days", 0))
		var duration := "%d ngày" % days if days > 0 else "Vĩnh viễn"
		if not Profile.item_record(profile, item_id).is_empty():
			duration = "Đã sở hữu"
		card.draw_string(typeface, Vector2(10, 115), duration, HORIZONTAL_ALIGNMENT_LEFT, 105, 12, S.MUTED)
		card.draw_style_box(UI.panel_style(Color("#f1e7f9"), Color("#f1e7f9"), 6), Rect2(131, 98, 58, 21))
		S.coin(card, Vector2(142, 108), "bound", 7.0)
		card.draw_string(typeface, Vector2(154, 113), str(Economy.price(Economy.Action.BUY, item_id)),
			HORIZONTAL_ALIGNMENT_LEFT, 32, 13, S.PURPLE)
	elif definition.has("tier"):
		S.stone(card, card.size * 0.5, minf(card.size.x, card.size.y) * 0.33, definition.color)
		_draw_mark(card, "C%d" % definition.tier, Color("#8a663b"))
		_draw_count(card, Stones.count(profile, item_id))
	elif item_id == MATERIAL:
		S.shard(card, card.size * 0.5 - Vector2(5, 0))
		_draw_count(card, int(profile.glass_shards))
	elif definition.kind == "quest":
		S.quest_letter(card, card.size * 0.5, 17)
		_draw_count(card, _supply_count(item_id))
	else:
		var record := Profile.item_record(profile, item_id)
		if definition.slot_type == "kit":
			_draw_kit(card, Catalog.clothing_parts(item_id), card.size * 0.5, card.size - Vector2(10, 7))
		else:
			_draw_item(card, definition, card.size * 0.5, card.size - Vector2(13, 11))
		if not Profile.is_active(record):
			_draw_mark(card, "Hết hạn", Color("#944a3a"))
		elif draft.get("shirt" if definition.slot_type == "kit" else definition.slot_type) == item_id:
			_draw_mark(card, "✓", S.TEAL)
		elif int(record.get("enhance_level", 0)) > 0:
			_draw_mark(card, "+%d" % int(record.enhance_level), Color("#91602b"))


func _draw_worn_kit(tile: Button) -> void:
	_draw_kit(tile, draft, tile.size * 0.5, tile.size - Vector2(8, 5))


func _draw_kit(canvas: CanvasItem, kit: Dictionary, center: Vector2, bounds: Vector2) -> void:
	for slot in ["shirt", "pants", "boots"]:
		var garment := Catalog.item(kit.get(slot, ""))
		if garment.is_empty():
			continue
		var layout: Array = {"shirt": [-0.22, 0.52], "pants": [0.12, 0.34], "boots": [0.37, 0.28]}[slot]
		_draw_item(canvas, garment, center + Vector2(0, bounds.y * layout[0]), Vector2(bounds.x, bounds.y * layout[1]))


func _draw_count(cell: Control, count: int) -> void:
	var typeface := ThemeDB.fallback_font
	var mark := str(count)
	var width := typeface.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 8
	var x := cell.size.x - width - 3
	cell.draw_style_box(UI.panel_style(BAG_PAPER, BAG_EDGE, 4), Rect2(x, cell.size.y - 17, width, 14))
	cell.draw_string(typeface, Vector2(x + 4, cell.size.y - 6), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, S.INK)


func _supply_count(id: String) -> int:
	if id == MATERIAL:
		return int(profile.glass_shards)
	if Catalog.QUEST_ITEMS.has(id):
		return Profile.owned_count(profile, id)
	return Stones.count(profile, id)


func _draw_item(canvas: CanvasItem, definition: Dictionary, center: Vector2, bounds: Vector2) -> void:
	var art: String = definition.appearance_id
	var image := Catalog.texture(art)
	var art_size := image.get_size()
	var draw_size := art_size * minf(bounds.x / art_size.x, bounds.y / art_size.y)
	canvas.draw_texture_rect(image, Rect2(center - draw_size * 0.5, draw_size), false, Catalog.tint(art))


func _draw_mark(cell: Control, mark: String, fill: Color) -> void:
	var typeface := ThemeDB.fallback_font
	var width := typeface.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 7
	var x := cell.size.x - width - 4
	cell.draw_style_box(UI.panel_style(fill, fill, 4), Rect2(x, 3, width, 14))
	cell.draw_string(typeface, Vector2(x + 3, 14), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, S.WHITE)
