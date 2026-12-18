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
const Gate = preload("res://ui/feature_gate.gd")
const MatchRules = preload("res://battle/match_rules.gd")
const BagConfirm = preload("res://ui/bag_confirm.gd")
const SlotGlyphs = preload("res://ui/slot_glyphs.gd")

signal close_requested
signal profile_changed(profile: Dictionary)
signal workshop_requested(item_id: String)
## SD-17/SD-18: a box, chest or key in the bag opens its screen in the shop.
signal shop_requested(item_id: String)

const MATERIAL := "glass_shard"
const SLOT_NAMES := {"hat": "Mũ/Nón", "shirt": "Áo", "glasses": "Kính", "hair": "Tóc", "weapon": "Vũ khí", "outfit": "Set trang bị", "kit": "Áo", "face": "Mặt", "eyes": "Mắt"}
const STAT_NAMES := {"attack": "Công", "defence": "Thủ", "agility": "Nhanh", "luck": "May mắn", "max_hp": "HP", "guard": "Hộ giáp"}

var profile: Dictionary
var committed: Dictionary
var draft: Dictionary
var selected_id := ""
var visible_ids := PackedStringArray()
var rig: Rig

var panel: Panel
var cards: Array[Button] = []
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
const FIT_SLOTS := ["hat", "hair", "kit", "glasses", "outfit", "weapon", "face", "eyes"]
## Storage tabs on the grid's right edge, as Gunny (SD-15 Pha F): gear with stats and weapons,
## props, then looks only (glasses, hair, Sets, the cosmetic hat).
const BAG_TABS := [["gear", "Trang bị"], ["props", "Đạo cụ"], ["fashion", "Thời trang"]]
## Pages across the top of the window; only the personal sheet exists yet.
const PAGE_TABS := ["Thông tin\ncá nhân", "Tu luyện", "Thẻ bài", "Vật Tổ", "Châu báu", "Phụ kiện", "Ma Thạch",
	"Miếu Thần", "Thừa Kế"]
## Switches of the Ẩn block, in the concept's order (SD-11).
const HIDE_SLOTS := [["hat", "Mũ"], ["glasses", "Kính"], ["outfit", "Set"], ["wing", "Cánh"]]
## SD-15 Pha F (2026-12-16): the window is concept 02 (705×435) drawn ×474/435, centred at 960×540.
## It ends at y 482 so the shared dock fits in the strip below it (SD-02, 2026-12-15).
const CS := 474.0 / 435.0
const BAG_WINDOW := Rect2(96, 8, 768, 474)
const BAG_COLUMNS := 7
const BAG_ROWS := 7
const BAG_TILE := Vector2(37, 37)
## Floating item menu beside the chosen grid cell.
const DETAIL_SIZE := Vector2(268, 206)
## Totals in the Gunny order: two columns, Tấn công and Nhanh nhẹn on top, Phòng thủ and May mắn under.
const TOTAL_STATS := [["attack", "Tấn công"], ["agility", "Nhanh nhẹn"], ["defence", "Phòng thủ"], ["luck", "May mắn"]]
const STAT_HELP := {"attack": "Tăng sát thương mỗi phát bắn.", "defence": "Giảm sát thương nhận và cộng HP tối đa.",
	"agility": "Thêm Thể lực mỗi lượt, giúp giành lượt đầu.", "luck": "Tăng tỷ lệ và sát thương chí mạng."}
## Glossy bars on the right of the stats plate. Chí mạng lives in the May mắn tooltip (2026-12-10).
const DERIVED := [["damage", "Sát thương", Color("#ea9b1c")], ["armor", "Giảm sát thương", Color("#0e7ed4")],
	["max_hp", "Máu", Color("#cd2206")], ["stamina", "Thể lực", Color("#93d30a")]]
## Worn slots, read top to bottom and left to right (user's order, 2026-12-10). Slots outside
## FIT_SLOTS have no item kind yet and stay locked (phương án A).
const WORN_LEFT := [["hat", "Nón"], ["glasses", "Kính"], ["hair", "Tóc"], ["face", "Mặt"],
	["kit", "Áo"], ["accessory", "Phụ kiện"], ["outfit", "Set"], ["wing", "Cánh"]]
const WORN_RIGHT := [["bracelet", "Vòng tay"], ["ring", "Nhẫn"], ["bracelet", "Vòng tay"], ["ring", "Nhẫn"],
	["necklace", "Dây chuyền"], ["balloon", "Bong bóng"], ["wedding_ring", "Nhẫn cưới"], ["eyes", "Mắt"]]
const WORN_MIDDLE := [["weapon", "Vũ khí"], ["weapon2", "Vũ khí phụ"], ["badge", "Huy hiệu"]]
const SLOT_CELL := 42.0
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
const TILE_GAP := 3
## Totals plate grid (2026-12-18), measured on Baloo ExtraBold: "Nhanh nhẹn" at 11 px is 59 px wide,
## "Giảm sát thương" 80 px, four digits at 13 px 30 px. Cells are caption + 4 + value box.
const STAT_CAPTION_W := 60.0
const STAT_BOX := Vector2(42, 24)
const STAT_CELL := STAT_CAPTION_W + 4.0 + 42.0
const STAT_X0 := 8.0
const STAT_COL_GAP := 6.0
## Dashed divider; the derived bars start 6 px to its right.
const PLATE_SPLIT := STAT_X0 + 2 * STAT_CELL + STAT_COL_GAP + 5.0
const BAR_H := 16.0
const BAR_GAP := 3.0
## EXP and Lực chiến row: bottom edge level with the Ẩn block.
const POWER_ROW_Y := 349.0
const POWER_ROW_H := 18.0
const POWER_FILL := Color("#c98a1e")
const POWER_EDGE := Color("#5a2a04")
## Preview colours on the dark value boxes (BAG_UP and BAG_DOWN are for light paper).
const UP_LIGHT := Color("#9cf07a")
const DOWN_LIGHT := Color("#ff9a84")


var bag_tab := "gear"
## The nine page tabs across the top and the Ẩn switches by slot.
var page_tabs: Array[Button] = []
var hide_checks := {}
var bag_tabs := {}
var bag_selections := {}
var bag_columns := 0
var scroller: ScrollContainer
var grid: GridContainer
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
## Explains an empty grid: nothing owned in this tab yet.
var empty_label: Label
var sort_button: Button
## Sort toggle under the grid: kind, then upgrade level, then name.
var bag_sorted := false


## Concept 02 pixels (705×435) to window pixels: the window draws the concept ×474/435.
static func _c(x0: float, y0: float, x1: float, y1: float) -> Rect2:
	var from := Vector2(roundf(x0 * CS), roundf(y0 * CS))
	return Rect2(from, Vector2(roundf(x1 * CS), roundf(y1 * CS)) - from)


func _build_bag() -> void:
	# SD-15 Pha F (2026-12-16): the window follows the clearer Gunny bag (tham-chieu/sd-15/02) ×1,09.
	# Title bar, a row of nine pages (only the personal sheet is open yet), the sheet on the left, the
	# 7×7 grid with Trang bị / Đạo cụ / Thời trang on its right edge, wallet and actions under the grid.
	# Wearing saves at once (D9), so there is no Undo or Save; the last result reads in the title bar.
	panel.theme = _tooltip_theme()
	panel.gui_input.connect(_close_detail_on_click)
	panel.draw.connect(_draw_bag_chrome)
	var heading := K.outlined(panel, Rect2(16, 1, 70, 30), "Túi", 19, K.LIGHT, 6, K.OUTLINE)
	heading.name = "Title"
	status = K.outlined(panel, Rect2(84, 3, _c(602, 0, 0, 0).position.x - 92, 28), "", 12, K.LIGHT, 4, K.OUTLINE)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var secret := K.button(panel, _c(602, 8, 656, 27), "Mật mã", "cream", 11)
	_in_development(secret, "Mật mã túi")

	# Page tabs: the personal sheet is the only page so far; the rest are disabled under a padlock.
	page_tabs.clear()
	var x := 15.0
	for index in range(PAGE_TABS.size()):
		var width := 62.0 if index == 0 else 72.0
		var title: String = PAGE_TABS[index]
		var tab := K.toggle(panel, _c(x, 34, x + width, 62), title, "bark", "red", 11)
		tab.set_pressed_no_signal(index == 0)
		tab.add_theme_constant_override("line_spacing", -6)
		tab.set("accessibility_name", title.replace("\n", " "))
		if index > 0:
			_in_development(tab, title.replace("\n", " "))
		else:
			tab.tooltip_text = "Thông tin cá nhân"
			tab.pressed.connect(func() -> void: tab.set_pressed_no_signal(true))
		page_tabs.append(tab)
		x += width + 2

	_build_fitting()
	_build_hide_block()
	K.field(panel, _c(365, 78, 640, 415))
	bag_columns = BAG_COLUMNS
	var tile_size := _bag_tile_size()
	var grid_size := Vector2(bag_columns * (tile_size.x + TILE_GAP) - TILE_GAP, BAG_ROWS * (tile_size.y + TILE_GAP) - TILE_GAP)
	var area := _c(365, 78, 640, 415)
	scroller = ScrollContainer.new()
	scroller.position = Vector2(area.position.x + floorf((area.size.x - grid_size.x - 12) * 0.5), _c(0, 90, 0, 0).position.y)
	scroller.size = grid_size + Vector2(12, 0)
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
	empty_label = K.text(panel, Rect2(scroller.position + Vector2(24, 96), Vector2(grid_size.x - 48, 76)), "", 13, K.MUTED)
	empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	var backing := K.box(Color(K.PAPER, 0.94), K.PAPER_EDGE, 8, 1)
	backing.content_margin_left = 8
	backing.content_margin_right = 8
	empty_label.add_theme_stylebox_override("normal", backing)

	# Storage tabs on the grid's right edge, as Gunny: gear with stats, props, then looks only.
	var tabs := ButtonGroup.new()
	bag_tabs.clear()
	var spans := [[78, 180], [195, 300], [312, 415]]
	for index in range(BAG_TABS.size()):
		var entry: Array = BAG_TABS[index]
		var button := K.toggle(panel, _c(642, spans[index][0], 680, spans[index][1]), "", "bark", "red", 12)
		button.set_meta("title", entry[1])
		button.set("accessibility_name", entry[1])
		button.tooltip_text = entry[1]
		button.button_group = tabs
		button.set_pressed_no_signal(entry[0] == bag_tab)
		button.pressed.connect(_set_bag_tab.bind(entry[0]))
		button.toggled.connect(func(_on: bool) -> void: button.queue_redraw())
		button.draw.connect(_draw_vertical_tab.bind(button))
		bag_tabs[entry[0]] = button

	_build_detail()
	_build_wallet(panel)
	sort_button = K.toggle(panel, _c(540, 352, 584, 373), "Sắp xếp", "gold", "red", 11)
	sort_button.set_pressed_no_signal(bag_sorted)
	sort_button.tooltip_text = "Xếp theo loại, cấp cường hóa rồi tên"
	sort_button.toggled.connect(func(on: bool) -> void:
		bag_sorted = on
		_refresh())
	var actions := [["Cất", 588, 352], ["Trả phí", 540, 377], ["Bán", 588, 377]]
	for entry: Array in actions:
		var action := K.button(panel, _c(entry[1], entry[2], entry[1] + 44, entry[2] + 21), entry[0], "gold", 11)
		action.disabled = true
		action.tooltip_text = "%s · Sắp có" % entry[0]
		action.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN
	# Built last so Tab reaches × after the footer, though it sits in the title bar.
	close_button = K.button(panel, _c(662, 6, 700, 28), "×", "red", 17)
	close_button.set("accessibility_name", "Đóng túi")
	close_button.tooltip_text = "Đóng (Esc)"
	close_button.pressed.connect(close_requested.emit)


## A top-row control (page tab, Mật mã) whose feature is not built yet: disabled in the kit's dim tone,
## a padlock on its corner so it reads by shape too, and a hover tooltip. Out of the Tab ring.
func _in_development(button: Button, title: String) -> void:
	button.disabled = true
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN
	button.tooltip_text = "%s\nTính năng đang được phát triển" % title
	button.set("accessibility_description", "Tính năng đang được phát triển")
	# The words centre left of the padlock instead of running under it.
	var face := button.get_theme_stylebox("disabled").duplicate() as StyleBox
	face.content_margin_left = maxf(face.content_margin_left, 0.0)
	face.content_margin_right = maxf(face.content_margin_right, 0.0) + 10.0 * CS
	button.add_theme_stylebox_override("disabled", face)
	button.draw.connect(_draw_padlock.bind(button))


## Small padlock in the top-right corner, clear of the centred words.
func _draw_padlock(button: Button) -> void:
	var k := CS
	var centre := Vector2(button.size.x - 7.0 * k, 7.5 * k)
	var ink: Color = K.TONES.dim[2]
	button.draw_arc(centre + Vector2(0, -1.0) * k, 2.6 * k, PI, TAU, 12, ink, 1.4 * k, true)
	button.draw_rect(Rect2(centre + Vector2(-3.8, -0.8) * k, Vector2(7.6, 5.8) * k), ink)
	button.draw_circle(centre + Vector2(0, 2.0) * k, 0.9 * k, K.TONES.dim[3], true, -1, true)


## Window chrome drawn once under every control: wood frame, a dark title band, the red tab rail.
func _draw_bag_chrome() -> void:
	var size := panel.size
	K.draw_frame(panel, Rect2(Vector2.ZERO, size))
	var band := Rect2(5, 4, size.x - 10, 28)
	panel.draw_style_box(K.box(Color("#4a2810"), Color("#2c1606"), 9, 1), band)
	panel.draw_rect(Rect2(band.position.x + 8, band.position.y + 2, band.size.x - 16, 2), Color(1, 1, 1, 0.12))
	panel.draw_line(Vector2(band.position.x + 8, band.end.y - 1), Vector2(band.end.x - 8, band.end.y - 1), Color(BAG_TRIM, 0.7), 1.0, true)
	var rail := _c(10, 30, 695, 65)
	panel.draw_style_box(K.box(Color("#9b2c17"), Color("#4c1305"), 8, 2, Color(0, 0, 0, 0.3), 2), rail)
	panel.draw_rect(Rect2(rail.position.x + 6, rail.position.y + 3, rail.size.x - 12, 2), Color(1, 1, 1, 0.16))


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


## SD-15 Pha E: the chosen item opens a small menu beside its cell (name, what it changes, actions);
## details also show in the cell's tooltip, so the grid keeps the whole right side.
func _build_detail() -> void:
	var detail := K.paper(panel, Rect2(Vector2.ZERO, DETAIL_SIZE))
	detail.mouse_filter = Control.MOUSE_FILTER_STOP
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
	detail_action = K.button(detail, Rect2(8, 132, DETAIL_SIZE.x - 16, 32), "", "gold", 15)
	K.set_tone(detail_action, "gold", "red")
	detail_action.pressed.connect(_activate)
	secondary_action = K.button(detail, Rect2(8, 168, DETAIL_SIZE.x - 16, 30), "", "cream", 13)
	K.set_tone(secondary_action, "cream", "red")
	secondary_action.pressed.connect(_secondary)
	# SD-15 A5: what a garment changes before it is worn, up green and down red. Weapons and props
	# use the value and note lines instead.
	detail_compare = RichTextLabel.new()
	detail_compare.bbcode_enabled = true
	detail_compare.scroll_active = false
	detail_compare.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_compare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail_compare.position = Vector2(10, 52)
	detail_compare.size = Vector2(text_width, 50)
	detail_compare.add_theme_font_size_override("normal_font_size", 15)
	detail_compare.add_theme_color_override("default_color", BAG_INK)
	detail_compare.hide()
	detail.add_child(detail_compare)


## Storage tabs stand on the right edge of the grid, their words turned to read top to bottom.
func _draw_vertical_tab(button: Button) -> void:
	var title: String = button.get_meta("title")
	var font := K.FONT
	var points := 13
	var width := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
	var on := button.button_pressed
	button.draw_set_transform(button.size * 0.5, PI * 0.5)
	if on:
		button.draw_string_outline(font, Vector2(-width * 0.5, 4), title, HORIZONTAL_ALIGNMENT_LEFT, -1, points, 4,
			K.TONES.red[4])
	button.draw_string(font, Vector2(-width * 0.5, 4), title, HORIZONTAL_ALIGNMENT_LEFT, -1, points,
		K.LIGHT if on else K.TONES.bark[3])
	button.draw_set_transform(Vector2.ZERO)


## Wallet under the grid: two by two, Vàng, Xu, Xu khóa and a spare place, as in the concept.
func _build_wallet(footer: Control) -> void:
	# SD-15 A6: balances stay visible while renewing; the coin and tooltip name each currency.
	wallet_values.clear()
	for index in range(4):
		var x := 372.0 + (index % 2) * 80
		var y := 352.0 + (index / 2) * 25
		var rect := _c(x, y, x + 76, y + 21)
		if index >= WALLET.size():
			K.panel(footer, rect, K.box(Color(K.PAPER, 0.3), Color(K.PAPER_EDGE, 0.7), 6, 1))
			continue
		var entry: Array = WALLET[index]
		var chip := K.panel(footer, rect, K.box(K.PAPER, K.PAPER_EDGE, 6, 1))
		chip.mouse_filter = Control.MOUSE_FILTER_STOP
		chip.tooltip_text = "%s · %s" % [entry[1], entry[2]]
		chip.draw.connect(S.coin.bind(chip, Vector2(11, rect.size.y * 0.5), entry[0], 7.0))
		var value := K.text(chip, Rect2(20, 0, rect.size.x - 26, rect.size.y), "", 11, K.INK)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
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
	# SD-15 Pha F, after tham-chieu/sd-15/02: a two-row name band with the round level badge on its
	# right, 16 worn slots in two 2×4 blocks round an unframed figure, three slots under it, the Ẩn
	# switches, EXP and Lực chiến, then the totals plate.
	K.paper(panel, _c(18, 80, 362, 420))
	_build_name_band()
	var figure := _c(118, 128, 256, 272)
	preview = Panel.new()
	preview.position = figure.position
	preview.size = figure.size
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	preview.draw.connect(_draw_preview)
	panel.add_child(preview)
	fit_tiles.clear()
	locked_tiles.clear()
	var live := {}
	for index in range(WORN_LEFT.size()):
		_worn_slot(panel, WORN_LEFT[index], _c(21 + (index % 2) * 48, 125 + (index / 2) * 43, 0, 0).position, live)
	for index in range(WORN_RIGHT.size()):
		_worn_slot(panel, WORN_RIGHT[index], _c(264 + (index % 2) * 49, 125 + (index / 2) * 43, 0, 0).position, live)
	for index in range(WORN_MIDDLE.size()):
		_worn_slot(panel, WORN_MIDDLE[index], _c(117 + index * 50, 274, 0, 0).position, live)
	# Index order stays FIT_SLOTS for _refresh_bag and tests.
	var images := {}
	for slot: String in FIT_SLOTS:
		fit_tiles.append(live[slot])
		images[slot] = live[slot].get_meta("image")
	for slot: String in FIT_SLOTS:
		slots.append(images[slot])

	# EXP bar and Lực chiến on one row (2026-12-18 grid): both as tall as the Ẩn block's lower edge, the
	# full word "Lực chiến" and a gold box, since it is the sheet's headline number.
	xp_meter = UI.meter(panel, Rect2(24, POWER_ROW_Y, 112, POWER_ROW_H), BAG_GOLD)
	xp_meter.mouse_filter = Control.MOUSE_FILTER_STOP
	xp_meter.add_theme_stylebox_override("background", K.box(EXP_BAR, Color("#1c1a1b"), 5, 1))
	var fill := K.box(BAG_GOLD, Color.TRANSPARENT, 5, 0)
	fill.border_width_top = 0
	xp_meter.add_theme_stylebox_override("fill", fill)
	xp_meter.draw.connect(func() -> void:
		xp_meter.draw_rect(Rect2(4, 2, xp_meter.size.x - 8, 3), Color(1, 1, 1, 0.14)))
	var exp_name := _cell_text(xp_meter, 6, 30, "EXP", 10, Color("#f1e7cf"), Color("#1c1a1b"))
	exp_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	xp_percent = _cell_text(xp_meter, 30, xp_meter.size.x - 36, "", 10, Color("#f1e7cf"), Color("#1c1a1b"))
	var power_name := _caption(panel, Rect2(140, POWER_ROW_Y, 56, POWER_ROW_H), "Lực chiến", BAG_GOLD, Color("#6a2a08"), 12)
	power_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var power_box := K.panel(panel, Rect2(198, POWER_ROW_Y, 83, POWER_ROW_H), K.box(POWER_FILL, POWER_EDGE, 5, 1))
	power_box.mouse_filter = Control.MOUSE_FILTER_STOP
	power_label = _cell_text(power_box, 0, power_box.size.x, "", 14, S.WHITE, POWER_EDGE)
	power_label.set_meta("caption", power_name)
	power_delta = _cell_text(power_box, 0, power_box.size.x - 5, "", 10, UP_LIGHT, POWER_EDGE)
	power_delta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	# Totals plate: olive paper, cream inner line, a dashed divider. Left, a 2×2 table: caption column
	# (one line, left edge shared), then a value box wide enough for four digits and an arrow. Right,
	# four bars with the caption inside on the left and the value on the right.
	var plate := K.panel(panel, _c(20, 340, 355, 418), K.box(PLATE_FILL, PLATE_EDGE, 7, 2))
	plate.draw.connect(_draw_stat_plate.bind(plate))
	stat_values.clear()
	stat_deltas.clear()
	derived_values.clear()
	var row_gap := (plate.size.y - 2 * STAT_BOX.y) / 3.0
	for index in range(TOTAL_STATS.size()):
		var key: String = TOTAL_STATS[index][0]
		var at := Vector2(STAT_X0 + (index % 2) * (STAT_CELL + STAT_COL_GAP), roundf(row_gap + (index / 2) * (STAT_BOX.y + row_gap)))
		var name := _caption(plate, Rect2(at, Vector2(STAT_CAPTION_W, STAT_BOX.y)), TOTAL_STATS[index][1], CAPTION, CAPTION_EDGE, 11)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var box := K.panel(plate, Rect2(at + Vector2(STAT_CAPTION_W + 4, 0), STAT_BOX), K.box(BOX_FILL, BOX_TOP, 4, 1))
		box.mouse_filter = Control.MOUSE_FILTER_STOP
		box.draw.connect(_draw_value_box.bind(box))
		var value := _cell_text(box, 0, box.size.x, "", 13, S.WHITE, Color("#2a1a08"))
		value.set_meta("caption", name)
		stat_values[key] = value
		# Preview arrow in the box's right edge; the number moves left to make room (_place_arrow).
		var delta := _cell_text(box, box.size.x - 11, 9, "", 10, UP_LIGHT, Color("#2a1a08"))
		stat_deltas[key] = delta
	var bar_x := PLATE_SPLIT + 6
	var bar_w := plate.size.x - bar_x - 8
	var bar_top := (plate.size.y - DERIVED.size() * BAR_H - (DERIVED.size() - 1) * BAR_GAP) / 2.0
	for index in range(DERIVED.size()):
		var key: String = DERIVED[index][0]
		var color: Color = DERIVED[index][2]
		var bar := K.panel(plate, Rect2(bar_x, roundf(bar_top + index * (BAR_H + BAR_GAP)), bar_w, BAR_H), K.box(color, color.darkened(0.55), 5, 1))
		bar.draw.connect(_draw_gloss_bar.bind(bar, color))
		var name := _cell_text(bar, 6, bar_w - 12, DERIVED[index][1], 11, S.WHITE, color.darkened(0.6))
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		name.mouse_filter = Control.MOUSE_FILTER_STOP
		var value := _cell_text(bar, 6, bar_w - 12, "", 11, S.WHITE, color.darkened(0.6))
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.set_meta("caption", name)
		derived_values[key] = value


## Name band. The concept has two rows: title, name and rank; guild, post and merit. Only the name
## exists in the game yet, so while the profile fields are hidden (ui/feature_gate.gd) the band keeps
## one row: Danh hiệu (locked) and the name.
func _build_name_band() -> void:
	var fields := Gate.state("profile_fields") != Gate.State.HIDDEN
	var band := K.panel(panel, _c(22, 84, 300, 123 if fields else 104), K.box(Color("#e2c992"), Color("#a07a3e"), 6, 1))
	band.name = "NameBand"
	if fields:
		band.draw.connect(func() -> void:
			band.draw_line(Vector2(6, band.size.y * 0.5), Vector2(band.size.x - 6, band.size.y * 0.5), Color("#a07a3e", 0.45), 1.0))
	var title := K.button(panel, _c(25, 86, 86, 102), "Danh hiệu", "cream", 10)
	title.alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.draw.connect(func() -> void:
		var tip := Vector2(title.size.x - 8, title.size.y * 0.5 + 2)
		title.draw_colored_polygon(PackedVector2Array([tip + Vector2(-3.5, -3), tip + Vector2(3.5, -3), tip + Vector2(0, 1.5)]), K.MUTED))
	if not Gate.is_open("title"):
		_in_development(title, "Danh hiệu")
	var name := K.text(panel, _c(90, 84, 200, 104), "Khách P1", 14, BAG_INK)
	name.name = "PlayerName"
	if fields:
		for entry: Array in [["Xếp hạng", 202, 84, 296, 104], ["Hội", 26, 104, 110, 123], ["Chức vụ", 112, 104, 200, 123],
				["Công trạng", 202, 104, 296, 123]]:
			var field := K.text(panel, _c(entry[1], entry[2], entry[3], entry[4]), "%s  —" % entry[0], 11, K.MUTED)
			field.mouse_filter = Control.MOUSE_FILTER_STOP
			field.tooltip_text = "%s · Sắp có" % entry[0]
	var badge := Control.new()
	var circle := _c(299, 62, 357, 122)
	badge.position = circle.position
	badge.size = circle.size
	badge.mouse_filter = Control.MOUSE_FILTER_STOP
	badge.draw.connect(_draw_level_badge.bind(badge))
	panel.add_child(badge)
	var word := K.text(badge, Rect2(0, 9, badge.size.x, 12), "Cấp", 10, Color("#6a3d08"))
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label = K.text(badge, Rect2(0, 18, badge.size.x, badge.size.y - 26), "", 21, S.INK)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	K.outline_text(level_label, Color("#fff1c4"), 3)


## Ẩn: four switches that hide worn looks on the figure, in the lobby and in battle, stats kept
## (SD-11, 2026-12-16). A switch may be set while its slot is empty: gear worn later stays hidden.
## Hiding hats leaves a Set's own hat on, since a Set is one designed look.
func _build_hide_block() -> void:
	var block := K.panel(panel, _c(263, 297, 354, 337), K.box(Color("#f1e1bc"), K.PAPER_EDGE, 5, 1))
	var heading := K.text(block, Rect2(5, 0, 60, 15), "Ẩn", 11, BAG_TITLE)
	heading.mouse_filter = Control.MOUSE_FILTER_STOP
	heading.tooltip_text = "Ẩn món đang mặc trên nhân vật.\nChỉ ẩn hình, giữ chỉ số. Lưu ngay khi bấm."
	hide_checks.clear()
	var hidden := Profile.hidden_slots(profile)
	for index in range(HIDE_SLOTS.size()):
		var entry: Array = HIDE_SLOTS[index]
		var cell := _c(266 + (index % 2) * 44, 309 + (index / 2) * 13.5, 266 + (index % 2) * 44 + 42, 322 + (index / 2) * 13.5)
		var check := Button.new()
		check.position = cell.position - block.position
		check.size = cell.size
		check.toggle_mode = true
		check.focus_mode = Control.FOCUS_ALL
		check.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			check.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		check.add_theme_stylebox_override("focus", bag_focus())
		check.set_pressed_no_signal(entry[0] in hidden)
		check.set_meta("tick", 1.0 if check.button_pressed else 0.0)
		check.set("accessibility_name", "Ẩn %s" % entry[1])
		check.tooltip_text = "Ẩn %s trên nhân vật · chỉ ẩn hình, giữ chỉ số" % entry[1].to_lower()
		if entry[0] == "hat":
			check.tooltip_text += "\nMũ đi kèm Set vẫn hiện"
		check.toggled.connect(_set_hidden.bind(entry[0], entry[1], check))
		check.draw.connect(_draw_check.bind(check, entry[1]))
		block.add_child(check)
		hide_checks[entry[0]] = check


## A checkbox: rounded box, the orange fill and white tick grow in with a small overshoot.
func _draw_check(check: Button, title: String) -> void:
	var side := 11.0
	var box := Rect2(1, roundf((check.size.y - side) * 0.5), side, side)
	var hovered := check.is_hovered()
	var tick: float = check.get_meta("tick", 0.0)
	check.draw_style_box(K.box(K.PAPER, BAG_ORANGE if hovered else Color("#8a6436"), 3, 1), box)
	if tick > 0.01:
		var grown := Rect2(box.get_center() - box.size * 0.5 * minf(tick, 1.0), box.size * minf(tick, 1.0))
		check.draw_style_box(K.box(BAG_ORANGE, BAG_ORANGE.darkened(0.35), 3, 1), grown)
		var c := box.get_center()
		var mark := PackedVector2Array([c + Vector2(-3, 0) * tick, c + Vector2(-0.8, 2.4) * tick, c + Vector2(3.4, -2.6) * tick])
		check.draw_polyline(mark, Color.WHITE, 1.6, true)
	var font := K.FONT
	var ink := BAG_TITLE if hovered else K.INK
	check.draw_string(font, Vector2(box.end.x + 4, check.size.y * 0.5 + 4), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, ink)


## Saves one hide switch at once and redresses the figure; the bag and every rig read the same list.
func _set_hidden(on: bool, slot: String, title: String, check: Button) -> void:
	var next := Profile.hidden_slots(profile)
	if on and not next.has(slot):
		next.append(slot)
	elif not on and next.has(slot):
		next.remove_at(next.find(slot))
	if Profile.save_hidden_slots(next) != OK:
		check.set_pressed_no_signal(not on)
		status.text = "Không lưu được. Thử lại sau."
		return
	profile = Profile.load_profile()
	rig.hidden = Profile.hidden_slots(profile)
	var tween := check.create_tween()
	tween.tween_method(func(value: float) -> void:
		check.set_meta("tick", value)
		check.queue_redraw(), check.get_meta("tick", 0.0), 1.0 if on else 0.0, 0.18 if on else 0.12) \
		.set_trans(Tween.TRANS_BACK if on else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	status.text = ("Đã ẩn %s · giữ chỉ số." if on else "Đã hiện %s.") % title.to_lower()
	if is_instance_valid(preview):
		preview.queue_redraw()
	profile_changed.emit(profile)


## One worn slot: a Button for kinds the game has, a locked Control for the rest (phương án A).
func _worn_slot(parent: Control, entry: Array, at: Vector2, live: Dictionary) -> void:
	var slot: String = entry[0]
	var rect := Rect2(at, Vector2(SLOT_CELL, SLOT_CELL))
	if slot in FIT_SLOTS:
		var tile := Button.new()
		tile.position = rect.position
		tile.size = rect.size
		tile.focus_mode = Control.FOCUS_ALL
		tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tile.add_theme_stylebox_override("normal", K.box(SLOT_BODY, SLOT_SHADE, 5, 1))
		tile.add_theme_stylebox_override("hover", K.box(SLOT_BODY.lightened(0.1), BAG_GOLD_EDGE, 5, 2))
		tile.add_theme_stylebox_override("pressed", K.box(SLOT_BODY.darkened(0.06), SLOT_SHADE, 5, 1))
		tile.add_theme_stylebox_override("focus", bag_focus())
		hover_lift(tile, 1.06)
		K.press_motion(tile)
		tile.set("accessibility_name", entry[1])
		tile.tooltip_text = entry[1]
		tile.pressed.connect(_filter_fit_slot.bind(slot))
		tile.gui_input.connect(_quick_unequip.bind(tile, slot))
		parent.add_child(tile)
		tile.draw.connect(_draw_slot_body.bind(tile, slot))
		if slot == "kit":
			tile.draw.connect(_draw_worn_kit.bind(tile))
		var image := S.item_image(tile, Rect2(4, 4, SLOT_CELL - 8, SLOT_CELL - 8))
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
	locked.add_theme_stylebox_override("panel", K.box(SLOT_BODY.darkened(0.03), SLOT_SHADE, 5, 1))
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


## Outlined bold caption on one line, vertically centred on the font's real height (_center_y).
func _caption(parent: Control, bounds: Rect2, text: String, fill := CAPTION, edge := CAPTION_EDGE, points := 13) -> Label:
	var label := S.label(parent, bounds, text, points, fill)
	label.add_theme_font_override("font", _bold())
	label.add_theme_constant_override("outline_size", 4 if points < 13 else 5)
	label.add_theme_color_override("font_outline_color", edge)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_STOP
	_center_y(label, bounds.size.y)
	label.position.y += bounds.position.y
	return label


## Outlined bold text across [x, x + width] of `parent`, centred both ways. Its height is the font's
## line height and it is moved up to sit centred, since a Label shorter than its font grows downward.
func _cell_text(parent: Control, x: float, width: float, text: String, points: int, fill: Color, edge: Color) -> Label:
	var label := S.label(parent, Rect2(x, 0, width, parent.size.y), text, points, fill)
	label.add_theme_font_override("font", _bold())
	label.add_theme_constant_override("outline_size", 3 if points < 13 else 4)
	label.add_theme_color_override("font_outline_color", edge)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_center_y(label, parent.size.y)
	return label


func _center_y(label: Label, height: float) -> void:
	var line := label.get_theme_font("font").get_height(label.get_theme_font_size("font_size"))
	label.size.y = maxf(height, line)
	label.position.y = roundf((height - label.size.y) * 0.5)


## Tints a total for the chosen garment and makes room for its arrow: the number stays centred in
## the part of the box the arrow leaves free.
func _tint_preview(value: Label, arrow: Label, change: int) -> void:
	var tone := UP_LIGHT if change > 0 else DOWN_LIGHT
	value.add_theme_color_override("font_color", S.WHITE if change == 0 else tone)
	arrow.add_theme_color_override("font_color", tone)
	var box := value.get_parent() as Control
	var room := 0.0
	if not arrow.text.is_empty():
		room = arrow.get_theme_font("font").get_string_size(arrow.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			arrow.get_theme_font_size("font_size")).x + 5.0
	value.size.x = box.size.x - room
	value.position.x = 2.0 if room > 0.0 else 0.0


## "Nếu mặc: 38 → 280 (+242)" under a tooltip, or nothing when the chosen item changes nothing.
static func _preview_line(now: int, after: int) -> String:
	return "" if now == after else "\nNếu mặc: %d → %d (%+d)" % [now, after, after - now]


## Baloo is already ExtraBold: only a light extra weight (0.8 smeared the captions at 960 px).
func _bold() -> FontVariation:
	if bold_font == null:
		bold_font = FontVariation.new()
		bold_font.base_font = K.FONT
		bold_font.variation_embolden = 0.3
	return bold_font


func _draw_stat_plate(plate: Control) -> void:
	var line := K.box(Color.TRANSPARENT, PLATE_LINE, 5, 1)
	line.draw_center = false
	plate.draw_style_box(line, Rect2(Vector2(3, 3), plate.size - Vector2(6, 6)))
	var x := PLATE_SPLIT
	plate.draw_dashed_line(Vector2(x, 10), Vector2(x, plate.size.y - 10), Color("#8a7444"), 1.0, 3.0)
	plate.draw_dashed_line(Vector2(x + 1, 10), Vector2(x + 1, plate.size.y - 10), Color("#d8c08a"), 1.0, 3.0)


## Recessed value box: dark lip on top, light lip below.
func _draw_value_box(box: Control) -> void:
	box.draw_line(Vector2(3, 1.5), Vector2(box.size.x - 3, 1.5), BOX_TOP, 2.0)
	box.draw_line(Vector2(3, box.size.y - 1), Vector2(box.size.x - 3, box.size.y - 1), BOX_LOW, 1.0)


## Glossy bar: a pale band over the top 40 %, a darker line along the bottom.
func _draw_gloss_bar(bar: Control, color: Color) -> void:
	var shine := K.box(Color(color.lightened(0.45), 0.8), Color.TRANSPARENT, 4, 0)
	bar.draw_style_box(shine, Rect2(3, 2, bar.size.x - 6, bar.size.y * 0.4))
	bar.draw_line(Vector2(4, bar.size.y - 2), Vector2(bar.size.x - 4, bar.size.y - 2), color.darkened(0.25), 2.0)


## Round gold level badge with a dark rim, a soft shine on its upper half and a thin inner ring.
func _draw_level_badge(badge: Control) -> void:
	var center := badge.size * 0.5
	var radius := minf(badge.size.x, badge.size.y) * 0.5 - 2.0
	badge.draw_circle(center + Vector2(0, 2), radius + 1.0, Color(0, 0, 0, 0.28), true, -1, true)
	badge.draw_circle(center, radius + 1.0, K.OUTLINE, true, -1, true)
	badge.draw_circle(center, radius - 1.0, BAG_GOLD_EDGE, true, -1, true)
	badge.draw_circle(center, radius - 3.5, BAG_GOLD, true, -1, true)
	badge.draw_circle(center - Vector2(0, radius * 0.22), radius * 0.6, Color(1, 1, 1, 0.2), true, -1, true)
	badge.draw_arc(center, radius - 6.5, 0, TAU, 48, Color(1, 1, 1, 0.55), 1.0, true)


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
	# While a garment is chosen, each box shows the total it would give, tinted up or down, with an
	# arrow in its right edge (Lực chiến also shows the step); the tooltip spells out before → after.
	var power_change := int(next.power) - int(summary.power)
	power_label.text = str(next.power)
	power_delta.text = "" if power_change == 0 else ("▲%d" % power_change if power_change > 0 else "▼%d" % -power_change)
	_tint_preview(power_label, power_delta, power_change)
	# Light green or red is hard to read on the gold box: the step beside it carries the colour.
	power_label.add_theme_color_override("font_color", S.WHITE)
	var power_tip := "Lực chiến của bộ đang mặc, tính từ chỉ số, sát thương vũ khí, Hộ giáp và HP.\nChỉ để so sánh: Phòng Công bằng không dùng."
	power_label.get_meta("caption").tooltip_text = power_tip + _preview_line(int(summary.power), int(next.power))
	power_label.get_parent().tooltip_text = power_label.get_meta("caption").tooltip_text
	for entry: Array in TOTAL_STATS:
		var key: String = entry[0]
		var change := int(next.stats[key]) - int(stats[key])
		stat_values[key].text = str(next.stats[key])
		stat_deltas[key].text = "" if change == 0 else ("▲" if change > 0 else "▼")
		_tint_preview(stat_values[key], stat_deltas[key], change)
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
		tip += _preview_line(int(stats[key]), int(next.stats[key]))
		stat_values[key].get_meta("caption").tooltip_text = tip
		stat_values[key].get_parent().tooltip_text = tip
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
		var hint := "Bấm để xem trong túi"
		if not worn_id.is_empty():
			hint += " · chuột phải để tháo"
		fit_tiles[index].tooltip_text = "%s · %s\n%s" % [SLOT_NAMES[slot],
			"Trống" if worn_id.is_empty() else Catalog.item(worn_id).get("name", worn_id), hint]
		fit_tiles[index].queue_redraw()
		fit_tiles[index].get_meta("overlay").queue_redraw()


## The worn set with the selected item put on, for the ▲▼ beside the totals (SD-15 D9);
## empty when the item cannot be worn now or is already worn.
func _try_on(worn_gear: Dictionary) -> Dictionary:
	if bag_tab == "props" or not Catalog.can_equip(selected_id):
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
	if bag_tab == "props" or not Catalog.can_equip(selected_id):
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


## A click on a worn slot opens the tab that holds its kind and picks what it wears.
func _filter_fit_slot(slot: String) -> void:
	var worn: String = Catalog.demo_loadout(draft).get("shirt" if slot == "kit" else slot, "")
	if not worn.is_empty():
		show_owned(worn)
		return
	var tab := "fashion" if slot in ["hair", "glasses", "outfit", "face", "eyes"] else "gear"
	_set_bag_tab(tab)
	status.text = "Chưa mặc %s." % SLOT_NAMES[slot].to_lower()


## Which storage tab holds an item: weapons and gear with stats, props, or looks only.
func _tab_of(definition: Dictionary) -> String:
	match definition.get("kind", ""):
		"weapon", "stat_gear":
			return "gear"
		"cosmetic":
			return "fashion"
	return "props" if not definition.is_empty() else bag_tab


func _set_bag_tab(tab: String) -> void:
	if bag_tab == tab:
		return
	bag_selections[bag_tab] = selected_id
	bag_tab = tab
	detail_open = false
	selected_id = bag_selections.get(tab, "")
	_build()
	if bag_tabs.has(tab):
		bag_tabs[tab].grab_focus()
	# The grid's new contents fade in, so the switch reads as the same shelf changing.
	scroller.modulate.a = 0.0
	scroller.create_tween().tween_property(scroller, "modulate:a", 1.0, 0.16).set_ease(Tween.EASE_OUT)


## Grows a control a little round its centre while the pointer is over it, and lifts it above its
## neighbours so the enlarged edge is not cut.
static func hover_lift(node: Control, amount := 1.06) -> void:
	node.pivot_offset = node.size * 0.5
	node.resized.connect(func() -> void: node.pivot_offset = node.size * 0.5)
	node.mouse_entered.connect(func() -> void:
		if node is BaseButton and node.disabled:
			return
		node.z_index = 1
		_tween_scale(node, amount, 0.12))
	node.mouse_exited.connect(func() -> void:
		node.z_index = 0
		_tween_scale(node, 1.0, 0.1))


static func _tween_scale(node: Control, value: float, seconds: float) -> void:
	if not node.is_inside_tree():
		node.scale = Vector2.ONE * value
		return
	var old: Tween = node.get_meta("scale_tween") if node.has_meta("scale_tween") else null
	if old != null and old.is_valid():
		old.kill()
	var tween := node.create_tween()
	tween.tween_property(node, "scale", Vector2.ONE * value, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	node.set_meta("scale_tween", tween)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	profile = Profile.load_profile()
	committed = Profile.loadout(profile)
	draft = committed.duplicate()
	rig = Rig.new(draft, UI.P1)
	rig.hidden = Profile.hidden_slots(profile)
	if get_parent() == get_tree().root:
		close_requested.connect(func() -> void: get_tree().change_scene_to_file("res://ui/lobby.tscn"))
	_build()


func show_page(data: Dictionary) -> void:
	profile = data
	committed = Profile.loadout(profile)
	draft = committed.duplicate()
	rig.hidden = Profile.hidden_slots(profile)
	for slot: String in hide_checks:
		hide_checks[slot].set_pressed_no_signal(slot in rig.hidden)
		hide_checks[slot].set_meta("tick", 1.0 if slot in rig.hidden else 0.0)
	detail_open = false
	show()
	_refresh()
	bag_tabs.get(bag_tab, close_button).grab_focus()
	# The window settles in from a touch smaller and transparent (180 ms), as the lobby pages do.
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2.ONE * 0.97
	panel.modulate.a = 0.0
	var tween := panel.create_tween().set_parallel()
	tween.tween_property(panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "modulate:a", 1.0, 0.14)


func show_owned(item_id: String) -> void:
	var tab := _tab_of(_definition(item_id))
	if tab != bag_tab:
		_set_bag_tab(tab)
	selected_id = item_id
	detail_open = true
	_refresh()
	var index := visible_ids.find(item_id)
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
	slots.clear()
	preview = null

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


func _choose(index: int) -> void:
	if index >= visible_ids.size():
		return
	# SD-15 A8 (Q2): choosing the selected item again wears it, so a second click, tap,
	# Enter or a double-click all equip. It never takes gear off; the detail button does.
	var again := bag_tab != "props" and selected_id == visible_ids[index] and detail_open
	selected_id = visible_ids[index]
	detail_open = true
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


## Right click on a worn slot takes that item off and saves at once, like the Tháo button (2026-12-14).
## Taking the weapon off leaves the slot empty; the room then refuses to start until one is worn.
func _quick_unequip(event: InputEvent, tile: Button, slot: String) -> void:
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_RIGHT:
		return
	tile.accept_event()
	if event.pressed:
		unequip_slot(slot)


## Takes off what the slot wears; false when it is already empty.
func unequip_slot(slot: String) -> bool:
	var key := "shirt" if slot == "kit" else slot
	var worn_id: String = draft.get(key, "")
	if worn_id.is_empty():
		return false
	if slot == "kit":
		for part in ["shirt", "pants", "boots"]:
			draft.erase(part)
	else:
		draft.erase(key)
	_save("Đã tháo %s." % String(_definition(worn_id).get("name", worn_id)).get_slice(" · ", 0))
	return true


func _quick_equip(event: InputEvent, card: Button, index: int) -> void:
	if bag_tab == "props" or not event is InputEventMouseButton \
			or event.button_index != MOUSE_BUTTON_RIGHT or card.disabled:
		return
	card.accept_event()
	if event.pressed:
		_choose(index)
		_activate(true)


func _matches(definition: Dictionary) -> bool:
	return _tab_of(definition) == bag_tab


func _results() -> PackedStringArray:
	var ids := PackedStringArray()
	if bag_tab == "props":
		for family: String in Stones.FAMILIES:
			for tier in range(1, Stones.MAX_TIER + 1):
				var id := Stones.key(family, tier)
				if Stones.count(profile, id) > 0:
					ids.append(id)
		for id: String in Stones.CHARMS:
			if Stones.count(profile, id) > 0:
				ids.append(id)
		for id: String in Stones.BOXES.keys() + Stones.CARDS.keys():
			if Stones.count(profile, id) > 0:
				ids.append(id)
		if int(profile.glass_shards) > 0:
			ids.append(MATERIAL)
		for id: String in Catalog.QUEST_ITEMS:
			if Profile.owned_count(profile, id) > 0:
				ids.append(id)
		return ids
	if bag_tab == "gear":
		for id in Catalog.DEMO_WEAPONS:
			if not Profile.item_record(profile, id).is_empty():
				ids.append(id)
	var worn := PackedStringArray()
	for index in range(profile.items.size() - 1, -1, -1):
		var record: Variant = profile.items[index]
		if record is not Dictionary:
			continue
		var item_id: String = record.get("item_id", "")
		var definition := _definition(item_id)
		if definition.is_empty() or definition.kind == "weapon" or not Catalog.can_equip(item_id) \
				or worn.has(item_id) or not _matches(definition):
			continue
		worn.append(item_id)
	# Kinds keep the figure's order (hat, hair, shirt, glasses, Set) after the weapons.
	for slot: String in FIT_SLOTS:
		for id in worn:
			if _definition(id).slot_type == slot:
				ids.append(id)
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
	if not visible_ids.has(selected_id):
		# The chosen item left the grid (tab, expiry): close its menu rather than move it.
		detail_open = false
		selected_id = visible_ids[0] if not visible_ids.is_empty() else ""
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
	match bag_tab:
		"gear":
			return "Chưa có trang bị.\nMua vũ khí, mũ và áo ở Cửa hàng."
		"props":
			return "Kho đạo cụ trống.\nĐá cường hóa và nguyên liệu sẽ hiện ở đây."
	return "Chưa có thời trang.\nMua kính, tóc và Set ở Cửa hàng."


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
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hover_lift(card, 1.08)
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
		card.tooltip_text = _card_tip(item_id, title) if active else ""
		card.set("accessibility_name", title)
		# Pha E: cream cells with a dark engraved 2 px edge, orange while chosen.
		var chosen := active and selected_id == item_id
		var edge := BAG_ORANGE if chosen else BAG_CELL_EDGE
		var style := K.box(BAG_CELL if active else BAG_CELL.darkened(0.04), edge if active else Color(BAG_CELL_EDGE, 0.55), 4,
			2 if chosen else 1)
		var hover := K.box(BAG_CELL.lightened(0.1), BAG_GOLD_EDGE if not chosen else edge, 4, 2)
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
	# Garments show what they change; weapons show damage and their stats on the value and note lines.
	var garment := slot != "weapon"
	detail_compare.visible = garment
	detail_value.visible = not garment
	detail_note.visible = not garment
	var worn: bool = Catalog.wears_clothing_parts(draft, selected_id) if slot == "kit" else draft.get(slot) == selected_id
	if slot == "outfit":
		worn = Catalog.matches_outfit(draft, selected_id)
	var level := int(Profile.item_record(profile, selected_id).get("enhance_level", 0))
	if slot == "weapon":
		level = Economy.weapon_level(profile, definition)
	var name: String = definition.get("name", "Chưa chọn món")
	if definition.has("wardrobe_set") or slot == "outfit":
		name = name.get_slice(" · ", 0)
	detail_name.text = name
	detail_name.add_theme_font_size_override("font_size", 17)
	if level > 0:
		detail_name.text += " +%d" % level
	detail_type.text = "" if definition.is_empty() else ("Nguyên liệu" if material else "%s · %s" % [SLOT_NAMES[slot], _duration(record)])
	detail_value.text = "Số lượng  %d" % int(profile.glass_shards) if material else _stats_text(definition)
	detail_note.text = "Dùng để ghép Kính Lam" if material else _compare(definition)
	if slot == "weapon":
		detail_type.add_theme_font_size_override("font_size", 14)
	var expired := not Profile.is_active(record)
	if worn and not expired and slot == "weapon":
		detail_type.text = "Đang trang bị"
	if is_instance_valid(detail_compare):
		detail_compare.text = _compare_bbcode(definition, worn and not expired, record)
	var lapsed := "" if material else _expired_text(record)
	var weapon: Dictionary = definition.get("combat", {})
	if slot == "weapon":
		var stats := Economy.gear_stats(profile, {"weapon": selected_id})
		detail_value.text = "Sát thương %d" % Economy.weapon_damage(definition, level)
		detail_note.text = "Công %d  ·  Thủ %d\nNhanh %d  ·  May %d" % [stats.attack, stats.defence, stats.agility, stats.luck]
		detail_status.text = "Đang trang bị" if worn else ""
		# A hidden saved weapon falls back to the demo default, which the match then uses.
		if not worn and demo_gear.get("weapon") == selected_id:
			detail_status.text = "Đang dùng · vũ khí mặc định"
	if not weapon.is_empty():
		detail_type.text = "Góc bắn %d–%d°" % [weapon.angles[0], weapon.angles[1]]
	detail_value.tooltip_text = "" if weapon.is_empty() else "Bán kính hố %d · %s" % [weapon.crater, _pow_text(weapon)]
	detail_action.visible = not definition.is_empty() and not material
	var renewable := record.has("expires_at") and Economy.price(Economy.Action.RENEW, selected_id) > 0
	detail_action.disabled = (expired and (not renewable or not Economy.problem(profile, Economy.Action.RENEW, selected_id).is_empty()))
	var wear := "Trang bị" if slot == "weapon" else ("Mặc Set" if slot == "outfit" else "Mặc")
	var remove := "Tháo Set" if slot == "outfit" else "Tháo"
	detail_action.text = ("Gia hạn · %d Xu khóa" % Economy.price(Economy.Action.RENEW, selected_id)) if expired else (remove if worn else wear)
	secondary_action.visible = (Economy.can_forge(Catalog.item(selected_id)) and not expired) or (renewable and not expired)
	secondary_action.disabled = renewable and not Economy.problem(profile, Economy.Action.RENEW, selected_id).is_empty()
	secondary_action.text = "Gia hạn · %d Xu khóa" % Economy.price(Economy.Action.RENEW, selected_id) if renewable else "Mở Xưởng"
	if renewable and Economy.problem(profile, Economy.Action.RENEW, selected_id) == "Thiếu Xu khóa":
		detail_note.text = "Thiếu Xu khóa"
	var cross := Catalog.cross_wear_note(selected_id, Catalog.frame(draft))
	if not cross.is_empty() and detail_status.text.is_empty():
		# SD-11 MB-22 (2026-12-18): a piece drawn for the other model still goes on; say so.
		detail_status.text = cross
	if not lapsed.is_empty():
		# Empty state for expired gear: say why it cannot be worn and whether it can be renewed.
		if not renewable:
			detail_action.text = "Đã hết hạn"
		detail_status.text = lapsed


func _refresh_prop() -> void:
	var definition := _definition(selected_id)
	var material := selected_id == MATERIAL
	detail_compare.hide()
	detail_value.show()
	detail_note.show()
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
	elif draft.get(slot) == selected_id:
		draft.erase(slot)
	else:
		draft[slot] = selected_id
	var title: String = _definition(selected_id).get("name", "")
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
	if definition.has("tier"):
		S.material(card, card.size * 0.5, minf(card.size.x, card.size.y) * 0.33, item_id, definition.color)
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
	var shirt := Catalog.item(kit.get("shirt", ""))
	if ProfileArt.kit_index(kit) >= 0 or shirt.get("avatar_only", false):
		_draw_item(canvas, shirt, center, bounds)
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
	var width := typeface.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 6
	var x := cell.size.x - width - 1
	cell.draw_style_box(K.box(BAG_PAPER, BAG_EDGE, 3, 1), Rect2(x, cell.size.y - 14, width, 13))
	cell.draw_string(typeface, Vector2(x + 3, cell.size.y - 4), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, S.INK)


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
	var width := typeface.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 5
	var x := 1.0 if corner.ends_with("left") else cell.size.x - width - 1
	var y := cell.size.y - 14 if corner.begins_with("bottom") else 1.0
	cell.draw_style_box(K.box(fill, fill.darkened(0.3), 3, 1), Rect2(x, y, width, 13))
	cell.draw_string(typeface, Vector2(x + 2.5, y + 10), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, S.WHITE)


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
	var shown := item_id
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
	else:
		var cross := Catalog.cross_wear_note(shown, Catalog.frame(draft))
		if not cross.is_empty():
			lines.append(cross)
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
	var index := visible_ids.find(selected_id)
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
	for control: Control in [detail_action, secondary_action]:
		if is_instance_valid(control) and control.visible:
			bottom = control.position.y + control.size.y
	detail_panel.size.y = bottom + 8
	var size := detail_panel.size
	var x := cell.end.x + 6
	if x + size.x > _c(642, 0, 0, 0).position.x - 4:
		x = cell.position.x - size.x - 6
	var y := clampf(cell.position.y, _c(0, 80, 0, 0).position.y, panel.size.y - 10 - size.y)
	var opening := not detail_panel.visible
	detail_panel.position = Vector2(x, y)
	detail_panel.show()
	if opening:
		# The menu grows out of the chosen cell's side in 120 ms.
		detail_panel.pivot_offset = Vector2(0.0 if x > cell.position.x else size.x, clampf(cell.get_center().y - y, 0, size.y))
		detail_panel.scale = Vector2.ONE * 0.94
		detail_panel.modulate.a = 0.0
		var tween := detail_panel.create_tween().set_parallel()
		tween.tween_property(detail_panel, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(detail_panel, "modulate:a", 1.0, 0.1)


## A click on the window outside the menu closes it.
func _close_detail_on_click(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and detail_open:
		detail_open = false
		detail_panel.hide()


## Pow line of the weapon tooltip. A three-way Pow shows the per-bullet share and the total when
## all three land, so "×1,5" is not read as the whole volley.
static func _pow_text(combat: Dictionary) -> String:
	var bonus := float(combat.get("pow", MatchRules.RAGE_DAMAGE_MULTIPLIER))
	if int(combat.get("shots", 1)) != 3:
		return "Pow ×%.2f" % bonus
	var share := float(combat.get("pow_shot_scale", MatchRules.POW_SHOT_SCALE))
	return "Pow 3 viên ×%.2f mỗi viên, trúng đủ ×%.2f" % [share * bonus, 3.0 * share * bonus]
