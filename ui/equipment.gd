extends Control

const S = preload("res://ui/player_ui.gd")
const UI = preload("res://ui/duel_ui.gd")
const Catalog = preload("res://equipment/catalog.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Wardrobe = preload("res://equipment/wardrobe_art.gd")
const CombatGallery = preload("res://ui/combat_item_gallery.gd")
const MatchRules = preload("res://battle/match_rules.gd")

signal close_requested
signal profile_changed(profile: Dictionary)
signal workshop_requested(item_id: String)
signal bag_requested(item_id: String)
## SD-17/SD-18: a box, chest or key in the bag opens its screen in the shop.
signal shop_requested(item_id: String)

const MATERIAL := "glass_shard"
const SHOP_FILTERS := [["all", "Tất cả"], ["hat", "Mũ/Nón"], ["kit", "Áo"], ["glasses", "Kính"],
	["hair", "Tóc"], ["weapon", "Vũ khí"]]
const SLOT_NAMES := {"hat": "Mũ/Nón", "shirt": "Áo", "glasses": "Kính", "hair": "Tóc", "weapon": "Vũ khí", "outfit": "Set trang bị", "kit": "Áo"}
const STAT_NAMES := {"attack": "Công", "defence": "Thủ", "agility": "Nhanh", "luck": "May mắn", "max_hp": "HP", "guard": "Hộ giáp"}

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
const BAG_DARK := Color("#102436")
const BAG_SLOT := Color("#23465a")
const BAG_SLOT_EDGE := Color("#537082")
const BAG_UP := Color("#8fe0a6")
const BAG_DOWN := Color("#ff9c8a")
const BAG_WARN := Color("#c8641e")
const WALLET := [["gold", "Vàng", "Kiếm Vàng khi thắng trận."], ["premium", "Xu", "Xu nạp, dùng cho món cao cấp."],
	["bound", "Xu khóa", "Nhận Xu khóa từ nhiệm vụ, dùng để mua và gia hạn."]]
const PROP_FILTERS := [["all", "Tất cả"], ["stones", "Cường hóa"], ["boxes", "Hòm"],
	["quest", "Nhiệm vụ"], ["materials", "Nguyên liệu"], ["battle", "Trận"]]
const CLOTHING_FILTERS := [["all", "Tất cả"], ["hat", "Mũ/Nón"], ["hair", "Tóc"],
	["glasses", "Kính"], ["kit", "Áo"], ["outfit", "Set"]]
const FILTER_PAD := 16
const FILTER_GAP := 6
const FIT_SLOTS := ["hat", "hair", "kit", "glasses", "outfit", "weapon"]
const BAG_TABS := [["clothes", "Nhân vật"], ["weapons", "Vũ khí"], ["props", "Đạo cụ"]]
const TOTAL_STATS := [["attack", "Công"], ["defence", "Thủ"], ["agility", "Nhanh"], ["luck", "May"]]
const STAT_HELP := {"attack": "Tăng sát thương mỗi phát bắn.", "defence": "Giảm sát thương nhận và cộng HP tối đa.",
	"agility": "Thêm Thể lực mỗi lượt, giúp giành lượt đầu.", "luck": "Tăng tỷ lệ và sát thương chí mạng."}
const DERIVED := [["damage", "Sát thương"], ["max_hp", "HP tối đa"], ["armor", "Giảm sát thương"],
	["stamina", "Thể lực"], ["crit", "Chí mạng"]]
const TILE := Vector2(62, 52)
const TILE_GAP := 4


var bag_tab := "clothes"
var bag_tabs := {}
var bag_selections := {}
var bag_columns := 0
var scroller: ScrollContainer
var grid: GridContainer
var skin_picker: OptionButton
var fit_tiles: Array[Button] = []
var level_label: Label
var xp_meter: ProgressBar
var xp_percent: Label
var stat_values := {}
var stat_deltas := {}
var derived_values := {}
var fit_pulse := 0.0
## Worn or trying state of the selected weapon, under the stats (SD-15 A2).
var detail_status: Label
var detail_compare: RichTextLabel
var wallet_values := {}
## Explains an empty grid: no match for the search or filter, or nothing owned yet.
var empty_label: Label


func _build_bag() -> void:
	panel.draw.connect(_draw_hangar)
	S.heading(panel, Rect2(23, 8, 146, 49), "Skyline Duel", 20).add_theme_color_override("font_color", S.WHITE)
	panel.draw.connect(S.icon.bind(panel, "bag", Vector2(177, 32), BAG_GOLD))
	S.heading(panel, Rect2(195, 6, 126, 52), "Túi đồ", 29).add_theme_color_override("font_color", S.WHITE)
	var tabs := ButtonGroup.new()
	bag_tabs.clear()
	for index in range(BAG_TABS.size()):
		var entry: Array = BAG_TABS[index]
		var button := _bag_button(panel, Rect2(326 + index * 165, 15, 158, 38), entry[1], 16)
		button.toggle_mode = true
		button.button_group = tabs
		button.set_pressed_no_signal(entry[0] == bag_tab)
		button.pressed.connect(_set_bag_tab.bind(entry[0]))
		bag_tabs[entry[0]] = button

	var cloth := bag_tab == "clothes"
	var left := 398.0 if cloth else 18.0
	var wide := 544.0 if cloth else 703.0 - left
	# Tab order follows tree order: build the left column first, then search above the filters.
	if cloth:
		_build_fitting()
	_bag_plate(Rect2(left, 66, wide, 415))
	if cloth:
		S.heading(panel, Rect2(left + 12, 72, 283, 29), "Trang phục sở hữu", 19).add_theme_color_override("font_color", S.WHITE)
		_add_search(Rect2(left + 305, 75, 227, 26), "Tìm trang phục")
		_build_filters(CLOTHING_FILTERS, Vector2(left + 12, 104), left + wide - 12)
	else:
		var props := bag_tab == "props"
		# The search narrows to 222 px so six Props filters fit beside it at 13 px (SD-17/SD-18 added Hòm).
		_add_search(Rect2(left + 12, 80, 222 if props else 300, 30), "Tìm vũ khí" if bag_tab == "weapons" else "Tìm vật phẩm")
		if props:
			_build_filters(PROP_FILTERS, Vector2(left + 242, 80), left + wide - 10)

	var grid_top := 140 if cloth else 124
	bag_columns = 8 if cloth else (5 if bag_tab == "weapons" else _wide_columns())
	var tile_size := _bag_tile_size()
	var grid_width := bag_columns * (tile_size.x + TILE_GAP) - TILE_GAP
	scroller = ScrollContainer.new()
	scroller.position = Vector2(left + floorf((wide - grid_width - 8) * 0.5), grid_top)
	scroller.size = Vector2(grid_width + 12, (405 if cloth else 474) - grid_top)
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroller.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroller.follow_focus = true
	panel.add_child(scroller)
	grid = GridContainer.new()
	grid.columns = bag_columns
	grid.add_theme_constant_override("h_separation", TILE_GAP)
	grid.add_theme_constant_override("v_separation", TILE_GAP)
	scroller.add_child(grid)
	empty_label = S.label(panel, Rect2(scroller.position + Vector2(24, 40), Vector2(scroller.size.x - 48, 70)), "", 15, S.WHITE)
	empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var backing := UI.panel_style(BAG_DARK, BAG_SLOT_EDGE, 10)
	empty_label.add_theme_stylebox_override("normal", backing)

	var detail := _bag_plate(Rect2(410, 410, 520, 64) if cloth else Rect2(708, 66, 237, 415))
	detail_panel = detail
	detail_stage = S.panel(detail, Rect2(12, 19, 213, 174), BAG_PAPER, BAG_PAPER)
	detail_stage.draw.connect(_draw_detail_stage)
	detail_stage.visible = not cloth
	detail_icon = S.item_image(detail_stage, Rect2(24, 16, 165, 141))
	detail_name = S.heading(detail, Rect2(8, 198, 221, 40), "", 23)
	detail_type = S.label(detail, Rect2(15, 238, 207, 26), "", 15, S.TEAL)
	detail_value = S.label(detail, Rect2(15, 267, 207, 25), "", 15)
	for label in [detail_name, detail_type, detail_value]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail_note = S.label(detail, Rect2(16, 291, 205, 52), "", 13, S.MUTED)
	detail_note.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	detail_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail_action = _bag_button(detail, Rect2(18, 346, 201, 32), "", 17, true)
	detail_action.pressed.connect(_activate)
	secondary_action = _bag_button(detail, Rect2(18, 381, 201, 30), "", 13)
	secondary_action.pressed.connect(_secondary)
	if cloth:
		detail_name.position = Vector2(10, 2)
		detail_name.size = Vector2(229, 22)
		detail_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		detail_name.add_theme_color_override("font_color", BAG_GOLD)
		detail_type.position = Vector2(11, 23)
		detail_type.size = Vector2(219, 18)
		detail_type.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		detail_type.add_theme_font_size_override("font_size", 13)
		detail_type.add_theme_color_override("font_color", S.WHITE)
		detail_value.hide()
		detail_note.hide()
		# SD-15 A5: second row shows what the item changes before it is worn.
		detail_compare = RichTextLabel.new()
		detail_compare.bbcode_enabled = true
		detail_compare.scroll_active = false
		detail_compare.autowrap_mode = TextServer.AUTOWRAP_OFF
		detail_compare.mouse_filter = Control.MOUSE_FILTER_IGNORE
		detail_compare.position = Vector2(11, 41)
		detail_compare.size = Vector2(499, 22)
		detail_compare.add_theme_font_size_override("normal_font_size", 15)
		detail_compare.add_theme_color_override("default_color", S.WHITE)
		detail.add_child(detail_compare)
		detail_action.position = Vector2(236, 9)
		detail_action.size = Vector2(133, 31)
		detail_action.add_theme_font_size_override("font_size", 13)
		secondary_action.position = Vector2(378, 9)
		secondary_action.size = Vector2(132, 31)
	elif bag_tab == "weapons":
		# SD-15 A2: one column from top to bottom so the skin picker never covers the stats.
		detail_stage.size = Vector2(213, 150)
		detail_icon.position = Vector2(24, 12)
		detail_icon.size = Vector2(165, 126)
		var rows := [[detail_name, 172, 32], [detail_type, 206, 24], [detail_value, 233, 24], [detail_note, 260, 36]]
		for row: Array in rows:
			row[0].position.y = row[1]
			row[0].size.y = row[2]
		detail_status = S.label(detail, Rect2(15, 330, 207, 18), "", 13, BAG_GOLD)
		detail_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		detail_action.position = Vector2(18, 350)
		detail_action.size = Vector2(201, 30)
		secondary_action.position = Vector2(18, 383)
		secondary_action.size = Vector2(201, 30)
		skin_picker = OptionButton.new()
		skin_picker.position = Vector2(18, 298)
		skin_picker.size = Vector2(201, 30)
		skin_picker.fit_to_longest_item = false
		skin_picker.item_selected.connect(func(index: int) -> void:
			selected_id = skin_picker.get_item_metadata(index)
			_refresh_tiles()
			_refresh_bag())
		detail.add_child(skin_picker)
		var style := UI.panel_style(BAG_SLOT, BAG_SLOT_EDGE, 7)
		for state in ["normal", "hover", "pressed"]:
			skin_picker.add_theme_stylebox_override(state, style)

	if not cloth:
		# Weapons and Props read white on the shared navy detail plate (C3).
		for label in [detail_name, detail_type, detail_value, detail_note]:
			label.add_theme_color_override("font_color", S.WHITE)

	var footer := S.panel(panel, Rect2(0, 490, 960, 50), BAG_NAVY, BAG_GOLD, 13)
	close_button = _bag_button(footer, Rect2(19, 9, 109, 31), "Về sảnh", 15)
	close_button.pressed.connect(close_requested.emit)
	status = S.label(footer, Rect2(140, 6, 190, 37), "", 13, S.WHITE)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_build_wallet(footer, Vector2(336, 10))
	cancel_button = _bag_button(footer, Rect2(616, 9, 130, 31), "Hoàn tác", 15)
	cancel_button.pressed.connect(_cancel)
	save_button = _bag_button(footer, Rect2(756, 9, 182, 31), "Lưu trang bị", 17, true)
	save_button.pressed.connect(_save)


func _build_wallet(footer: Control, at: Vector2) -> void:
	# SD-15 A6: balances stay visible while renewing; the coin letter and tooltip name each currency.
	wallet_values.clear()
	for index in range(WALLET.size()):
		var entry: Array = WALLET[index]
		var chip := S.panel(footer, Rect2(at + Vector2(index * 92, 0), Vector2(86, 29)), BAG_PAPER, BAG_EDGE, 8)
		chip.mouse_filter = Control.MOUSE_FILTER_STOP
		chip.tooltip_text = "%s · %s" % [entry[1], entry[2]]
		chip.draw.connect(S.coin.bind(chip, Vector2(15, 14.5), entry[0], 9.0))
		var value := S.label(chip, Rect2(27, 0, 55, 29), "", 13, S.INK)
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wallet_values[entry[0]] = value


func _refresh_wallet() -> void:
	for currency in wallet_values:
		wallet_values[currency].text = short_balance(Economy.balance(profile, currency))


static func short_balance(value: int) -> String:
	if value >= 1_000_000_000:
		return ("%.1f Tỷ" % (value / 1e9)).replace(".0 ", " ").replace(".", ",")
	if value >= 1_000_000:
		return ("%.1f Tr" % (value / 1e6)).replace(".0 ", " ").replace(".", ",")
	var digits := str(value)
	var result := ""
	while digits.length() > 3:
		result = "." + digits.right(3) + result
		digits = digits.left(digits.length() - 3)
	return digits + result


func _wide_columns() -> int:
	var width := get_window().size.x
	if width < 800:
		return 6
	if width < 1280:
		return 8
	return 10


func _bag_tile_size() -> Vector2:
	if bag_tab == "clothes":
		return Vector2(60, 51)
	if bag_tab == "weapons":
		return Vector2(124, 133)
	if bag_tab != "clothes" and bag_columns < 10:
		return Vector2(floorf(654.0 / bag_columns) - TILE_GAP, 68 if bag_columns == 6 else 57)
	return TILE


func _bag_plate(bounds: Rect2) -> Panel:
	# SD-15 C3 (Q6): all three tabs share the dark navy plate of the Character tab.
	return S.panel(panel, bounds, BAG_DARK, BAG_SLOT_EDGE, 10)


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
	# SD-15 Pha B: one column for who the guest is, what they wear and what it adds up to (DDTank41
	# PersonalInfoView): name and level, six slots around the figure, totals and derived stats.
	var fitting := _bag_plate(Rect2(18, 66, 365, 415))
	S.heading(fitting, Rect2(13, 5, 145, 32), "Khách P1", 22).add_theme_color_override("font_color", S.WHITE)
	level_label = S.label(fitting, Rect2(158, 6, 66, 28), "", 15, BAG_GOLD)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	xp_meter = UI.meter(fitting, Rect2(231, 15, 80, 10), BAG_GOLD)
	xp_meter.mouse_filter = Control.MOUSE_FILTER_STOP
	xp_percent = S.label(fitting, Rect2(315, 6, 44, 28), "", 13, S.WHITE)
	xp_percent.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	preview = S.panel(fitting, Rect2(105, 44, 155, 188), S.MINT)
	preview.clip_contents = true
	preview.draw.connect(_draw_preview)
	var positions := [Vector2(13, 44), Vector2(13, 114), Vector2(13, 184),
		Vector2(272, 44), Vector2(272, 114), Vector2(142, 236)]
	fit_tiles.clear()
	for index in range(FIT_SLOTS.size()):
		var slot: String = FIT_SLOTS[index]
		var tall := 58.0 if slot == "weapon" else 64.0
		var tile := _bag_button(fitting, Rect2(positions[index], Vector2(80, tall)), "", 13)
		tile.tooltip_text = SLOT_NAMES[slot] + ("\nMở tab Vũ khí" if slot == "weapon" else "")
		tile.set("accessibility_name", SLOT_NAMES[slot])
		tile.pressed.connect(_filter_fit_slot.bind(slot))
		var label := S.label(tile, Rect2(1, 1, 78, 19), SLOT_NAMES[slot], 13)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slots.append(S.item_image(tile, Rect2(12, 20, 55, tall - 23)))
		if slot == "kit":
			tile.draw.connect(_draw_worn_kit.bind(tile))
		tile.draw.connect(_draw_fit_slot.bind(tile, slot))
		fit_tiles.append(tile)
	stat_values.clear()
	stat_deltas.clear()
	derived_values.clear()
	for index in range(TOTAL_STATS.size()):
		var key: String = TOTAL_STATS[index][0]
		var y := 300.0 + index * 23
		var name := S.label(fitting, Rect2(12, y, 60, 23), TOTAL_STATS[index][1], 15, S.WHITE)
		name.mouse_filter = Control.MOUSE_FILTER_STOP
		var value := S.label(fitting, Rect2(72, y, 56, 23), "", 15, S.WHITE)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var delta := S.label(fitting, Rect2(132, y, 52, 23), "", 13, BAG_UP)
		value.set_meta("caption", name)
		stat_values[key] = value
		stat_deltas[key] = delta
	for index in range(DERIVED.size()):
		var key: String = DERIVED[index][0]
		var y := 300.0 + index * 18
		var name := S.label(fitting, Rect2(192, y, 116, 18), DERIVED[index][1], 13, S.WHITE)
		name.mouse_filter = Control.MOUSE_FILTER_STOP
		var value := S.label(fitting, Rect2(306, y, 46, 18), "", 13, BAG_GOLD)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.set_meta("caption", name)
		derived_values[key] = value
	var fair := S.label(fitting, Rect2(12, 393, 340, 18), "Phòng Công bằng: mọi người HP %d" % MatchRules.MAX_HP, 13, BAG_EDGE)
	fair.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _refresh_fitting(demo_gear: Dictionary) -> void:
	var summary := Economy.profile_summary(profile, demo_gear)
	var saved := Economy.profile_summary(profile, Catalog.demo_loadout(committed))
	var progress: Vector2i = summary.progress
	level_label.text = "Cấp %d" % summary.level
	xp_meter.max_value = maxi(1, progress.y)
	xp_meter.value = xp_meter.max_value if progress.y == 0 else progress.x
	xp_percent.text = "Tối đa" if progress.y == 0 else "%d%%" % floori(100.0 * progress.x / progress.y)
	xp_meter.tooltip_text = "KN tối đa" if progress.y == 0 else "KN %d / %d" % [progress.x, progress.y]
	var stats: Dictionary = summary.stats
	var combat: Dictionary = summary.combat
	for entry: Array in TOTAL_STATS:
		var key: String = entry[0]
		var change := int(stats[key]) - int(saved.stats[key])
		stat_values[key].text = str(stats[key])
		stat_deltas[key].text = "" if change == 0 else ("▲%d" % change if change > 0 else "▼%d" % -change)
		stat_deltas[key].add_theme_color_override("font_color", BAG_UP if change > 0 else BAG_DOWN)
		var parts := PackedStringArray()
		for source: String in summary.sources:
			var amount := int(summary.sources[source].get(key, 0))
			if amount != 0:
				parts.append("%s %+d" % [source, amount])
		var help: String = STAT_HELP[key]
		if key == "attack":
			help += " Sát thương ×%.2f." % combat.attack_multiplier
		var tip := "%s\n%s" % [help, " · ".join(parts) if not parts.is_empty() else "Chưa có nguồn cộng"]
		stat_values[key].get_meta("caption").tooltip_text = tip
	var shown := {
		"damage": [str(combat.damage), "Sát thương gốc của vũ khí, nhân với Công ×%.2f khi bắn." % combat.attack_multiplier],
		"max_hp": [str(combat.get("max_hp", MatchRules.MAX_HP)), "Theo cấp, Thủ và trang bị. Phòng Công bằng dùng HP %d." % MatchRules.MAX_HP],
		"armor": ["%d%%" % roundi(combat.armor * 100), "Phần sát thương được Thủ chặn lại."],
		"stamina": [str(summary.stamina), "Thể lực mỗi lượt: %d cộng 1 mỗi %d Nhanh." % [MatchRules.MAX_STAMINA, MatchRules.STAMINA_AGILITY_STEP]],
		"crit": ["%d%%" % roundi(combat.crit * 100), "Đòn chí mạng gây ×%.2f sát thương." % combat.crit_mult],
	}
	for key: String in derived_values:
		derived_values[key].text = shown[key][0]
		derived_values[key].get_meta("caption").tooltip_text = shown[key][1]
	for index in range(fit_tiles.size()):
		var slot: String = FIT_SLOTS[index]
		var worn_id: String = demo_gear.get("shirt" if slot == "kit" else slot, "")
		var hint := "Mở tab Vũ khí" if slot == "weapon" else "Bấm để lọc %s trong túi" % SLOT_NAMES[slot]
		fit_tiles[index].tooltip_text = "%s · %s\n%s" % [SLOT_NAMES[slot],
			"Trống" if worn_id.is_empty() else Catalog.item(worn_id).get("name", worn_id), hint]
		fit_tiles[index].queue_redraw()


## Slot the selected item would go into, so that slot can light up (B5).
func _fit_target() -> String:
	if bag_tab != "clothes" or not Catalog.can_equip(selected_id):
		return ""
	var slot: String = _definition(selected_id).get("slot_type", "")
	return "kit" if slot == "shirt" else (slot if slot in FIT_SLOTS else "")


func _draw_fit_slot(tile: Button, slot: String) -> void:
	var gear := Catalog.demo_loadout(draft)
	var item_id: String = gear.get("shirt" if slot == "kit" else slot, "")
	if item_id.is_empty():
		var inset := Rect2(Vector2(5, 21), tile.size - Vector2(10, 26))
		var corners := [inset.position, Vector2(inset.end.x, inset.position.y), inset.end, Vector2(inset.position.x, inset.end.y)]
		for side in 4:
			tile.draw_dashed_line(corners[side], corners[(side + 1) % 4], BAG_EDGE.darkened(0.25), 1.0, 4.0)
		tile.draw_string(ThemeDB.fallback_font, Vector2(0, inset.get_center().y + 5), "Trống",
			HORIZONTAL_ALIGNMENT_CENTER, tile.size.x, 13, BAG_EDGE)
	else:
		var definition := Catalog.item(item_id)
		var level := Economy.weapon_level(profile, definition) if slot == "weapon" \
			else int(Profile.item_record(profile, item_id).get("enhance_level", 0))
		if level > 0:
			_draw_mark(tile, "+%d" % level, Color("#91602b"), "bottom_left")
	if _fit_target() == slot:
		var glow := 1.0 if Rig.reduced_motion else 0.6 + 0.4 * cos(fit_pulse * TAU / 0.8)
		var edge := StyleBoxFlat.new()
		edge.draw_center = false
		edge.set_border_width_all(2)
		edge.set_corner_radius_all(8)
		edge.border_color = Color(BAG_GOLD, glow)
		tile.draw_style_box(edge, Rect2(Vector2.ZERO, tile.size))


func _filter_fit_slot(slot: String) -> void:
	if slot == "weapon":
		show_owned(Catalog.demo_loadout(draft).weapon)
		return
	search.clear()
	_set_filter(slot)
	for index in range(CLOTHING_FILTERS.size()):
		filters[index].set_pressed_no_signal(CLOTHING_FILTERS[index][0] == slot)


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
	if visible and not is_shop and bag_tab == "props" and bag_columns != _wide_columns():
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
	elif not shop and bag_tab == "props" and bag_columns != _wide_columns():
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
	match item.get("slot_type"):
		"weapon":
			tab = "weapons"
		"material": tab = "props"
	category = "all"
	query = ""
	if tab != bag_tab:
		_set_bag_tab(tab)
	if not filters.is_empty():
		filters[0].set_pressed_no_signal(true)
	search.clear()
	selected_id = item_id
	_refresh()
	var index := visible_ids.find(_bag_row(item_id))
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
	preview = null
	skin_picker = null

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
	_build_filters(SHOP_FILTERS, Vector2(16, 71), 428)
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


func _build_filters(definitions: Array, at: Vector2, right: float) -> void:
	# SD-15 A3: size each filter to its words; step the font down only when the row would overflow.
	var font := get_theme_default_font()
	var points := 14
	var widths: Array[float] = []
	for size in [14, 13]:
		points = size
		widths.clear()
		var total := -float(FILTER_GAP)
		for item in definitions:
			widths.append(ceilf(font.get_string_size(item[1], HORIZONTAL_ALIGNMENT_LEFT, -1, points).x) + FILTER_PAD)
			total += widths[-1] + FILTER_GAP
		if at.x + total <= right:
			break
	var x := at.x
	var group := ButtonGroup.new()
	for index in range(definitions.size()):
		var item: Array = definitions[index]
		var tab := S.button(panel, Rect2(x, at.y, widths[index], 33 if is_shop else 30), item[1])
		tab.add_theme_font_size_override("font_size", points)
		tab.toggle_mode = true
		tab.button_group = group
		tab.add_theme_stylebox_override("pressed", UI.panel_style(S.MINT, S.TEAL, 8))
		tab.add_theme_stylebox_override("hover_pressed", UI.panel_style(S.MINT, S.TEAL, 8))
		tab.set_pressed_no_signal(item[0] == category)
		tab.set_meta("filter", item[0])
		tab.pressed.connect(_set_filter.bind(item[0]))
		filters.append(tab)
		x += widths[index] + FILTER_GAP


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
	# SD-15 A8 (Q2): choosing the selected item again wears it, so a second click, tap,
	# Enter or a double-click all equip. It never takes gear off; the detail button does.
	var again := not is_shop and bag_tab != "props" and _bag_row(selected_id) == visible_ids[offset]
	selected_id = visible_ids[offset]
	if not is_shop and bag_tab == "weapons" and selected_id == "weapon_standard":
		selected_id = _preferred_skin()
	if is_shop:
		_refresh()
		return
	_refresh_tiles()
	_refresh_bag()
	if again:
		_activate(true)
	elif bag_tab != "props" and detail_action.visible and not detail_action.disabled and _wears_hint():
		status.text = "Bấm lần nữa để mặc"


func _wears_hint() -> bool:
	var slot: String = _definition(selected_id).get("slot_type", "")
	var record := Profile.item_record(profile, selected_id)
	if slot.is_empty() or not Catalog.can_equip(selected_id) or not Profile.is_active(record):
		return false
	return not (Catalog.wears_clothing_parts(draft, selected_id) if slot == "kit" else draft.get(slot) == selected_id)


func _quick_equip(event: InputEvent, card: Button, index: int) -> void:
	if is_shop or bag_tab == "props" or not event is InputEventMouseButton \
			or event.button_index != MOUSE_BUTTON_RIGHT or card.disabled:
		return
	card.accept_event()
	if event.pressed:
		_choose(index)
		_activate(true)


func _matches(definition: Dictionary) -> bool:
	var name: String = definition.name
	if not query.is_empty() and not name.to_lower().contains(query):
		return false
	if not is_shop:
		match bag_tab:
			"clothes":
				if definition.kind in ["weapon", "material", "quest"]:
					return false
			"weapons": return definition.kind == "weapon"
			"props": return category == "all" or definition.get("group") == category
	match category:
		"all": return true
		"apparel": return definition.slot_type in ["hat", "shirt"]
	return definition.slot_type == category


func _results() -> PackedStringArray:
	var ids := PackedStringArray()
	if is_shop:
		for offer in Catalog.offers():
			if Catalog.is_demo_visible(offer.item_id) and _matches(_definition(offer.item_id)):
				ids.append(offer.item_id)
	elif bag_tab == "props":
		if category == "battle":
			for id: String in CombatGallery.ITEMS:
				if _matches(CombatGallery.ITEMS[id]):
					ids.append(id)
			return ids
		for family: String in Stones.FAMILIES:
			for tier in range(1, Stones.MAX_TIER + 1):
				var id := Stones.key(family, tier)
				if Stones.count(profile, id) > 0 and _matches(_definition(id)):
					ids.append(id)
		for id: String in Stones.CHARMS:
			if Stones.count(profile, id) > 0 and _matches(_definition(id)):
				ids.append(id)
		for id: String in Stones.BOXES:
			if Stones.count(profile, id) > 0 and _matches(_definition(id)):
				ids.append(id)
		if int(profile.glass_shards) > 0 and _matches(_definition(MATERIAL)):
			ids.append(MATERIAL)
		for id: String in Catalog.QUEST_ITEMS:
			if Profile.owned_count(profile, id) > 0 and _matches(_definition(id)):
				ids.append(id)
	elif bag_tab == "weapons":
		for id in Catalog.DEMO_WEAPONS:
			if not Profile.item_record(profile, id).is_empty() and _matches(Catalog.item(id)):
				ids.append(id)
	else:
		for index in range(profile.items.size() - 1, -1, -1):
			var record: Variant = profile.items[index]
			if record is not Dictionary:
				continue
			var item_id: String = record.get("item_id", "")
			var definition := _definition(item_id)
			if not definition.is_empty() and Catalog.can_equip(item_id) \
					and not ids.has(item_id) and _matches(definition):
				ids.append(item_id)
		if bag_tab == "clothes" and category == "all":
			var ordered := PackedStringArray()
			for slot: String in FIT_SLOTS:
				for id in ids:
					if _definition(id).slot_type == slot:
						ordered.append(id)
			ids = ordered
	return ids


func _definition(item_id: String) -> Dictionary:
	if CombatGallery.ITEMS.has(item_id):
		return CombatGallery.ITEMS[item_id]
	if item_id == MATERIAL:
		return {"name": "Mảnh kính", "kind": "material", "slot_type": "material", "group": "materials"}
	var stone := Stones.item(item_id)
	if not stone.is_empty():
		stone.group = "boxes" if stone.family == "box" else "stones"
		return stone
	var definition := Catalog.item(item_id)
	if definition.is_empty():
		return definition
	if definition.slot_type == "shirt":
		definition = definition.duplicate()
		definition.slot_type = "kit"
		definition.name = "Áo " + String(definition.name).trim_prefix("Áo ")
	elif definition.slot_type == "outfit":
		definition = definition.duplicate()
		definition.name = "Set " + definition.name
	return definition


func _refresh() -> void:
	visible_ids = _results()
	if not is_shop:
		_drop_expired()
		if not visible_ids.has(_bag_row(selected_id)):
			selected_id = visible_ids[0] if not visible_ids.is_empty() else ""
		if bag_tab == "weapons" and selected_id == "weapon_standard":
			selected_id = _preferred_skin()
		empty_label.text = _empty_text() if visible_ids.is_empty() else ""
		empty_label.visible = visible_ids.is_empty()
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


## Gear that expires while the bag is open leaves the draft and the saved set, as
## Profile.loadout would drop it on the next load, so slots and totals never show it.
func _drop_expired() -> void:
	for gear: Dictionary in [draft, committed]:
		for slot in gear.keys():
			var record := Profile.item_record(profile, gear[slot]) if slot != "frame" else {}
			if record.has("expires_at") and not Profile.is_active(record):
				gear.erase(slot)


func _empty_text() -> String:
	if not query.is_empty():
		return "Không có món nào khớp “%s”.\nXóa ô tìm để xem lại cả túi." % search.text.strip_edges()
	if category != "all":
		var title := category
		for tab in filters:
			if tab.get_meta("filter") == category:
				title = tab.text
		return "Chưa có món trong mục %s.\nChọn Tất cả hoặc mua thêm ở Cửa hàng." % title
	match bag_tab:
		"weapons":
			return "Chưa có vũ khí.\nMua vũ khí ở Cửa hàng."
		"props":
			return "Kho đạo cụ trống.\nĐá cường hóa và nguyên liệu sẽ hiện ở đây."
	return "Chưa có trang phục.\nMua trang phục ở Cửa hàng."


## Why an expired item cannot be worn and what to do about it, or "" while it is active.
func _expired_text(record: Dictionary) -> String:
	if record.is_empty() or Profile.is_active(record):
		return ""
	if record.has("expires_at") and Economy.price(Economy.Action.RENEW, selected_id) > 0:
		return "Hết hạn · Gia hạn để mặc lại"
	return "Hết hạn · Món này không gia hạn được"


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
		card.gui_input.connect(_quick_equip.bind(card, index))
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
		var title: String = "Súng chuẩn" if item_id == "weapon_standard" and bag_tab == "weapons" else definition.get("name", "")
		card.tooltip_text = title + "\nBấm lần nữa để mặc · Chuột phải: mặc nhanh" if active and bag_tab != "props" else title
		if active and bag_tab != "props" and Catalog.can_equip(item_id) \
				and not Profile.is_active(Profile.item_record(profile, item_id)):
			card.tooltip_text = title + "\nHết hạn · Chọn rồi bấm Gia hạn"
		card.set("accessibility_name", title)
		var chosen := active and _bag_row(selected_id) == item_id
		var fill := BAG_SLOT if active else BAG_NAVY
		var edge := BAG_GOLD if chosen else BAG_SLOT_EDGE
		var style := UI.panel_style(fill, edge, 8)
		style.set_border_width_all(2 if chosen else 1)
		card.add_theme_stylebox_override("normal", style)
		card.add_theme_stylebox_override("hover", UI.panel_style(fill.lightened(0.06), edge, 8))
		card.add_theme_stylebox_override("disabled", style)
		card.queue_redraw()


func _refresh_shop() -> void:
	var definition := _definition(selected_id)
	var offer := Catalog.offer(selected_id)
	rig.loadout = Catalog.demo_loadout(committed)
	if not definition.is_empty():
		if definition.slot_type == "kit":
			rig.loadout.merge(Catalog.clothing_parts(selected_id), true)
		else:
			rig.loadout[definition.slot_type] = selected_id
		if definition.slot_type != "weapon":
			rig.loadout.erase("outfit")
			rig.loadout = Catalog.fitting_look(rig.loadout)
	detail_name.text = definition.get("name", "Không tìm thấy vật phẩm")
	var days := int(offer.get("days", 0))
	detail_type.text = "" if offer.is_empty() else ("Hiệu lực %d ngày" % days if days > 0 else "Sở hữu vĩnh viễn")
	var issue := Economy.problem(profile, Economy.Action.BUY, selected_id)
	var owned := not Profile.item_record(profile, selected_id).is_empty()
	detail_note.text = "Áo, quần và giày cùng bộ" if definition.get("slot_type") == "kit" else ("Xem và gia hạn trong Túi." if owned and days > 0 else "")
	if issue == "Thiếu Xu khóa":
		detail_note.text = "Thiếu Xu khóa"
	detail_action.visible = not offer.is_empty()
	detail_action.disabled = not issue.is_empty() and not owned
	detail_action.text = "Mở Túi" if owned else "Mua · %d Xu khóa" % int(offer.get("price", 0))


func _refresh_bag() -> void:
	detail_panel.queue_redraw()
	var demo_gear := Catalog.demo_loadout(draft)
	rig.loadout = Catalog.fitting_look(demo_gear)
	for index in range(slots.size()):
		var slot: String = FIT_SLOTS[index]
		if slot == "kit":
			slots[index].get_parent().queue_redraw()
		else:
			S.show_item(slots[index], Catalog.item(demo_gear.get(slot, "")))
	if bag_tab == "clothes":
		_refresh_fitting(demo_gear)
	var edited := committed != draft
	save_button.disabled = not edited
	cancel_button.disabled = not edited
	status.text = "Thay đổi chưa lưu" if edited else "Bộ đã lưu"
	_refresh_wallet()
	if is_instance_valid(preview):
		preview.queue_redraw()
	if bag_tab == "props":
		_refresh_prop()
		return
	var definition := _definition(selected_id)
	var record := Profile.item_record(profile, selected_id)
	var material := selected_id == MATERIAL
	var slot: String = definition.get("slot_type", "")
	var worn: bool = Catalog.wears_clothing_parts(draft, selected_id) if slot == "kit" else draft.get(slot) == selected_id
	if slot == "outfit":
		worn = Catalog.matches_outfit(draft, selected_id)
	var level := int(Profile.item_record(profile, Catalog.weapon_base_id(selected_id)).get("enhance_level", 0))
	if slot == "weapon":
		level = Economy.weapon_level(profile, definition)
	var name: String = definition.get("name", "Chưa chọn món")
	var standard := bag_tab == "weapons" and Catalog.is_standard_weapon(selected_id)
	_refresh_skins(standard)
	if standard:
		name = "Súng chuẩn"
	var gender := ""
	if definition.has("wardrobe_set") or slot == "outfit":
		gender = name.get_slice(" · ", 1)
		name = name.get_slice(" · ", 0)
	detail_name.text = name
	detail_name.add_theme_font_size_override("font_size", 17 if bag_tab == "clothes" else (18 if name.length() >= 14 else 23))
	if level > 0:
		detail_name.text += " +%d" % level
	S.show_item(detail_icon, {} if slot == "kit" else definition)
	detail_stage.queue_redraw()
	detail_type.text = "" if definition.is_empty() else ("Nguyên liệu" if material else "%s · %s" % [SLOT_NAMES[slot], _duration(record)])
	detail_value.text = "Số lượng  %d" % int(profile.glass_shards) if material else _stats_text(definition)
	detail_note.text = "Dùng để ghép Kính Lam" if material else _compare(definition)
	if standard:
		detail_type.text = "Kiểu dáng · cùng chỉ số"
		detail_type.add_theme_font_size_override("font_size", 13)
		detail_note.text = ""
	elif bag_tab == "weapons":
		detail_type.add_theme_font_size_override("font_size", 15)
	var expired := not Profile.is_active(record)
	if worn and not expired and bag_tab != "clothes":
		if not standard:
			detail_type.text = "Đang thử" if draft != committed else "Đang trang bị"
	if not gender.is_empty():
		detail_type.text += " · %s" % gender
	if is_instance_valid(detail_compare):
		detail_compare.text = _compare_bbcode(definition, worn and not expired, record)
	var lapsed := "" if material else _expired_text(record)
	var weapon: Dictionary = definition.get("combat", {})
	if slot == "weapon":
		var stats := Economy.gear_stats(profile, {"weapon": selected_id})
		detail_value.text = "Sát thương %d" % Economy.weapon_damage(definition, level)
		detail_note.text = "Công %d  ·  Thủ %d\nNhanh %d  ·  May %d" % [stats.attack, stats.defence, stats.agility, stats.luck]
		if is_instance_valid(detail_status):
			detail_status.text = "" if not worn else ("Đang thử" if draft.weapon != committed.get("weapon") else "Đang trang bị")
			# A hidden saved weapon falls back to the demo default, which the match then uses.
			if not worn and demo_gear.weapon == selected_id:
				detail_status.text = "Đang dùng · vũ khí mặc định"
	if not weapon.is_empty():
		detail_type.text = "Góc bắn %d–%d°" % [weapon.angles[0], weapon.angles[1]]
	detail_value.tooltip_text = "" if weapon.is_empty() else (
		"Bán kính hố %d · Pow ×%.2f" % [weapon.crater, weapon.pow])
	detail_action.visible = not definition.is_empty() and not material
	var renewable := record.has("expires_at") and Economy.price(Economy.Action.RENEW, selected_id) > 0
	detail_action.disabled = (standard and worn) or (expired and (not renewable or not Economy.problem(profile, Economy.Action.RENEW, selected_id).is_empty()))
	var wear := ("Trang bị kiểu dáng" if standard else "Trang bị") if slot == "weapon" else ("Mặc Set" if slot == "outfit" else "Mặc")
	var remove := "Tháo Set" if slot == "outfit" else "Tháo"
	detail_action.text = ("Gia hạn · %d Xu khóa" % Economy.price(Economy.Action.RENEW, selected_id)) if expired else (remove if worn and not standard else wear)
	secondary_action.visible = (Economy.can_forge(Catalog.item(selected_id)) and not expired) or (renewable and not expired)
	secondary_action.disabled = renewable and not Economy.problem(profile, Economy.Action.RENEW, selected_id).is_empty()
	secondary_action.text = "Gia hạn · %d Xu khóa" % Economy.price(Economy.Action.RENEW, selected_id) if renewable else "Mở Xưởng"
	if renewable and Economy.problem(profile, Economy.Action.RENEW, selected_id) == "Thiếu Xu khóa":
		detail_note.text = "Thiếu Xu khóa"
	if not lapsed.is_empty():
		# Empty state for expired gear: say why it cannot be worn and whether it can be renewed.
		if not renewable:
			detail_action.text = "Đã hết hạn"
		if is_instance_valid(detail_status):
			detail_status.text = lapsed
		elif not is_instance_valid(detail_compare):
			detail_note.text = lapsed


func _refresh_prop() -> void:
	var definition := _definition(selected_id)
	var material := selected_id == MATERIAL
	if definition.get("kind") == "combat_preview":
		detail_name.text = definition.name
		detail_name.add_theme_font_size_override("font_size", 18)
		detail_icon.texture = definition.icon
		detail_stage.queue_redraw()
		detail_type.text = definition.status
		detail_value.text = "Thông tin đạo cụ trận"
		detail_value.tooltip_text = ""
		detail_note.text = definition.effect
		detail_action.hide()
		secondary_action.hide()
		return
	detail_name.text = definition.get("name", "Chưa chọn món")
	detail_name.add_theme_font_size_override("font_size", 18)
	detail_icon.texture = null
	detail_stage.queue_redraw()
	var quest: bool = definition.get("kind") == "quest"
	var box: bool = definition.get("family") == "box"
	var category_label := "Nguyên liệu" if material else "Nhiệm vụ" if quest else "Hòm" if box else (
		"Cường hóa" if definition.get("family") == "enhance" else "Hợp thành")
	detail_type.text = category_label if not definition.is_empty() else ""
	detail_value.text = "Số lượng %d" % _supply_count(selected_id) if not definition.is_empty() else ""
	detail_value.tooltip_text = ""
	detail_note.text = "Dùng để ghép Kính Lam." if material else definition.get("effect", "")
	detail_action.visible = not definition.is_empty() and not quest
	detail_action.disabled = false
	detail_action.text = _box_action(selected_id) if box else "Mở Xưởng"
	secondary_action.hide()


## The bag never opens a box itself: the shop screen shows the odds before anything is spent.
func _box_action(id: String) -> String:
	match id:
		"chest_fortune": return "Mở rương"
		"key_fortune": return "Dùng ở rương"
	return "Mở hòm"


func _stats_text(definition: Dictionary) -> String:
	if definition.is_empty() or definition.has("combat"):
		return ""
	if definition.get("kind") == "cosmetic" and Catalog.item_stats(selected_id).is_empty():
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
	if Catalog.item_stats(selected_id).is_empty() and definition.slot_type != "kit":
		return "Đổi toàn bộ ngoại hình." if definition.slot_type == "outfit" else "Trang trí"
	var parts := PackedStringArray()
	for change: Array in _stat_changes(definition):
		parts.append("%+d %s" % [change[1], STAT_NAMES[change[0]]])
	return "Nếu mặc: %s" % " · ".join(parts) if not parts.is_empty() else ""


func _compare_bbcode(definition: Dictionary, worn: bool, record: Dictionary) -> String:
	if definition.is_empty():
		return ""
	var lapsed := _expired_text(record)
	if not lapsed.is_empty():
		return "[color=#%s]%s[/color]" % [BAG_DOWN.to_html(false), lapsed]
	if worn:
		return "[color=#%s]%s[/color]" % [BAG_GOLD.to_html(false), "Đang thử" if draft != committed else "Đang mặc"]
	if Catalog.item_stats(selected_id).is_empty() and definition.slot_type != "kit":
		return "Đổi toàn bộ ngoại hình" if definition.slot_type == "outfit" else "Chỉ đổi ngoại hình"
	var parts := PackedStringArray()
	for change: Array in _stat_changes(definition):
		var tone: Color = BAG_UP if change[1] > 0 else BAG_DOWN
		parts.append("[color=#%s]%+d %s[/color]" % [tone.to_html(false), change[1], STAT_NAMES[change[0]]])
	return "Nếu mặc: %s" % ("  ·  ".join(parts) if not parts.is_empty() else "không đổi chỉ số")


func _stat_changes(definition: Dictionary) -> Array:
	var changed := Catalog.demo_loadout(draft)
	changed["shirt" if definition.slot_type == "kit" else definition.slot_type] = selected_id
	var current := Economy.gear_stats(profile, Catalog.demo_loadout(draft))
	var next := Economy.gear_stats(profile, changed)
	var result := []
	for key in STAT_NAMES:
		if current[key] != next[key]:
			result.append([key, next[key] - current[key]])
	return result


func _duration(record: Dictionary) -> String:
	if not record.has("expires_at"):
		return "Vĩnh viễn"
	var left := int(record.expires_at) - int(Time.get_unix_time_from_system())
	if left <= 0:
		return "Hết hạn"
	if left < 86400:
		return "Còn %d giờ" % maxi(1, ceili(float(left) / 3600))
	return "Còn %d ngày" % ceili(float(left) / 86400)


func _activate(equip_only := false) -> void:
	if is_shop:
		if not Profile.item_record(profile, selected_id).is_empty():
			bag_requested.emit(selected_id)
		elif not selected_id.is_empty():
			_confirm(Economy.Action.BUY)
		return
	if bag_tab == "props":
		if _definition(selected_id).get("family") == "box":
			shop_requested.emit(selected_id)
		elif _definition(selected_id).get("kind") == "material":
			workshop_requested.emit(selected_id)
		return
	if not Catalog.can_equip(selected_id):
		return
	var record := Profile.item_record(profile, selected_id)
	if record.is_empty():
		return
	if not Profile.is_active(record):
		if equip_only:
			status.text = "Trang bị đã hết hiệu lực."
			return
		_confirm(Economy.Action.RENEW)
		return
	var slot: String = _definition(selected_id).slot_type
	var worn: bool = Catalog.wears_clothing_parts(draft, selected_id) if slot == "kit" else draft.get(slot) == selected_id
	if equip_only and worn:
		return
	if slot == "kit":
		var kit := Catalog.clothing_parts(selected_id)
		for part in kit:
			if not worn and not Profile.is_active(Profile.item_record(profile, kit[part])):
				status.text = "Áo thiếu món đang có hiệu lực."
				return
		for part in ["shirt", "pants", "boots"]:
			draft.erase(part)
		if not worn:
			draft.merge(kit)
			if draft.get("frame", "male") == "male" and ProfileArt.kit_index(draft) >= 0:
				draft.erase("outfit")
		if not draft.has("frame"):
			draft.frame = Wardrobe.model(Catalog.item(selected_id).get("wardrobe_set", ""))
	elif draft.get(slot) == selected_id and not Catalog.is_standard_weapon(selected_id):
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
	var target := _fit_target() if not is_shop and is_visible_in_tree() else ""
	if not target.is_empty() and not Rig.reduced_motion and fit_tiles.size() == FIT_SLOTS.size() \
			and is_instance_valid(fit_tiles[0]):
		fit_pulse = fmod(fit_pulse + delta, 0.8)
		fit_tiles[FIT_SLOTS.find(target)].queue_redraw()


func _draw_preview() -> void:
	var center := preview.size * 0.5
	if is_shop:
		S.stage(preview, center, 63)
		rig.draw(preview, Vector2(center.x, preview.size.y - 19), 1.0, 26.0, 2.43)
	else:
		S.stage(preview, center + Vector2(0, 34), 60)
		rig.draw(preview, Vector2(center.x, center.y + 95), 1.0, 26.0, 3.3, {"hide_shadow": true})

func _draw_detail_stage() -> void:
	var center := detail_stage.size * 0.5
	var radius := minf(detail_stage.size.x, detail_stage.size.y) * 0.5 - 5
	detail_stage.draw_circle(center, radius - 5, Color("#f1dfc5"), true, -1, true)
	detail_stage.draw_arc(center, radius, 0, TAU, 64, BAG_EDGE, 1, true)
	detail_stage.draw_arc(center, radius - 6, 0, TAU, 64, Color("#dec9aa"), 1, true)
	var definition := _definition(selected_id)
	if definition.get("slot_type") == "kit":
		_draw_kit(detail_stage, Catalog.clothing_parts(selected_id), center, Vector2(145, 136))
	elif selected_id == MATERIAL:
		S.shard(detail_stage, center)
	elif definition.has("tier"):
		S.material(detail_stage, center, 56, selected_id, definition.color)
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
		if definition.slot_type == "kit":
			_draw_kit(card, Catalog.clothing_parts(item_id), plate.get_center(), Vector2(105, 59))
		else:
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
	elif definition.get("kind") == "combat_preview":
		var icon: Texture2D = definition.icon
		card.draw_texture_rect(icon, Rect2(Vector2(4, 3), card.size - Vector2(8, 6)), false)
	elif definition.has("tier"):
		S.material(card, card.size * 0.5, minf(card.size.x, card.size.y) * 0.33, item_id, definition.color)
		_draw_count(card, Stones.count(profile, item_id))
	elif item_id == MATERIAL:
		S.shard(card, card.size * 0.5 - Vector2(5, 0))
		_draw_count(card, int(profile.glass_shards))
	elif definition.kind == "quest":
		S.quest_letter(card, card.size * 0.5, 17)
		_draw_count(card, _supply_count(item_id))
	else:
		if bag_tab == "weapons":
			var name: String = "Súng chuẩn" if item_id == "weapon_standard" else definition.name
			_draw_weapon_tile_name(card, name)
		if item_id == "weapon_standard" and bag_tab == "weapons":
			item_id = _preferred_skin()
			definition = _definition(item_id)
		var record := Profile.item_record(profile, item_id)
		if definition.slot_type == "kit":
			_draw_kit(card, Catalog.clothing_parts(item_id), card.size * 0.5, card.size - Vector2(10, 7))
		elif bag_tab == "weapons":
			_draw_item(card, definition, Vector2(card.size.x * 0.5, 49), Vector2(87, 77))
		else:
			_draw_item(card, definition, card.size * 0.5, card.size - Vector2(13, 11))
		# SD-15 A7: +N top left, worn tick top right, short time left bottom left, expired dims the tile.
		if not Profile.is_active(record):
			card.draw_style_box(UI.panel_style(Color("#0b1622b8"), Color.TRANSPARENT, 6), Rect2(Vector2.ZERO, card.size))
			_draw_mark(card, "Hết hạn", Color("#944a3a"))
			return
		var level := Economy.weapon_level(profile, definition) if definition.slot_type == "weapon" \
			else int(record.get("enhance_level", 0))
		if level > 0:
			_draw_mark(card, "+%d" % level, Color("#91602b"), "top_left")
		if Catalog.demo_loadout(draft).get("shirt" if definition.slot_type == "kit" else definition.slot_type) == item_id:
			_draw_mark(card, "✓", S.TEAL)
		var short := _short_left(record)
		if not short.is_empty():
			_draw_mark(card, short, BAG_WARN, "bottom_left")


func _draw_weapon_tile_name(card: Button, title: String) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	card.draw_string(font, Vector2(maxf(5, (card.size.x - width) * 0.5), 111),
		title, HORIZONTAL_ALIGNMENT_LEFT, card.size.x - 10, 15, S.WHITE)


func _draw_worn_kit(tile: Button) -> void:
	_draw_kit(tile, draft, Vector2(tile.size.x * 0.5, 40), Vector2(54, 38))


func _draw_kit(canvas: CanvasItem, kit: Dictionary, center: Vector2, bounds: Vector2) -> void:
	var authored := ProfileArt.kit_index(kit)
	if authored >= 0:
		var size := minf(bounds.x / 28.0, bounds.y / 32.0)
		ProfileArt.draw_front_body(canvas, Transform2D(0.0, Vector2.ONE * size, 0.0,
			center + Vector2(0, bounds.y * 0.46)), authored, Color.WHITE)
		return
	for slot in ["shirt", "pants", "boots"]:
		var garment := Catalog.item(kit.get(slot, ""))
		if garment.is_empty():
			continue
		var layout: Array = {"shirt": [-0.22, 0.52], "pants": [0.12, 0.34], "boots": [0.37, 0.28]}[slot]
		_draw_item(canvas, garment, center + Vector2(0, bounds.y * layout[0]), Vector2(bounds.x, bounds.y * layout[1]))


func _draw_count(cell: Control, count: int) -> void:
	var typeface := ThemeDB.fallback_font
	var mark := str(count)
	var width := typeface.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 8
	var x := cell.size.x - width - 2
	cell.draw_style_box(UI.panel_style(BAG_PAPER, BAG_EDGE, 4), Rect2(x, cell.size.y - 19, width, 17))
	cell.draw_string(typeface, Vector2(x + 4, cell.size.y - 6), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, S.INK)


func _supply_count(id: String) -> int:
	if id == MATERIAL:
		return int(profile.glass_shards)
	if Catalog.QUEST_ITEMS.has(id):
		return Profile.owned_count(profile, id)
	return Stones.count(profile, id)


func _draw_item(canvas: CanvasItem, definition: Dictionary, center: Vector2, bounds: Vector2) -> void:
	var art: String = definition.appearance_id
	var image := Catalog.icon(art)
	var art_size := image.get_size()
	var draw_size := art_size * minf(bounds.x / art_size.x, bounds.y / art_size.y)
	canvas.draw_texture_rect(image, Rect2(center - draw_size * 0.5, draw_size), false, Catalog.icon_tint(art))


func _draw_mark(cell: Control, mark: String, fill: Color, corner := "top_right") -> void:
	var typeface := ThemeDB.fallback_font
	var width := typeface.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 6
	var x := 2.0 if corner.ends_with("left") else cell.size.x - width - 2
	var y := cell.size.y - 19 if corner.begins_with("bottom") else 2.0
	cell.draw_style_box(UI.panel_style(fill, fill, 4), Rect2(x, y, width, 17))
	cell.draw_string(typeface, Vector2(x + 3, y + 13), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, S.WHITE)


func _short_left(record: Dictionary) -> String:
	if not record.has("expires_at"):
		return ""
	var left := int(record.expires_at) - int(Time.get_unix_time_from_system())
	if left <= 0 or left >= 3 * 86400:
		return ""
	return "%dg" % maxi(1, ceili(left / 3600.0)) if left < 86400 else "%dn" % ceili(left / 86400.0)

func _bag_row(id: String) -> String:
	return "weapon_standard" if not is_shop and bag_tab == "weapons" and Catalog.is_standard_weapon(id) else id


func _owned_skins() -> Array[String]:
	var ids: Array[String] = []
	for item: Dictionary in Catalog.options("weapon"):
		if Catalog.is_standard_weapon(item.item_id) and Profile.is_active(Profile.item_record(profile, item.item_id)):
			ids.append(item.item_id)
	return ids


func _preferred_skin() -> String:
	var equipped: String = draft.get("weapon", "")
	var skins := _owned_skins()
	if skins.has(equipped):
		return equipped
	return skins[0] if not skins.is_empty() else ""


func _refresh_skins(visible: bool) -> void:
	if not is_instance_valid(skin_picker) or skin_picker.is_queued_for_deletion():
		return
	skin_picker.visible = visible
	if not visible:
		return
	skin_picker.clear()
	skin_picker.set("accessibility_name", "Kiểu dáng Súng chuẩn")
	for id in _owned_skins():
		skin_picker.add_item(Catalog.item(id).name)
		var index := skin_picker.item_count - 1
		skin_picker.set_item_metadata(index, id)
		if id == selected_id:
			skin_picker.select(index)
