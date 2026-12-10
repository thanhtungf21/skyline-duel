extends Control

const S = preload("res://ui/player_ui.gd")
const K = preload("res://ui/wood_kit.gd")
const UI = preload("res://ui/duel_ui.gd")
const Economy = preload("res://equipment/economy.gd")
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Stones = preload("res://equipment/forge_stones.gd")
## SD-15 D8 palette and buttons, shared with the bag.
const Bag = preload("res://ui/equipment.gd")
## Modes. 2 is Dung luyện and 4 is Ghép Kính Lam: both keep their code but have no tab (XR-N6 tab update);
## Ghép Kính Lam opens only from the bag or shop. 5 and 6 are placeholder tabs marked "Sắp có".
const MODE_MERGE := 2
## Di chuyển: two weapons swap enhancement level and Hợp thành.
const MODE_TRANSFER := 3
const MODE_GLASS := 4
const MODE_INLAY := 5
const MODE_GILD := 6
## Tabs in order: label and mode.
const TABS := [["Cường hóa", 0], ["Hợp thành", 1], ["Khảm nạm", MODE_INLAY], ["Dát vàng", MODE_GILD], ["Di chuyển", MODE_TRANSFER]]
const SOON_MODES := [MODE_INLAY, MODE_GILD]
## Khảm nạm holes on a weapon after Gunny (enhance level to open, kind). The Công hole waits for the effect gems.
const INLAY_HOLES := [[3, "Công", true], [6, "Thuộc tính", false], [9, "Thuộc tính", false], [12, "Thuộc tính", false]]
const GLASS := "glass_shard"
## Result word after gunny-online forge789: red with a white rim on a hit, pale grey with a dark rim on a miss.
const BANNER_FONT = preload("res://art/fonts/baloo_extrabold.tres")
const BANNER_HIT := Color("#d4161c")
const BANNER_MISS := Color("#eeeeee")
const BANNER_MISS_EDGE := Color("#3a3a3a")
const WARN := Color("#a3473a")
const ATTRS := ["attack", "defence", "agility", "luck"]
const ATTR_NAMES := ["Công", "Thủ", "Nhanh", "May"]

signal changed(profile: Dictionary)
## Mua đá on an empty stone bench: open the shop at this stone.
signal shop_requested(item_id: String)

var profile: Dictionary
var mode := Economy.StoneAction.ENHANCE
var stone_id := ""
var target_id := Economy.FORGE_ITEM
var initial_item := ""
var action_button: Button
var status: Label
var surface: Panel
var _result := ""
## Cường hóa tab after the Gunny PC Tiệm rèn: charm slots with buy buttons, stones in a cross around the item,
## chance split by source, hammer, and equipment and prop grids.
## Bench stones by slot; "" is an empty slot. Taking one out leaves a hole, the others do not shift.
var enhance_stones: Array[String] = []
var last_enhance_stone := ""
## Luck charm id used by the next attempt, "" for none; one attempt takes at most one luck charm.
var lucky := ""
## Luck charm the bench slot shows and buys: the one in use, else the last one picked.
var shown_luck: String = Stones.LUCKY
var protect := false
var continuous := false
var running := false
var item_cells: Array[Button] = []
var prop_cells: Array[Button] = []
var stone_slots: Array[Button] = []
var charm_buttons: Array[Button] = []
var buy_buttons: Array[Button] = []
var banner: Label
## Popup that says why continuous enhancement stopped; gone on the next rebuild.
var notice: Panel
## Weapons on the Di chuyển bench; "" for an empty slot.
var transfer_a := ""
var transfer_b := ""
var _repeat: Timer


func _ready() -> void:
	profile = Profile.load_profile()
	if initial_item == GLASS:
		mode = MODE_GLASS
	else:
		var stone := Stones.item(initial_item)
		if not stone.is_empty():
			if stone.family == "enhance":
				last_enhance_stone = initial_item
			else:
				stone_id = initial_item
				mode = Economy.StoneAction.COMPOSE
		elif Catalog.is_demo_visible(initial_item) and Economy.can_forge(Catalog.item(initial_item)):
			target_id = Catalog.weapon_base_id(initial_item)
	if Stones.count(profile, last_enhance_stone) == 0:
		for tier in range(1, Stones.MAX_TIER + 1):
			var id := Stones.key("enhance", tier)
			if Stones.count(profile, id) > 0:
				last_enhance_stone = id
				break
	if Stones.count(profile, last_enhance_stone) > 0:
		enhance_stones.append(last_enhance_stone)
	_repeat = Timer.new()
	_repeat.one_shot = true
	_repeat.wait_time = 0.7
	_repeat.timeout.connect(_continue_enhance)
	add_child(_repeat)
	_build()


func _build() -> void:
	notice = null
	if is_instance_valid(surface):
		remove_child(surface)
		surface.queue_free()
	# Sits on the page's parchment plate, so the surface itself has no fill.
	surface = S.panel(self, Rect2(0, 0, 896, 357), Color.TRANSPARENT, Color.TRANSPARENT)
	var group := ButtonGroup.new()
	for index in range(TABS.size()):
		var tab_mode: int = TABS[index][1]
		var button := K.toggle(surface, Rect2(12 + index * 175, 4, 169, 32), "" if tab_mode in SOON_MODES else TABS[index][0],
			"gold", "red", 15)
		button.button_group = group
		button.set_pressed_no_signal(mode == tab_mode)
		button.pressed.connect(_switch.bind(tab_mode))
		if tab_mode in SOON_MODES:
			button.tooltip_text = "Sắp có"
			_centered(button, Rect2(0, 4, 112, 24), TABS[index][0], 15, S.INK).mouse_filter = Control.MOUSE_FILTER_IGNORE
			var tag := S.panel(button, Rect2(112, 6, 52, 20), S.GOLD, S.EDGE, 6)
			tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_centered(tag, Rect2(0, 0, 52, 20), "Sắp có", 11, S.INK).mouse_filter = Control.MOUSE_FILTER_IGNORE
	if mode == MODE_GLASS:
		_build_glass()
	elif mode == Economy.StoneAction.ENHANCE:
		_build_enhance()
	elif mode == MODE_TRANSFER:
		_build_transfer()
	elif mode == MODE_INLAY:
		_build_inlay()
	elif mode == MODE_GILD:
		_build_gild()
	else:
		_build_stones()
	if mode in SOON_MODES:
		_soon_ribbon(TABS[2 if mode == MODE_INLAY else 3][0])
	else:
		status = S.label(surface, Rect2(17, 320, 860, 30), _result, 14, Bag.BAG_MUTED)


func _switch(index: int) -> void:
	running = false
	mode = index
	_result = ""
	_build()
	if mode in SOON_MODES:
		return
	if not action_button.disabled:
		action_button.grab_focus()
	elif mode == MODE_TRANSFER:
		_focus_transfer()
	elif mode == Economy.StoneAction.COMPOSE or mode == MODE_MERGE:
		_focus_stone()


## Hợp thành and Dung luyện on the Cường hóa bench: the bench on the left, the stock to pick from on the right.
func _build_stones() -> void:
	var merge := mode == Economy.StoneAction.MERGE
	var owned := PackedStringArray()
	for family: String in Stones.FAMILIES:
		if not merge and family == "enhance":
			continue
		for tier in range(1, Stones.MAX_TIER + 1):
			var id := Stones.key(family, tier)
			if Stones.count(profile, id) > 0:
				owned.append(id)
	if not owned.has(stone_id) and not owned.is_empty():
		stone_id = owned[0]
	var targets := _forgeable_ids()
	if not targets.has(target_id) and not targets.is_empty():
		target_id = targets[0]
	var left := K.field(surface, Rect2(12, 52, 490, 262))
	var right := K.field(surface, Rect2(514, 52, 370, 262))
	item_cells.clear()
	prop_cells.clear()
	charm_buttons.clear()
	buy_buttons.clear()
	_settle_luck()
	if owned.is_empty():
		_stone_empty(left, merge)
	elif merge:
		_bench_merge(left)
	elif targets.is_empty():
		_centered(left, Rect2(12, 110, 466, 24), "Chưa có trang bị rèn được", 16, S.INK)
		_stone_action(left, "Hợp thành", false)
	else:
		_bench_compose(left)
	if merge:
		_stone_stock(right, "Đá trong kho", "Chọn loại đá để dung luyện", owned, 4, 4)
	else:
		# One row of equipment while it fits, two when it does not; the stones take the rest.
		var shown := _shown_targets()
		var item_rows := 1 if shown.size() <= 7 else 2
		S.label(right, Rect2(12, 3, 110, 22), "① Trang bị", 14)
		if _target_kinds().size() < 2:
			_hint(right, 4, "Chọn món cần hợp thành")
		_target_tabs(right)
		for index in item_rows * 7:
			var bounds := Rect2(11 + index % 7 * 50, 26 + index / 7 * 50, 48, 48)
			if index >= shown.size():
				S.panel(right, bounds, S.PAPER, S.EDGE, 8)
				continue
			var id := shown[index]
			var cell := _slot(right, bounds, id == target_id, _choose_target.bind(id))
			cell.tooltip_text = _target_name(id)
			S.show_item(S.item_image(cell, Rect2(4, 4, 40, 40)), Catalog.item(id))
			item_cells.append(cell)
		# Luck charms sit after the stones once the bench can take them (XR-N1).
		var props := owned.duplicate()
		if not owned.is_empty() and not targets.is_empty():
			for charm_id: String in Stones.LUCKY_CHARMS:
				if Stones.count(profile, charm_id) > 0:
					props.append(charm_id)
		_stone_stock(right, "② Đá và bùa may", "Chọn đá, bấm bùa để dùng", props, 29 + item_rows * 50,
			4 - item_rows)
	banner = _make_banner(left, Rect2(30, 100, 300, 60))


func _hint(parent: Control, top: float, text: String) -> void:
	var node := S.label(parent, Rect2(122, top, 236, 20), text, 13, S.MUTED)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _centered(parent: Control, bounds: Rect2, text: String, size := 13, color := S.MUTED) -> Label:
	var node := S.label(parent, bounds, text, size, color)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return node


## Owned stones only, each with its stock; picking one puts it on the bench.
func _stone_stock(parent: Control, title: String, hint: String, ids: PackedStringArray, top: float, rows: int) -> void:
	S.label(parent, Rect2(12, top, 130, 22), title, 14)
	_hint(parent, top + 1, hint)
	for index in rows * 7:
		var bounds := Rect2(11 + index % 7 * 50, top + 23 + index / 7 * 50, 48, 48)
		if index >= ids.size():
			S.panel(parent, bounds, S.PAPER, S.EDGE, 8)
			continue
		var id := ids[index]
		var charm := Stones.CHARMS.has(id)
		var cell := _slot(parent, bounds, id == (lucky if charm else stone_id),
			_toggle_charm.bind(id) if charm else _choose_stone.bind(id))
		var color: Color = Stones.item(id).color
		var stock := Stones.count(profile, id)
		cell.tooltip_text = "%s: %s · còn %d" % [Stones.item(id).name, Stones.item(id).effect, stock] if charm \
			else "%s · còn %d" % [Stones.item(id).name, stock]
		cell.set_meta("stone_id", id)
		if charm:
			cell.button_mask |= MOUSE_BUTTON_MASK_RIGHT
		cell.draw.connect(func() -> void:
			S.material(cell, cell.size * 0.5 + Vector2(0, -1), 15, id, color)
			cell.draw_string(cell.get_theme_default_font(), Vector2(3, 44), str(stock), HORIZONTAL_ALIGNMENT_RIGHT, 42, 12, S.INK))
		prop_cells.append(cell)


## Bench stone slot: shows the stone, or a plus when empty; pressing it moves focus to the stock grid.
func _bench_stone(parent: Control, bounds: Rect2, id: String, filled: bool) -> Button:
	var cell := _slot(parent, bounds, filled, _focus_stone)
	cell.focus_mode = Control.FOCUS_NONE
	var color: Color = Stones.item(id).color
	cell.draw.connect(func() -> void:
		if filled:
			S.material(cell, cell.size * 0.5, cell.size.x * 0.29, id, color)
		else:
			cell.draw_string(cell.get_theme_default_font(), Vector2(0, cell.size.y * 0.5 + 9), "+",
				HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 24, S.MUTED))
	return cell


func _stone_row(parent: Control, top: float, title: String, value: String, strong := false) -> void:
	var row := S.panel(parent, Rect2(350, top, 128, 26), S.MINT if strong else S.PAPER, S.TEAL if strong else S.EDGE, 6)
	S.label(row, Rect2(8, 2, 70, 22), title, 13, S.INK if strong else S.MUTED)
	var node := S.label(row, Rect2(48, 1, 74, 24), value, 15, S.PINE if strong else S.INK)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _stone_action(parent: Control, text: String, enabled: bool) -> void:
	action_button = K.button(parent, Rect2(350, 206, 128, 48), text, "gold", 14)
	action_button.add_theme_font_size_override("font_size", 18)
	action_button.disabled = not enabled
	action_button.pressed.connect(_use_stone)


func _stone_note(parent: Control, bounds: Rect2, issue: String, size: int) -> void:
	var note := S.label(parent, bounds, issue, size, WARN)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.tooltip_text = issue
	note.mouse_filter = Control.MOUSE_FILTER_PASS


## No stone to work with: where stones come from and a way to the shop.
func _stone_empty(parent: Control, merge: bool) -> void:
	_centered(parent, Rect2(12, 92, 466, 24), "Chưa có đá để dung luyện" if merge else "Chưa có đá thuộc tính", 16, S.INK)
	_centered(parent, Rect2(12, 118, 466, 22), "Nhận đá cấp 1 từ thưởng trận 1v1, hoặc mua ở Cửa hàng.")
	action_button = K.button(parent, Rect2(165, 156, 160, 42), "Mua đá", "gold", 14)
	action_button.pressed.connect(func() -> void:
		shop_requested.emit(Stones.key("enhance" if merge else "attack", 1)))


## Luck charm the next Hợp thành attempt spends: none when the stone already has 100%.
func _compose_luck() -> String:
	return lucky if Stones.compose_chance(int(Stones.item(stone_id).get("tier", 0))) < 100.0 else ""


## Luck charm with its buy button, item plus one stone, the four ranks it already has,
## and the step, fee and chance split by source of this attempt.
func _bench_compose(left: Control) -> void:
	var stone := Stones.item(stone_id)
	var ranks: Dictionary = Profile.item_record(profile, target_id).get("composition", {})
	var attr := ATTRS.find(stone.family)
	var now := int(ranks.get(stone.family, 0))
	var price := Economy.charm_price(shown_luck)
	charm_buttons.append(_charm_slot(left, Rect2(16, 44, 80, 84), shown_luck, lucky == shown_luck))
	var buy := K.button(left, Rect2(16, 134, 80, 26), "Mua · %d" % price, "gold", 14)
	buy.add_theme_font_size_override("font_size", 13)
	var buy_problem := Economy.charm_problem(profile, shown_luck)
	buy.disabled = not buy_problem.is_empty()
	buy.tooltip_text = "Mua 1 %s · %d Vàng" % [Stones.CHARMS[shown_luck].name, price] if buy_problem.is_empty() \
		else buy_problem
	buy.pressed.connect(_buy_charm.bind(shown_luck, 0))
	buy_buttons.append(buy)
	_centered(left, Rect2(104, 14, 236, 24), _target_name(target_id), 16, S.INK)
	var item_slot := _slot(left, Rect2(108, 52, 100, 100), true, _focus_items)
	item_slot.focus_mode = Control.FOCUS_NONE
	item_slot.tooltip_text = "%s · đổi món ở lưới Trang bị" % _target_name(target_id)
	S.show_item(S.item_image(item_slot, Rect2(10, 10, 80, 80)), Catalog.item(target_id))
	_centered(left, Rect2(208, 86, 36, 30), "+", 26)
	_bench_stone(left, Rect2(244, 58, 88, 88), stone_id, true).tooltip_text = \
		"%s · đổi đá ở lưới bên phải" % stone.name
	_centered(left, Rect2(224, 152, 128, 20), "%s · cấp %d" % [ATTR_NAMES[attr], stone.tier])
	_centered(left, Rect2(30, 186, 300, 20), "Hợp thành đang có")
	for index in 4:
		var on := index == attr
		var chip := S.panel(left, Rect2(30 + index * 76, 210, 72, 34), S.MINT if on else S.PAPER, S.TEAL if on else S.EDGE, 6)
		_centered(chip, Rect2(0, 6, 72, 22), "%s +%d" % [ATTR_NAMES[index], int(ranks.get(ATTRS[index], 0)) * 2],
			13, S.INK if on else S.MUTED)
	var badge := S.panel(left, Rect2(350, 8, 128, 48), S.PAPER)
	_centered(badge, Rect2(0, 2, 128, 16), ATTR_NAMES[attr])
	# A stone at or below the current rank cannot replace it, so fee and chance do not apply.
	var low: bool = stone.tier <= now
	var step := S.heading(badge, Rect2(0, 17, 128, 28),
		"+%d đang có" % (now * Stones.COMPOSE_PER_TIER) if low else "+%d  →  +%d" % [now * Stones.COMPOSE_PER_TIER, stone.tier * Stones.COMPOSE_PER_TIER], 19)
	step.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var luck := _compose_luck()
	var base := Stones.compose_chance(stone.tier)
	var total := Stones.compose_chance(stone.tier, luck)
	_stone_row(left, 60, "Phí", "—" if low else "%d Vàng" % Economy.stone_fee(mode, stone.tier))
	_stone_row(left, 87, "Tỷ lệ gốc", "—" if low else "%s%%" % _percent(base))
	_stone_row(left, 114, "Bùa may", "—" if low or luck.is_empty() else "+%s%%" % _percent(total - base))
	_stone_row(left, 141, "Tổng", "—" if low else "%s%%" % _percent(total), true)
	var issue := Economy.stone_problem(profile, mode, target_id, stone_id, luck)
	if not issue.is_empty():
		_stone_note(left, Rect2(350, 166, 128, 40), issue, 12)
	elif not lucky.is_empty() and luck.is_empty():
		S.label(left, Rect2(350, 169, 128, 18), "Đá đã 100%", 12)
		S.label(left, Rect2(350, 186, 128, 18), "Không tốn bùa", 12)
	elif total < 100.0:
		S.label(left, Rect2(350, 169, 128, 18), "Trượt: giữ +%d" % (now * Stones.COMPOSE_PER_TIER), 12)
		S.label(left, Rect2(350, 186, 128, 18), "Mất đá, bùa và phí" if not luck.is_empty() else "Mất đá và phí", 12, WARN)
	_stone_action(left, "Hợp thành", issue.is_empty())


## Four stones of one kind and tier above the one they become, with need, fee and chance.
func _bench_merge(left: Control) -> void:
	var stone := Stones.item(stone_id)
	var have := Stones.count(profile, stone_id)
	var top: bool = stone.tier >= Stones.MAX_TIER
	var next_id := Stones.key(stone.family, mini(stone.tier + 1, Stones.MAX_TIER))
	_centered(left, Rect2(30, 8, 300, 22), "%s  ·  có %d" % [stone.name, have], 15, S.INK)
	for index in Stones.MERGE_COUNT:
		_bench_stone(left, Rect2(36 + index * 74, 36, 66, 66), stone_id, index < have and not top)
	_centered(left, Rect2(30, 108, 300, 30), "↓", 26, S.TEAL)
	_bench_stone(left, Rect2(131, 142, 98, 90), next_id, not top)
	_centered(left, Rect2(30, 234, 300, 20), "Đã ở cấp cao nhất" if top else Stones.item(next_id).name)
	var badge := S.panel(left, Rect2(350, 8, 128, 32), S.PAPER)
	var step := S.heading(badge, Rect2(0, 1, 128, 30),
		"Cấp 5 · tối đa" if top else "Cấp %d  →  %d" % [stone.tier, stone.tier + 1], 18)
	step.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stone_row(left, 48, "Cần", "%d viên" % Stones.MERGE_COUNT)
	_stone_row(left, 76, "Phí", "—" if top else "%d Vàng" % Economy.stone_fee(mode, stone.tier))
	var chance := Stones.merge_chance(stone.family, stone.tier)
	_stone_row(left, 104, "Tỷ lệ", "—" if top else "%s%%" % _percent(chance), true)
	var issue := Economy.stone_problem(profile, mode, target_id, stone_id)
	if not issue.is_empty():
		_stone_note(left, Rect2(350, 140, 128, 56), issue, 13)
	elif chance < 100.0:
		S.label(left, Rect2(350, 140, 128, 18), "Trượt: mất", 12)
		S.label(left, Rect2(350, 157, 128, 18), "%d đá và phí" % Stones.MERGE_COUNT, 12, WARN)
	_stone_action(left, "Dung luyện", issue.is_empty())


func _choose_stone(id: String) -> void:
	stone_id = id
	_result = ""
	_build()
	_focus_stone()


func _focus_stone() -> void:
	for cell in prop_cells:
		if cell.get_meta("stone_id") == stone_id:
			cell.grab_focus()
			return


## Equipment kinds the "① Trang bị" grid filters by; a tab shows only when the profile owns one.
const TARGET_KINDS := [["hat", "Nón"], ["shirt", "Áo"], ["glasses", "Kính"], ["ring", "Nhẫn"],
	["bracelet", "Vòng"], ["weapon", "Vũ khí"]]
## Slot the equipment grid shows; follows the item on the bench until a tab is pressed.
var target_filter := ""


func _target_slot(id: String) -> String:
	return String(Catalog.item(id).get("slot_type", ""))


## Items the equipment grid lists: Cường hóa takes hats, shirts and weapons only, Hợp thành also glasses and the like.
func _grid_ids() -> PackedStringArray:
	if mode != Economy.StoneAction.ENHANCE:
		return _forgeable_ids()
	return PackedStringArray(Array(_forgeable_ids()).filter(func(id: String) -> bool:
		return Economy.can_enhance(Catalog.item(id))))


func _target_kinds() -> Array:
	var owned := {}
	for id in _grid_ids():
		owned[_target_slot(id)] = true
	return TARGET_KINDS.filter(func(kind: Array) -> bool: return owned.has(kind[0]))


## Forgeable items of the slot the grid shows, so each tab fits the 14 cells.
func _shown_targets() -> PackedStringArray:
	var kinds := _target_kinds()
	var slots := kinds.map(func(kind: Array) -> String: return kind[0])
	var own := _target_slot(target_id)
	if slots.has(own):
		target_filter = own
	elif not slots.has(target_filter):
		target_filter = slots[0] if not slots.is_empty() else ""
	var ids := PackedStringArray()
	for id in _grid_ids():
		if _target_slot(id) == target_filter:
			ids.append(id)
	return ids


## Tabs on the title row of the equipment grid, where the hint used to sit.
func _target_tabs(parent: Control) -> void:
	var kinds := _target_kinds()
	if kinds.size() < 2:
		return
	var width := 236.0 / kinds.size()
	for index in kinds.size():
		var kind: Array = kinds[index]
		var on: bool = kind[0] == target_filter
		var tab := S.button(parent, Rect2(122 + index * width, 3, width - 3, 22), kind[1], S.MINT if on else S.PAPER,
			S.INK, S.TEAL if on else S.EDGE)
		tab.add_theme_font_size_override("font_size", 12)
		tab.disabled = running
		tab.pressed.connect(_choose_filter.bind(kind[0]))


func _choose_filter(slot: String) -> void:
	if slot == _target_slot(target_id):
		return
	target_filter = slot
	for id in _grid_ids():
		if _target_slot(id) == slot:
			target_id = id
			break
	_result = ""
	_build()


func _forgeable_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for record in profile.items:
		if record is Dictionary and Profile.is_active(record) and Catalog.is_demo_visible(record.item_id) \
				and Economy.can_forge(Catalog.item(record.item_id)):
			var id := Catalog.weapon_base_id(record.item_id)
			if not ids.has(id):
				ids.append(id)
	return ids


func _target_name(id: String) -> String:
	return "Súng chuẩn" if id == "weapon_standard" else str(Catalog.item(id).get("name", ""))


func _enhance_request() -> Dictionary:
	var stacks := {}
	for id in enhance_stones:
		if id.is_empty():
			continue
		stacks[id] = int(stacks.get(id, 0)) + 1
	return {"stones": stacks, "lucky": lucky, "protect": protect}


func _build_enhance() -> void:
	var targets := _grid_ids()
	if not targets.has(target_id) and not targets.is_empty():
		target_id = targets[0]
	var stones := PackedStringArray()
	for tier in range(1, Stones.MAX_TIER + 1):
		var id := Stones.key("enhance", tier)
		if Stones.count(profile, id) > 0:
			stones.append(id)
	if not stones.has(last_enhance_stone):
		last_enhance_stone = stones[0] if not stones.is_empty() else ""
	_settle_luck()
	protect = protect and Stones.count(profile, Stones.PROTECT) > 0
	var request := _enhance_request()
	var preview := Economy.enhance_preview(profile, target_id, request)
	var base: float = Economy.enhance_preview(profile, target_id, {"stones": request.stones}).chance

	# Forge bench: charms on the left with their buy buttons, stones in a cross around the item.
	var left := K.field(surface, Rect2(12, 52, 490, 262))
	charm_buttons.clear()
	buy_buttons.clear()
	for row in 2:
		var charm_id: String = [shown_luck, Stones.PROTECT][row]
		var price := Economy.charm_price(charm_id)
		var buy := K.button(left, Rect2(22, 10 if row == 0 else 226, 92, 26), "Mua · %d" % price, "gold", 14)
		buy.add_theme_font_size_override("font_size", 13)
		var problem := Economy.charm_problem(profile, charm_id)
		buy.disabled = running or not problem.is_empty()
		buy.tooltip_text = "Mua 1 %s · %d Vàng" % [Stones.CHARMS[charm_id].name, price] if problem.is_empty() else problem
		buy.pressed.connect(_buy_charm.bind(charm_id, row))
		buy_buttons.append(buy)
		charm_buttons.append(_charm_slot(left, Rect2(30, 42 if row == 0 else 136, 76, 82), charm_id,
			lucky == charm_id if row == 0 else protect))

	var item_slot := _slot(left, Rect2(170, 84, 88, 88), true, _focus_items)
	item_slot.tooltip_text = "%s · đổi món ở lưới Trang bị" % _target_name(target_id)
	S.show_item(S.item_image(item_slot, Rect2(8, 8, 72, 72)), Catalog.item(target_id))
	var forged := int(preview.level)
	if forged > 0:
		item_slot.draw.connect(func() -> void:
			item_slot.draw_string(item_slot.get_theme_default_font(), Vector2(4, 82), "+%d" % forged,
				HORIZONTAL_ALIGNMENT_RIGHT, 80, 15, S.TEAL))
	stone_slots.clear()
	for index in Stones.MAX_ENHANCE_STONES:
		var bounds: Rect2 = [Rect2(180, 8, 68, 68), Rect2(268, 94, 68, 68), Rect2(180, 180, 68, 68)][index]
		var filled := index < enhance_stones.size() and not enhance_stones[index].is_empty()
		var addable := not filled and _can_add_enhance_stone(last_enhance_stone)
		var cell := _slot(left, bounds, filled, _set_stone_slot.bind(index))
		cell.disabled = running or not (filled or addable)
		var shown := enhance_stones[index] if filled else last_enhance_stone
		var stone := Stones.item(shown)
		if filled:
			cell.button_mask |= MOUSE_BUTTON_MASK_RIGHT
			cell.tooltip_text = "%s · chuột phải để bỏ" % stone.name
		elif addable:
			cell.tooltip_text = "Thêm 1 %s" % stone.name
		cell.draw.connect(func() -> void:
			if filled:
				S.material(cell, cell.size * 0.5 + Vector2(0, 2), 20, shown, stone.color)
			elif addable:
				cell.draw_string(cell.get_theme_default_font(), Vector2(0, 44), "+",
					HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 26, S.MUTED))
		stone_slots.append(cell)

	# Readout column: level step, chance split by source, miss result, continuous, hammer.
	var badge := S.panel(left, Rect2(350, 8, 128, 32), S.PAPER)
	var capped: bool = preview.level >= preview.cap
	var levels := S.heading(badge, Rect2(0, 1, 128, 30),
		"+%d · tối đa" % preview.level if capped else "+%d  →  +%d" % [preview.level, preview.next], 19)
	levels.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var rows := [["Tỷ lệ gốc", base], ["Bùa may", float(preview.chance) - base], ["Tổng", float(preview.chance)]]
	for index in rows.size():
		var total: bool = index == rows.size() - 1
		var row := S.panel(left, Rect2(350, 48 + index * 28, 128, 26), S.MINT if total else S.PAPER,
			S.TEAL if total else S.EDGE, 6)
		S.label(row, Rect2(8, 2, 64, 22), rows[index][0], 13, S.INK if total else S.MUTED)
		var value := S.label(row, Rect2(64, 1, 58, 24), ("+" if index == 1 else "") + "%s%%" % _percent(rows[index][1]),
			16 if total else 14, S.PINE if total else S.INK)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var miss: int = preview.miss
	var level: int = preview.level
	var miss_text := "Trượt: tụt về +%d" % miss if miss < level else "Trượt: giữ +%d" % level
	S.label(left, Rect2(350, 132, 128, 20), "" if capped else miss_text,
		13, WARN if miss < level else S.MUTED)
	var issue := Economy.enhance_problem(profile, target_id, _enhance_request())
	var issue_label := S.label(left, Rect2(350, 152, 128, 20), issue, 13, S.MUTED)
	issue_label.tooltip_text = issue
	issue_label.mouse_filter = Control.MOUSE_FILTER_PASS
	charm_buttons.append(_toggle(left, Rect2(350, 174, 128, 28), "Liên tục", continuous, true,
		func(on: bool) -> void: continuous = on))
	action_button = K.button(left, Rect2(350, 206, 128, 48), "Dừng" if running else "Cường hóa", "gold", 14)
	action_button.add_theme_font_size_override("font_size", 19)
	action_button.disabled = not running and not issue.is_empty()
	action_button.pressed.connect(_press_enhance)

	# Stock: equipment on top, enhancement stones and charms below, like the two Gunny bag grids.
	var right := K.field(surface, Rect2(514, 52, 370, 262))
	S.label(right, Rect2(12, 3, 110, 22), "① Trang bị", 14)
	if _target_kinds().size() < 2:
		var item_hint := S.label(right, Rect2(122, 4, 236, 20), "Chọn món cần cường hóa", 13, S.MUTED)
		item_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_target_tabs(right)
	var shown := _shown_targets()
	item_cells.clear()
	for index in 14:
		var bounds := Rect2(11 + index % 7 * 50, 26 + index / 7 * 50, 48, 48)
		if index >= shown.size():
			S.panel(right, bounds, S.PAPER, S.EDGE, 8)
			continue
		var id := shown[index]
		var cell := _slot(right, bounds, id == target_id, _choose_target.bind(id))
		cell.disabled = running
		cell.tooltip_text = _target_name(id)
		S.show_item(S.item_image(cell, Rect2(4, 4, 40, 40)), Catalog.item(id))
		var level_mark := Stones.enhance_level(Profile.item_record(profile, id), Economy.enhancement_cap(Catalog.item(id)))
		if level_mark > 0:
			cell.draw.connect(func() -> void:
				cell.draw_string(cell.get_theme_default_font(), Vector2(3, 44), "+%d" % level_mark,
					HORIZONTAL_ALIGNMENT_RIGHT, 42, 13, S.TEAL))
		item_cells.append(cell)
	if targets.is_empty():
		S.label(right, Rect2(12, 64, 346, 22), "Chưa có trang bị rèn được", 14, S.MUTED) \
			.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	S.label(right, Rect2(12, 129, 110, 22), "② Đạo cụ", 14)
	var prop_hint := S.label(right, Rect2(122, 130, 236, 20), "Chuột phải để thêm đá, bùa", 13, S.MUTED)
	prop_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var props := stones.duplicate()
	for charm_id: String in Stones.CHARMS:
		if Stones.count(profile, charm_id) > 0:
			props.append(charm_id)
	prop_cells.clear()
	for index in 14:
		var bounds := Rect2(11 + index % 7 * 50, 152 + index / 7 * 50, 48, 48)
		if index >= props.size():
			S.panel(right, bounds, S.PAPER, S.EDGE, 8)
			continue
		var id := props[index]
		var definition := Stones.item(id)
		var is_stone: bool = definition.family == "enhance"
		var chosen: bool = id in enhance_stones or id == lucky or (id == Stones.PROTECT and protect)
		var cell := _slot(right, bounds, chosen, _choose_prop.bind(id))
		cell.disabled = running
		cell.set_meta("prop_id", id)
		cell.button_mask |= MOUSE_BUTTON_MASK_RIGHT
		if is_stone:
			cell.tooltip_text = "%s · chuột phải để thêm" % definition.name
		else:
			cell.tooltip_text = "%s: %s" % [definition.name, definition.effect]
		var color: Color = definition.color
		var stock := Stones.count(profile, id)
		cell.draw.connect(func() -> void:
			S.material(cell, cell.size * 0.5 + Vector2(0, -1), 15, id, color)
			var typeface := cell.get_theme_default_font()
			cell.draw_string(typeface, Vector2(3, 44), str(stock), HORIZONTAL_ALIGNMENT_RIGHT, 42, 12, S.INK))
		prop_cells.append(cell)
	if props.is_empty():
		S.label(right, Rect2(12, 190, 346, 22), "Chưa có đá cường hóa", 14, S.MUTED) \
			.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	banner = _make_banner(left, Rect2(40, 98, 300, 60))


## Result word over the bench, hidden until an attempt ends.
func _make_banner(parent: Control, bounds: Rect2) -> Label:
	var node := S.label(parent, bounds, "", 34, S.INK)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_override("font", BANNER_FONT)
	node.add_theme_constant_override("outline_size", 8)
	node.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	node.add_theme_constant_override("shadow_offset_x", 2)
	node.add_theme_constant_override("shadow_offset_y", 3)
	node.add_theme_constant_override("shadow_outline_size", 8)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.visible = false
	return node


## Drop a luck charm that ran out, and show the one in use, else one still owned.
func _settle_luck() -> void:
	if Stones.count(profile, lucky) == 0:
		lucky = ""
	if not lucky.is_empty():
		shown_luck = lucky
	elif Stones.count(profile, shown_luck) == 0:
		for charm_id: String in Stones.LUCKY_CHARMS:
			if Stones.count(profile, charm_id) > 0:
				shown_luck = charm_id
				break


## Charm slot on the bench, filled like a stone slot: empty until a charm is added, and a charm in the
## slot is used by every attempt. Pressing the slot adds or removes it.
func _charm_slot(parent: Control, bounds: Rect2, charm_id: String, on: bool) -> Button:
	var stock := Stones.count(profile, charm_id)
	var charm: Dictionary = Stones.CHARMS[charm_id]
	var cell := _slot(parent, bounds, on, _toggle_charm.bind(charm_id))
	cell.disabled = running or stock == 0
	if on:
		cell.button_mask |= MOUSE_BUTTON_MASK_RIGHT
		cell.tooltip_text = "%s: %s · còn %d · bấm để bỏ" % [charm.name, charm.effect, stock]
	elif stock > 0:
		cell.tooltip_text = "Thêm 1 %s: %s · còn %d" % [charm.name, charm.effect, stock]
	else:
		cell.tooltip_text = "Chưa có %s" % charm.name
	if charm_id in Stones.LUCKY_CHARMS:
		cell.tooltip_text += "\nMỗi lượt một bùa may; đổi loại ở lưới bên phải"
	var caption: String = charm.caption if on else ("Bùa may" if charm_id in Stones.LUCKY_CHARMS else charm.caption)
	cell.draw.connect(func() -> void:
		var typeface := cell.get_theme_default_font()
		cell.draw_string(typeface, Vector2(0, 17), caption, HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 13,
			S.INK if on else S.MUTED)
		if on:
			S.material(cell, Vector2(cell.size.x * 0.5, 46), 18, charm_id, charm.color)
			cell.draw_string(typeface, Vector2(4, cell.size.y - 6), str(stock), HORIZONTAL_ALIGNMENT_RIGHT,
				cell.size.x - 8, 13, S.INK)
		elif stock > 0:
			cell.draw_string(typeface, Vector2(0, 56), "+", HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 26, S.MUTED))
	return cell


func _slot(parent: Control, bounds: Rect2, selected: bool, action: Callable) -> Button:
	var cell := S.button(parent, bounds, "", S.PAPER, S.INK, S.TEAL if selected else S.EDGE)
	if selected:
		for state in ["normal", "hover", "pressed", "disabled"]:
			var style := UI.panel_style(S.MINT.lightened(0.2) if state == "hover" else S.MINT, S.TEAL, 8)
			style.set_border_width_all(2)
			cell.add_theme_stylebox_override(state, style)
	cell.pressed.connect(action)
	return cell


func _toggle(parent: Control, bounds: Rect2, text: String, on: bool, enabled: bool, apply: Callable) -> Button:
	var node := S.button(parent, bounds, ("☑  " if on else "☐  ") + text)
	node.alignment = HORIZONTAL_ALIGNMENT_LEFT
	node.toggle_mode = true
	node.set_pressed_no_signal(on)
	node.disabled = not enabled or running
	for state in ["pressed", "hover_pressed"]:
		node.add_theme_stylebox_override(state, UI.panel_style(S.MINT, S.TEAL, 8))
	var index := charm_buttons.size()
	node.toggled.connect(func(value: bool) -> void:
		apply.call(value)
		_build()
		charm_buttons[index].grab_focus())
	return node


func _focus_items() -> void:
	if not item_cells.is_empty():
		item_cells[maxi(0, _shown_targets().find(target_id))].grab_focus()


func _choose_target(id: String) -> void:
	target_id = id
	_result = ""
	_build()
	(action_button if not action_button.disabled else item_cells[maxi(0, _shown_targets().find(id))]).grab_focus()


func _can_add_enhance_stone(id: String) -> bool:
	var used := enhance_stones.size() - enhance_stones.count("")
	return not running and not id.is_empty() and used < Stones.MAX_ENHANCE_STONES \
		and Stones.count(profile, id) > enhance_stones.count(id)


## Put a stone in the first empty slot (a hole left by a removal, else the next one).
func _put_stone(id: String) -> void:
	var hole := enhance_stones.find("")
	if hole >= 0:
		enhance_stones[hole] = id
	else:
		enhance_stones.append(id)


## Empty one slot without moving the others; only trailing empties are dropped.
func _take_stone(index: int) -> void:
	enhance_stones[index] = ""
	while not enhance_stones.is_empty() and enhance_stones.back().is_empty():
		enhance_stones.pop_back()


func _choose_prop(id: String) -> void:
	if Stones.CHARMS.has(id):
		_toggle_charm(id)
		return
	if not _can_add_enhance_stone(id):
		return
	last_enhance_stone = id
	_put_stone(id)
	_result = ""
	_build()
	for cell in prop_cells:
		if cell.get_meta("prop_id") == id:
			cell.grab_focus()
			break


func _set_stone_slot(index: int) -> void:
	if index < enhance_stones.size() and not enhance_stones[index].is_empty():
		_take_stone(index)
	elif _can_add_enhance_stone(last_enhance_stone):
		# Fill exactly the slot pressed, even when an earlier one is empty.
		if index < enhance_stones.size():
			enhance_stones[index] = last_enhance_stone
		else:
			while enhance_stones.size() < index:
				enhance_stones.append("")
			enhance_stones.append(last_enhance_stone)
	_result = ""
	_build()
	(stone_slots[index] if not stone_slots[index].disabled else action_button).grab_focus()


## A luck charm replaces the one in use, or clears it when picked again; protection toggles.
func _toggle_charm(charm_id: String) -> void:
	var luck: bool = charm_id in Stones.LUCKY_CHARMS
	if luck:
		lucky = "" if lucky == charm_id else charm_id
		shown_luck = charm_id
	else:
		protect = not protect
	_result = ""
	_build()
	charm_buttons[0 if luck else 1].grab_focus()


func _buy_charm(charm_id: String, row: int) -> void:
	var charm_name: String = Stones.CHARMS[charm_id].name
	if Economy.buy_charm(charm_id) == OK:
		profile = Profile.load_profile()
		_result = "Đã mua 1 %s, còn %d Vàng." % [charm_name, Economy.balance(profile, "gold")]
		changed.emit(profile)
	else:
		profile = Profile.load_profile()
		_result = Economy.charm_problem(profile, charm_id)
		if _result.is_empty():
			_result = "Chưa lưu được giao dịch."
	_build()
	(buy_buttons[row] if not buy_buttons[row].disabled else charm_buttons[row]).grab_focus()


func _press_enhance() -> void:
	if running:
		running = false
		_repeat.stop()
		_result = "Đã dừng rèn liên tục."
		_build()
		action_button.grab_focus()
		return
	running = continuous
	_enhance_once()


func _continue_enhance() -> void:
	if running and mode == Economy.StoneAction.ENHANCE:
		_enhance_once()


func _enhance_once() -> void:
	var before := Economy.enhance_preview(profile, target_id, _enhance_request())
	var receipt := Profile.new_id()
	var result := Economy.enhance(target_id, _enhance_request(), receipt)
	profile = Profile.load_profile()
	var entry := Economy.stone_receipt(profile, receipt)
	var success: bool = entry.get("success", false)
	if result != OK:
		running = false
		_result = Economy.enhance_problem(profile, target_id, _enhance_request())
		if _result.is_empty():
			_result = "Chưa lưu được giao dịch."
	else:
		var level := int(entry.get("level", before.level))
		if success:
			_result = "Thành công! %s đạt +%d." % [_target_name(target_id), level]
		elif level < before.level:
			_result = "Thất bại. Trang bị tụt về +%d." % level
		else:
			_result = "Thất bại. Trang bị giữ +%d." % level
	changed.emit(profile)
	var stop_reason := ""
	if running and not Economy.enhance_problem(profile, target_id, _enhance_request()).is_empty():
		running = false
		# Read before the bench drops what ran out.
		stop_reason = _shortage()
		_result += " Đã dừng rèn liên tục."
	elif running and success:
		# A hit ends the run: the player decides whether to push on from the new level.
		running = false
		_result += " Đã dừng rèn liên tục."
	# Reuse the same recipe while affordable. Once stopped, keep only stones still in stock.
	var available: Dictionary = profile.stones.duplicate()
	for index in range(enhance_stones.size() - 1, -1, -1):
		var id := enhance_stones[index]
		if id.is_empty():
			continue
		if int(available.get(id, 0)) > 0:
			available[id] -= 1
		else:
			enhance_stones[index] = ""
	while not enhance_stones.is_empty() and enhance_stones.back().is_empty():
		enhance_stones.pop_back()
	_build()
	if result == OK:
		_show_banner(success)
	if not action_button.disabled:
		action_button.grab_focus()
	if not stop_reason.is_empty():
		_show_notice(stop_reason)
	if running:
		_repeat.start()


## Every material that cannot cover the next attempt, else the other reason it is refused.
func _shortage() -> String:
	var request := _enhance_request()
	var lines := PackedStringArray()
	for id: String in request.stones:
		var stock := Stones.count(profile, id)
		if stock < request.stones[id]:
			lines.append("Hết %s" % Stones.item(id).name if stock == 0 \
				else "Không đủ %s: còn %d, cần %d" % [Stones.item(id).name, stock, request.stones[id]])
	if not lucky.is_empty() and Stones.count(profile, lucky) == 0:
		lines.append("Hết %s" % Stones.CHARMS[lucky].name)
	if protect and Stones.count(profile, Stones.PROTECT) == 0:
		lines.append("Hết %s" % Stones.CHARMS[Stones.PROTECT].name)
	return "\n".join(lines) if not lines.is_empty() else Economy.enhance_problem(profile, target_id, request)


## Over the stock grids, so the result word on the bench stays readable.
func _show_notice(reason: String) -> void:
	notice = S.panel(surface, Rect2(534, 72, 330, 220), S.PAPER, WARN, 10)
	_centered(notice, Rect2(12, 14, 306, 28), "Đã dừng cường hóa liên tục", 18, WARN)
	var text := _centered(notice, Rect2(16, 50, 298, 104), reason, 15, S.INK)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var close := K.button(notice, Rect2(95, 164, 140, 40), "Đã hiểu", "gold", 14)
	close.pressed.connect(func() -> void:
		notice.queue_free()
		notice = null
		if not action_button.disabled:
			action_button.grab_focus()
		else:
			_focus_items())
	close.grab_focus()


## Rising result word over the item slot, like gunny-online forge789 success and failure banners.
func _show_banner(success: bool) -> void:
	banner.text = "Thành công !!" if success else "Thất bại . . ."
	banner.add_theme_color_override("font_color", BANNER_HIT if success else BANNER_MISS)
	banner.add_theme_color_override("font_outline_color", Color.WHITE if success else BANNER_MISS_EDGE)
	banner.visible = true
	banner.modulate.a = 0.0
	var rest := banner.position
	banner.position = rest + Vector2(0, 12)
	var tween := banner.create_tween()
	tween.tween_property(banner, "modulate:a", 1.0, 0.12)
	tween.parallel().tween_property(banner, "position", rest, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.55)
	tween.tween_property(banner, "modulate:a", 0.0, 0.3)

func _weapon_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for id in _forgeable_ids():
		if Catalog.item(id).get("slot_type") == "weapon":
			ids.append(id)
	return ids


## Value shown on row `index` of the Di chuyển table: enhancement level, then the four Hợp thành attributes.
func _transfer_value(id: String, index: int) -> int:
	if id == "":
		return 0
	var record := Profile.item_record(profile, id)
	if index == 0:
		return Stones.enhance_level(record, Stones.WEAPON_MAX_LEVEL)
	return int(record.get("composition", {}).get(ATTRS[index - 1], 0)) * Stones.COMPOSE_PER_TIER


## Di chuyển tab: weapons A and B swap level and Hợp thành; the stock on the right picks them.
func _build_transfer() -> void:
	var weapons := _weapon_ids()
	if not weapons.has(transfer_a):
		transfer_a = ""
	if not weapons.has(transfer_b) or transfer_b == transfer_a:
		transfer_b = ""
	var left := K.field(surface, Rect2(12, 52, 490, 262))
	var right := K.field(surface, Rect2(514, 52, 370, 262))
	_transfer_side(left, 8, "A", transfer_a, transfer_b)
	_transfer_side(left, 212, "B", transfer_b, transfer_a)
	_centered(left, Rect2(126, 24, 84, 40), "⇄", 34, S.TEAL)
	var labels := ["Cấp", "Công", "Thủ", "Nhanh", "May"]
	for index in labels.size():
		_centered(left, Rect2(126, 116 + index * 26, 84, 22), labels[index], 14)

	var issue := Economy.transfer_problem(profile, transfer_a, transfer_b)
	var ready := not transfer_a.is_empty() and not transfer_b.is_empty()
	var badge := S.panel(left, Rect2(350, 8, 128, 32), S.PAPER)
	S.heading(badge, Rect2(0, 1, 128, 30), "A  ⇄  B", 18).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stone_row(left, 48, "Phí Vàng", str(Economy.transfer_fee(profile, transfer_a, transfer_b)) if ready else "—")
	_stone_row(left, 76, "Có Vàng", str(Economy.balance(profile, "gold")))
	var rule := S.label(left, Rect2(350, 106, 128, 40), "Phí: cấp cao hơn × %d Vàng" % Economy.TRANSFER_FEE_PER_LEVEL, 12, S.MUTED)
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stone_note(left, Rect2(350, 150, 128, 50), issue, 12)
	action_button = K.button(left, Rect2(350, 206, 128, 48), "Di chuyển", "gold", 14)
	action_button.add_theme_font_size_override("font_size", 18)
	action_button.disabled = not issue.is_empty()
	action_button.pressed.connect(_transfer)

	S.label(right, Rect2(12, 3, 130, 22), "Vũ khí", 14)
	_hint(right, 4, "Chọn lần lượt ô A rồi ô B")
	item_cells.clear()
	for index in 14:
		var bounds := Rect2(11 + index % 7 * 50, 26 + index / 7 * 50, 48, 48)
		if index >= weapons.size():
			S.panel(right, bounds, S.PAPER, S.EDGE, 8)
			continue
		var id := weapons[index]
		var tag := "A" if id == transfer_a else ("B" if id == transfer_b else "")
		var cell := _slot(right, bounds, not tag.is_empty(), _pick_transfer.bind(id))
		cell.tooltip_text = _target_name(id)
		S.show_item(S.item_image(cell, Rect2(4, 4, 40, 40)), Catalog.item(id))
		var level_mark := _transfer_value(id, 0)
		cell.draw.connect(func() -> void:
			if level_mark > 0:
				cell.draw_string(cell.get_theme_default_font(), Vector2(3, 44), "+%d" % level_mark,
					HORIZONTAL_ALIGNMENT_RIGHT, 42, 13, S.TEAL)
			if not tag.is_empty():
				cell.draw_string(cell.get_theme_default_font(), Vector2(5, 14), tag, HORIZONTAL_ALIGNMENT_LEFT, 20, 13, S.PINE))
		item_cells.append(cell)
	if weapons.is_empty():
		S.label(right, Rect2(12, 64, 346, 22), "Chưa có vũ khí rèn được", 14, S.MUTED) \
			.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	S.label(right, Rect2(12, 132, 346, 22), "Giữ nguyên", 14)
	var keep := S.label(right, Rect2(12, 156, 346, 96),
		"· Hai món vẫn của bạn, chỉ đổi cấp và Hợp thành.\n· Mẫu ngoại hình đổi theo cấp mới (mốc +10, +12).\n· Chọn món cấp thấp ở một bên để dồn cấp sang món đang dùng.",
		13, S.MUTED)
	keep.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner = _make_banner(left, Rect2(30, 100, 300, 60))


## One weapon column of the bench: slot plus the level and Hợp thành rows, before → after the swap.
func _transfer_side(parent: Control, left: float, tag: String, id: String, other: String) -> void:
	S.label(parent, Rect2(left + 4, 6, 20, 22), tag, 15, S.PINE)
	_centered(parent, Rect2(left, 6, 110, 22), _target_name(id) if id != "" else "Chưa chọn", 14, S.INK if id != "" else S.MUTED)
	var slot := _slot(parent, Rect2(left + 17, 30, 76, 76), id != "", _clear_transfer.bind(tag))
	slot.tooltip_text = "Bỏ vũ khí %s" % tag if id != "" else "Chọn vũ khí ở lưới bên phải"
	if id != "":
		S.show_item(S.item_image(slot, Rect2(6, 6, 64, 64)), Catalog.item(id))
	else:
		slot.draw.connect(func() -> void:
			slot.draw_string(slot.get_theme_default_font(), Vector2(0, 50), "+", HORIZONTAL_ALIGNMENT_CENTER, 76, 28, S.MUTED))
	for index in 5:
		var before := _transfer_value(id, index)
		var after := _transfer_value(other, index)
		var changed := id != "" and other != "" and before != after
		var text := "—" if id == "" else ("+%d → +%d" % [before, after] if other != "" else "+%d" % before)
		var chip := S.panel(parent, Rect2(left, 112 + index * 26, 110, 24), S.MINT if changed else S.PAPER,
			S.TEAL if changed else S.EDGE, 6)
		_centered(chip, Rect2(0, 1, 110, 22), text, 13, S.INK if changed else S.MUTED)


func _pick_transfer(id: String) -> void:
	if id == transfer_a:
		transfer_a = ""
	elif id == transfer_b:
		transfer_b = ""
	elif transfer_a.is_empty():
		transfer_a = id
	elif transfer_b.is_empty():
		transfer_b = id
	else:
		transfer_b = id
	_result = ""
	_build()
	var index := _weapon_ids().find(id)
	if index >= 0 and index < item_cells.size():
		item_cells[index].grab_focus()


func _clear_transfer(tag: String) -> void:
	if tag == "A":
		transfer_a = ""
	else:
		transfer_b = ""
	_result = ""
	_build()
	_focus_transfer()


func _focus_transfer() -> void:
	if not item_cells.is_empty():
		item_cells[0].grab_focus()


func _transfer() -> void:
	var name_a := _target_name(transfer_a)
	var name_b := _target_name(transfer_b)
	var fee := Economy.transfer_fee(profile, transfer_a, transfer_b)
	var receipt := Profile.new_id()
	var result := Economy.transfer(transfer_a, transfer_b, receipt)
	profile = Profile.load_profile()
	if result != OK:
		_result = Economy.transfer_problem(profile, transfer_a, transfer_b)
		if _result.is_empty():
			_result = "Chưa lưu được giao dịch."
	else:
		_result = "Đã đổi: %s +%d · %s +%d. Trừ %d Vàng." % [name_a, _transfer_value(transfer_a, 0), name_b,
			_transfer_value(transfer_b, 0), fee]
	changed.emit(profile)
	_build()
	if result == OK:
		_show_banner(true)
	_focus_transfer()


func _build_glass() -> void:
	var card := S.panel(surface, Rect2(12, 48, 872, 266), Bag.BAG_SLOT, Bag.BAG_SLOT_EDGE)
	var image := S.item_image(card, Rect2(36, 44, 244, 169))
	S.show_item(image, Catalog.item(Economy.CRAFT_ITEM))
	S.heading(card, Rect2(306, 28, 480, 41), "Ghép Kính Lam", 25).add_theme_color_override("font_color", Bag.BAG_TITLE)
	S.label(card, Rect2(309, 82, 470, 31), "Mảnh kính %d / %d" % [profile.glass_shards, Economy.SHARDS_PER_CRAFT], 17)
	var issue := Economy.problem(profile, Economy.Action.CRAFT)
	S.label(card, Rect2(309, 125, 470, 31), issue, 15, Bag.BAG_MUTED)
	action_button = Bag.bag_button(card, Rect2(309, 175, 482, 44), "Ghép · %d Vàng" % -Economy.CHANGES[Economy.Action.CRAFT].gold, 17, true)
	action_button.disabled = not issue.is_empty()
	action_button.pressed.connect(_craft)


static func _percent(value: float) -> String:
	var text := String.num(value, 3 if value < 1.0 else (2 if value < 10.0 else 1))
	return text.trim_suffix(".0") if text.contains(".") else text


func _use_stone() -> void:
	var stone := Stones.item(stone_id)
	var item_name := _target_name(target_id)
	var before := int(Profile.item_record(profile, target_id).get("composition", {}).get(stone.family, 0))
	var fee := Economy.stone_fee(mode, stone.tier)
	var luck := _compose_luck() if mode == Economy.StoneAction.COMPOSE else ""
	var receipt := Profile.new_id()
	var result := Economy.use_stone(mode, target_id, stone_id, receipt, luck)
	profile = Profile.load_profile()
	var success: bool = Economy.stone_receipt(profile, receipt).get("success", false)
	if result != OK:
		_result = Economy.stone_problem(profile, mode, target_id, stone_id, luck)
		if _result.is_empty():
			_result = "Chưa lưu được giao dịch."
	elif mode == Economy.StoneAction.MERGE and not success:
		_result = "Thất bại. Mất %d %s và %d Vàng." % [Stones.MERGE_COUNT, stone.name, fee]
	elif mode == Economy.StoneAction.MERGE:
		var product := Stones.key(stone.family, stone.tier + 1)
		_result = "Đã dung luyện %d %s thành 1 %s." % [Stones.MERGE_COUNT, stone.name, Stones.item(product).name]
		# The last stones of a kind became the next tier: keep the bench on what was just made.
		if Stones.count(profile, stone_id) == 0:
			stone_id = product
	else:
		var attr: String = ATTR_NAMES[ATTRS.find(stone.family)]
		_result = "Thành công! %s đạt %s +%d." % [item_name, attr, stone.tier * Stones.COMPOSE_PER_TIER] if success \
			else "Thất bại. %s giữ %s +%d, mất 1 đá%s và %d Vàng." % [item_name, attr, before * Stones.COMPOSE_PER_TIER,
				", 1 bùa" if not luck.is_empty() else "", fee]
	changed.emit(profile)
	_build()
	if result == OK:
		_show_banner(success)
	if not action_button.disabled:
		action_button.grab_focus()
	else:
		_focus_stone()


func _craft() -> void:
	var result := Economy.transact(Economy.Action.CRAFT)
	profile = Profile.load_profile()
	_result = "Đã ghép Kính Lam." if result == OK else Economy.problem(profile, Economy.Action.CRAFT)
	changed.emit(profile)
	_build()


## Weapon the placeholder tabs show: the one on the bench, else the first weapon.
func _preview_weapon() -> String:
	if target_id.begins_with("weapon_"):
		return target_id
	for id in _forgeable_ids():
		if id.begins_with("weapon_"):
			return id
	return ""


func _soon_ribbon(name: String) -> void:
	var ribbon := S.panel(surface, Rect2(12, 320, 872, 30), Color("#f3e3a8"), S.EDGE, 8)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_centered(ribbon, Rect2(0, 3, 872, 24), "%s · Sắp có. Bố cục xem trước, chưa thao tác được." % name, 15, S.INK)


## Placeholder bench shared by Khảm nạm and Dát vàng: dimmed, nothing to press.
func _soon_bench() -> Array[Panel]:
	var left := K.field(surface, Rect2(12, 52, 490, 262))
	var right := K.field(surface, Rect2(514, 52, 370, 262))
	left.modulate = Color(1, 1, 1, 0.6)
	right.modulate = Color(1, 1, 1, 0.6)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return [left, right]


func _soon_weapon(left: Panel, center_x: float, top: float) -> void:
	var id := _preview_weapon()
	if id == "":
		return
	var level := Stones.enhance_level(Profile.item_record(profile, id), 12)
	_centered(left, Rect2(0, 4, 490, 22), "%s  +%d" % [_target_name(id), level], 15, S.INK)
	var slot := _slot(left, Rect2(center_x - 38, top, 76, 76), true, func() -> void: pass)
	slot.disabled = true
	S.show_item(S.item_image(slot, Rect2(6, 6, 64, 64)), Catalog.item(id))


func _soon_stock(right: Panel, title: String, hint: String, lines: String) -> void:
	S.label(right, Rect2(12, 3, 200, 22), title, 14)
	if hint != "":
		_hint(right, 4, hint)
	for index in 14:
		S.panel(right, Rect2(11 + index % 7 * 50, 26 + index / 7 * 50, 48, 48), S.PAPER, S.EDGE, 8)
	var how := S.label(right, Rect2(12, 156, 346, 96), lines, 13, S.MUTED)
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## Khảm nạm preview: four holes open at enhance +3, +6, +9, +12. Nothing can be socketed yet.
func _build_inlay() -> void:
	var panels := _soon_bench()
	var left := panels[0]
	_soon_weapon(left, 245, 70)
	var id := _preview_weapon()
	var level := Stones.enhance_level(Profile.item_record(profile, id), 12) if id != "" else 0
	var spots := [Vector2(-100, -42), Vector2(100, -42), Vector2(-100, 52), Vector2(100, 52)]
	for index in INLAY_HOLES.size():
		var hole: Array = INLAY_HOLES[index]
		var at: Vector2 = Vector2(245, 108) + spots[index]
		var cell := _slot(left, Rect2(at.x - 26, at.y - 26, 52, 52), false, func() -> void: pass)
		cell.disabled = true
		if hole[2] or level < int(hole[0]):
			_centered(cell, Rect2(0, 14, 52, 22), "🔒", 16, S.MUTED)
		_centered(left, Rect2(at.x - 56, at.y + 28, 112, 18), "+%d · %s" % [hole[0], hole[1]], 12, S.INK)
		var sub := "Sắp có" if hole[2] else ("Trống" if level >= int(hole[0]) else "Mở ở +%d" % hole[0])
		_centered(left, Rect2(at.x - 56, at.y + 42, 112, 18), sub, 11, WARN if hole[2] or level < int(hole[0]) else S.MUTED)
	S.label(left, Rect2(12, 236, 260, 22), "Phí khảm: cấp châu báu × 100 Vàng", 12, S.MUTED)
	S.button(left, Rect2(310, 218, 84, 36), "Gỡ", S.PAPER).disabled = true
	K.button(left, Rect2(400, 218, 82, 36), "Khảm", "gold", 14).disabled = true
	_soon_stock(panels[1], "Châu báu trong kho", "Chọn viên để khảm vào lỗ trống",
		"· Lỗ mở theo cấp cường hóa của món: +3, +6, +9, +12.\n· Công, Thủ, Nhanh, May: mỗi viên cộng thẳng chỉ số.\n· Gỡ miễn phí, châu báu về kho. Ghép 4 viên lên cấp.")


## Dát vàng preview: mechanism not researched yet, so only the frame shows.
func _build_gild() -> void:
	var panels := _soon_bench()
	var left := panels[0]
	_soon_weapon(left, 245, 60)
	var bar := S.panel(left, Rect2(60, 154, 370, 20), S.PAPER, S.EDGE, 10)
	S.panel(bar, Rect2(2, 2, 150, 16), S.GOLD, S.GOLD, 8)
	_centered(left, Rect2(60, 176, 370, 20), "Tiến độ dát vàng", 12, S.MUTED)
	K.button(left, Rect2(350, 218, 132, 36), "Dát vàng", "gold", 14).disabled = true
	_soon_stock(panels[1], "Nguyên liệu", "", "· Cơ chế đang nghiên cứu.\n· Tab giữ chỗ để người chơi biết sẽ có.")
