extends Control

## Cửa hàng SD-16 theo ảnh concept: khung gỗ, ba cột. Trái là Phòng thử với các ô đồ quanh nhân
## vật (chỉ trang phục mới thử được), giỏ hàng, ví và nút Mua. Giữa là tab khu hàng và lưới thẻ ngang 2 cột có nút Mua riêng.
## Phải là Ưu đãi hôm nay. Rê chuột hoặc focus một món để xem chỉ số. Rules and prices come from
## equipment/shop.gd.

const S = preload("res://ui/player_ui.gd")
const UI = preload("res://ui/duel_ui.gd")
const Bag = preload("res://ui/equipment.gd")
const Catalog = preload("res://equipment/catalog.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Shop = preload("res://equipment/shop.gd")

signal close_requested
signal profile_changed(profile: Dictionary)
signal bag_requested(item_id: String)

const SECTIONS := [["featured", "Nổi bật"], ["apparel", "Trang phục"], ["weapon", "Vũ khí"], ["items", "Đạo cụ"]]
const CHIPS := {
	"featured": [["all", "Hot"], ["deal", "Ưu đãi"]],
	"apparel": [["all", "Tất cả"], ["hat", "Mũ"], ["hair", "Tóc"], ["glasses", "Kính"], ["shirt", "Áo"], ["outfit", "Set"]],
	"weapon": [["all", "Tất cả"]],
	"items": [["all", "Tất cả"], ["enhance", "Đá cường hóa"], ["attribute", "Đá thuộc tính"], ["charm", "Bùa"]],
}
## Fitting slots stand around the figure: left column, then right column. Only looks are tried
## on; weapons and items go straight to the cart.
const FIT_SLOTS := [["hat", "Mũ"], ["hair", "Tóc"], ["glasses", "Kính"], ["shirt", "Áo"], ["outfit", "Set"]]
const SLOT_NAMES := {"hat": "Mũ", "hair": "Tóc", "glasses": "Kính", "shirt": "Áo", "outfit": "Set trang phục", "weapon": "Vũ khí"}
const STAT_ROWS := [["attack", "Công"], ["defence", "Thủ"], ["agility", "Nhanh"], ["luck", "May"]]
const PAGE_SIZE := 8
const CARD := Vector2(204, 80)

# Concept palette: dark wood frame, orange tabs, cream paper, brown item cards.
const WOOD := Color("#4a2a14")
const WOOD_DARK := Color("#2c180a")
const WOOD_EDGE := Color("#d08a35")
const PAPER := Color("#f6e9cb")
const PAPER_EDGE := Color("#b98d55")
const PAPER_INK := Color("#4a2a12")
const PAPER_MUTED := Color("#7a5a36")
const SLOT := Color("#d7e2e2")
const SLOT_EDGE := Color("#7f969a")
const TAB := Color("#e8891d")
const TAB_ON := Color("#c4411b")
const CARD_FILL := Color("#5d361a")
const CARD_EDGE := Color("#8f5a2a")
const CREAM := Color("#ffefcf")
const MUTED := Color("#e0b981")
const ORANGE := Color("#ffb43c")
const ICON_PLATE := Color("#f1dfc5")
const SALE := Color("#d23b26")
const GOOD := Color("#9be37c")
const BAD := Color("#ff8a6a")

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
## Right column: today's Set first, then the deals.
var deal_rows: Array[Button] = []
var deal_buys: Array[Button] = []
var deal_ids := PackedStringArray()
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
var info_body: Label
var info_price: Label
var dialog: Control
var dialog_text: Label
var dialog_count: Label
var dialog_list: VBoxContainer
var dialog_summary: Panel
var dialog_ok: Button
var dialog_cancel: Button
## What the open dialog buys: the whole cart, or one card's Mua.
var _pending := {}
var _quoted := {}
var _tick := 0.0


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
	_build_chips()
	_refresh()
	section_tabs[section].grab_focus()


# --- Frame ----------------------------------------------------------------------------------------

func _build() -> void:
	panel = Panel.new()
	panel.size = size
	panel.add_theme_stylebox_override("panel", _box(WOOD, WOOD_DARK, 0, 0))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.draw.connect(_draw_backdrop)
	add_child(panel)
	_build_fitting()
	_build_center()
	_build_deals()
	_build_info()
	_build_dialog()


func _build_fitting() -> void:
	var room := _frame(Rect2(8, 8, 290, 524), "Phòng thử")
	var stage := _panel(room, Rect2(8, 40, 274, 178), PAPER, PAPER_EDGE, 8)
	preview = _panel(stage, Rect2(68, 5, 138, 168), Color("#fffaf0"), PAPER_EDGE, 8)
	preview.clip_contents = true
	preview.draw.connect(_draw_preview)
	for index in range(FIT_SLOTS.size()):
		var entry: Array = FIT_SLOTS[index]
		var at := Vector2(8, 5 + index * 57) if index < 3 else Vector2(214, 33 + (index - 3) * 57)
		var tile := _button(stage, Rect2(at, Vector2(52, 52)), "", 13, SLOT, PAPER_INK, SLOT_EDGE)
		tile.set("accessibility_name", entry[1])
		tile.draw.connect(_draw_fit_tile.bind(tile, entry[0], entry[1]))
		tile.pressed.connect(_press_fit_tile.bind(entry[0]))
		tile.mouse_entered.connect(_show_fit_info.bind(tile, entry[0]))
		tile.focus_entered.connect(_show_fit_info.bind(tile, entry[0]))
		tile.mouse_exited.connect(_hide_info)
		tile.focus_exited.connect(_hide_info)
		fit_tiles[entry[0]] = tile
	room.draw.connect(S.icon.bind(room, "shop", Vector2(21, 237), ORANGE))
	cart_title = _label(room, Rect2(36, 224, 150, 26), "", 15, ORANGE)
	cart_title.add_theme_font_override("font", S.SERIF)
	cart_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	clear_button = _button(room, Rect2(196, 224, 86, 24), "Bỏ hết", 13)
	clear_button.pressed.connect(_clear_cart)
	var list_box := _panel(room, Rect2(8, 252, 274, 164), Color("#ead5ab"), PAPER_EDGE, 8)
	var scroller := ScrollContainer.new()
	scroller.position = Vector2(4, 4)
	scroller.size = Vector2(268, 156)
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroller.follow_focus = true
	list_box.add_child(scroller)
	cart_list = VBoxContainer.new()
	cart_list.add_theme_constant_override("separation", 4)
	scroller.add_child(cart_list)
	cart_empty = _label(list_box, Rect2(16, 40, 242, 80), "Giỏ đang trống.\nBấm một món để thử hoặc thêm vào giỏ.", 13, PAPER_MUTED)
	cart_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cart_empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cart_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cart_empty.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	total_label = _label(room, Rect2(12, 420, 270, 20), "", 15, CREAM)
	total_label.add_theme_font_override("font", S.SERIF)
	issue_label = _label(room, Rect2(12, 440, 270, 16), "", 13, BAD)
	for index in range(Bag.WALLET.size()):
		var entry: Array = Bag.WALLET[index]
		var chip_box := _panel(room, Rect2(Vector2(8 + index * 92, 459), Vector2(88, 25)), PAPER, PAPER_EDGE, 6)
		chip_box.mouse_filter = Control.MOUSE_FILTER_STOP
		chip_box.tooltip_text = "Bạn có · %s · %s" % [entry[1], entry[2]]
		chip_box.draw.connect(S.coin.bind(chip_box, Vector2(14, 12.5), entry[0], 8.5))
		var value := _label(chip_box, Rect2(25, 0, 58, 25), "", 13, PAPER_INK)
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wallet_values[entry[0]] = value
	close_button = _button(room, Rect2(8, 490, 104, 28), "Về sảnh", 16)
	close_button.add_theme_font_override("font", S.SERIF)
	close_button.pressed.connect(close_requested.emit)
	buy_button = _button(room, Rect2(118, 490, 164, 28), "", 16, ORANGE)
	buy_button.add_theme_font_override("font", S.SERIF)
	buy_button.pressed.connect(_ask_buy)


func _build_center() -> void:
	center = _frame(Rect2(306, 8, 440, 524), "Cửa hàng")
	center.draw.connect(S.icon.bind(center, "shop", Vector2(117, 18), ORANGE))
	search = S.search_field(center, Rect2(196, 5, 236, 26), "Nhập tên vật phẩm")
	search.text_changed.connect(_set_query)
	var group := ButtonGroup.new()
	for index in range(SECTIONS.size()):
		var entry: Array = SECTIONS[index]
		var tab := _tab(center, Rect2(8 + index * 107, 38, 103, 32), entry[1], 15)
		tab.button_group = group
		tab.pressed.connect(_set_section.bind(entry[0]))
		section_tabs[entry[0]] = tab
	chip_row = Control.new()
	chip_row.position = Vector2(8, 76)
	chip_row.size = Vector2(424, 26)
	chip_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(chip_row)
	var grid := _panel(center, Rect2(8, 106, 424, 352), WOOD_DARK, CARD_EDGE, 8)
	for index in range(PAGE_SIZE):
		_add_card(grid, Vector2(6 + (index % 2) * 210, 6 + floori(index / 2.0) * 86))
	empty_label = _label(grid, Rect2(40, 130, 344, 70), "", 15, CREAM)
	empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	empty_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	empty_label.hide()
	first_page = _button(center, Rect2(104, 464, 34, 26), "«", 15)
	previous_page = _button(center, Rect2(142, 464, 34, 26), "‹", 15)
	page_label = _label(center, Rect2(180, 464, 80, 26), "", 14, CREAM)
	page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	next_page = _button(center, Rect2(264, 464, 34, 26), "›", 15)
	last_page = _button(center, Rect2(302, 464, 34, 26), "»", 15)
	first_page.set("accessibility_name", "Trang đầu")
	previous_page.set("accessibility_name", "Trang trước")
	next_page.set("accessibility_name", "Trang sau")
	last_page.set("accessibility_name", "Trang cuối")
	first_page.pressed.connect(_change_page.bind(-1000))
	previous_page.pressed.connect(_change_page.bind(-1))
	next_page.pressed.connect(_change_page.bind(1))
	last_page.pressed.connect(_change_page.bind(1000))
	status = _label(center, Rect2(10, 494, 270, 26), "", 13, CREAM)
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bag_link = _button(center, Rect2(290, 494, 142, 26), "Xem trong Túi", 13, ORANGE)
	bag_link.pressed.connect(func() -> void: bag_requested.emit(bag_link_item))
	bag_link.hide()


func _build_deals() -> void:
	var side := _frame(Rect2(754, 8, 198, 524), "Ưu đãi hôm nay")
	countdown = _label(side, Rect2(8, 36, 182, 22), "", 13, MUTED)
	countdown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for index in range(1 + Shop.DEAL_COUNT):
		var row := _card_button(side, Rect2(8, 62 + index * 114, 182, 106), PAPER, PAPER_EDGE)
		var slot := index
		row.draw.connect(_draw_deal.bind(row, slot))
		row.pressed.connect(func() -> void:
			if slot < deal_ids.size():
				_pick(deal_ids[slot]))
		_watch(row)
		var buy := _button(row, Rect2(110, 78, 64, 22), "Mua", 14, ORANGE)
		buy.pressed.connect(func() -> void:
			if slot < deal_ids.size():
				_ask_buy_one(deal_ids[slot]))
		deal_rows.append(row)
		deal_buys.append(buy)


func _build_info() -> void:
	info = _panel(panel, Rect2(0, 0, 232, 150), WOOD_DARK, WOOD_EDGE, 8)
	info.z_index = 10
	info_name = _label(info, Rect2(12, 8, 208, 24), "", 17, ORANGE)
	info_name.add_theme_font_override("font", S.SERIF)
	info_kind = _label(info, Rect2(12, 32, 208, 20), "", 13, MUTED)
	info_body = _label(info, Rect2(12, 54, 208, 66), "", 14, CREAM)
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
	var box := _panel(dialog, Rect2(210, 52, 540, 436), WOOD, WOOD_EDGE, 10)
	box.add_theme_stylebox_override("panel", _box(WOOD, WOOD_EDGE, 10, 3))
	box.draw.connect(func() -> void:
		box.draw_style_box(_box(Color("#7a4218"), WOOD_EDGE, 8, 0), Rect2(3, 3, box.size.x - 6, 36))
		box.draw_line(Vector2(3, 39), Vector2(box.size.x - 3, 39), WOOD_EDGE, 2.0))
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


func _build_chips() -> void:
	for node in chip_row.get_children():
		chip_row.remove_child(node)
		node.queue_free()
	chips.clear()
	for key in section_tabs:
		section_tabs[key].set_pressed_no_signal(key == section)
	var font := get_theme_default_font()
	var group := ButtonGroup.new()
	var x := 0.0
	for entry: Array in CHIPS[section]:
		var width := ceilf(font.get_string_size(entry[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x) + 22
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
			_ask_buy_one(card_ids[index]))
	cards.append(card)
	card_buys.append(buy)


func _watch(card: Button) -> void:
	card.mouse_entered.connect(_show_card_info.bind(card))
	card.focus_entered.connect(_show_card_info.bind(card))
	card.mouse_exited.connect(_hide_info)
	card.focus_exited.connect(_hide_info)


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
func _pick(id: String) -> void:
	if id.is_empty():
		return
	bag_link.hide()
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
	buy_button.grab_focus()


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
		status.text = "Đã mua %d món. %s" % [count, "Món mới nằm trong Túi." if not wearable.is_empty() else "Đá và bùa dùng ở Xưởng."]
	elif result == ERR_INVALID_DATA:
		day = Shop.day_index(Shop.now())
		status.text = "Giá vừa đổi theo ngày mới. Xem lại rồi mua lại."
	else:
		var issue := Shop.problem(profile, bought, day)
		status.text = "Giao dịch chưa được lưu." if issue.is_empty() else issue
	_pending.clear()
	_refresh()
	profile_changed.emit(profile)
	(bag_link if bag_link.visible else buy_button).grab_focus()


## Escape closes the dialog before the menu sees it and leaves the shop.
func _unhandled_key_input(event: InputEvent) -> void:
	if dialog.visible and event is InputEventKey and event.pressed and not event.echo \
			and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_close_dialog()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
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
	countdown.text = "Đổi sau %s" % _clock(Shop.seconds_to_rotation(Shop.now()))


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
	var today := Shop.featured(day)
	deal_ids = PackedStringArray([today.hero] if not today.hero.is_empty() else [])
	deal_ids.append_array(today.deals)
	for index in range(deal_rows.size()):
		_show_card(deal_rows[index], deal_buys[index], deal_ids[index] if index < deal_ids.size() else "")
	countdown.text = "Đổi sau %s" % _clock(Shop.seconds_to_rotation(Shop.now()))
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
		card.add_theme_stylebox_override("normal", _box(fill, edge, 8, 2 if chosen else 1))
		card.add_theme_stylebox_override("hover", _box(fill.lightened(0.08), ORANGE, 8, 2))
		card.add_theme_stylebox_override("pressed", _box(fill.lightened(0.08), ORANGE, 8, 2))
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
		return family if family in ["enhance", "charm"] else "attribute"
	return _slot(id)


func _refresh_cart() -> void:
	for row in cart_list.get_children():
		cart_list.remove_child(row)
		row.queue_free()
	var count := 0
	for id: String in cart:
		count += int(cart[id])
		cart_list.add_child(_cart_row(id))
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
		var minus := _button(row, Rect2(160, 4, 22, 22), "−", 15)
		minus.set("accessibility_name", "Bớt một %s" % _name(id))
		minus.pressed.connect(_change_count.bind(id, -1))
		var amount := _label(row, Rect2(182, 4, 28, 22), str(int(cart[id])), 14, PAPER_INK)
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		amount.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var plus := _button(row, Rect2(210, 4, 22, 22), "+", 15)
		plus.set("accessibility_name", "Thêm một %s" % _name(id))
		plus.disabled = int(cart[id]) >= Shop.MAX_STACK
		plus.pressed.connect(_change_count.bind(id, 1))
	else:
		var fixed := _label(row, Rect2(160, 4, 72, 22), "×1", 13, PAPER_MUTED)
		fixed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fixed.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var remove := _button(row, Rect2(236, 4, 18, 22), "×", 14, Color("#e9c9a3"))
	remove.set("accessibility_name", "Bỏ %s khỏi giỏ" % _name(id))
	remove.pressed.connect(_remove.bind(id))
	return row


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
	if stats.is_empty():
		return "Chỉ đổi ngoại hình"
	var lines := PackedStringArray()
	lines.append("Công +%d    Thủ +%d" % [int(stats.get("attack", 0)), int(stats.get("defence", 0))])
	lines.append("Nhanh +%d    May +%d" % [int(stats.get("agility", 0)), int(stats.get("luck", 0))])
	if int(stats.get("guard", 0)) > 0:
		lines.append("Hộ giáp %d" % int(stats.guard))
	return "\n".join(lines)


func _kind(id: String) -> String:
	if Shop.is_stack(id):
		var kind: String = {"enhance": "Đá cường hóa", "charm": "Bùa"}.get(Stones.item(id).family, "Đá thuộc tính")
		return kind + " · cộng dồn"
	var days := int(Shop.offer(id).get("days", 0))
	var kind: String = SLOT_NAMES.get(_slot(id), "Vật phẩm")
	if _slot(id) == "outfit" and _name(id).contains(" · "):
		kind += " " + _name(id).get_slice(" · ", 1).to_lower()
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

## Wood planks behind the three frames.
func _draw_backdrop() -> void:
	for y in range(0, 540, 22):
		panel.draw_line(Vector2(0, y), Vector2(960, y), Color("#3a200e"), 2.0)
	for index in range(12):
		var x := float((index * 173) % 960)
		var y := float(index * 45 % 540)
		panel.draw_line(Vector2(x, y + 4), Vector2(x + 60, y + 4), Color("#5a341a"), 1.0)


func _draw_preview() -> void:
	var middle := preview.size * 0.5
	S.stage(preview, middle + Vector2(0, 40), 54)
	rig.draw(preview, Vector2(middle.x, middle.y + 86), 1.0, 26.0, 3.1, {"hide_shadow": true})


func _draw_card(card: Button, index: int) -> void:
	if index >= card_ids.size():
		return
	var id := card_ids[index]
	var plate := Rect2(6, 6, 68, 68)
	card.draw_style_box(_box(ICON_PLATE, PAPER_EDGE, 6, 1), plate)
	_draw_art(card, id, plate.get_center(), plate.size - Vector2(10, 10))
	var font := ThemeDB.fallback_font
	card.draw_string(font, Vector2(82, 22), _card_name(id), HORIZONTAL_ALIGNMENT_LEFT, 116, 14, CREAM)
	_draw_subline(card, id, Vector2(82, 41), 116, MUTED)
	_draw_price(card, id, Vector2(82, 51))
	_draw_tags(card, id)


func _draw_deal(row: Button, index: int) -> void:
	if index >= deal_ids.size():
		return
	var id := deal_ids[index]
	var font := ThemeDB.fallback_font
	var title := "Set của ngày" if index == 0 and Catalog.item(id).get("slot_type") == "outfit" \
		else "Giảm %d%% · gốc %d" % [Shop.DISCOUNT_PERCENT, Shop.list_price(id)]
	row.draw_string(font, Vector2(8, 17), title, HORIZONTAL_ALIGNMENT_LEFT, row.size.x - 16, 12, SALE)
	var plate := Rect2(8, 24, 74, 74)
	row.draw_style_box(_box(ICON_PLATE, PAPER_EDGE, 6, 1), plate)
	_draw_art(row, id, plate.get_center(), plate.size - Vector2(10, 10))
	row.draw_multiline_string(font, Vector2(90, 40), _card_name(id), HORIZONTAL_ALIGNMENT_LEFT, 86, 13, 2, PAPER_INK)
	if Shop.owned(profile, id):
		row.draw_string(font, Vector2(92, 92), "Đã có", HORIZONTAL_ALIGNMENT_LEFT, 80, 13, Color("#2f7a45"))
	else:
		S.coin(row, Vector2(98, 68), Shop.currency(id), 6.5)
		row.draw_string(font, Vector2(108, 73), str(Shop.price(id, day)), HORIZONTAL_ALIGNMENT_LEFT, 66, 13, PAPER_INK)


## Second line: struck-out list price for deals, otherwise the item's kind.
func _draw_subline(card: Button, id: String, at: Vector2, width: float, color: Color) -> void:
	var font := ThemeDB.fallback_font
	if Shop.is_deal(id, day) and not Shop.owned(profile, id):
		var old := "Gốc %d" % Shop.list_price(id)
		var old_width := font.get_string_size(old, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		card.draw_string(font, at, old, HORIZONTAL_ALIGNMENT_LEFT, width, 12, color)
		card.draw_line(at + Vector2(-1, -4), at + Vector2(old_width + 1, -4), color, 1.2, true)
		return
	card.draw_string(font, at, _kind(id).get_slice(" · ", 0), HORIZONTAL_ALIGNMENT_LEFT, width, 12, color)


func _draw_price(card: Button, id: String, at: Vector2) -> void:
	var font := ThemeDB.fallback_font
	if Shop.owned(profile, id):
		card.draw_style_box(_box(Color("#2f6b3e"), Color("#2f6b3e"), 5, 0), Rect2(at, Vector2(58, 22)))
		card.draw_string(font, at + Vector2(8, 16), "Đã có", HORIZONTAL_ALIGNMENT_LEFT, 48, 13, CREAM)
		return
	var text := str(Shop.price(id, day))
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	card.draw_style_box(_box(WOOD_DARK, CARD_EDGE, 5, 1), Rect2(at, Vector2(width + 30, 22)))
	S.coin(card, at + Vector2(11, 11), Shop.currency(id), 7.0)
	card.draw_string(font, at + Vector2(22, 16), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ORANGE)


## A red Hot/-20% ribbon over the icon, like the concept, and a cart mark at the top right.
func _draw_tags(card: Button, id: String) -> void:
	var font := ThemeDB.fallback_font
	if Shop.is_deal(id, day) and not Shop.owned(profile, id):
		_draw_badge(card, "-%d%%" % Shop.DISCOUNT_PERCENT, SALE, Vector2(3, 3), font)
	elif section == "featured" and id == Shop.featured(day).hero:
		_draw_badge(card, "Hot", SALE, Vector2(3, 3), font)
	var mark := ""
	if Shop.is_stack(id) and cart.has(id):
		mark = "×%d" % int(cart[id])
	elif cart.has(id):
		mark = "Trong giỏ"
	elif trial.values().has(id):
		mark = "Đang thử"
	if not mark.is_empty():
		var width := font.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 10
		_draw_badge(card, mark, Color("#2f6b3e"), Vector2(4, card.size.y - 22), font)


func _draw_badge(card: Button, text: String, fill: Color, at: Vector2, font: Font) -> void:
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
	if Shop.is_stack(id):
		var stone := Stones.item(id)
		S.stone(canvas, center, minf(bounds.x, bounds.y) * 0.36, stone.color)
		if int(stone.tier) > 0:
			var font := ThemeDB.fallback_font
			canvas.draw_string(font, center + Vector2(-10, bounds.y * 0.5), "C%d" % stone.tier,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#6b4a22"))
		return
	var definition := Catalog.item(id)
	match definition.get("slot_type"):
		"outfit":
			var size := minf(bounds.x / 28.0, bounds.y / 32.0)
			ProfileArt.draw_front_body(canvas, Transform2D(0.0, Vector2.ONE * size, 0.0,
				center + Vector2(0, bounds.y * 0.46)), int(ProfileArt.SETS.get(id, 0)), Color.WHITE)
		"shirt":
			var kit := Catalog.clothing_parts(id)
			var authored := ProfileArt.kit_index(kit)
			if authored >= 0:
				var size := minf(bounds.x / 28.0, bounds.y / 32.0)
				ProfileArt.draw_front_body(canvas, Transform2D(0.0, Vector2.ONE * size, 0.0,
					center + Vector2(0, bounds.y * 0.46)), authored, Color.WHITE)
			else:
				_draw_icon(canvas, definition, center, bounds)
		_:
			_draw_icon(canvas, definition, center, bounds)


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
	if Shop.is_stack(id):
		return Stones.item(id).name
	var definition := Catalog.item(id)
	match definition.get("slot_type"):
		"shirt":
			return "Áo " + String(definition.name).trim_prefix("Áo ")
		"outfit":
			return "Set " + definition.name
	return definition.get("name", id)


## Shorter title for a 140 px card: the stone tier is on the art, the Set model in the hover card.
func _card_name(id: String) -> String:
	if Shop.is_stack(id):
		var stone := Stones.item(id)
		return stone.name if stone.family == "charm" else Stones.NAMES[Stones.FAMILIES.find(stone.family)]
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


## A wood frame with an orange-edged title plate across its top, like the concept's panels.
func _frame(bounds: Rect2, title: String) -> Panel:
	var frame := _panel(panel, bounds, WOOD, WOOD_EDGE, 10)
	frame.add_theme_stylebox_override("panel", _box(WOOD, WOOD_EDGE, 10, 3))
	frame.draw.connect(func() -> void:
		frame.draw_style_box(_box(Color("#7a4218"), WOOD_EDGE, 8, 0), Rect2(3, 3, frame.size.x - 6, 30))
		frame.draw_line(Vector2(3, 33), Vector2(frame.size.x - 3, 33), WOOD_EDGE, 2.0))
	var heading := _label(frame, Rect2(12, 2, 180, 32), title, 19, ORANGE)
	heading.add_theme_font_override("font", S.SERIF)
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_outline_color", WOOD_DARK)
	heading.add_theme_constant_override("outline_size", 4)
	return frame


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


## Rounded cream or orange button with dark brown text.
func _button(parent: Control, bounds: Rect2, title: String, points: int, fill := PAPER, ink := PAPER_INK, edge := PAPER_EDGE) -> Button:
	var button := S.button(parent, bounds, title, fill, ink, edge)
	button.add_theme_font_size_override("font_size", points)
	button.add_theme_stylebox_override("disabled", _box(fill.darkened(0.35), edge.darkened(0.3), 8, 1))
	button.add_theme_color_override("font_disabled_color", fill.darkened(0.6))
	button.add_theme_stylebox_override("focus", _box(Color.TRANSPARENT, Color("#fff2a8"), 8, 2))
	return button


## Orange tab that turns red when chosen, like the concept's section tabs.
func _tab(parent: Control, bounds: Rect2, title: String, points: int) -> Button:
	var tab := Button.new()
	tab.position = bounds.position
	tab.size = bounds.size
	tab.text = title
	tab.toggle_mode = true
	tab.add_theme_font_size_override("font_size", points)
	tab.add_theme_font_override("font", S.SERIF)
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		tab.add_theme_color_override(state, Color.WHITE)
	tab.add_theme_color_override("font_outline_color", Color("#5a2306"))
	tab.add_theme_constant_override("outline_size", 3)
	tab.add_theme_stylebox_override("normal", _box(TAB, Color("#ffd27a"), 7, 1))
	tab.add_theme_stylebox_override("hover", _box(TAB.lightened(0.12), Color("#ffe3a6"), 7, 1))
	for state in ["pressed", "hover_pressed"]:
		tab.add_theme_stylebox_override(state, _box(TAB_ON, Color("#ffd27a"), 7, 2))
	tab.add_theme_stylebox_override("focus", _box(Color.TRANSPARENT, Color("#fff2a8"), 7, 2))
	parent.add_child(tab)
	return tab
