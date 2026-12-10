extends Control

const S = preload("res://ui/player_ui.gd")
const UI = preload("res://ui/duel_ui.gd")
const K = preload("res://ui/wood_kit.gd")
const Catalog = preload("res://equipment/catalog.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const GearRank = preload("res://equipment/gear_rank.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const Wardrobe = preload("res://equipment/wardrobe_art.gd")
const CombatGallery = preload("res://ui/combat_item_gallery.gd")
const MatchRules = preload("res://battle/match_rules.gd")
const BagConfirm = preload("res://ui/bag_confirm.gd")
const SlotGlyphs = preload("res://ui/slot_glyphs.gd")

signal close_requested
signal profile_changed(profile: Dictionary)
signal workshop_requested(item_id: String)
## SD-17/SD-18: a box, chest or key in the bag opens its screen in the shop.
signal shop_requested(item_id: String)

const MATERIAL := "glass_shard"
const SLOT_NAMES := {"hat": "Mũ/Nón", "shirt": "Áo", "glasses": "Kính", "hair": "Tóc", "weapon": "Vũ khí", "outfit": "Set trang bị", "kit": "Áo"}
const STAT_NAMES := {"attack": "Công", "defence": "Thủ", "agility": "Nhanh", "luck": "May mắn", "max_hp": "HP", "guard": "Hộ giáp"}

var profile: Dictionary
var committed: Dictionary
var draft: Dictionary
var selected_id := ""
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
var detail_panel: Panel
var status: Label
var detail_action: Button
var secondary_action: Button
var close_button: Button
var preview: Panel
var slots: Array[TextureRect] = []
var confirmation: BagConfirm
var pending_action: Economy.Action
var pending_item := ""
## MB-12: the card's own confirmation, so the renew dialog keeps its single job.
var gender_confirmation: BagConfirm
var pending_gender := ""



const Stones = preload("res://equipment/forge_stones.gd")
const GenderChange = preload("res://equipment/gender_change.gd")
# SD-15 Pha D theme, after the Gunny bag concept: a wood frame with gold trim, parchment plates,
# cream slots, glossy yellow actions and orange for whatever is active.
const BAG_WOOD := Color("#6e4120")
const BAG_TRIM := Color("#e2a63c")
const BAG_TITLE_BAR := Color("#3f2311")
const BAG_CREAM := Color("#fbecc8")
const BAG_PARCH := Color("#f3e2bd")
const BAG_PARCH_EDGE := Color("#b08048")
const BAG_GRID := Color("#e4d3ae")
const BAG_SLOT := Color("#fbf3e0")
const BAG_SLOT_EMPTY := Color("#ecdfc2")
const BAG_SLOT_EDGE := Color("#c4a372")
const BAG_INK := Color("#4a2a12")
const BAG_MUTED := Color("#7a5530")
const BAG_CHIP := Color("#7a4520")
const BAG_TAB := Color("#8c4f22")
const BAG_GOLD := Color("#f6c443")
const BAG_GOLD_EDGE := Color("#b97a17")
const BAG_ORANGE := Color("#e0791f")
const BAG_RED := Color("#cf3b26")
const BAG_TITLE := Color("#a8410a")
const BAG_PAPER := Color("#fbefdc")
const BAG_EDGE := Color("#cfb893")
const BAG_UP := Color("#26773a")
const BAG_DOWN := Color("#b3301f")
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
const BAG_TABS := [["clothes", "Trang phục"], ["weapons", "Vũ khí"], ["props", "Đạo cụ"]]
## Window layout at 960×540, in window coordinates (SD-15 Pha E: personal sheet ~half the window).
const BAG_WINDOW := Rect2(16, 26, 928, 488)
const SHEET := Rect2(12, 46, 474, 432)
const BAG_AREA := Rect2(494, 46, 378, 432)
const BAG_TAB_X := 876.0
const BAG_COLUMNS := 7
const BAG_TILE := Vector2(48, 48)
## Floating item menu beside the chosen grid cell; taller on the Weapons tab for the skin picker.
const DETAIL_SIZE := Vector2(268, 206)
## Totals in the Gunny order: two columns, Tấn công and Nhanh nhẹn on top, Phòng thủ and May mắn under.
const TOTAL_STATS := [["attack", "Tấn công"], ["agility", "Nhanh\nnhẹn"], ["defence", "Phòng thủ"], ["luck", "May mắn"]]
const STAT_HELP := {"attack": "Tăng sát thương mỗi phát bắn.", "defence": "Giảm sát thương nhận và cộng HP tối đa.",
	"agility": "Thêm Thể lực mỗi lượt, giúp giành lượt đầu.", "luck": "Tăng tỷ lệ và sát thương chí mạng."}
## Glossy bars on the right of the stats plate. Chí mạng lives in the May mắn tooltip (2026-12-10).
const DERIVED := [["damage", "Sát thương", Color("#ea9b1c")], ["armor", "Giảm\nsát thương", Color("#0e7ed4")],
	["max_hp", "Máu", Color("#cd2206")], ["stamina", "Thể lực", Color("#93d30a")]]
## Worn slots, read top to bottom and left to right (user's order, 2026-12-10). Slots outside
## FIT_SLOTS have no item kind yet and stay locked (phương án A).
const WORN_LEFT := [["hat", "Nón"], ["glasses", "Kính"], ["hair", "Tóc"], ["face", "Mặt"],
	["kit", "Áo"], ["accessory", "Phụ kiện"], ["outfit", "Set"], ["wing", "Cánh"]]
const WORN_RIGHT := [["bracelet", "Vòng tay"], ["ring", "Nhẫn"], ["bracelet", "Vòng tay"], ["ring", "Nhẫn"],
	["necklace", "Dây chuyền"], ["balloon", "Bong bóng"], ["wedding_ring", "Nhẫn cưới"], ["other", "Khác"]]
const WORN_MIDDLE := [["weapon", "Vũ khí"], ["weapon2", "Vũ khí phụ"], ["badge", "Huy hiệu"]]
const SLOT_CELL := 52.0
const SLOT_STEP := Vector2(60, 56)
# Gunny concept colours (Pha E5).
const SLOT_BODY := Color("#dcd5b9")
const SLOT_LIGHT := Color("#fff0cf")
const SLOT_SHADE := Color("#aea485")
const GLYPH_LIGHT := Color("#f4ecd6")
const GLYPH_DARK := Color("#a2977a")
const BAG_CELL := Color("#ebe0cc")
const BAG_CELL_EDGE := Color("#6f5d44")
const EXP_BAR := Color("#353132")
const PLATE_FILL := Color("#b89a5c")
const PLATE_EDGE := Color("#5d4c2e")
const PLATE_LINE := Color("#fff1cd")
const BOX_FILL := Color("#86693d")
const BOX_TOP := Color("#4e361a")
const BOX_LOW := Color("#c0a56a")
const CAPTION := Color("#fff3d6")
const CAPTION_EDGE := Color("#6b451a")
const TIP_FILL := Color(0.15, 0.09, 0.04, 0.96)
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
## Locked slots (no item kind yet), for tests and redraws.
var locked_tiles: Array[Control] = []
## Whether the item menu is open beside the chosen cell (opened by a click, Enter or show_owned).
var detail_open := false
var bold_font: FontVariation
var level_label: Label
var xp_meter: ProgressBar
var xp_percent: Label
var power_label: Label
var power_delta: Label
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
var sort_button: Button
## Sort toggle under the grid: kind, then upgrade level, then name.
var bag_sorted := false


func _build_bag() -> void:
	# SD-15 Pha D: a window over the lobby, after the Gunny bag. Personal info on the left for every
	# tab, the owned grid on the right with vertical tabs on its edge, the chosen item in a box under
	# the grid, then wallet and Sort. Wearing saves at once (D9), so there is no Undo or Save.
	bag_title(panel, "Túi", "bag").size.x = 60
	var section := S.label(panel, Rect2(104, 8, 150, 26), "Thông tin cá nhân", 14, Color.WHITE)
	section.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	section.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	section.add_theme_stylebox_override("normal", K.box(K.TONES.red[0], K.TONES.red[1], 7, 2, K.TONES.red[2], 3))
	K.outline_text(section, K.TONES.red[4], 4)
	var tabs := ButtonGroup.new()
	bag_tabs.clear()
	for index in range(BAG_TABS.size()):
		var entry: Array = BAG_TABS[index]
		var button := _bag_button(panel, Rect2(BAG_TAB_X, 58 + index * 112, 44, 104), "", 15)
		button.set_meta("title", entry[1])
		button.set("accessibility_name", entry[1])
		button.tooltip_text = entry[1]
		button.toggle_mode = true
		button.button_group = tabs
		button.set_pressed_no_signal(entry[0] == bag_tab)
		button.pressed.connect(_set_bag_tab.bind(entry[0]))
		button.toggled.connect(func(_on: bool) -> void: button.queue_redraw())
		button.draw.connect(_draw_vertical_tab.bind(button))
		K.set_tone(button, "gold", "red")
		bag_tabs[entry[0]] = button

	# Tab order follows tree order: the slots on the left first, then search above the filters.
	panel.theme = _tooltip_theme()
	panel.gui_input.connect(_close_detail_on_click)
	_build_fitting()
	var cloth := bag_tab == "clothes"
	var weapons := bag_tab == "weapons"
	var area := BAG_AREA
	_bag_plate(area, BAG_GRID)
	var titles := {"clothes": "Trang phục", "weapons": "Vũ khí sở hữu", "props": "Đạo cụ"}
	S.heading(panel, Rect2(area.position.x + 10, area.position.y + 6, 150, 30), titles[bag_tab], 17) \
		.add_theme_color_override("font_color", BAG_INK)
	var hints := {"clothes": "Tìm trang phục", "weapons": "Tìm vũ khí", "props": "Tìm vật phẩm"}
	_add_search(Rect2(area.end.x - 202, area.position.y + 6, 194, 30), hints[bag_tab])
	var grid_top := area.position.y + 42.0
	if not weapons:
		grid_top = _build_filters(CLOTHING_FILTERS if cloth else PROP_FILTERS, area.position + Vector2(8, 42), area.end.x - 8) + 6

	bag_columns = BAG_COLUMNS
	var tile_size := _bag_tile_size()
	var grid_width := bag_columns * (tile_size.x + TILE_GAP) - TILE_GAP
	var footer_top := area.end.y - 40
	scroller = ScrollContainer.new()
	scroller.position = Vector2(area.position.x + floorf((area.size.x - grid_width - 12) * 0.5), grid_top)
	scroller.size = Vector2(grid_width + 12, footer_top - 4 - grid_top)
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroller.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroller.follow_focus = true
	panel.add_child(scroller)
	scroller.get_v_scroll_bar().value_changed.connect(func(_value: float) -> void: _place_detail())
	grid = GridContainer.new()
	grid.columns = bag_columns
	grid.add_theme_constant_override("h_separation", TILE_GAP)
	grid.add_theme_constant_override("v_separation", TILE_GAP)
	scroller.add_child(grid)
	empty_label = S.label(panel, Rect2(scroller.position + Vector2(20, 30), Vector2(scroller.size.x - 40, 70)), "", 15, BAG_MUTED)
	empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var backing := UI.panel_style(BAG_SLOT, BAG_SLOT_EDGE, 10)
	empty_label.add_theme_stylebox_override("normal", backing)

	# SD-15 Pha E: the chosen item opens a small menu beside its cell (name, what it changes, actions);
	# details also show in the cell's tooltip, so the grid keeps the whole right side.
	var height := DETAIL_SIZE.y + (36.0 if weapons else 0.0)
	var detail := K.paper(panel, Rect2(Vector2.ZERO, Vector2(DETAIL_SIZE.x, height)))
	detail_panel = detail
	detail.hide()
	var text_width := DETAIL_SIZE.x - 20
	detail_name = S.heading(detail, Rect2(10, 4, text_width, 26), "", 17)
	detail_name.add_theme_color_override("font_color", BAG_TITLE)
	detail_type = S.label(detail, Rect2(10, 30, text_width, 20), "", 13, BAG_INK)
	detail_value = S.label(detail, Rect2(10, 50, text_width, 20), "", 14, BAG_INK)
	detail_note = S.label(detail, Rect2(10, 70, text_width, 40), "", 13, BAG_INK)
	detail_note.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	detail_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_status = S.label(detail, Rect2(10, 110, text_width, 18), "", 13, BAG_TITLE)
	detail_action = _bag_button(detail, Rect2(8, 132, DETAIL_SIZE.x - 16, 32), "", 15, true)
	detail_action.pressed.connect(_activate)
	secondary_action = _bag_button(detail, Rect2(8, 168, DETAIL_SIZE.x - 16, 30), "", 13)
	secondary_action.pressed.connect(_secondary)
	if cloth:
		detail_value.hide()
		detail_note.hide()
		# SD-15 A5: what the garment changes before it is worn, up green and down red.
		detail_compare = RichTextLabel.new()
		detail_compare.bbcode_enabled = true
		detail_compare.scroll_active = false
		detail_compare.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail_compare.mouse_filter = Control.MOUSE_FILTER_IGNORE
		detail_compare.position = Vector2(10, 52)
		detail_compare.size = Vector2(text_width, 50)
		detail_compare.add_theme_font_size_override("normal_font_size", 15)
		detail_compare.add_theme_color_override("default_color", BAG_INK)
		detail.add_child(detail_compare)
	elif weapons:
		skin_picker = OptionButton.new()
		skin_picker.position = Vector2(8, 204)
		skin_picker.size = Vector2(DETAIL_SIZE.x - 16, 30)
		skin_picker.fit_to_longest_item = false
		skin_picker.item_selected.connect(func(index: int) -> void:
			selected_id = skin_picker.get_item_metadata(index)
			_refresh_tiles()
			_refresh_bag())
		detail.add_child(skin_picker)
		var style := UI.panel_style(BAG_SLOT, BAG_SLOT_EDGE, 7)
		for state in ["normal", "hover", "pressed"]:
			skin_picker.add_theme_stylebox_override(state, style)
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			skin_picker.add_theme_color_override(state, BAG_INK)

	_build_wallet(panel, Vector2(area.position.x + 8, footer_top + 5))
	sort_button = _bag_button(panel, Rect2(area.end.x - 100, footer_top + 4, 92, 30), "Sắp xếp", 14, true)
	sort_button.toggle_mode = true
	sort_button.set_pressed_no_signal(bag_sorted)
	sort_button.tooltip_text = "Xếp theo loại, cấp cường hóa rồi tên"
	sort_button.toggled.connect(func(on: bool) -> void:
		bag_sorted = on
		_refresh())

	# SD-15 D9: wearing saves at once, as in Gunny, so the bottom Undo and Save bar is gone and the
	# last result reads in the title bar.
	status = K.outlined(panel, Rect2(262, 6, panel.size.x - 316, 30), "", 13, K.LIGHT, 4, K.OUTLINE)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	close_button = bag_close(panel, "Đóng túi")
	close_button.tooltip_text = "Đóng (Esc)"
	close_button.pressed.connect(close_requested.emit)


## SD-15 D8, redrawn 2026-12-10 after the shop concept (ui/wood_kit.gd): the tan wood window with plank
## seams and a striped awning across its top that every lobby page shares (bag, shop, workshop, settings).
static func bag_window(parent: Control, bounds: Rect2) -> Panel:
	var window := S.panel(parent, bounds, Color.TRANSPARENT, Color.TRANSPARENT, 14)
	window.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	window.mouse_filter = Control.MOUSE_FILTER_STOP
	window.draw.connect(func() -> void:
		K.draw_frame(window, Rect2(Vector2.ZERO, window.size))
		K.draw_awning(window, Rect2(4, 3, window.size.x - 8, 44), K.AWNING_WOOD))
	return window


## Outlined white title on the window's awning, after an optional gold icon.
static func bag_title(window: Control, title: String, icon := "") -> Label:
	var left := 16.0
	if not icon.is_empty():
		window.draw.connect(func() -> void:
			S.icon(window, icon, Vector2(28, 21), K.OUTLINE)
			S.icon(window, icon, Vector2(26, 20), BAG_GOLD))
		left = 44.0
	var heading := K.outlined(window, Rect2(left, 1, 300, 36), title, 24, K.LIGHT, 7, K.OUTLINE)
	return heading


## The red × at the right end of the awning.
static func bag_close(window: Control, label: String) -> Button:
	var button := K.button(window, Rect2(window.size.x - 46, 6, 36, 30), "×", "red", 18)
	button.set("accessibility_name", label)
	return button


## Bag tabs stand on the right edge of the grid, their words turned to read top to bottom.
func _draw_vertical_tab(button: Button) -> void:
	var title: String = button.get_meta("title")
	var font := ThemeDB.fallback_font
	var points := 15
	var width := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
	button.draw_set_transform(button.size * 0.5, PI * 0.5)
	if button.button_pressed:
		button.draw_string_outline(font, Vector2(-width * 0.5, 5), title, HORIZONTAL_ALIGNMENT_LEFT, -1, points, 4,
			K.TONES.red[4])
	button.draw_string(font, Vector2(-width * 0.5, 5), title, HORIZONTAL_ALIGNMENT_LEFT, -1, points,
		K.LIGHT if button.button_pressed else K.TONES.gold[3])
	button.draw_set_transform(Vector2.ZERO)


func _build_wallet(footer: Control, at: Vector2) -> void:
	# SD-15 A6: balances stay visible while renewing; the coin letter and tooltip name each currency.
	wallet_values.clear()
	for index in range(WALLET.size()):
		var entry: Array = WALLET[index]
		var chip := S.panel(footer, Rect2(at + Vector2(index * 84, 0), Vector2(80, 29)), BAG_PAPER, BAG_EDGE, 8)
		chip.mouse_filter = Control.MOUSE_FILTER_STOP
		chip.tooltip_text = "%s · %s" % [entry[1], entry[2]]
		chip.draw.connect(S.coin.bind(chip, Vector2(15, 14.5), entry[0], 9.0))
		var value := S.label(chip, Rect2(27, 0, 49, 29), "", 13, S.INK)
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


func _bag_tile_size() -> Vector2:
	return BAG_TILE


func _bag_plate(bounds: Rect2, fill := BAG_PARCH) -> Panel:
	# Concept look: the grid sits on a stitched khaki field, the sheets with text on cream paper.
	if fill == BAG_GRID:
		return K.field(panel, bounds)
	return K.paper(panel, bounds)


func _bag_button(parent: Control, bounds: Rect2, title: String, points: int, primary := false) -> Button:
	return bag_button(parent, bounds, title, points, primary)


## Cream button, or the glossy gold one for the main action; red with white text while pressed or
## chosen (ui/wood_kit.gd tones).
static func bag_button(parent: Control, bounds: Rect2, title: String, points: int, primary := false) -> Button:
	var button := K.button(parent, bounds, title, "gold" if primary else "cream", points)
	K.set_tone(button, "gold" if primary else "cream", "red")
	if points >= 17:
		button.add_theme_font_override("font", S.SERIF)
	return button


## Keyboard focus ring in the bag's orange, on every page in the bag theme.
static func bag_focus() -> StyleBoxFlat:
	var focus := UI.panel_style(Color.TRANSPARENT, BAG_ORANGE, 8)
	focus.draw_center = false
	focus.set_border_width_all(2)
	return focus


## The shine on the top half of a yellow action button, as on the concept's buttons.
static func draw_gloss(button: Button) -> void:
	if button.button_pressed or button.disabled:
		return
	var shine := UI.panel_style(Color(1, 1, 1, 0.3), Color.TRANSPARENT, 7)
	shine.corner_radius_bottom_left = 2
	shine.corner_radius_bottom_right = 2
	button.draw_style_box(shine, Rect2(3, 2, button.size.x - 6, button.size.y * 0.42))


func _build_fitting() -> void:
	# SD-15 Pha E, after the clearer Gunny bag (tham-chieu/sd-15/02): level and name on top, 16 worn
	# slots in two 2×4 blocks round an unframed figure, three slots under it, the EXP bar and Lực chiến,
	# then the totals on their own plate. Light rising under the figure shows the weapon's rank.
	var fitting := _bag_plate(SHEET)
	var badge := Control.new()
	badge.position = Vector2(8, 5)
	badge.size = Vector2(36, 36)
	badge.mouse_filter = Control.MOUSE_FILTER_STOP
	badge.draw.connect(_draw_level_badge.bind(badge))
	fitting.add_child(badge)
	level_label = S.label(badge, Rect2(Vector2.ZERO, badge.size), "", 17, S.INK)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level_label.mouse_filter = Control.MOUSE_FILTER_PASS
	S.heading(fitting, Rect2(52, 5, 200, 36), "Khách P1", 22).add_theme_color_override("font_color", BAG_INK)
	preview = Panel.new()
	preview.position = Vector2(128, 34)
	preview.size = Vector2(218, 174)
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	preview.draw.connect(_draw_preview)
	fitting.add_child(preview)
	fit_tiles.clear()
	locked_tiles.clear()
	var live := {}
	var right_x := SHEET.size.x - 8 - SLOT_CELL - SLOT_STEP.x
	for index in range(WORN_LEFT.size()):
		_worn_slot(fitting, WORN_LEFT[index], Vector2(8 + (index % 2) * SLOT_STEP.x, 44 + (index / 2) * SLOT_STEP.y), live)
	for index in range(WORN_RIGHT.size()):
		_worn_slot(fitting, WORN_RIGHT[index], Vector2(right_x + (index % 2) * SLOT_STEP.x, 44 + (index / 2) * SLOT_STEP.y), live)
	var middle_x := preview.position.x + (preview.size.x - (SLOT_CELL * 3 + 16)) * 0.5
	for index in range(WORN_MIDDLE.size()):
		_worn_slot(fitting, WORN_MIDDLE[index], Vector2(middle_x + index * (SLOT_CELL + 8), 44 + 3 * SLOT_STEP.y), live)
	# Index order stays FIT_SLOTS (hat, hair, kit, glasses, outfit, weapon) for _refresh_bag and tests.
	var images := {}
	for slot: String in FIT_SLOTS:
		fit_tiles.append(live[slot])
		images[slot] = live[slot].get_meta("image")
	for slot: String in FIT_SLOTS:
		slots.append(images[slot])

	# EXP bar and Lực chiến on one row, as Gunny's "EXP … LC:".
	var row_y := 44 + 4 * SLOT_STEP.y + 4
	xp_meter = UI.meter(fitting, Rect2(8, row_y, 262, 20), BAG_GOLD)
	xp_meter.mouse_filter = Control.MOUSE_FILTER_STOP
	xp_meter.add_theme_stylebox_override("background", UI.panel_style(EXP_BAR, Color("#1c1a1b"), 3))
	xp_meter.add_theme_stylebox_override("fill", UI.panel_style(BAG_GOLD, Color.TRANSPARENT, 3))
	var exp_name := S.label(xp_meter, Rect2(6, 0, 40, 20), "EXP", 13, Color("#e9e1ce"))
	exp_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	xp_percent = S.label(xp_meter, Rect2(46, 0, 170, 20), "", 13, Color("#e9e1ce"))
	xp_percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	xp_percent.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var power_name := _caption(fitting, Rect2(274, row_y - 2, 36, 24), "LC:", Color("#f0c040"), Color("#7a1d0a"))
	power_name.tooltip_text = "Lực chiến"
	var power_box := S.panel(fitting, Rect2(312, row_y, 104, 20), Color("#6e6a5a"), Color("#3e3a2e"), 3)
	power_label = S.label(power_box, Rect2(Vector2.ZERO, power_box.size), "", 14, S.WHITE)
	power_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	power_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	power_label.add_theme_font_override("font", _bold())
	power_label.set_meta("caption", power_name)
	power_delta = S.label(fitting, Rect2(418, row_y - 2, 52, 24), "", 13, BAG_UP)
	power_delta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	# Totals plate: olive paper, cream inner line, a dashed divider, captions outlined in brown.
	var plate_rect := Rect2(4, row_y + 26, SHEET.size.x - 8, SHEET.size.y - row_y - 30)
	var plate := Panel.new()
	plate.position = plate_rect.position
	plate.size = plate_rect.size
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_theme_stylebox_override("panel", UI.panel_style(PLATE_FILL, PLATE_EDGE, 5))
	plate.draw.connect(_draw_stat_plate.bind(plate))
	fitting.add_child(plate)
	stat_values.clear()
	stat_deltas.clear()
	derived_values.clear()
	for index in range(TOTAL_STATS.size()):
		var key: String = TOTAL_STATS[index][0]
		var at := Vector2(4 + (index % 2) * 128, 20 + (index / 2) * 54)
		var name := _caption(plate, Rect2(at, Vector2(68, 34)), TOTAL_STATS[index][1])
		var box := Panel.new()
		box.position = at + Vector2(71, 0)
		box.size = Vector2(54, 34)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_theme_stylebox_override("panel", UI.panel_style(BOX_FILL, BOX_TOP, 3))
		box.draw.connect(_draw_value_box.bind(box))
		plate.add_child(box)
		var value := _outlined_value(box, 16)
		value.set_meta("caption", name)
		stat_values[key] = value
		var delta := S.label(plate, Rect2(box.position + Vector2(0, -17), Vector2(box.size.x, 17)), "", 13, BAG_UP)
		delta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		stat_deltas[key] = delta
	var bar_x := 268.0
	for index in range(DERIVED.size()):
		var key: String = DERIVED[index][0]
		var y := 8 + index * 30.0
		var name := _caption(plate, Rect2(bar_x, y - 3, 84, 32), DERIVED[index][1])
		var bar := Panel.new()
		bar.position = Vector2(bar_x + 88, y + 1)
		bar.size = Vector2(plate_rect.size.x - bar_x - 96, 25)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var color: Color = DERIVED[index][2]
		bar.add_theme_stylebox_override("panel", UI.panel_style(color, color.darkened(0.55), 5))
		bar.draw.connect(_draw_gloss_bar.bind(bar, color))
		plate.add_child(bar)
		var value := _outlined_value(bar, 16)
		value.set_meta("caption", name)
		derived_values[key] = value


## One worn slot: a Button for kinds the game has, a locked Control for the rest (phương án A).
func _worn_slot(parent: Control, entry: Array, at: Vector2, live: Dictionary) -> void:
	var slot: String = entry[0]
	var rect := Rect2(at, Vector2(SLOT_CELL, SLOT_CELL))
	if slot in FIT_SLOTS:
		var tile := Button.new()
		tile.position = rect.position
		tile.size = rect.size
		tile.focus_mode = Control.FOCUS_ALL
		var body := UI.panel_style(SLOT_BODY, SLOT_SHADE, 4)
		tile.add_theme_stylebox_override("normal", body)
		tile.add_theme_stylebox_override("hover", UI.panel_style(SLOT_BODY.lightened(0.08), BAG_GOLD_EDGE, 4))
		tile.add_theme_stylebox_override("pressed", UI.panel_style(SLOT_BODY.darkened(0.06), SLOT_SHADE, 4))
		tile.add_theme_stylebox_override("focus", bag_focus())
		tile.set("accessibility_name", entry[1])
		tile.tooltip_text = entry[1]
		tile.pressed.connect(_filter_fit_slot.bind(slot))
		parent.add_child(tile)
		tile.draw.connect(_draw_slot_body.bind(tile, slot))
		if slot == "kit":
			tile.draw.connect(_draw_worn_kit.bind(tile))
		var image := S.item_image(tile, Rect2(5, 5, SLOT_CELL - 10, SLOT_CELL - 10))
		tile.set_meta("image", image)
		# Rank border, +N and the lit-target ring go on top of the icon.
		var overlay := Control.new()
		overlay.size = rect.size
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.draw.connect(_draw_fit_slot.bind(overlay, slot))
		tile.add_child(overlay)
		tile.set_meta("overlay", overlay)
		live[slot] = tile
		return
	var locked := Panel.new()
	locked.position = rect.position
	locked.size = rect.size
	locked.mouse_filter = Control.MOUSE_FILTER_STOP
	locked.tooltip_text = "%s\nChưa mở · sắp có" % entry[1]
	locked.add_theme_stylebox_override("panel", UI.panel_style(SLOT_BODY, SLOT_SHADE, 4))
	locked.draw.connect(_draw_slot_body.bind(locked, slot, true))
	parent.add_child(locked)
	locked_tiles.append(locked)


## Raised face of a slot: light on the top and left edges; an engraved glyph while empty or locked.
func _draw_slot_body(tile: Control, slot: String, locked := false) -> void:
	tile.draw_line(Vector2(3, 1.5), Vector2(tile.size.x - 3, 1.5), SLOT_LIGHT, 1.0)
	tile.draw_line(Vector2(1.5, 3), Vector2(1.5, tile.size.y - 3), SLOT_LIGHT, 1.0)
	var worn := "" if locked else String(Catalog.demo_loadout(draft).get("shirt" if slot == "kit" else slot, ""))
	if worn.is_empty():
		var centre := tile.size * 0.5
		SlotGlyphs.draw(tile, slot, centre + Vector2(0, 1), GLYPH_DARK)
		SlotGlyphs.draw(tile, slot, centre, GLYPH_LIGHT)


## Outlined bold caption, right-aligned, one or two lines like Gunny's stat labels.
func _caption(parent: Control, bounds: Rect2, text: String, fill := CAPTION, edge := CAPTION_EDGE) -> Label:
	var label := S.label(parent, bounds, text, 13, fill)
	label.add_theme_font_override("font", _bold())
	label.add_theme_constant_override("outline_size", 5)
	label.add_theme_color_override("font_outline_color", edge)
	label.add_theme_constant_override("line_spacing", -7)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_STOP
	return label


func _outlined_value(parent: Control, points: int) -> Label:
	var label := S.label(parent, Rect2(Vector2.ZERO, parent.size), "", points, S.WHITE)
	label.add_theme_font_override("font", _bold())
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", Color("#2a1a08"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _bold() -> FontVariation:
	if bold_font == null:
		bold_font = FontVariation.new()
		bold_font.base_font = K.FONT
		bold_font.variation_embolden = 0.8
	return bold_font


func _draw_stat_plate(plate: Control) -> void:
	plate.draw_style_box(UI.panel_style(Color.TRANSPARENT, PLATE_LINE, 4), Rect2(Vector2(3, 3), plate.size - Vector2(6, 6)))
	var x := 262.0
	plate.draw_dashed_line(Vector2(x, 10), Vector2(x, plate.size.y - 10), Color("#8a7444"), 1.0, 3.0)
	plate.draw_dashed_line(Vector2(x + 1, 10), Vector2(x + 1, plate.size.y - 10), Color("#d8c08a"), 1.0, 3.0)


## Recessed value box: dark lip on top, light lip below.
func _draw_value_box(box: Control) -> void:
	box.draw_line(Vector2(3, 1.5), Vector2(box.size.x - 3, 1.5), BOX_TOP, 2.0)
	box.draw_line(Vector2(3, box.size.y - 1), Vector2(box.size.x - 3, box.size.y - 1), BOX_LOW, 1.0)


## Glossy bar: a pale band over the top 40 %, a darker line along the bottom.
func _draw_gloss_bar(bar: Control, color: Color) -> void:
	var shine := UI.panel_style(Color(color.lightened(0.45), 0.85), Color.TRANSPARENT, 4)
	shine.set_border_width_all(0)
	bar.draw_style_box(shine, Rect2(3, 2, bar.size.x - 6, bar.size.y * 0.4))
	bar.draw_line(Vector2(4, bar.size.y - 2), Vector2(bar.size.x - 4, bar.size.y - 2), color.darkened(0.25), 2.0)


func _draw_level_badge(badge: Control) -> void:
	var center := badge.size * 0.5
	badge.draw_circle(center, 17.5, BAG_GOLD.darkened(0.4), true, -1, true)
	badge.draw_circle(center, 15.5, BAG_GOLD, true, -1, true)
	badge.draw_arc(center, 12.5, 0, TAU, 40, Color(S.WHITE, 0.55), 1.0, true)


func _refresh_fitting(demo_gear: Dictionary) -> void:
	var summary := Economy.profile_summary(profile, demo_gear)
	var tried := _try_on(demo_gear)
	var next := summary if tried.is_empty() else Economy.profile_summary(profile, tried)
	var progress: Vector2i = summary.progress
	level_label.text = str(summary.level)
	level_label.get_parent().tooltip_text = "Cấp %d" % summary.level
	xp_meter.max_value = maxi(1, progress.y)
	xp_meter.value = xp_meter.max_value if progress.y == 0 else progress.x
	xp_percent.text = "Tối đa" if progress.y == 0 else "%d%%" % floori(100.0 * progress.x / progress.y)
	xp_meter.tooltip_text = "KN tối đa" if progress.y == 0 else "KN %d / %d" % [progress.x, progress.y]
	var stats: Dictionary = summary.stats
	var combat: Dictionary = summary.combat
	var power_change := int(next.power) - int(summary.power)
	power_label.text = str(summary.power)
	power_delta.text = "" if power_change == 0 else ("▲%d" % power_change if power_change > 0 else "▼%d" % -power_change)
	power_delta.add_theme_color_override("font_color", BAG_UP if power_change > 0 else BAG_DOWN)
	power_label.get_meta("caption").tooltip_text = "Lực chiến của bộ đang mặc, tính từ chỉ số, sát thương vũ khí, Hộ giáp và HP.\nChỉ để so sánh: Phòng Công bằng không dùng."
	power_label.get_parent().tooltip_text = power_label.get_meta("caption").tooltip_text
	for entry: Array in TOTAL_STATS:
		var key: String = entry[0]
		var change := int(next.stats[key]) - int(stats[key])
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
		elif key == "luck":
			help += "\nTỉ lệ chí mạng %d%% · Sát thương chí mạng ×%.2f." % [roundi(combat.crit * 100), combat.crit_mult]
		var tip := "%s\n%s" % [help, " · ".join(parts) if not parts.is_empty() else "Chưa có nguồn cộng"]
		stat_values[key].get_meta("caption").tooltip_text = tip
	var shown := {
		"damage": [str(combat.damage), "Sát thương gốc của vũ khí, nhân với Công ×%.2f khi bắn." % combat.attack_multiplier],
		"max_hp": [str(combat.get("max_hp", MatchRules.MAX_HP)), "Theo cấp, Thủ và trang bị. Phòng Công bằng dùng HP %d." % MatchRules.MAX_HP],
		"armor": ["%d%%" % roundi(combat.armor * 100), "Phần sát thương được Hộ giáp và Thủ chặn lại."],
		"stamina": [str(summary.stamina), "Thể lực mỗi lượt: %d cộng 1 mỗi %d Nhanh." % [MatchRules.MAX_STAMINA, MatchRules.STAMINA_AGILITY_STEP]],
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
		fit_tiles[index].get_meta("overlay").queue_redraw()


## The worn set with the selected item put on, for the ▲▼ beside the totals (SD-15 D9);
## empty when the item cannot be worn now or is already worn.
func _try_on(worn_gear: Dictionary) -> Dictionary:
	if bag_tab == "props" or not Catalog.can_equip(selected_id) or not _fits(selected_id):
		return {}
	if not Profile.is_active(Profile.item_record(profile, selected_id)):
		return {}
	var slot: String = _definition(selected_id).get("slot_type", "")
	var key := "shirt" if slot == "kit" else slot
	if key.is_empty() or worn_gear.get(key) == selected_id:
		return {}
	var gear := worn_gear.duplicate()
	gear[key] = selected_id
	return gear


## Slot the selected item would go into, so that slot can light up (B5).
func _fit_target() -> String:
	if bag_tab != "clothes" or not Catalog.can_equip(selected_id) or not _fits(selected_id):
		return ""
	var slot: String = _definition(selected_id).get("slot_type", "")
	return "kit" if slot == "shirt" else (slot if slot in FIT_SLOTS else "")


## Over the slot icon: rank border and +N for weapon, hat and shirt alike, and the lit ring on the
## slot the chosen item goes into (B5).
func _draw_fit_slot(overlay: Control, slot: String) -> void:
	var gear := Catalog.demo_loadout(draft)
	var item_id: String = gear.get("shirt" if slot == "kit" else slot, "")
	if not item_id.is_empty():
		var definition := Catalog.item(item_id)
		var level := Economy.weapon_level(profile, definition) if slot == "weapon" \
			else int(Profile.item_record(profile, item_id).get("enhance_level", 0))
		if level > 0:
			GearRank.slot_border(overlay, GearRank.tier_for(level), 4)
			_draw_mark(overlay, "+%d" % level, Color("#91602b"), "bottom_left")
	if _fit_target() == slot:
		var glow := 1.0 if Rig.reduced_motion else 0.6 + 0.4 * cos(fit_pulse * TAU / 0.8)
		var edge := StyleBoxFlat.new()
		edge.draw_center = false
		edge.set_border_width_all(2)
		edge.set_corner_radius_all(4)
		edge.border_color = Color(BAG_ORANGE, glow)
		overlay.draw_style_box(edge, Rect2(Vector2.ZERO, overlay.size))


func _filter_fit_slot(slot: String) -> void:
	if slot == "weapon":
		show_owned(Catalog.demo_loadout(draft).weapon)
		return
	if bag_tab != "clothes":
		_set_bag_tab("clothes")
	search.clear()
	_set_filter(slot)
	for index in range(CLOTHING_FILTERS.size()):
		filters[index].set_pressed_no_signal(CLOTHING_FILTERS[index][0] == slot)


func _set_bag_tab(tab: String) -> void:
	if bag_tab == tab:
		return
	bag_selections[bag_tab] = selected_id
	bag_tab = tab
	detail_open = false
	category = "all"
	query = ""
	selected_id = bag_selections.get(tab, "")
	_build()
	if bag_tabs.has(tab):
		bag_tabs[tab].grab_focus()
	else:
		search.grab_focus()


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


func show_page(data: Dictionary) -> void:
	profile = data
	committed = Profile.loadout(profile)
	draft = committed.duplicate()
	detail_open = false
	show()
	_refresh()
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
	detail_open = true
	_refresh()
	var index := visible_ids.find(_bag_row(item_id))
	if index >= 0:
		cards[index].grab_focus()


func _build() -> void:
	if is_instance_valid(panel):
		remove_child(panel)
		panel.queue_free()
	for question in [confirmation, gender_confirmation]:
		if is_instance_valid(question):
			remove_child(question)
			question.queue_free()
	cards.clear()
	filters.clear()
	slots.clear()
	preview = null
	skin_picker = null

	panel = bag_window(self, BAG_WINDOW)
	_build_bag()
	_build_confirmation()
	_refresh()


func _build_confirmation() -> void:
	# Both questions wear the bag theme instead of Godot's grey ConfirmationDialog.
	confirmation = BagConfirm.new()
	confirmation.title = "Xác nhận giao dịch"
	confirmation.confirmed.connect(_complete_purchase)
	add_child(confirmation)
	gender_confirmation = BagConfirm.new()
	gender_confirmation.title = "Đổi giới tính"
	gender_confirmation.ok_text = "Đổi giới"
	gender_confirmation.confirmed.connect(_complete_gender_change)
	add_child(gender_confirmation)


## Filter chips sized to their words. When the row would overflow even at 13 px it wraps onto a
## second row (the Props tab in the narrower Pha E grid). Returns the y under the last row.
func _build_filters(definitions: Array, at: Vector2, right: float) -> float:
	# SD-15 A3: size each filter to its words; step the font down only when the row would overflow.
	var font := K.FONT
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
	var y := at.y
	var group := ButtonGroup.new()
	for index in range(definitions.size()):
		var item: Array = definitions[index]
		if x + widths[index] > right:
			x = at.x
			y += 34
		# Teal filter chips, brighter while chosen, as in the shop (ui/wood_kit.gd).
		var tab := K.toggle(panel, Rect2(x, y, widths[index], 30), item[1], "teal", "teal_on", points)
		tab.button_group = group
		tab.set_pressed_no_signal(item[0] == category)
		tab.set_meta("filter", item[0])
		tab.pressed.connect(_set_filter.bind(item[0]))
		filters.append(tab)
		x += widths[index] + FILTER_GAP
	return y + 30


func _add_search(bounds: Rect2, hint: String) -> void:
	search = S.search_field(panel, bounds, hint)
	search.text = query
	search.text_changed.connect(_set_query)


func _set_filter(value: String) -> void:
	category = value
	for tab in filters:
		tab.set_pressed_no_signal(tab.get_meta("filter") == value)
	scroller.scroll_vertical = 0
	_refresh()


func _set_query(value: String) -> void:
	query = value.strip_edges().to_lower()
	scroller.scroll_vertical = 0
	_refresh()


func _choose(index: int) -> void:
	if index >= visible_ids.size():
		return
	# SD-15 A8 (Q2): choosing the selected item again wears it, so a second click, tap,
	# Enter or a double-click all equip. It never takes gear off; the detail button does.
	var again := bag_tab != "props" and _bag_row(selected_id) == visible_ids[index] and detail_open
	selected_id = visible_ids[index]
	detail_open = true
	if bag_tab == "weapons" and selected_id == "weapon_standard":
		selected_id = _preferred_skin()
	_refresh_tiles()
	_refresh_bag()
	if again:
		_activate(true)
	elif bag_tab != "props" and detail_action.visible and not detail_action.disabled and _wears_hint():
		status.text = "Bấm lần nữa để mặc"


## Whether the character being dressed may wear an item (Set gender, MB-11).
func _fits(item_id: String) -> bool:
	return Catalog.fits(item_id, Catalog.frame(draft))


func _gender_lock(item_id: String) -> String:
	return "Chỉ nhân vật %s mặc được." % Catalog.GENDER_NAMES.get(Catalog.gender(item_id), "").to_lower()


func _is_worn(item_id: String) -> bool:
	var slot: String = _definition(item_id).get("slot_type", "")
	if slot == "outfit":
		return Catalog.matches_outfit(draft, item_id)
	return Catalog.wears_clothing_parts(draft, item_id) if slot == "kit" else draft.get(slot) == item_id


func _wears_hint() -> bool:
	var slot: String = _definition(selected_id).get("slot_type", "")
	var record := Profile.item_record(profile, selected_id)
	if slot.is_empty() or not Catalog.can_equip(selected_id) or not _fits(selected_id) or not Profile.is_active(record):
		return false
	return not (Catalog.wears_clothing_parts(draft, selected_id) if slot == "kit" else draft.get(slot) == selected_id)


func _quick_equip(event: InputEvent, card: Button, index: int) -> void:
	if bag_tab == "props" or not event is InputEventMouseButton \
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
	if bag_tab == "props":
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
		for id: String in Stones.BOXES.keys() + Stones.CARDS.keys():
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
		if bag_sorted:
			ids = _sorted_ids(ids)
	return ids


## Sort order of the Sắp xếp toggle: slot kind as on the figure, higher upgrade first, then name.
func _sorted_ids(ids: PackedStringArray) -> PackedStringArray:
	var rows := Array(ids)
	var rank := func(id: String) -> Array:
		var definition := _definition(id)
		var kind := FIT_SLOTS.find("kit" if definition.get("slot_type") == "shirt" else definition.get("slot_type", ""))
		var level := Economy.weapon_level(profile, definition) if definition.get("slot_type") == "weapon" \
			else int(Profile.item_record(profile, id).get("enhance_level", 0))
		return [kind, -level, String(definition.get("name", id))]
	rows.sort_custom(func(a: String, b: String) -> bool:
		var left: Array = rank.call(a)
		var right: Array = rank.call(b)
		if left[0] != right[0]:
			return left[0] < right[0]
		if left[1] != right[1]:
			return left[1] < right[1]
		return left[2] < right[2])
	return PackedStringArray(rows)


func _definition(item_id: String) -> Dictionary:
	if CombatGallery.ITEMS.has(item_id):
		return CombatGallery.ITEMS[item_id]
	if item_id == MATERIAL:
		return {"name": "Mảnh kính", "kind": "material", "slot_type": "material", "group": "materials"}
	var stone := Stones.item(item_id)
	if not stone.is_empty():
		stone.group = {"box": "boxes", "card": "cards"}.get(stone.family, "stones")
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
	_drop_expired()
	if not visible_ids.has(_bag_row(selected_id)):
		# The chosen item left the grid (filter, search, expiry): close its menu rather than move it.
		detail_open = detail_open and bag_tab == "weapons" and Catalog.is_standard_weapon(selected_id)
		selected_id = visible_ids[0] if not visible_ids.is_empty() else ""
	if bag_tab == "weapons" and selected_id == "weapon_standard":
		selected_id = _preferred_skin()
	empty_label.text = _empty_text() if visible_ids.is_empty() else ""
	empty_label.visible = visible_ids.is_empty()
	_refresh_tiles()
	_refresh_bag()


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
		card.tooltip_text = _card_tip(item_id, title) if active else ""
		card.set("accessibility_name", title)
		# Pha E: cream cells with a dark engraved 2 px edge, orange while chosen.
		var chosen := active and _bag_row(selected_id) == item_id
		var edge := BAG_ORANGE if chosen else BAG_CELL_EDGE
		var style := UI.panel_style(BAG_CELL, edge, 3)
		style.set_border_width_all(2)
		var hover := UI.panel_style(BAG_CELL.lightened(0.08), BAG_GOLD_EDGE if not chosen else edge, 3)
		hover.set_border_width_all(2)
		card.add_theme_stylebox_override("normal", style)
		card.add_theme_stylebox_override("hover", hover)
		card.add_theme_stylebox_override("disabled", style)
		card.add_theme_stylebox_override("focus", bag_focus())
		card.queue_redraw()


func _refresh_bag() -> void:
	detail_panel.queue_redraw()
	_place_detail()
	var demo_gear := Catalog.demo_loadout(draft)
	rig.loadout = Catalog.fitting_look(demo_gear)
	for index in range(slots.size()):
		var slot: String = FIT_SLOTS[index]
		if slot == "kit":
			slots[index].get_parent().queue_redraw()
		else:
			S.show_item(slots[index], Catalog.item(demo_gear.get(slot, "")))
	_refresh_fitting(demo_gear)
	detail_status.text = ""
	if status.text.is_empty():
		status.text = "Mặc hoặc tháo là lưu ngay"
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
	var gender: String = Catalog.GENDER_NAMES.get(Catalog.gender(selected_id), "")
	if definition.has("wardrobe_set") or slot == "outfit":
		name = name.get_slice(" · ", 0)
	detail_name.text = name
	detail_name.add_theme_font_size_override("font_size", 17)
	if level > 0:
		detail_name.text += " +%d" % level
	detail_type.text = "" if definition.is_empty() else ("Nguyên liệu" if material else "%s · %s" % [SLOT_NAMES[slot], _duration(record)])
	detail_value.text = "Số lượng  %d" % int(profile.glass_shards) if material else _stats_text(definition)
	detail_note.text = "Dùng để ghép Kính Lam" if material else _compare(definition)
	if standard:
		detail_type.text = "Kiểu dáng · cùng chỉ số"
		detail_type.add_theme_font_size_override("font_size", 13)
		detail_note.text = ""
	elif bag_tab == "weapons":
		detail_type.add_theme_font_size_override("font_size", 14)
	var expired := not Profile.is_active(record)
	if worn and not expired and bag_tab != "clothes":
		if not standard:
			detail_type.text = "Đang trang bị"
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
		if bag_tab == "weapons":
			detail_status.text = "Đang trang bị" if worn else ""
			# A hidden saved weapon falls back to the demo default, which the match then uses.
			if not worn and demo_gear.weapon == selected_id:
				detail_status.text = "Đang dùng · vũ khí mặc định"
	if not weapon.is_empty():
		detail_type.text = "Góc bắn %d–%d°" % [weapon.angles[0], weapon.angles[1]]
	detail_value.tooltip_text = "" if weapon.is_empty() else "Bán kính hố %d · %s" % [weapon.crater, _pow_text(weapon)]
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
	if not _fits(selected_id) and not worn:
		# SD-11 MB-11: the Bag keeps gear made for the other model, as DDTank does, but will not put it on.
		detail_action.disabled = true
		detail_status.text = _gender_lock(selected_id)
	if not lapsed.is_empty():
		# Empty state for expired gear: say why it cannot be worn and whether it can be renewed.
		if not renewable:
			detail_action.text = "Đã hết hạn"
		detail_status.text = lapsed


func _refresh_prop() -> void:
	var definition := _definition(selected_id)
	var material := selected_id == MATERIAL
	if definition.get("kind") == "combat_preview":
		detail_name.text = definition.name
		detail_name.add_theme_font_size_override("font_size", 17)
		detail_type.text = definition.status
		detail_value.text = "Thông tin đạo cụ trận"
		detail_value.tooltip_text = ""
		detail_note.text = definition.effect
		detail_action.hide()
		secondary_action.hide()
		return
	detail_name.text = definition.get("name", "Chưa chọn món")
	detail_name.add_theme_font_size_override("font_size", 17)
	var quest: bool = definition.get("kind") == "quest"
	var box: bool = definition.get("family") == "box"
	var card: bool = definition.get("family") == "card"
	var category_label := "Nguyên liệu" if material else "Nhiệm vụ" if quest else "Hòm" if box else "Thẻ" if card else (
		"Cường hóa" if definition.get("family") == "enhance" else "Hợp thành")
	detail_type.text = category_label if not definition.is_empty() else ""
	detail_value.text = "Số lượng %d" % _supply_count(selected_id) if not definition.is_empty() else ""
	detail_value.tooltip_text = ""
	detail_note.text = "Dùng để ghép Kính Lam." if material else definition.get("effect", "")
	detail_action.visible = not definition.is_empty() and not quest
	detail_action.disabled = false
	detail_action.text = _box_action(selected_id) if box else "Dùng thẻ" if card else "Mở Xưởng"
	secondary_action.hide()
	if card:
		var issue := GenderChange.problem(profile)
		detail_action.disabled = not issue.is_empty()
		detail_status.text = issue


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
		return "[color=#%s]%s[/color]" % [BAG_TITLE.to_html(false), "Đang mặc"]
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
	if bag_tab == "props":
		if _definition(selected_id).get("family") == "box":
			shop_requested.emit(selected_id)
		elif _definition(selected_id).get("family") == "card":
			_confirm_gender_change()
		elif _definition(selected_id).get("kind") == "material":
			workshop_requested.emit(selected_id)
		return
	if not Catalog.can_equip(selected_id):
		return
	var record := Profile.item_record(profile, selected_id)
	if record.is_empty():
		return
	if not _fits(selected_id) and not _is_worn(selected_id):
		status.text = _gender_lock(selected_id)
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
	elif draft.get(slot) == selected_id and not Catalog.is_standard_weapon(selected_id):
		draft.erase(slot)
	else:
		draft[slot] = selected_id
	var title: String = "Súng chuẩn" if Catalog.is_standard_weapon(selected_id) else _definition(selected_id).get("name", "")
	_save(("Đã tháo %s." if worn else "Đã mặc %s.") % title.get_slice(" · ", 0))


func _secondary() -> void:
	if Profile.item_record(profile, selected_id).has("expires_at"):
		_confirm(Economy.Action.RENEW)
	else:
		workshop_requested.emit(selected_id)


## The bag's only paid action is renewing an expired item; buying lives in the shop panel.
func _confirm(action: Economy.Action) -> void:
	if not Economy.problem(profile, action, selected_id).is_empty():
		return
	pending_action = action
	pending_item = selected_id
	var days := int(Catalog.offer(selected_id).get("days", 0))
	var duration := "%d ngày" % days if days > 0 else "vĩnh viễn"
	confirmation.dialog_text = "%s %s (%s) với %d Xu khóa?" % [
		"Gia hạn", Catalog.item(selected_id).name, duration, Economy.price(action, selected_id)]
	confirmation.popup_centered(Vector2i(440, 180))


func _complete_purchase() -> void:
	var result := Economy.transact(pending_action, pending_item)
	profile = Profile.load_profile()
	committed = Profile.loadout(profile)
	draft = committed.duplicate()
	_refresh()
	profile_changed.emit(profile)
	if result == OK:
		status.text = "Đã gia hạn."
	else:
		var issue := Economy.problem(profile, pending_action, pending_item)
		status.text = "Giao dịch chưa được lưu." if issue.is_empty() else issue


## MB-12, after DDTank's change-sex alert: say what changes before the card is spent. Unlike
## DDTank the dialog also names every Set the new body cannot wear, since those come off.
func _confirm_gender_change() -> void:
	var issue := GenderChange.problem(profile)
	if not issue.is_empty():
		status.text = issue
		return
	pending_gender = GenderChange.target(profile)
	var names := PackedStringArray()
	for item_id in GenderChange.removed(profile):
		names.append(_definition(item_id).get("name", item_id))
	var lines := PackedStringArray(["Dùng 1 Thẻ đổi giới để đổi nhân vật từ %s sang %s?" % [
		String(Catalog.GENDER_NAMES[GenderChange.current(profile)]).to_lower(),
		String(Catalog.GENDER_NAMES[pending_gender]).to_lower()]])
	if names.is_empty():
		lines.append("Đồ đang mặc đều giữ nguyên.")
	else:
		lines.append("Tự tháo về Túi: %s." % ", ".join(names))
	lines.append("Đổi lại cần thêm 1 thẻ.")
	gender_confirmation.dialog_text = "\n".join(lines)
	gender_confirmation.popup_centered(Vector2i(480, 200))


func _complete_gender_change() -> void:
	var taken_off := GenderChange.removed(profile)
	var result := GenderChange.use(pending_gender)
	profile = Profile.load_profile()
	committed = Profile.loadout(profile)
	draft = committed.duplicate()
	_refresh()
	profile_changed.emit(profile)
	if result == OK:
		var done := "Đã đổi sang nhân vật %s." % String(Catalog.GENDER_NAMES[pending_gender]).to_lower()
		status.text = done if taken_off.is_empty() else "%s Đã tháo %d món về Túi." % [done, taken_off.size()]
	else:
		var issue := GenderChange.problem(profile)
		status.text = "Chưa đổi được giới tính." if issue.is_empty() else issue


## SD-15 D9: every wear or take-off is written at once; a failed write puts the saved set back.
func _save(done: String) -> void:
	if Profile.save_loadout(profile, draft) != OK:
		draft = committed.duplicate()
		status.text = "Không lưu được bộ đồ. Đã trả về bộ đang mặc."
		_refresh()
		return
	profile = Profile.load_profile()
	committed = Profile.loadout(profile)
	draft = committed.duplicate()
	status.text = done
	_refresh()
	profile_changed.emit(profile)


func _process(delta: float) -> void:
	if is_visible_in_tree() and is_instance_valid(preview):
		rig.advance(delta)
		preview.queue_redraw()
	var target := _fit_target() if is_visible_in_tree() else ""
	if not target.is_empty() and not Rig.reduced_motion and fit_tiles.size() == FIT_SLOTS.size() \
			and is_instance_valid(fit_tiles[0]):
		fit_pulse = fmod(fit_pulse + delta, 0.8)
		fit_tiles[FIT_SLOTS.find(target)].get_meta("overlay").queue_redraw()


func _draw_preview() -> void:
	# Pha E: no frame or disc; the figure stands on the sheet and fills the gap between the slot blocks.
	var area := Rect2(Vector2.ZERO, preview.size)
	var fit := Stage.layout(area, 4.0)
	fit.scale = fit.scale / Stage.FIT_SHARE * 0.97
	fit.feet = Vector2(area.get_center().x, area.end.y - Stage.MARGIN - Stage.POOL_DEPTH * fit.scale)
	Stage.draw(preview, rig, fit, GearRank.tier_of(profile, Catalog.demo_loadout(draft)), {})


func _draw_card(card: Button, index: int) -> void:
	if index >= visible_ids.size():
		return
	var item_id := visible_ids[index]
	var definition := _definition(item_id)
	if definition.get("kind") == "combat_preview":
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
		if item_id == "weapon_standard" and bag_tab == "weapons":
			item_id = _preferred_skin()
			definition = _definition(item_id)
		var record := Profile.item_record(profile, item_id)
		if definition.slot_type == "kit":
			_draw_kit(card, Catalog.clothing_parts(item_id), card.size * 0.5, card.size - Vector2(10, 7))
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
			GearRank.slot_border(card, GearRank.tier_for(level), 3)
			_draw_mark(card, "+%d" % level, Color("#91602b"), "top_left")
		if Catalog.demo_loadout(draft).get("shirt" if definition.slot_type == "kit" else definition.slot_type) == item_id:
			_draw_mark(card, "✓", S.TEAL)
		var short := _short_left(record)
		if not short.is_empty():
			_draw_mark(card, short, BAG_WARN, "bottom_left")


func _draw_worn_kit(tile: Button) -> void:
	_draw_kit(tile, draft, tile.size * 0.5, tile.size - Vector2(10, 10))


func _draw_kit(canvas: CanvasItem, kit: Dictionary, center: Vector2, bounds: Vector2) -> void:
	if ProfileArt.kit_index(kit) >= 0:
		_draw_item(canvas, Catalog.item(kit.shirt), center, bounds)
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

## Tooltip of a grid cell (Pha E): what the detail box used to say, so hovering is enough to compare.
func _card_tip(item_id: String, title: String) -> String:
	if bag_tab == "props":
		var info := _definition(item_id)
		var prop_lines := PackedStringArray([title])
		if not String(info.get("effect", "")).is_empty():
			prop_lines.append(info.effect)
		prop_lines.append("Bấm: thao tác")
		return "\n".join(prop_lines)
	var shown := _preferred_skin() if item_id == "weapon_standard" else item_id
	var definition := _definition(shown)
	var record := Profile.item_record(profile, shown)
	var lines := PackedStringArray()
	var level := Economy.weapon_level(profile, definition) if definition.get("slot_type") == "weapon" \
		else int(record.get("enhance_level", 0))
	lines.append(title + (" +%d" % level if level > 0 else ""))
	var kept := selected_id
	selected_id = shown
	if definition.get("slot_type") == "weapon":
		var combat: Dictionary = definition.get("combat", {})
		var stats := Economy.gear_stats(profile, {"weapon": shown})
		if not combat.is_empty():
			lines.append("Góc bắn %d–%d° · %s" % [combat.angles[0], combat.angles[1], _duration(record)])
		lines.append("Sát thương %d" % Economy.weapon_damage(definition, level))
		lines.append("Công %d · Thủ %d · Nhanh %d · May %d" % [stats.attack, stats.defence, stats.agility, stats.luck])
	else:
		lines.append("%s · %s" % [SLOT_NAMES.get(definition.get("slot_type", ""), ""), _duration(record)])
		var stats_text := _stats_text(definition)
		if not stats_text.is_empty():
			lines.append(stats_text)
		var compare := _compare(definition)
		if not compare.is_empty():
			lines.append(compare)
	selected_id = kept
	if not Profile.is_active(record):
		lines.append("Hết hạn · Chọn rồi bấm Gia hạn")
	elif not _fits(shown):
		lines.append(_gender_lock(shown))
	else:
		lines.append("Bấm: thao tác · Bấm đúp hoặc chuột phải: mặc")
	return "\n".join(lines)


## Dark brown tooltips with a gold edge, like the bag concept's hover cards.
func _tooltip_theme() -> Theme:
	var theme := Theme.new()
	var box := UI.panel_style(TIP_FILL, BAG_TRIM, 5)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 6
	box.content_margin_bottom = 6
	theme.set_stylebox("panel", "TooltipPanel", box)
	theme.set_color("font_color", "TooltipLabel", BAG_CREAM)
	theme.set_font_size("font_size", "TooltipLabel", 14)
	return theme


## The item menu floats beside the chosen cell: to its right, or its left near the tabs.
func _place_detail() -> void:
	if not is_instance_valid(detail_panel) or not is_instance_valid(panel):
		return
	var index := visible_ids.find(_bag_row(selected_id))
	if not detail_open or index < 0 or index >= cards.size():
		detail_panel.hide()
		return
	# Work the cell out from its row and column, so the menu is in place before the grid lays out.
	var step := _bag_tile_size() + Vector2(TILE_GAP, TILE_GAP)
	var at := scroller.position + Vector2((index % bag_columns) * step.x, (index / bag_columns) * step.y - scroller.scroll_vertical)
	var cell := Rect2(at, _bag_tile_size())
	if not Rect2(scroller.position, scroller.size).grow(2).encloses(cell):
		detail_panel.hide()
		return
	# Fit the menu to what it shows: stop under the last visible button.
	var bottom := detail_status.position.y + detail_status.size.y
	for control: Control in [detail_action, secondary_action, skin_picker]:
		if is_instance_valid(control) and control.visible:
			bottom = control.position.y + control.size.y
	detail_panel.size.y = bottom + 8
	var size := detail_panel.size
	var x := cell.end.x + 6
	if x + size.x > BAG_TAB_X - 4:
		x = cell.position.x - size.x - 6
	var y := clampf(cell.position.y, SHEET.position.y, SHEET.end.y - size.y)
	detail_panel.position = Vector2(x, y)
	detail_panel.show()


## A click on the window outside the menu closes it.
func _close_detail_on_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and detail_open:
		detail_open = false
		detail_panel.hide()


func _bag_row(id: String) -> String:
	return "weapon_standard" if bag_tab == "weapons" and Catalog.is_standard_weapon(id) else id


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


## Pow line of the weapon tooltip. A three-way Pow shows the per-bullet share and the total when
## all three land, so "×1,5" is not read as the whole volley.
static func _pow_text(combat: Dictionary) -> String:
	var bonus := float(combat.get("pow", MatchRules.RAGE_DAMAGE_MULTIPLIER))
	if int(combat.get("shots", 1)) != 3:
		return "Pow ×%.2f" % bonus
	var share := float(combat.get("pow_shot_scale", MatchRules.POW_SHOT_SCALE))
	return "Pow 3 viên ×%.2f mỗi viên, trúng đủ ×%.2f" % [share * bonus, 3.0 * share * bonus]
