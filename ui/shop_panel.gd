extends Control

## Cửa hàng SD-16 theo ảnh concept: khung gỗ, ba cột. Trái là Phòng thử với các ô đồ quanh nhân
## vật (chỉ trang phục mới thử được), giỏ hàng, ví và nút Mua. Giữa là tab khu hàng và lưới thẻ ngang 2 cột có nút Mua riêng.
## Phải là Ưu đãi hôm nay. Rê chuột hoặc focus một món để xem chỉ số. Rules and prices come from
## equipment/shop.gd.

const S = preload("res://ui/player_ui.gd")
const UI = preload("res://ui/duel_ui.gd")
const Bag = preload("res://ui/equipment.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const GearRank = preload("res://equipment/gear_rank.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Shop = preload("res://equipment/shop.gd")
const LootBox = preload("res://equipment/loot_box.gd")
const GenderChange = preload("res://equipment/gender_change.gd")
const FortuneChest = preload("res://equipment/fortune_chest.gd")
const FortunePanel = preload("res://ui/fortune_panel.gd")
const K = preload("res://ui/wood_kit.gd")

signal close_requested
signal profile_changed(profile: Dictionary)
signal bag_requested(item_id: String)

const SECTIONS := [["featured", "Nổi bật"], ["apparel", "Trang phục"], ["weapon", "Vũ khí"], ["items", "Đạo cụ"]]
const CHIPS := {
	"featured": [["all", "Hot"], ["deal", "Ưu đãi"]],
	"apparel": [["all", "Tất cả"], ["hat", "Mũ"], ["hair", "Tóc"], ["glasses", "Kính"], ["shirt", "Áo"], ["outfit", "Set"]],
	"weapon": [["all", "Tất cả"]],
	"items": [["all", "Tất cả"], ["enhance", "Đá cường hóa"], ["attribute", "Đá hợp thành"], ["charm", "Bùa"], ["box", "Hòm"], ["card", "Thẻ"]],
}
## Fitting slots stand around the figure: left column, then right column. Only looks are tried
## on; weapons and items go straight to the cart.
const FIT_SLOTS := [["hat", "Mũ"], ["hair", "Tóc"], ["glasses", "Kính"], ["shirt", "Áo"], ["outfit", "Set"]]
const SLOT_NAMES := {"hat": "Mũ", "hair": "Tóc", "glasses": "Kính", "shirt": "Áo", "outfit": "Set trang phục", "weapon": "Vũ khí"}
const STAT_ROWS := [["attack", "Công"], ["defence", "Thủ"], ["agility", "Nhanh"], ["luck", "May"]]
## Three rows of two: the window stops above the shared dock strip (SD-02, 2026-12-15).
const PAGE_SIZE := 6
const CARD := Vector2(204, 80)

## Mua nhiều: the stacks people buy by the dozen, each row opening the quantity picker.
## Row pitch of the Mua nhiều column (five rows in 392 px).
const BULK_STEP := 76
const BULK := ["stone_enhance_1", "charm_lucky", "charm_protect", "box_lucky", "chest_fortune"]

# Concept palette (ui/wood_kit.gd): tan wood, khaki fields, brown cards on dark icon wells, cream paper.
const WOOD := K.WOOD
const WOOD_DARK := K.WELL
const WOOD_EDGE := Color("#e2b04a")
const PAPER := K.PAPER
const PAPER_EDGE := K.PAPER_EDGE
const PAPER_INK := K.INK
const PAPER_MUTED := K.MUTED
const SLOT := K.SLOT
const SLOT_EDGE := K.SLOT_EDGE
const TAB := Color("#f2c62c")
const CARD_FILL := K.CARD
const CARD_EDGE := K.CARD_EDGE
const CREAM := K.LIGHT
const MUTED := K.LIGHT_MUTED
const ORANGE := K.PRICE
const ICON_PLATE := K.WELL
const SALE := K.HOT
const GOOD := Color("#9be37c")
const BAD := Color("#ffb09a")

var profile: Dictionary
var committed: Dictionary
var section := "featured"
var chip := "all"
var query := ""
var page := 0
## Item ID → count. Wearables are always 1; stones and charms stack.
var cart := {}
## Slot → item ID being tried on. Never saved; the bag saves outfits.
var trial := {}
var day := 0
var rig: Rig

var panel: Panel
var center: Panel
var section_tabs := {}
var chip_row: Control
var chips: Array[Button] = []
var search: LineEdit
var cards: Array[Button] = []
var card_buys: Array[Button] = []
var card_ids := PackedStringArray()
## Right column, Mua nhiều: one row per BULK stack.
var bulk_rows: Array[Button] = []
var bulk_buys: Array[Button] = []
var bulk_ids := PackedStringArray()
var countdown: Label
var empty_label: Label
var page_label: Label
var first_page: Button
var previous_page: Button
var next_page: Button
var last_page: Button
var preview: Panel
var fit_tiles := {}
var cart_title: Label
var cart_list: VBoxContainer
var cart_empty: Label
var total_label: Label
var issue_label: Label
var buy_button: Button
var clear_button: Button
var close_button: Button
var status: Label
var bag_link: Button
var bag_link_item := ""
var wallet_values := {}
var info: Panel
var info_name: Label
var info_kind: Label
const INFO_BODY_HEIGHT := 66.0
var info_body: Label
var info_price: Label
var dialog: Control
var dialog_text: Label
var dialog_count: Label
var dialog_list: VBoxContainer
var dialog_summary: Panel
var dialog_ok: Button
var dialog_cancel: Button
## Quantity picker: a card's Mua on a stone, charm or box asks how many before the confirmation.
var qty_view: Control
var qty_id := ""
var qty_count := 1
var qty_edit: LineEdit
var qty_minus: Button
var qty_plus: Button
var qty_total: Label
var qty_issue: Label
var qty_ok: Button
var qty_plate: Panel
var qty_name: Label
## What the open dialog buys: the whole cart, or one card's Mua.
var _pending := {}
var _quoted := {}
var _tick := 0.0
## Hòm may mắn view (SD-17): the box, pity and Mở buttons on the left, the odds on the right.
var box_view: Control
var box_id := ""
var box_count: Label
var box_pity: Panel
var box_art: Panel
var box_open_one: Button
var box_open_many: Button
var box_buy: Button
var box_close: Button
var box_results: Panel
var box_result_title: Label
var box_tiles: Array[Panel] = []
var box_drops: Array = []
var _box_pop := -1.0  # seconds into the lid pop, -1 when still
## Rương Thần Tài view (SD-18), ui/fortune_panel.gd.
var fortune: FortunePanel


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	size = Vector2(960, 540)
	profile = Profile.load_profile()
	committed = Profile.loadout(profile)
	rig = Rig.new(_look(), UI.P1)
	day = Shop.day_index(Shop.now())
	_build()
	_build_chips()
	_refresh()


func show_page(data: Dictionary) -> void:
	profile = data
	committed = Profile.loadout(profile)
	cart.clear()
	trial.clear()
	section = "featured"
	chip = "all"
	query = ""
	page = 0
	day = Shop.day_index(Shop.now())
	status.text = ""
	search.text = ""
	bag_link.hide()
	show()
	_hide_info()
	dialog.hide()
	box_view.hide()
	fortune.hide()
	_build_chips()
	_refresh()
	section_tabs[section].grab_focus()


# --- Frame ----------------------------------------------------------------------------------------

func _build() -> void:
	panel = Panel.new()
	panel.size = size
	panel.add_theme_stylebox_override("panel", _box(Color("#5a3a1c"), Color("#5a3a1c"), 0, 0))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.draw.connect(_draw_backdrop)
	add_child(panel)
	_build_fitting()
	_build_center()
	_build_bulk()
	_build_info()
	_build_box_view()
	_build_fortune()
	_build_dialog()
	_build_quantity()


## Left window like the concept: teal awning, a name bar, the figure on cream paper with the look
## slots on both sides, then the cart tab with the wallet and two big steel buttons.
func _build_fitting() -> void:
	var room := K.window(panel, Rect2(6, 24, 318, 460))
	K.awning(panel, Rect2(2, 2, 326, 50), "Phòng thử", K.AWNING_TEAL)
	var bar := _panel(room, Rect2(10, 32, 298, 24), Color("#4a2e14"), K.OUTLINE, 6)
	_label(bar, Rect2(10, 0, 150, 24), "Khách P1", 14, CREAM).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var hint := _label(bar, Rect2(130, 0, 158, 24), "Bấm món để thử", 12, ORANGE)
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var stage := K.paper(room, Rect2(10, 60, 298, 174))
	preview = _panel(stage, Rect2(70, 6, 158, 162), Color.TRANSPARENT, Color.TRANSPARENT, 8)
	preview.clip_contents = true
	preview.draw.connect(_draw_preview)
	for index in range(FIT_SLOTS.size()):
		var entry: Array = FIT_SLOTS[index]
		var at := Vector2(8, 6 + index * 56) if index < 3 else Vector2(238, 34 + (index - 3) * 56)
		var tile := _slot_button(stage, Rect2(at, Vector2(52, 52)))
		tile.set("accessibility_name", entry[1])
		tile.draw.connect(_draw_fit_tile.bind(tile, entry[0], entry[1]))
		tile.pressed.connect(_press_fit_tile.bind(entry[0]))
		tile.mouse_entered.connect(_show_fit_info.bind(tile, entry[0]))
		tile.focus_entered.connect(_show_fit_info.bind(tile, entry[0]))
		tile.mouse_exited.connect(_hide_info)
		tile.focus_exited.connect(_hide_info)
		fit_tiles[entry[0]] = tile
	cart_title = K.tab_label(room, Rect2(14, 240, 130, 24), "")
	clear_button = _button(room, Rect2(230, 241, 78, 22), "Bỏ hết", 13)
	clear_button.pressed.connect(_clear_cart)
	var pocket := K.field(room, Rect2(10, 264, 298, 150))
	var list_box := _panel(pocket, Rect2(8, 8, 282, 72), Color("#c9ab72"), K.FIELD_EDGE, 6)
	var scroller := ScrollContainer.new()
	scroller.position = Vector2(4, 4)
	scroller.size = Vector2(274, 82)
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroller.follow_focus = true
	list_box.add_child(scroller)
	cart_list = VBoxContainer.new()
	cart_list.add_theme_constant_override("separation", 4)
	scroller.add_child(cart_list)
	cart_empty = _label(list_box, Rect2(12, 8, 258, 74), "Giỏ đang trống.\nBấm một món để thử hoặc thêm vào giỏ.", 13, PAPER_INK)
	cart_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cart_empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cart_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cart_empty.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	total_label = K.outlined(pocket, Rect2(10, 82, 280, 22), "", 15, CREAM, 4, K.OUTLINE)
	issue_label = K.outlined(pocket, Rect2(10, 102, 280, 18), "", 13, BAD, 4, K.OUTLINE)
	for index in range(Bag.WALLET.size()):
		var entry: Array = Bag.WALLET[index]
		var chip_box := _panel(pocket, Rect2(Vector2(8 + index * 95, 120), Vector2(91, 24)), K.BAR, K.FIELD_EDGE, 5)
		chip_box.mouse_filter = Control.MOUSE_FILTER_STOP
		chip_box.tooltip_text = "Bạn có · %s · %s" % [entry[1], entry[2]]
		chip_box.draw.connect(S.coin.bind(chip_box, Vector2(13, 12), entry[0], 8.5))
		var value := _label(chip_box, Rect2(24, 0, 61, 24), "", 13, PAPER_INK)
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wallet_values[entry[0]] = value
	close_button = K.button(room, Rect2(10, 418, 118, 36), "Về sảnh", "steel", 18)
	close_button.pressed.connect(close_requested.emit)
	buy_button = K.button(room, Rect2(136, 418, 172, 36), "", "steel", 18)
	buy_button.pressed.connect(_ask_buy)


## Shop window: brown awning with the search, gold section tabs, the khaki field with teal filter
## chips and the 2 × 4 card grid, gold page buttons; Mua nhiều stands on its right.
func _build_center() -> void:
	center = K.window(panel, Rect2(332, 24, 622, 460))
	K.awning(panel, Rect2(328, 2, 630, 50), "Cửa hàng", K.AWNING_WOOD)
	search = S.search_field(panel, Rect2(704, 9, 182, 28), "Nhập tên vật phẩm")
	search.text_changed.connect(_set_query)
	var find := K.button(panel, Rect2(890, 9, 58, 28), "Tìm", "red", 14)
	find.pressed.connect(func() -> void: _set_query(search.text))
	var group := ButtonGroup.new()
	for index in range(SECTIONS.size()):
		var entry: Array = SECTIONS[index]
		var tab := K.toggle(center, Rect2(10 + index * 98, 32, 92, 32), entry[1], "gold", "red", 15)
		tab.button_group = group
		tab.pressed.connect(_set_section.bind(entry[0]))
		section_tabs[entry[0]] = tab
	var grid := K.field(center, Rect2(8, 70, 424, 342))
	chip_row = Control.new()
	chip_row.position = Vector2(10, 10)
	chip_row.size = Vector2(404, 26)
	chip_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid.add_child(chip_row)
	countdown = K.outlined(grid, Rect2(214, 10, 200, 26), "", 12, CREAM, 4, K.OUTLINE)
	countdown.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for index in range(PAGE_SIZE):
		_add_card(grid, Vector2(8 + (index % 2) * 206, 42 + floori(index / 2.0) * 86))
	empty_label = K.outlined(grid, Rect2(40, 140, 344, 70), "", 15, CREAM, 4, K.OUTLINE)
	empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	empty_label.hide()
	first_page = _page_button(Rect2(204, 418, 40, 26), -1, true)
	previous_page = _page_button(Rect2(248, 418, 40, 26), -1, false)
	var page_box := _panel(center, Rect2(292, 418, 52, 26), WOOD_DARK, K.OUTLINE, 5)
	page_label = _label(page_box, Rect2(0, 0, 52, 26), "", 13, CREAM)
	page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	next_page = _page_button(Rect2(348, 418, 40, 26), 1, false)
	last_page = _page_button(Rect2(392, 418, 40, 26), 1, true)
	first_page.set("accessibility_name", "Trang đầu")
	previous_page.set("accessibility_name", "Trang trước")
	next_page.set("accessibility_name", "Trang sau")
	last_page.set("accessibility_name", "Trang cuối")
	first_page.pressed.connect(_change_page.bind(-1000))
	previous_page.pressed.connect(_change_page.bind(-1))
	next_page.pressed.connect(_change_page.bind(1))
	last_page.pressed.connect(_change_page.bind(1000))
	status = K.outlined(center, Rect2(12, 418, 188, 26), "", 13, CREAM, 4, K.OUTLINE)
	bag_link = _button(center, Rect2(10, 418, 150, 26), "Xem trong Túi", 13, ORANGE)
	bag_link.pressed.connect(func() -> void: bag_requested.emit(bag_link_item))
	bag_link.hide()


## Mua nhiều: a tab over a khaki field, five rows of stacks with icon, name, price and Mua.
func _build_bulk() -> void:
	K.tab_label(center, Rect2(446, 36, 112, 26), "Mua nhiều")
	var side := K.field(center, Rect2(440, 60, 174, 392))
	side.draw.connect(func() -> void:
		for index in range(1, BULK.size()):
			var y := 8.0 + index * BULK_STEP - 3
			side.draw_line(Vector2(10, y), Vector2(side.size.x - 10, y), K.FIELD_EDGE, 2.0)
			side.draw_line(Vector2(10, y + 2), Vector2(side.size.x - 10, y + 2), Color(K.STITCH, 0.5), 1.0))
	for index in range(BULK.size()):
		var row := _card_button(side, Rect2(6, 8 + index * BULK_STEP, 162, BULK_STEP - 4), Color.TRANSPARENT, Color.TRANSPARENT)
		var slot := index
		row.draw.connect(_draw_bulk.bind(row, slot))
		row.pressed.connect(func() -> void:
			if slot < bulk_ids.size():
				_pick(bulk_ids[slot]))
		_watch(row)
		var buy := _button(row, Rect2(84, 46, 72, 24), "Mua", 14, ORANGE)
		buy.pressed.connect(func() -> void:
			if slot < bulk_ids.size():
				_ask_buy_card(bulk_ids[slot]))
		bulk_rows.append(row)
		bulk_buys.append(buy)


func _build_info() -> void:
	info = _panel(panel, Rect2(0, 0, 232, 150), WOOD_DARK, WOOD_EDGE, 8)
	info.z_index = 10
	info_name = _label(info, Rect2(12, 8, 208, 24), "", 17, ORANGE)
	info_name.add_theme_font_override("font", S.SERIF)
	info_kind = _label(info, Rect2(12, 32, 208, 20), "", 13, MUTED)
	info_body = _label(info, Rect2(12, 54, 208, INFO_BODY_HEIGHT), "", 14, CREAM)
	info_body.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	info_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_price = _label(info, Rect2(12, 122, 208, 20), "", 13, GOOD)
	for node: Control in [info_name, info_kind, info_body, info_price]:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.hide()


func _build_dialog() -> void:
	dialog = Control.new()
	dialog.size = Vector2(960, 540)
	dialog.z_index = 20
	panel.add_child(dialog)
	var dim := ColorRect.new()
	dim.size = dialog.size
	dim.color = Color("#160b03", 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dialog.add_child(dim)
	var box := _dialog_box(dialog, Rect2(210, 52, 540, 436))
	var title := _label(box, Rect2(16, 4, 300, 34), "Xác nhận đơn hàng", 20, ORANGE)
	title.add_theme_font_override("font", S.SERIF)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialog_count = _label(box, Rect2(320, 4, 204, 34), "", 13, MUTED)
	dialog_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dialog_count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var sheet := _panel(box, Rect2(14, 48, 512, 214), Color("#ead5ab"), PAPER_EDGE, 8)
	var columns := _label(sheet, Rect2(62, 2, 440, 20), "", 12, PAPER_MUTED)
	columns.text = "Món"
	sheet.draw.connect(func() -> void:
		var font := ThemeDB.fallback_font
		sheet.draw_string(font, Vector2(264, 16), "Đơn giá", HORIZONTAL_ALIGNMENT_RIGHT, 80, 12, PAPER_MUTED)
		sheet.draw_string(font, Vector2(352, 16), "SL", HORIZONTAL_ALIGNMENT_CENTER, 40, 12, PAPER_MUTED)
		sheet.draw_string(font, Vector2(400, 16), "Thành tiền", HORIZONTAL_ALIGNMENT_RIGHT, 100, 12, PAPER_MUTED))
	var scroller := ScrollContainer.new()
	scroller.position = Vector2(4, 24)
	scroller.size = Vector2(504, 186)
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sheet.add_child(scroller)
	dialog_list = VBoxContainer.new()
	dialog_list.add_theme_constant_override("separation", 4)
	scroller.add_child(dialog_list)
	dialog_summary = _panel(box, Rect2(14, 270, 512, 104), PAPER, PAPER_EDGE, 8)
	dialog_summary.draw.connect(_draw_summary)
	dialog_text = _label(dialog_summary, Rect2(12, 4, 488, 26), "", 16, PAPER_INK)
	dialog_text.add_theme_font_override("font", S.SERIF)
	dialog_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialog_cancel = _button(box, Rect2(14, 386, 160, 36), "Hủy", 16)
	dialog_cancel.pressed.connect(_close_dialog)
	dialog_ok = _button(box, Rect2(186, 386, 340, 36), "Xác nhận", 18, ORANGE)
	dialog_ok.add_theme_font_override("font", S.SERIF)
	dialog_ok.pressed.connect(_complete_purchase)
	dialog.hide()


## How many? A small box in front of the shop: − n + with a typed field, quick steps, Tối đa.
func _build_quantity() -> void:
	qty_view = Control.new()
	qty_view.size = Vector2(960, 540)
	qty_view.z_index = 19
	panel.add_child(qty_view)
	var dim := ColorRect.new()
	dim.size = qty_view.size
	dim.color = Color("#160b03", 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	qty_view.add_child(dim)
	var box := _dialog_box(qty_view, Rect2(300, 112, 360, 316))
	var title := _label(box, Rect2(16, 4, 328, 34), "Chọn số lượng", 20, ORANGE)
	title.add_theme_font_override("font", S.SERIF)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var sheet := _panel(box, Rect2(14, 48, 332, 64), PAPER, PAPER_EDGE, 8)
	qty_plate = _panel(sheet, Rect2(8, 8, 48, 48), ICON_PLATE, PAPER_EDGE, 5)
	qty_plate.draw.connect(func() -> void:
		_draw_art(qty_plate, qty_id, qty_plate.size * 0.5, qty_plate.size - Vector2(6, 6)))
	qty_name = _label(sheet, Rect2(66, 6, 256, 28), "", 16, PAPER_INK)
	qty_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var unit := _label(sheet, Rect2(66, 34, 256, 22), "", 13, PAPER_MUTED)
	unit.name = "Unit"
	unit.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	qty_minus = _button(box, Rect2(62, 126, 44, 38), "−", 20)
	qty_minus.set("accessibility_name", "Bớt một")
	qty_minus.pressed.connect(func() -> void: _set_quantity(qty_count - 1))
	qty_edit = LineEdit.new()
	qty_edit.position = Vector2(112, 126)
	qty_edit.size = Vector2(136, 38)
	qty_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	qty_edit.max_length = 3
	qty_edit.select_all_on_focus = true
	qty_edit.add_theme_font_size_override("font_size", 20)
	qty_edit.add_theme_color_override("font_color", PAPER_INK)
	qty_edit.add_theme_stylebox_override("normal", _box(Color("#fbf1d9"), PAPER_EDGE, 6, 1))
	qty_edit.add_theme_stylebox_override("focus", _box(Color("#fbf1d9"), ORANGE, 6, 2))
	qty_edit.set("accessibility_name", "Số lượng cần mua")
	qty_edit.text_changed.connect(_quantity_typed)
	qty_edit.text_submitted.connect(func(_text: String) -> void: _confirm_quantity())
	qty_edit.gui_input.connect(_quantity_key)
	box.add_child(qty_edit)
	qty_plus = _button(box, Rect2(254, 126, 44, 38), "+", 20)
	qty_plus.set("accessibility_name", "Thêm một")
	qty_plus.pressed.connect(func() -> void: _set_quantity(qty_count + 1))
	var x := 22.0
	for step: int in [10, 50, 100]:
		var chip_button := _button(box, Rect2(x, 174, 68, 32), "+%d" % step, 15)
		chip_button.set("accessibility_name", "Thêm %d" % step)
		chip_button.pressed.connect(func() -> void: _set_quantity(qty_count + step))
		x += 74.0
	var most := _button(box, Rect2(244, 174, 94, 32), "Tối đa", 15, Color("#e9c9a3"))
	most.set("accessibility_name", "Mua tối đa trong khả năng")
	most.pressed.connect(func() -> void:
		_set_quantity(maxi(1, Shop.max_count(profile, {}, qty_id, day))))
	qty_total = _label(box, Rect2(16, 218, 328, 28), "", 17, CREAM)
	qty_total.add_theme_font_override("font", S.SERIF)
	qty_total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qty_total.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	qty_issue = _label(box, Rect2(16, 246, 328, 22), "", 13, BAD)
	qty_issue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qty_issue.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var cancel := _button(box, Rect2(14, 270, 110, 36), "Hủy", 16)
	cancel.pressed.connect(_close_quantity)
	qty_ok = _button(box, Rect2(134, 270, 212, 36), "Mua", 18, ORANGE)
	qty_ok.add_theme_font_override("font", S.SERIF)
	qty_ok.pressed.connect(_confirm_quantity)
	qty_view.hide()


func _build_chips() -> void:
	for node in chip_row.get_children():
		chip_row.remove_child(node)
		node.queue_free()
	chips.clear()
	for key in section_tabs:
		section_tabs[key].set_pressed_no_signal(key == section)
	var font := K.FONT
	var group := ButtonGroup.new()
	var x := 0.0
	for entry: Array in CHIPS[section]:
		# MB-12: the card chip waits until the shop sells a card (after MB-6).
		if entry[0] == "card" and Shop.offer(GenderChange.CARD).is_empty():
			continue
		var width := ceilf(font.get_string_size(entry[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x) + 24
		var button := _tab(chip_row, Rect2(x, 0, width, 26), entry[1], 13)
		button.button_group = group
		button.set_pressed_no_signal(entry[0] == chip)
		button.pressed.connect(_set_chip.bind(entry[0]))
		chips.append(button)
		x += width + 6


func _add_card(parent: Control, at: Vector2) -> void:
	var card := _card_button(parent, Rect2(at, CARD), CARD_FILL, CARD_EDGE)
	var index := cards.size()
	card.draw.connect(_draw_card.bind(card, index))
	card.pressed.connect(func() -> void:
		if index < card_ids.size():
			_pick(card_ids[index]))
	_watch(card)
	var buy := _button(card, Rect2(144, 50, 54, 24), "Mua", 14, ORANGE)
	buy.pressed.connect(func() -> void:
		if index < card_ids.size():
			_ask_buy_card(card_ids[index]))
	cards.append(card)
	card_buys.append(buy)


func _watch(card: Button) -> void:
	card.mouse_entered.connect(_show_card_info.bind(card))
	card.focus_entered.connect(_show_card_info.bind(card))
	card.mouse_exited.connect(_hide_info)
	card.focus_exited.connect(_hide_info)


# --- Hòm may mắn (SD-17) --------------------------------------------------------------------------

## Same wood dialog as the order sheet. Left: the box, how many the player has, the pity track,
## Mở 1 / Mở 10 and the last drops. Right: every reward line with its public chance.
func _build_box_view() -> void:
	box_view = Control.new()
	box_view.size = Vector2(960, 540)
	box_view.z_index = 15
	panel.add_child(box_view)
	var dim := ColorRect.new()
	dim.size = box_view.size
	dim.color = Color("#160b03", 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	box_view.add_child(dim)
	var box := _dialog_box(box_view, Rect2(150, 40, 660, 460))
	var title := _label(box, Rect2(16, 4, 300, 34), "Hòm may mắn", 20, ORANGE)
	title.add_theme_font_override("font", S.SERIF)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box_close = _button(box, Rect2(546, 7, 100, 28), "Đóng", 14)
	box_close.pressed.connect(_close_box)
	box_art = _panel(box, Rect2(14, 50, 300, 166), Color("#3a1f0c"), CARD_EDGE, 8)
	box_art.draw.connect(_draw_box_stage)
	box_count = _label(box, Rect2(14, 220, 300, 22), "", 14, CREAM)
	box_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box_pity = _panel(box, Rect2(14, 244, 300, 44), WOOD_DARK, CARD_EDGE, 6)
	box_pity.draw.connect(_draw_box_pity)
	box_open_one = _button(box, Rect2(14, 296, 144, 36), "Mở 1", 17, ORANGE)
	box_open_many = _button(box, Rect2(170, 296, 144, 36), "Mở 10", 17, ORANGE)
	for button in [box_open_one, box_open_many]:
		button.add_theme_font_override("font", S.SERIF)
	box_open_one.pressed.connect(_open_boxes.bind(1))
	box_open_many.pressed.connect(func() -> void: _open_boxes(mini(LootBox.MAX_OPEN, LootBox.count(profile, box_id))))
	box_results = _panel(box, Rect2(14, 340, 300, 108), PAPER, PAPER_EDGE, 8)
	box_result_title = _label(box_results, Rect2(8, 2, 284, 20), "", 12, PAPER_MUTED)
	for index in LootBox.MAX_OPEN:
		var tile := _panel(box_results, Rect2(6 + index % 5 * 58, 24 + floori(index / 5.0) * 42, 54, 40),
			ICON_PLATE, PAPER_EDGE, 6)
		tile.mouse_filter = Control.MOUSE_FILTER_PASS
		tile.pivot_offset = tile.size * 0.5
		tile.draw.connect(_draw_drop.bind(tile, index))
		tile.hide()
		box_tiles.append(tile)
	var odds := _panel(box, Rect2(326, 50, 320, 352), PAPER, PAPER_EDGE, 8)
	odds.name = "Odds"
	var heading := _label(odds, Rect2(10, 2, 300, 22), "Có thể nhận", 14, PAPER_INK)
	heading.add_theme_font_override("font", S.SERIF)
	odds.draw.connect(func() -> void:
		odds.draw_string(ThemeDB.fallback_font, Vector2(210, 17), "Tỉ lệ", HORIZONTAL_ALIGNMENT_RIGHT, 100, 12, PAPER_MUTED)
		odds.draw_line(Vector2(8, 24), Vector2(312, 24), PAPER_EDGE, 1.0))
	var rows := VBoxContainer.new()
	rows.name = "Rows"
	rows.position = Vector2(4, 27)
	rows.size = Vector2(312, 300)
	rows.add_theme_constant_override("separation", 0)
	odds.add_child(rows)
	var note := _label(odds, Rect2(10, 328, 300, 20), "", 12, PAPER_MUTED)
	note.name = "Note"
	box_buy = _button(box, Rect2(326, 412, 320, 36), "Mua 1 hòm", 15)
	box_buy.pressed.connect(func() -> void: _ask_buy_one(box_id))
	box_view.hide()


func _build_fortune() -> void:
	fortune = FortunePanel.new()
	panel.add_child(fortune)
	fortune.setup(self)
	fortune.buy_requested.connect(_confirm)
	fortune.profile_changed.connect(func(data: Dictionary) -> void:
		profile = data
		committed = Profile.loadout(profile)
		_refresh()
		profile_changed.emit(profile))


## Called by the fortune view when it closes.
func fortune_closed() -> void:
	if not cards.is_empty():
		cards[0].grab_focus()


func _show_box(id: String) -> void:
	box_id = id
	box_drops = []
	var odds := box_view.get_child(1).get_node("Odds")
	var rows: VBoxContainer = odds.get_node("Rows")
	for row in rows.get_children():
		rows.remove_child(row)
		row.queue_free()
	var lines := LootBox.rewards(id)
	for index in range(lines.size()):
		rows.add_child(_odds_row(lines[index], LootBox.chance(id, index)))
	(odds.get_node("Note") as Label).text = "Trang phục đã có đổi thành %d Vàng." % int(LootBox.table(id).get("refund_gold", 0))
	_hide_info()
	_refresh_box()
	box_view.show()
	(box_open_one if not box_open_one.disabled else box_buy).grab_focus()


func _close_box() -> void:
	box_view.hide()
	for tile in box_tiles:
		tile.hide()
	if not cards.is_empty():
		cards[0].grab_focus()


func _refresh_box() -> void:
	var owned := LootBox.count(profile, box_id)
	box_count.text = "Đang có %d hòm" % owned if owned > 0 else "Chưa có hòm. Mua thêm ở bên phải."
	box_open_one.disabled = owned < 1
	var many := mini(LootBox.MAX_OPEN, owned)
	box_open_many.text = "Mở %d" % (many if many >= 2 else LootBox.MAX_OPEN)
	box_open_many.disabled = many < 2
	var issue := Shop.problem(profile, {box_id: 1}, day)
	box_buy.text = "Mua 1 hòm · %d %s" % [Shop.price(box_id, day), Shop.CURRENCY_NAMES[Shop.currency(box_id)]]
	box_buy.disabled = not issue.is_empty()
	box_buy.tooltip_text = issue
	if box_drops.is_empty():
		box_result_title.text = "Món mở được hiện ở đây."
	for tile in box_tiles:
		tile.visible = box_tiles.find(tile) < box_drops.size()
	box_pity.queue_redraw()
	box_art.queue_redraw()


## One press opens `amount` boxes in a single profile write, then the box shakes and the drops pop
## in one after another; rare drops glow.
func _open_boxes(amount: int) -> void:
	var issue := LootBox.problem(profile, box_id, amount)
	if not issue.is_empty():
		box_result_title.text = issue
		return
	var receipt := Profile.new_id()
	var result := LootBox.open(box_id, amount, receipt)
	profile = Profile.load_profile()
	committed = Profile.loadout(profile)
	if result != OK:
		box_drops = []
		_refresh_box()
		box_result_title.text = "Chưa mở được hòm. Thử lại."
		return
	box_drops = LootBox.opened(profile, receipt)
	var rare := box_drops.filter(func(drop: Dictionary) -> bool: return drop.rare).size()
	box_result_title.text = "Mở %d hòm%s" % [amount, " · %d món hiếm" % rare if rare > 0 else ""]
	status.text = "Đã mở %d hòm. Món đã vào kho." % amount
	_refresh()
	_refresh_box()
	_box_pop = 0.0
	for index in range(box_drops.size()):
		var drop: Dictionary = box_drops[index]
		var tile := box_tiles[index]
		var label := "%s ×%d" % [_name(drop.id), int(drop.count)]
		if drop.has("refund"):
			label += " · đã có, đổi %d Vàng" % int(drop.refund)
		tile.tooltip_text = label
		tile.set("accessibility_name", label)
		tile.queue_redraw()
		tile.scale = Vector2(0.4, 0.4)
		tile.modulate.a = 0.0
		var tween := tile.create_tween().set_parallel()
		# Rewards leave as the lid springs open.
		tween.tween_property(tile, "scale", Vector2.ONE, 0.22).set_delay(S.LID_ANTICIPATE + index * 0.06) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(tile, "modulate:a", 1.0, 0.14).set_delay(S.LID_ANTICIPATE + index * 0.06)
	profile_changed.emit(profile)
	(box_open_one if not box_open_one.disabled else box_buy).grab_focus()


func _odds_row(line: Dictionary, chance: float) -> Control:
	var row := Panel.new()
	row.custom_minimum_size = Vector2(312, 20)
	row.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var id: String = line.id
	var rare: bool = line.get("rare", false)
	var title := "%d Vàng" % int(line.count) if id == LootBox.GOLD else "%s ×%d" % [_name(id), int(line.count)]
	var percent := ("%.1f" % chance).trim_suffix(".0").replace(".", ",") + "%"
	row.draw.connect(func() -> void:
		var font := ThemeDB.fallback_font
		if rare:
			row.draw_style_box(_box(Color("#ffe2a0"), Color.TRANSPARENT, 4, 0), Rect2(0, 1, 312, 18))
		_draw_art(row, id, Vector2(14, 10), Vector2(18, 18))
		row.draw_string(font, Vector2(28, 15), title, HORIZONTAL_ALIGNMENT_LEFT, 200, 13, PAPER_INK)
		if rare:
			_draw_badge(row, "Hiếm", SALE, Vector2(230, 1), font)
		row.draw_string(font, Vector2(206, 15), percent, HORIZONTAL_ALIGNMENT_RIGHT, 100, 13,
			SALE if rare else PAPER_MUTED))
	return row


# --- Box drawing ----------------------------------------------------------------------------------

## Fallback when the box picture is missing: a plain red plate with a question mark.
func _draw_box_art(canvas: CanvasItem, center: Vector2, size: float, dim := false) -> void:
	var plate := Rect2(center - Vector2(size * 0.32, size * 0.28), Vector2(size * 0.64, size * 0.56))
	var fill: Color = Stones.BOXES.box_lucky.color
	canvas.draw_style_box(_box(fill.lerp(PAPER, 0.5) if dim else fill, ORANGE, maxi(3, roundi(size * 0.06)), 2), plate)
	var points := maxi(10, roundi(size * 0.36))
	canvas.draw_string(S.SERIF, Vector2(plate.position.x, center.y + points * 0.36), "?",
		HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, points, CREAM)


func _draw_box_stage() -> void:
	var middle := box_art.size * 0.5
	box_art.draw_circle(middle + Vector2(0, 8), 62, Color("#5a3112"))
	box_art.draw_circle(middle + Vector2(0, 8), 44, Color("#7a4218"))
	var dim := LootBox.count(profile, box_id) == 0 and box_drops.is_empty()
	# Closed while waiting, open once the rewards are out; the lid pop squashes then springs it.
	var opened := S.lid_open(not box_drops.is_empty(), _box_pop)
	if not S.box_sprite(box_art, box_id, middle + Vector2(0, 8), 130, opened, dim, S.lid_scale(_box_pop)):
		_draw_box_art(box_art, middle, 130, dim)


## Pity track: one notch per open without a rare; the last notch is the guaranteed one.
func _draw_box_pity() -> void:
	var font := ThemeDB.fallback_font
	var limit := LootBox.pity(box_id)
	if limit <= 0:
		return
	var misses := LootBox.misses(profile, box_id)
	var left := limit - misses
	var text := "Lần mở tới chắc chắn ra món hiếm" if left <= 1 else "Còn %d lần mở chắc chắn ra món hiếm" % left
	box_pity.draw_string(font, Vector2(10, 17), text, HORIZONTAL_ALIGNMENT_LEFT, 280, 13, CREAM)
	var gap := 3.0
	var width := (280.0 - gap * (limit - 1)) / limit
	for index in limit:
		var notch := Rect2(10 + index * (width + gap), 24, width, 12)
		var fill := ORANGE if index < misses else Color("#4a2a14")
		if index == limit - 1:
			fill = SALE if misses >= limit - 1 else Color("#6b2a14")
		box_pity.draw_style_box(_box(fill, CARD_EDGE, 3, 1), notch)


func _draw_drop(tile: Panel, index: int) -> void:
	if index >= box_drops.size():
		return
	var drop: Dictionary = box_drops[index]
	if drop.rare:
		tile.draw_style_box(_box(Color("#ffe2a0"), SALE, 6, 2), Rect2(Vector2.ZERO, tile.size))
	_draw_art(tile, drop.id, Vector2(18, 20), Vector2(30, 30))
	var font := ThemeDB.fallback_font
	if drop.has("refund"):
		# Already owned: the drop paid Gold instead.
		S.coin(tile, Vector2(34, 31), "gold", 4.5)
		tile.draw_string(font, Vector2(30, 36), str(int(drop.refund)), HORIZONTAL_ALIGNMENT_RIGHT, 22, 11, SALE)
	else:
		tile.draw_string(font, Vector2(30, 36), "×%d" % int(drop.count), HORIZONTAL_ALIGNMENT_RIGHT, 22, 12,
			SALE if drop.rare else PAPER_INK)


# --- State changes ----------------------------------------------------------------------------

func _set_section(value: String) -> void:
	section = value
	chip = "all"
	page = 0
	query = ""
	search.set_block_signals(true)
	search.text = ""
	search.set_block_signals(false)
	_hide_info()
	_build_chips()
	_refresh()


func _set_chip(value: String) -> void:
	chip = value
	page = 0
	_refresh()


func _set_query(value: String) -> void:
	query = value.strip_edges().to_lower()
	page = 0
	_refresh()


func _change_page(offset: int) -> void:
	page += offset
	_refresh()
	cards[0].grab_focus()


## Clicking a card: items add one to the cart and weapons go in or out of it, without the
## fitting room. Looks go on the figure, and into the cart when not owned. Clicking the same look
## again takes it off and out of the cart.
## From the bag: show the box or the fortune chest screen for an owned box, chest or key.
func open_supply(id: String) -> void:
	_set_section("items")
	_set_chip("box")
	_pick(FortuneChest.CHEST if id == FortuneChest.key_of(FortuneChest.CHEST) else id)


func _pick(id: String) -> void:
	if id.is_empty():
		return
	bag_link.hide()
	if LootBox.is_box(id):
		_show_box(id)
		return
	if FortuneChest.is_chest(id):
		_hide_info()
		fortune.open_view(profile)
		return
	if Shop.is_stack(id):
		cart[id] = mini(int(cart.get(id, 0)) + 1, Shop.MAX_STACK)
		status.text = "Đã thêm %s vào giỏ" % _name(id)
	elif not _tryable(id):
		if Shop.owned(profile, id):
			status.text = "%s · đã có trong Túi" % _name(id)
		elif cart.has(id):
			cart.erase(id)
			status.text = "Đã bỏ %s khỏi giỏ" % _name(id)
		else:
			cart[id] = 1
			status.text = "Đã thêm %s vào giỏ" % _name(id)
	else:
		var slot := _slot(id)
		if trial.get(slot) == id:
			trial.erase(slot)
			cart.erase(id)
			status.text = "Đã bỏ thử %s" % _name(id)
		else:
			if trial.has(slot):
				cart.erase(trial[slot])
			trial[slot] = id
			if Shop.owned(profile, id):
				status.text = "%s · đã có trong Túi" % _name(id)
			else:
				cart[id] = 1
				status.text = "Đang thử %s · đã thêm vào giỏ" % _name(id)
	_refresh()


func _press_fit_tile(slot: String) -> void:
	if trial.has(slot):
		cart.erase(trial[slot])
		trial.erase(slot)
		_hide_info()
		_refresh()
		return
	_set_section("apparel")
	_set_chip(slot)
	for index in range(chips.size()):
		chips[index].set_pressed_no_signal(CHIPS.apparel[index][0] == slot)


func _remove(id: String) -> void:
	cart.erase(id)
	if _tryable(id) and trial.get(_slot(id)) == id:
		trial.erase(_slot(id))
	_refresh()


func _clear_cart() -> void:
	cart.clear()
	trial.clear()
	status.text = ""
	_refresh()


func _ask_buy() -> void:
	_confirm(cart)


## A card's own Mua buys that one item at once, without touching the rest of the cart.
func _ask_buy_one(id: String) -> void:
	_confirm({id: 1})


## A card's Mua: stones, charms and boxes ask how many first; wearables are always one.
func _ask_buy_card(id: String) -> void:
	if not Shop.is_stack(id):
		_ask_buy_one(id)
		return
	qty_id = id
	qty_name.text = _name(id)
	var unit := qty_view.find_child("Unit", true, false) as Label
	unit.text = "%s / cái" % _price_text(id)
	qty_plate.queue_redraw()
	_hide_info()
	_set_quantity(1)
	qty_view.show()
	qty_edit.grab_focus()


## Set the count (kept to 0..MAX_STACK), refresh the total and say why Mua is locked.
func _set_quantity(value: int, rewrite := true) -> void:
	qty_count = clampi(value, 0, Shop.MAX_STACK)
	if rewrite:
		qty_edit.text = str(qty_count)
		qty_edit.caret_column = qty_edit.text.length()
	var order := {qty_id: qty_count}
	var issue := "Nhập số lượng" if qty_count < 1 else Shop.problem(profile, order, day)
	qty_total.text = "Tổng: " + (_money(Shop.quote(order, day)) if qty_count > 0 else "0")
	qty_issue.text = issue
	qty_ok.disabled = not issue.is_empty()
	qty_ok.text = "Mua %d" % qty_count if qty_count > 0 else "Mua"
	qty_minus.disabled = qty_count <= 1
	qty_plus.disabled = qty_count >= Shop.MAX_STACK


## Typing updates the total on every key; only digits stay and the count caps at MAX_STACK.
func _quantity_typed(text: String) -> void:
	var count := _digits_value(text)
	var shown := str(count) if count > 0 else ""
	if shown != text:
		qty_edit.text = shown
		qty_edit.caret_column = shown.length()
	_set_quantity(count, false)


static func _digits_value(text: String) -> int:
	var digits := ""
	for letter in text:
		if letter >= "0" and letter <= "9":
			digits += letter
	return mini(int(digits.substr(0, 4)) if not digits.is_empty() else 0, Shop.MAX_STACK)


func _quantity_key(event: InputEvent) -> void:
	if event is not InputEventKey or not event.pressed:
		return
	var step := 0
	match event.keycode:
		KEY_UP: step = 1
		KEY_DOWN: step = -1
		KEY_PAGEUP: step = 10
		KEY_PAGEDOWN: step = -10
	if step != 0:
		qty_edit.accept_event()
		_set_quantity(maxi(qty_count + step, 1))


func _confirm_quantity() -> void:
	if qty_ok.disabled:
		return
	qty_view.hide()
	_confirm({qty_id: qty_count})


func _close_quantity() -> void:
	qty_view.hide()


func _confirm(order: Dictionary) -> void:
	var issue := Shop.problem(profile, order, day)
	if not issue.is_empty():
		status.text = issue
		return
	_pending = order.duplicate()
	_quoted = Shop.quote(_pending, day)
	for row in dialog_list.get_children():
		dialog_list.remove_child(row)
		row.queue_free()
	var count := 0
	for id: String in _pending:
		count += int(_pending[id])
		dialog_list.add_child(_order_row(id, int(_pending[id])))
	dialog_count.text = "%d dòng · %d món" % [_pending.size(), count]
	dialog_text.text = "Tổng: " + _money(_quoted)
	dialog_summary.queue_redraw()
	dialog_ok.text = "Mua %d món" % count
	_hide_info()
	dialog.show()
	dialog_ok.grab_focus()


func _close_dialog() -> void:
	dialog.hide()
	if fortune.visible:
		fortune._focus_main()
		return
	(box_buy if box_view.visible else buy_button).grab_focus()


func _complete_purchase() -> void:
	dialog.hide()
	var bought := _pending.duplicate()
	var result := Shop.buy(bought, _quoted)
	profile = Profile.load_profile()
	committed = Profile.loadout(profile)
	if result == OK:
		var count := 0
		var whole_cart := bought == cart
		var wearable := ""
		for id: String in bought:
			count += int(bought[id])
			if whole_cart or not Shop.is_stack(id):
				cart.erase(id)
			if wearable.is_empty() and not Shop.is_stack(id):
				wearable = id
		# Stones and charms live at the forge, so only wearables point the link at the bag.
		if not wearable.is_empty():
			bag_link_item = wearable
			bag_link.show()
		var where := "Món mới nằm trong Túi." if not wearable.is_empty() else "Đá và bùa dùng ở Xưởng."
		if bought.keys().any(LootBox.is_box):
			where = "Bấm thẻ hòm để mở."
		if bought.keys().any(func(id: String) -> bool: return Stones.BOXES.has(id) and not LootBox.is_box(id)):
			where = "Bấm thẻ Rương Thần Tài để mở và quay."
		if bought.has(GenderChange.CARD):
			where = "Thẻ đổi giới nằm trong Túi, mục Đạo cụ."
		status.text = "Đã mua %d món. %s" % [count, where]
	elif result == ERR_INVALID_DATA:
		day = Shop.day_index(Shop.now())
		status.text = "Giá vừa đổi theo ngày mới. Xem lại rồi mua lại."
	else:
		var issue := Shop.problem(profile, bought, day)
		status.text = "Giao dịch chưa được lưu." if issue.is_empty() else issue
	_pending.clear()
	_refresh()
	profile_changed.emit(profile)
	if fortune.visible:
		fortune.refresh(profile)
		fortune._focus_main()
		return
	if box_view.visible:
		_refresh_box()
		(box_open_one if not box_open_one.disabled else box_close).grab_focus()
		return
	(bag_link if bag_link.visible else buy_button).grab_focus()


## Escape closes the dialog before the menu sees it and leaves the shop.
func _unhandled_key_input(event: InputEvent) -> void:
	if event is not InputEventKey or not event.pressed or event.echo or event.keycode != KEY_ESCAPE:
		return
	# A hidden shop may still hold an open box view; leave Escape to the menu.
	if not is_visible_in_tree():
		return
	if dialog.visible:
		get_viewport().set_input_as_handled()
		_close_dialog()
	elif qty_view.visible:
		get_viewport().set_input_as_handled()
		_close_quantity()
	elif fortune.visible:
		get_viewport().set_input_as_handled()
		fortune.escape()
	elif box_view.visible:
		get_viewport().set_input_as_handled()
		_close_box()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if _box_pop >= 0.0:
		_box_pop += delta
		if _box_pop >= S.LID_POP:
			_box_pop = -1.0
		box_art.queue_redraw()
	rig.advance(delta)
	preview.queue_redraw()
	_tick += delta
	if _tick < 0.25:
		return
	_tick = 0.0
	var today := Shop.day_index(Shop.now())
	if today != day:
		day = today
		_refresh()
	countdown.text = _countdown_text()


# --- Refresh ----------------------------------------------------------------------------------

func _refresh() -> void:
	# Drop lines the shop no longer sells or the player now owns.
	for id: String in cart.keys():
		if Shop.offer(id).is_empty() or Shop.owned(profile, id):
			cart.erase(id)
	var ids := _results()
	var pages := maxi(1, ceili(float(ids.size()) / PAGE_SIZE))
	page = clampi(page, 0, pages - 1)
	card_ids = ids.slice(page * PAGE_SIZE, (page + 1) * PAGE_SIZE)
	for index in range(cards.size()):
		_show_card(cards[index], card_buys[index], card_ids[index] if index < card_ids.size() else "")
	page_label.text = "%d/%d" % [page + 1, pages]
	first_page.disabled = page == 0
	previous_page.disabled = page == 0
	next_page.disabled = page >= pages - 1
	last_page.disabled = page >= pages - 1
	empty_label.visible = ids.is_empty()
	empty_label.text = ("Không có món nào khớp “%s”." % search.text.strip_edges()) if not query.is_empty() \
		else "Chưa có món trong mục này."
	bulk_ids = PackedStringArray(BULK.filter(func(id: String) -> bool: return not Shop.offer(id).is_empty()))
	for index in range(bulk_rows.size()):
		_show_card(bulk_rows[index], bulk_buys[index], bulk_ids[index] if index < bulk_ids.size() else "")
	countdown.text = _countdown_text()
	# The clock belongs to the deals, so it shows on Nổi bật only and leaves the other chip rows their width.
	countdown.visible = section == "featured"
	rig.loadout = _look()
	for slot in fit_tiles:
		fit_tiles[slot].queue_redraw()
	_refresh_cart()
	for money in wallet_values:
		wallet_values[money].text = Bag.short_balance(Economy.balance(profile, money))


func _show_card(card: Button, buy: Button, id: String) -> void:
	card.visible = not id.is_empty()
	card.disabled = id.is_empty()
	card.set_meta("item", id)
	if not id.is_empty():
		var tag := _tag(id)
		card.set("accessibility_name", "%s, %s%s" % [_name(id), _price_text(id), (", " + tag) if not tag.is_empty() else ""])
		var chosen := cart.has(id) or trial.values().has(id)
		var fill: Color = (card.get_meta("fill") as Color)
		var edge: Color = ORANGE if chosen else (card.get_meta("edge") as Color)
		var lit := Color(1, 1, 1, 0.12) if fill.a == 0.0 else K.CARD_HOVER
		card.add_theme_stylebox_override("normal", _box(fill, edge, 8, 2))
		card.add_theme_stylebox_override("hover", _box(lit, ORANGE, 8, 2))
		card.add_theme_stylebox_override("pressed", _box(lit, ORANGE, 8, 2))
		buy.visible = not Shop.owned(profile, id)
		buy.set("accessibility_name", "Mua ngay %s" % _name(id))
	card.queue_redraw()


func _results() -> PackedStringArray:
	var source := PackedStringArray()
	if section == "featured":
		# Hot: today's Set and deals first, then every other wearable and weapon.
		source = Shop.items("featured", day)
		if chip == "all":
			for other in ["apparel", "weapon"]:
				for id in Shop.items(other, day):
					if not source.has(id):
						source.append(id)
		else:
			source = PackedStringArray(Shop.featured(day).deals)
	else:
		source = Shop.items(section, day)
	var result := PackedStringArray()
	for id in source:
		if not query.is_empty() and not _name(id).to_lower().contains(query):
			continue
		if section == "featured" or chip == "all" or _chip_of(id) == chip:
			result.append(id)
	return result


func _chip_of(id: String) -> String:
	if Shop.is_stack(id):
		var family: String = Stones.item(id).family
		return family if family in ["enhance", "charm", "box", "card"] else "attribute"
	return _slot(id)


func _refresh_cart() -> void:
	for row in cart_list.get_children():
		cart_list.remove_child(row)
		row.queue_free()
	for id: String in cart:
		cart_list.add_child(_cart_row(id))
	_update_cart_totals()


## Everything under the rows that follows the cart. Typing a count calls this alone so the field
## keeps focus; rows are only rebuilt by clicks.
func _update_cart_totals() -> void:
	var count := 0
	for id: String in cart:
		count += int(cart[id])
	cart_empty.visible = cart.is_empty()
	cart_title.text = "Giỏ hàng (%d)" % count if count > 0 else "Giỏ hàng"
	var totals := Shop.quote(cart, day)
	total_label.text = "Tổng: " + (_money(totals) if not totals.is_empty() else "0")
	var issue := Shop.problem(profile, cart, day) if not cart.is_empty() else ""
	issue_label.text = issue
	buy_button.text = "Mua %d món" % count if count > 0 else "Mua"
	buy_button.disabled = cart.is_empty() or not issue.is_empty()
	clear_button.disabled = cart.is_empty() and trial.is_empty()


## One cart line like a store basket: picture, name, unit price, a − n + stepper for stones and
## charms, the line total and a remove button.
func _cart_row(id: String) -> Control:
	var row := Panel.new()
	row.custom_minimum_size = Vector2(256, 50)
	row.add_theme_stylebox_override("panel", _box(Color("#fbf1d9"), PAPER_EDGE, 6, 1))
	row.tooltip_text = _name(id)
	row.draw.connect(_draw_cart_row.bind(row, id))
	var title := _label(row, Rect2(52, 3, 104, 22), _card_name(id), 13, PAPER_INK)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if Shop.is_stack(id):
		# Line 3: − [n] + for exact counts, then quick steps and Tối đa.
		row.custom_minimum_size = Vector2(256, 78)
		title.size.x = 176
		var minus := _button(row, Rect2(52, 52, 22, 22), "−", 15)
		minus.set("accessibility_name", "Bớt một %s" % _name(id))
		minus.pressed.connect(_change_count.bind(id, -1))
		var amount := LineEdit.new()
		amount.position = Vector2(76, 52)
		amount.size = Vector2(38, 22)
		amount.text = str(int(cart[id]))
		amount.max_length = 3
		amount.alignment = HORIZONTAL_ALIGNMENT_CENTER
		amount.select_all_on_focus = true
		amount.add_theme_font_size_override("font_size", 13)
		amount.add_theme_color_override("font_color", PAPER_INK)
		amount.add_theme_stylebox_override("normal", _box(Color("#fbf1d9"), PAPER_EDGE, 5, 1))
		amount.add_theme_stylebox_override("focus", _box(Color("#fbf1d9"), ORANGE, 5, 2))
		amount.set("accessibility_name", "Số lượng %s" % _name(id))
		amount.text_changed.connect(_cart_typed.bind(id, amount, row))
		amount.text_submitted.connect(func(_text: String) -> void: _cart_settle(id, amount))
		amount.focus_exited.connect(_cart_settle.bind(id, amount))
		row.add_child(amount)
		var plus := _button(row, Rect2(116, 52, 22, 22), "+", 15)
		plus.set("accessibility_name", "Thêm một %s" % _name(id))
		plus.disabled = int(cart[id]) >= Shop.MAX_STACK
		plus.pressed.connect(_change_count.bind(id, 1))
		var x := 144.0
		for step: int in [10, 50]:
			var quick := _button(row, Rect2(x, 52, 32, 22), "+%d" % step, 12)
			quick.set("accessibility_name", "Thêm %d %s" % [step, _name(id)])
			quick.disabled = int(cart[id]) >= Shop.MAX_STACK
			quick.pressed.connect(_change_count.bind(id, step))
			x += 34.0
		var most := _button(row, Rect2(212, 52, 42, 22), "Max", 12, Color("#e9c9a3"))
		most.set("accessibility_name", "Mua tối đa %s trong khả năng" % _name(id))
		most.tooltip_text = "Tối đa trong khả năng: Vàng còn lại và trần %d" % Shop.MAX_STACK
		most.pressed.connect(_cart_max.bind(id))
	else:
		var fixed := _label(row, Rect2(160, 4, 72, 22), "×1", 13, PAPER_MUTED)
		fixed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fixed.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var remove := _button(row, Rect2(236, 4, 18, 22), "×", 14, Color("#e9c9a3"))
	remove.set("accessibility_name", "Bỏ %s khỏi giỏ" % _name(id))
	remove.pressed.connect(_remove.bind(id))
	return row


## Typing a count updates the cart and its totals in place; rows are not rebuilt so the field
## keeps focus. Digits only, capped at MAX_STACK; an empty field waits until focus leaves.
func _cart_typed(text: String, id: String, edit: LineEdit, row: Control) -> void:
	var count := _digits_value(text)
	var shown := str(count) if count > 0 else ""
	if shown != text:
		edit.text = shown
		edit.caret_column = shown.length()
	if count < 1 or not cart.has(id):
		return
	cart[id] = count
	row.queue_redraw()
	_update_cart_totals()


## Leaving the field (or Enter) shows the count the cart really holds.
func _cart_settle(id: String, edit: LineEdit) -> void:
	if is_instance_valid(edit) and cart.has(id):
		edit.text = str(int(cart[id]))


## Max: the most this line can hold after paying for the other lines, at least one.
func _cart_max(id: String) -> void:
	cart[id] = maxi(1, Shop.max_count(profile, cart, id, day))
	_refresh()


func _change_count(id: String, delta: int) -> void:
	var count := int(cart.get(id, 0)) + delta
	if count <= 0:
		# Going below one takes the line out, as shoppers expect from the minus button.
		_remove(id)
		return
	cart[id] = mini(count, Shop.MAX_STACK)
	_refresh()


## A read-only line in the confirmation: picture, name and kind, unit price, amount, line total.
func _order_row(id: String, count: int) -> Control:
	var row := Panel.new()
	row.custom_minimum_size = Vector2(496, 44)
	row.add_theme_stylebox_override("panel", _box(Color("#fbf1d9"), PAPER_EDGE, 6, 1))
	row.draw.connect(func() -> void:
		var font := ThemeDB.fallback_font
		var plate := Rect2(4, 4, 36, 36)
		row.draw_style_box(_box(ICON_PLATE, PAPER_EDGE, 5, 1), plate)
		_draw_art(row, id, plate.get_center(), plate.size - Vector2(6, 6))
		row.draw_string(font, Vector2(50, 19), _name(id), HORIZONTAL_ALIGNMENT_LEFT, 206, 14, PAPER_INK)
		row.draw_string(font, Vector2(50, 36), _kind(id), HORIZONTAL_ALIGNMENT_LEFT, 206, 12, PAPER_MUTED)
		_draw_amount(row, Shop.price(id, day), Shop.currency(id), Vector2(340, 27), 13, PAPER_INK)
		if Shop.is_deal(id, day):
			row.draw_string(font, Vector2(260, 40), "-%d%%" % Shop.DISCOUNT_PERCENT, HORIZONTAL_ALIGNMENT_RIGHT, 80, 11, SALE)
		row.draw_string(font, Vector2(348, 27), "×%d" % count, HORIZONTAL_ALIGNMENT_CENTER, 40, 13, PAPER_INK)
		_draw_amount(row, Shop.price(id, day) * count, Shop.currency(id), Vector2(488, 27), 14, PAPER_INK))
	return row


# --- Hover card ---------------------------------------------------------------------------------

func _show_card_info(card: Button) -> void:
	_show_info(card, String(card.get_meta("item", "")))


func _show_fit_info(tile: Button, slot: String) -> void:
	var gear := _gear()
	var id: String = gear.get(slot, "")
	if id.is_empty():
		_hide_info()
		return
	_show_info(tile, id, "Bấm để bỏ thử" if trial.has(slot) else "Đang mặc")


func _show_info(anchor: Control, id: String, footnote := "") -> void:
	if id.is_empty() or dialog.visible:
		return
	info_name.text = _name(id)
	info_kind.text = _kind(id)
	info_body.text = _details(id)
	# The card grows past its three body lines (stats plus the designed_for note) instead of
	# letting the last line run under the price.
	var body_height := maxf(INFO_BODY_HEIGHT, info_body.get_line_count() * info_body.get_line_height())
	info_body.size.y = body_height
	info_price.position.y = info_body.position.y + body_height + 2
	info.size.y = info_price.position.y + 28
	info_price.text = footnote if not footnote.is_empty() else _price_line(id)
	info_price.add_theme_color_override("font_color", GOOD if footnote.is_empty() and not Shop.owned(profile, id) else MUTED)
	var box := anchor.get_global_rect()
	var origin := panel.get_global_rect().position
	var at := Vector2(box.end.x + 8, box.position.y) - origin
	if at.x + info.size.x > 952:
		at.x = box.position.x - origin.x - info.size.x - 8
	at.y = clampf(at.y, 8, 532 - info.size.y)
	info.position = at
	info.show()


func _hide_info() -> void:
	if is_instance_valid(info):
		info.hide()


## Stats for wearables, damage and attributes for weapons, the effect for stones and charms.
func _details(id: String) -> String:
	if Shop.is_stack(id):
		var stone := Stones.item(id)
		if LootBox.is_box(id):
			return "%s. Đang có %d hòm.\nBấm để xem tỉ lệ và mở." % [stone.effect, LootBox.count(profile, id)]
		if FortuneChest.is_chest(id):
			return "%s. Đang có %d rương.\nBấm để mở và quay." % [stone.effect, Stones.count(profile, id)]
		if Stones.BOXES.has(id):
			return "%s. Đang có %d chìa.\nDùng ở màn Rương Thần Tài." % [stone.effect, Stones.count(profile, id)]
		if Stones.CARDS.has(id):
			return "%s\nĐang có %d thẻ. Dùng ở Túi." % [stone.effect, Stones.count(profile, id)]
		return "%s\nDùng ở Xưởng." % stone.effect
	var definition := Catalog.item(id)
	if definition.slot_type == "weapon":
		var attributes := Economy.weapon_attributes(definition, 0)
		var parts := PackedStringArray()
		for row: Array in STAT_ROWS:
			if int(attributes.get(row[0], 0)) != 0:
				parts.append("%s +%d" % [row[1], attributes[row[0]]])
		var damage := Economy.weapon_damage(definition, 0)
		return "Sát thương %d\n%s" % [damage, "   ".join(parts)] if not parts.is_empty() else "Sát thương %d" % damage
	var stats := Catalog.item_stats(id)
	# SD-11 MB-22 (2026-12-18): a piece drawn for the other model still fits; say so.
	var cross := Catalog.cross_wear_note(id, Catalog.frame(committed))
	if stats.is_empty():
		return "Chỉ đổi ngoại hình" + ("\n" + cross if not cross.is_empty() else "")
	var lines := PackedStringArray()
	lines.append("Công +%d    Thủ +%d" % [int(stats.get("attack", 0)), int(stats.get("defence", 0))])
	lines.append("Nhanh +%d    May +%d" % [int(stats.get("agility", 0)), int(stats.get("luck", 0))])
	if int(stats.get("guard", 0)) > 0:
		lines.append("Hộ giáp %d" % int(stats.guard))
	if not cross.is_empty():
		lines.append(cross)
	return "\n".join(lines)


func _kind(id: String) -> String:
	if Shop.is_stack(id):
		var stone := Stones.item(id)
		var kind: String = {"enhance": "Đá cường hóa", "charm": "Bùa", "box": "Hòm", "card": "Thẻ"}.get(stone.family, "Đá hợp thành")
		# The icon shows the tier by shape and colour; the text line names it.
		return "%s · cấp %d" % [kind, stone.tier] if int(stone.tier) > 0 else kind + " · cộng dồn"
	var days := int(Shop.offer(id).get("days", 0))
	var kind: String = SLOT_NAMES.get(_slot(id), "Vật phẩm")
	return "%s · %s" % [kind, "%d ngày" % days if days > 0 else "Vĩnh viễn"]


func _price_line(id: String) -> String:
	if Shop.owned(profile, id):
		return "Đã có trong Túi"
	if Shop.offer(id).is_empty():
		return "Không bán"
	var line := "Giá %s" % _price_text(id)
	if Shop.is_deal(id, day):
		line += " (gốc %d)" % Shop.list_price(id)
	return line


# --- Drawing ------------------------------------------------------------------------------------

## Dark planks behind the two windows.
func _draw_backdrop() -> void:
	for y in range(0, 540, 24):
		panel.draw_line(Vector2(0, y), Vector2(960, y), Color("#43290f"), 2.0)
		panel.draw_line(Vector2(0, y + 2), Vector2(960, y + 2), Color("#6c4a26"), 1.0)


func _draw_preview() -> void:
	var fit := Stage.layout(Rect2(Vector2.ZERO, preview.size))
	Stage.disc(preview, fit, Color("#eef4e9"), Color("#c3d9c9"))
	Stage.draw(preview, rig, fit, GearRank.tier_of(profile, Catalog.demo_loadout(committed)), {"hide_shadow": true})


func _draw_card(card: Button, index: int) -> void:
	if index >= card_ids.size():
		return
	var id := card_ids[index]
	var plate := Rect2(6, 6, 70, 70)
	K.draw_well(card, plate)
	_draw_art(card, id, plate.get_center(), plate.size - Vector2(12, 12))
	var font := K.FONT
	card.draw_string(font, Vector2(84, 21), _card_name(id), HORIZONTAL_ALIGNMENT_LEFT, 110, 14, CREAM)
	_draw_subline(card, id, Vector2(84, 40), 110, MUTED)
	_draw_price(card, id, Vector2(84, 52))
	_draw_tags(card, id)


func _draw_bulk(row: Button, index: int) -> void:
	if index >= bulk_ids.size():
		return
	var id := bulk_ids[index]
	var plate := Rect2(4, 4, 54, 54)
	K.draw_well(row, plate)
	_draw_art(row, id, plate.get_center(), plate.size - Vector2(10, 10))
	var font := K.FONT
	row.draw_string_outline(font, Vector2(64, 20), _card_name(id), HORIZONTAL_ALIGNMENT_LEFT, 94, 13, 3, K.OUTLINE)
	row.draw_string(font, Vector2(64, 20), _card_name(id), HORIZONTAL_ALIGNMENT_LEFT, 94, 13, CREAM)
	var price := _card_price(Shop.price(id, day))
	row.draw_string_outline(font, Vector2(64, 42), price, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 3, K.OUTLINE)
	row.draw_string(font, Vector2(64, 42), price, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ORANGE)
	S.coin(row, Vector2(72 + font.get_string_size(price, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x, 37), Shop.currency(id), 6.5)
	_draw_tags(row, id)


## Second line: struck-out list price for deals, otherwise the item's kind.
func _draw_subline(card: Button, id: String, at: Vector2, width: float, color: Color) -> void:
	var font := ThemeDB.fallback_font
	if Shop.is_deal(id, day) and not Shop.owned(profile, id):
		var old := "Gốc %d" % Shop.list_price(id)
		var old_width := font.get_string_size(old, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		card.draw_string(font, at, old, HORIZONTAL_ALIGNMENT_LEFT, width, 12, color)
		card.draw_line(at + Vector2(-1, -4), at + Vector2(old_width + 1, -4), color, 1.2, true)
		return
	var line := _kind(id).get_slice(" · ", 0)
	# Five tiers of one stone share a name, so the card names the tier; the title already says Đá.
	if Shop.is_stack(id) and int(Stones.item(id).tier) > 0:
		line = _kind(id).trim_prefix("Đá ")
		line = line.left(1).to_upper() + line.substr(1)
	card.draw_string(font, at, line, HORIZONTAL_ALIGNMENT_LEFT, width, 12, color)


func _draw_price(card: Button, id: String, at: Vector2) -> void:
	var font := ThemeDB.fallback_font
	if Shop.owned(profile, id):
		card.draw_style_box(_box(Color("#2f6b3e"), Color("#2f6b3e"), 5, 0), Rect2(at, Vector2(58, 22)))
		card.draw_string(font, at + Vector2(8, 16), "Đã có", HORIZONTAL_ALIGNMENT_LEFT, 48, 13, CREAM)
		return
	var text := _card_price(Shop.price(id, day))
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	card.draw_style_box(_box(WOOD_DARK, K.WELL_EDGE, 5, 1), Rect2(at, Vector2(width + 30, 22)))
	S.coin(card, at + Vector2(11, 11), Shop.currency(id), 7.0)
	card.draw_string(font, at + Vector2(22, 16), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ORANGE)


## The card's price pill has room for four digits before the Mua button, so 10.000 and up read as "12K".
## The tooltip, cart and confirm dialog keep the full amount.
static func _card_price(amount: int) -> String:
	if amount < 10000:
		return str(amount)
	var thousands := amount / 1000.0
	return ("%dK" % int(thousands)) if is_equal_approx(thousands, roundf(thousands)) \
		else ("%.1fK" % thousands).replace(".", ",")


## A red Hot/-20% ribbon over the icon, like the concept, and a cart mark at the top right.
func _draw_tags(card: Button, id: String) -> void:
	var font := ThemeDB.fallback_font
	if Shop.is_deal(id, day) and not Shop.owned(profile, id):
		K.draw_ribbon(card, Vector2(1, 1), "-%d%%" % Shop.DISCOUNT_PERCENT)
	elif section == "featured" and id == Shop.featured(day).hero:
		K.draw_ribbon(card, Vector2(1, 1), "Hot")
	var mark := ""
	if Shop.is_stack(id) and cart.has(id):
		mark = "×%d" % int(cart[id])
	elif cart.has(id):
		mark = "Trong giỏ"
	elif trial.values().has(id):
		mark = "Đang thử"
	elif LootBox.is_box(id) and LootBox.count(profile, id) > 0:
		mark = "Có %d" % LootBox.count(profile, id)
	if not mark.is_empty():
		_draw_badge(card, mark, K.OWNED, Vector2(4, card.size.y - 22), font)


func _draw_badge(card: CanvasItem, text: String, fill: Color, at: Vector2, font: Font) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 10
	card.draw_style_box(_box(fill, fill.lightened(0.3), 4, 1), Rect2(at, Vector2(width, 18)))
	card.draw_string(font, at + Vector2(5, 13), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)


func _draw_cart_row(row: Panel, id: String) -> void:
	var plate := Rect2(4, 4, 42, 42)
	row.draw_style_box(_box(ICON_PLATE, PAPER_EDGE, 5, 1), plate)
	_draw_art(row, id, plate.get_center(), plate.size - Vector2(6, 6))
	var font := ThemeDB.fallback_font
	# Unit price under the name; the line total under the stepper.
	var unit := Shop.price(id, day)
	S.coin(row, Vector2(58, 38), Shop.currency(id), 5.5)
	var each := "%d%s" % [unit, " / cái" if Shop.is_stack(id) else ""]
	row.draw_string(font, Vector2(66, 42), each, HORIZONTAL_ALIGNMENT_LEFT, 90, 12, SALE if Shop.is_deal(id, day) else PAPER_MUTED)
	_draw_amount(row, unit * int(cart.get(id, 1)), Shop.currency(id), Vector2(250, 44), 14, PAPER_INK)


## Right-aligned coin and number ending at `right`.
func _draw_amount(canvas: CanvasItem, amount: int, money: String, right: Vector2, points: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var text := Bag.short_balance(amount)
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
	canvas.draw_string(font, Vector2(right.x - width, right.y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, points, color)
	S.coin(canvas, Vector2(right.x - width - 10, right.y - points * 0.35), money, points * 0.42)


## Per currency in the order: what the player has now and what is left after buying.
func _draw_summary() -> void:
	var font := ThemeDB.fallback_font
	var y := 48.0
	dialog_summary.draw_line(Vector2(10, 32), Vector2(502, 32), PAPER_EDGE, 1.0)
	for money in ["gold", "premium", "bound"]:
		if not _quoted.has(money):
			continue
		var have := Economy.balance(profile, money)
		var left := have - int(_quoted[money])
		S.coin(dialog_summary, Vector2(20, y - 5), money, 7.0)
		dialog_summary.draw_string(font, Vector2(32, y), Shop.CURRENCY_NAMES[money], HORIZONTAL_ALIGNMENT_LEFT, 90, 13, PAPER_INK)
		dialog_summary.draw_string(font, Vector2(130, y), "Đang có %s" % Bag.short_balance(have), HORIZONTAL_ALIGNMENT_LEFT, 130, 13, PAPER_MUTED)
		dialog_summary.draw_string(font, Vector2(266, y), "Trả %s" % Bag.short_balance(int(_quoted[money])), HORIZONTAL_ALIGNMENT_LEFT, 110, 13, SALE)
		dialog_summary.draw_string(font, Vector2(380, y), "Còn %s" % Bag.short_balance(left), HORIZONTAL_ALIGNMENT_RIGHT, 120, 14,
			Color("#2f7a45") if left >= 0 else SALE)
		y += 22


func _draw_fit_tile(tile: Button, slot: String, caption: String) -> void:
	var id: String = _gear().get(slot, "")
	if id.is_empty():
		tile.draw_string(ThemeDB.fallback_font, Vector2(0, tile.size.y * 0.5 + 5), caption,
			HORIZONTAL_ALIGNMENT_CENTER, tile.size.x, 13, SLOT_EDGE.darkened(0.15))
	else:
		_draw_art(tile, id, tile.size * 0.5, tile.size - Vector2(10, 10))
	if trial.has(slot):
		tile.draw_style_box(_box(Color.TRANSPARENT, TAB, 8, 3), Rect2(Vector2.ZERO, tile.size))


func _draw_art(canvas: CanvasItem, id: String, center: Vector2, bounds: Vector2) -> void:
	if id == LootBox.GOLD:
		S.coin(canvas, center, "gold", minf(bounds.x, bounds.y) * 0.3)
		return
	if LootBox.is_box(id) and not S.material_icon(id):
		_draw_box_art(canvas, center, minf(bounds.x, bounds.y))
		return
	if Shop.is_stack(id):
		var stone := Stones.item(id)
		S.material(canvas, center, minf(bounds.x, bounds.y) * 0.36, id, stone.color)
		return
	_draw_icon(canvas, Catalog.item(id), center, bounds)


func _draw_icon(canvas: CanvasItem, definition: Dictionary, center: Vector2, bounds: Vector2) -> void:
	var art: String = definition.get("appearance_id", "")
	if art.is_empty():
		return
	var image := Catalog.icon(art)
	var art_size := image.get_size()
	var draw_size := art_size * minf(bounds.x / art_size.x, bounds.y / art_size.y)
	canvas.draw_texture_rect(image, Rect2(center - draw_size * 0.5, draw_size), false, Catalog.icon_tint(art))


# --- Helpers ------------------------------------------------------------------------------------

## Worn gear with the trial on top, in fitting-room slots (shirt stands for the whole kit).
func _gear() -> Dictionary:
	var gear := Catalog.demo_loadout(committed)
	for slot: String in trial:
		gear[slot] = trial[slot]
	if _wears_trial() and not trial.has("outfit"):
		gear.erase("outfit")
	return gear


func _wears_trial() -> bool:
	return trial.keys().any(func(slot: String) -> bool: return slot != "outfit")


## What the figure wears: saved gear plus the trial. Trying a garment takes the saved set off so
## the garment shows, as the old shop did.
func _look() -> Dictionary:
	var look := Catalog.demo_loadout(committed)
	for slot: String in trial:
		if slot == "shirt":
			look.merge(Catalog.clothing_parts(trial.shirt), true)
		else:
			look[slot] = trial[slot]
	if _wears_trial() and not trial.has("outfit"):
		look.erase("outfit")
	var front := Catalog.fitting_look(look)
	# The shop shows looks only; the weapon stays out of the preview.
	front.erase("weapon")
	return front


## Looks go on the figure; weapons, stones and charms only go in the cart.
func _tryable(id: String) -> bool:
	return not Shop.is_stack(id) and _slot(id) in ["hat", "hair", "glasses", "shirt", "outfit"]


func _slot(id: String) -> String:
	return Catalog.item(id).get("slot_type", "")


func _name(id: String) -> String:
	if id == LootBox.GOLD:
		return "Vàng"
	if Shop.is_stack(id):
		return Stones.item(id).name
	var definition := Catalog.item(id)
	match definition.get("slot_type"):
		"shirt":
			return "Áo " + String(definition.name).trim_prefix("Áo ")
		"outfit":
			return "Set " + definition.name
	return definition.get("name", id)


## Shorter title for a 140 px card: the stone tier is in the kind line, the Set model in the hover card.
## "Bùa may mắn 15%" is cut on the card, so luck charms read "Bùa may 15%".
func _card_name(id: String) -> String:
	if Shop.is_stack(id):
		var stone := Stones.item(id)
		if stone.family in ["charm", "box", "card"]:
			return String(stone.name).replace("Bùa may mắn", "Bùa may")
		return Stones.NAMES[Stones.FAMILIES.find(stone.family)]
	# The kind line already says "Set trang phục", so the card drops the word Set.
	return _name(id).get_slice(" · ", 0).trim_prefix("Set ")


func _tag(id: String) -> String:
	if Shop.owned(profile, id):
		return "đã có"
	if cart.has(id):
		return "trong giỏ"
	return "giảm %d%%" % Shop.DISCOUNT_PERCENT if Shop.is_deal(id, day) else ""


func _price_text(id: String) -> String:
	return "%d %s" % [Shop.price(id, day), Shop.CURRENCY_NAMES[Shop.currency(id)]]


func _money(totals: Dictionary) -> String:
	var parts := PackedStringArray()
	for money in ["gold", "premium", "bound"]:
		if totals.has(money):
			parts.append("%s %s" % [Bag.short_balance(int(totals[money])), Shop.CURRENCY_NAMES[money]])
	return " · ".join(parts)


func _section_title() -> String:
	for entry: Array in SECTIONS:
		if entry[0] == section:
			return entry[1]
	return ""


static func _clock(seconds: int) -> String:
	return "%02d:%02d:%02d" % [floori(seconds / 3600.0), floori(seconds / 60.0) % 60, seconds % 60]


func _box(fill: Color, edge: Color, radius: int, border: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(border)
	style.set_corner_radius_all(radius)
	return style


func _panel(parent: Control, bounds: Rect2, fill: Color, edge: Color, radius: int) -> Panel:
	var block := Panel.new()
	block.position = bounds.position
	block.size = bounds.size
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_theme_stylebox_override("panel", _box(fill, edge, radius, 1))
	parent.add_child(block)
	return block


func _label(parent: Control, bounds: Rect2, value: String, points: int, color: Color) -> Label:
	return S.label(parent, bounds, value, points, color)


## A wood dialog: the concept frame with a dark title strip across its top.
func _dialog_box(parent: Control, bounds: Rect2) -> Panel:
	var box := K.window(parent, bounds)
	box.draw.connect(func() -> void:
		box.draw_style_box(_box(Color("#4a2e14"), K.OUTLINE, 8, 2), Rect2(6, 6, box.size.x - 12, 32)))
	return box


func _card_button(parent: Control, bounds: Rect2, fill: Color, edge: Color) -> Button:
	var card := Button.new()
	card.position = bounds.position
	card.size = bounds.size
	card.focus_mode = Control.FOCUS_ALL
	card.set_meta("fill", fill)
	card.set_meta("edge", edge)
	for state in ["normal", "disabled"]:
		card.add_theme_stylebox_override(state, _box(fill, edge, 8, 1))
	for state in ["hover", "pressed", "hover_pressed"]:
		card.add_theme_stylebox_override(state, _box(fill.lightened(0.08), ORANGE, 8, 2))
	card.add_theme_stylebox_override("focus", _box(Color.TRANSPARENT, Color("#fff2a8"), 8, 3))
	parent.add_child(card)
	return card


## Glossy kit button: red for buying (`ORANGE` fill, kept from the old call sites), cream otherwise.
func _button(parent: Control, bounds: Rect2, title: String, points: int, fill := PAPER, _ink := PAPER_INK,
		_edge := PAPER_EDGE) -> Button:
	return K.button(parent, bounds, title, "red" if fill == ORANGE else "cream", points)


## A look slot around the figure: a flat beige tile that lights gold on hover.
func _slot_button(parent: Control, bounds: Rect2) -> Button:
	var tile := Button.new()
	tile.position = bounds.position
	tile.size = bounds.size
	tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tile.add_theme_stylebox_override("normal", _box(SLOT, SLOT_EDGE, 8, 2))
	for state in ["hover", "pressed", "hover_pressed"]:
		tile.add_theme_stylebox_override(state, _box(SLOT.lightened(0.3), TAB, 8, 2))
	tile.add_theme_stylebox_override("focus", _box(Color.TRANSPARENT, Color("#fff2a8"), 8, 2))
	parent.add_child(tile)
	return tile


## Gold page button with a drawn arrow (double for first and last).
func _page_button(bounds: Rect2, direction: int, end: bool) -> Button:
	var button := K.button(center, bounds, "", "gold", 14)
	button.draw.connect(func() -> void:
		K.draw_arrow(button, button.size * 0.5, direction, end, K.OUTLINE if not button.disabled else Color("#e4d6ba")))
	return button


## Teal filter chip, brighter while chosen.
func _tab(parent: Control, bounds: Rect2, title: String, points: int) -> Button:
	return K.toggle(parent, bounds, title, "teal", "teal_on", points)


func _countdown_text() -> String:
	return "Ưu đãi đổi sau %s" % _clock(Shop.seconds_to_rotation(Shop.now()))
