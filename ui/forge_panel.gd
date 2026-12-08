extends Control

const S = preload("res://ui/player_ui.gd")
const UI = preload("res://ui/duel_ui.gd")
const Economy = preload("res://equipment/economy.gd")
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Stones = preload("res://equipment/forge_stones.gd")
## SD-15 D8 palette and buttons, shared with the bag.
const Bag = preload("res://ui/equipment.gd")
const MODE_NAMES := ["Cường hóa", "Hợp thành", "Dung luyện", "Ghép Kính Lam"]
const GLASS := "glass_shard"
## Result word after gunny-online forge789: red with a white rim on a hit, pale grey with a dark rim on a miss.
const BANNER_FONT = preload("res://art/fonts/baloo_extrabold.tres")
const BANNER_HIT := Color("#d4161c")
const BANNER_MISS := Color("#eeeeee")
const BANNER_MISS_EDGE := Color("#3a3a3a")

signal changed(profile: Dictionary)

var profile: Dictionary
var mode := Economy.StoneAction.ENHANCE
var stone_id := ""
var target_id := Economy.FORGE_ITEM
var initial_item := ""
var target_choice: OptionButton
var stone_choice: OptionButton
var action_button: Button
var status: Label
var surface: Panel
var _result := ""
## Cường hóa tab after the Gunny PC Tiệm rèn: charm slots with buy buttons, stones in a cross around the item,
## chance split by source, hammer, and equipment and prop grids.
var quantity := 1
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
var _repeat: Timer


func _ready() -> void:
	profile = Profile.load_profile()
	if initial_item == GLASS:
		mode = MODE_NAMES.size() - 1
	else:
		var stone := Stones.item(initial_item)
		if not stone.is_empty():
			stone_id = initial_item
			mode = Economy.StoneAction.ENHANCE if stone.family == "enhance" else Economy.StoneAction.COMPOSE
		elif Catalog.is_demo_visible(initial_item) and Economy.can_forge(Catalog.item(initial_item)):
			target_id = Catalog.weapon_base_id(initial_item)
	_repeat = Timer.new()
	_repeat.one_shot = true
	_repeat.wait_time = 0.7
	_repeat.timeout.connect(_continue_enhance)
	add_child(_repeat)
	_build()


func _build() -> void:
	if is_instance_valid(surface):
		remove_child(surface)
		surface.queue_free()
	# Sits on the page's parchment plate, so the surface itself has no fill.
	surface = S.panel(self, Rect2(0, 0, 896, 357), Color.TRANSPARENT, Color.TRANSPARENT)
	var group := ButtonGroup.new()
	for index in range(MODE_NAMES.size()):
		var button := Bag.bag_button(surface, Rect2(12 + index * 218, 4, 211, 32), MODE_NAMES[index], 15)
		button.toggle_mode = true
		button.button_group = group
		button.set_pressed_no_signal(mode == index)
		button.pressed.connect(_switch.bind(index))
	if mode == MODE_NAMES.size() - 1:
		_build_glass()
	elif mode == Economy.StoneAction.ENHANCE:
		_build_enhance()
	else:
		_build_stones()
	status = S.label(surface, Rect2(17, 320, 860, 30), _result, 14, Bag.BAG_MUTED)


func _switch(index: int) -> void:
	running = false
	mode = index
	_result = ""
	_build()
	if not action_button.disabled:
		action_button.grab_focus()
	elif mode != Economy.StoneAction.ENHANCE and mode < MODE_NAMES.size() - 1:
		stone_choice.grab_focus()


func _build_stones() -> void:
	var merge := mode == Economy.StoneAction.MERGE
	var left := S.panel(surface, Rect2(12, 48, 405, 266), Bag.BAG_SLOT, Bag.BAG_SLOT_EDGE)
	var right := S.panel(surface, Rect2(429, 48, 454, 266), Bag.BAG_SLOT, Bag.BAG_SLOT_EDGE)
	target_choice = _picker(left, Rect2(12, 39, 381, 33))
	target_choice.visible = not merge
	if not merge:
		S.label(left, Rect2(12, 7, 382, 28), "Trang bị", 15)
		var target_ids := PackedStringArray()
		for record in profile.items:
			if record is Dictionary and Profile.is_active(record) and Catalog.is_demo_visible(record.item_id) \
					and Economy.can_forge(Catalog.item(record.item_id)):
				var id := Catalog.weapon_base_id(record.item_id)
				if not target_ids.has(id):
					target_ids.append(id)
		_fill_picker(target_choice, target_ids, target_id,
			func(id: String) -> String: return "Súng chuẩn" if id == "weapon_standard" else Catalog.item(id).name)
		target_id = target_choice.get_selected_metadata() if target_choice.selected >= 0 else ""
		target_choice.item_selected.connect(_select_target)
	var stone_top := 12 if merge else 93
	S.label(left, Rect2(12, stone_top, 382, 26), "Đá trong kho", 15)
	stone_choice = _picker(left, Rect2(12, stone_top + 30, 381, 35))
	var stone_ids := PackedStringArray()
	for family: String in Stones.FAMILIES:
		if not merge and family == "enhance":
			continue
		for tier in range(1, Stones.MAX_TIER + 1):
			stone_ids.append(Stones.key(family, tier))
	var default_id := stone_id
	if not stone_ids.has(default_id):
		default_id = stone_ids[0]
		for id in stone_ids:
			if Stones.count(profile, id) > 0:
				default_id = id
				break
	_fill_picker(stone_choice, stone_ids, default_id, func(id: String) -> String:
		return "%s  ·  Kho %d" % [Stones.item(id).name, Stones.count(profile, id)])
	stone_id = stone_choice.get_selected_metadata()
	stone_choice.item_selected.connect(_select_stone)
	var stone := Stones.item(stone_id)
	var stage := S.panel(left, Rect2(12, stone_top + 77, 381, 78), Bag.BAG_PARCH, Bag.BAG_PARCH_EDGE)
	stage.draw.connect(func() -> void: S.material(stage, stage.size * 0.5, 30, stone_id, stone.color))
	S.heading(right, Rect2(15, 9, 421, 34), MODE_NAMES[mode], 22).add_theme_color_override("font_color", Bag.BAG_TITLE)
	var record := Profile.item_record(profile, target_id)
	match mode:
		Economy.StoneAction.COMPOSE:
			var previous := int(record.get("composition", {}).get(stone.family, 0))
			S.label(right, Rect2(15, 57, 410, 27), "%s  →  %s" % ["Cấp %d" % previous, stone.effect], 16)
			S.label(right, Rect2(15, 91, 410, 26), "Tỷ lệ %d%%  ·  Tiêu 1 viên" % Stones.CHANCES[stone.tier - 1], 15)
			S.label(right, Rect2(15, 122, 410, 24), "Thất bại giữ cấp thuộc tính đã có.", 14)
		Economy.StoneAction.MERGE:
			var product: String = Stones.item(Stones.key(stone.family, stone.tier + 1)).get("name", "Cấp tối đa")
			S.label(right, Rect2(15, 57, 410, 27), "%d viên cùng loại và cấp" % Stones.MERGE_COUNT, 16)
			S.label(right, Rect2(15, 91, 410, 26), "Nhận 1 %s" % product if stone.tier < 5 else product, 15)
			S.label(right, Rect2(15, 122, 410, 24), "Tỷ lệ 100%", 15)
	var issue := Economy.stone_problem(profile, mode, target_id, stone_id)
	S.label(right, Rect2(15, 173, 410, 25), issue, 14, Bag.BAG_MUTED)
	action_button = Bag.bag_button(right, Rect2(15, 205, 424, 42),
		"%s · %d Vàng" % [MODE_NAMES[mode], Economy.stone_fee(mode, stone.tier)], 17, true)
	action_button.disabled = not issue.is_empty()
	action_button.pressed.connect(_use_stone)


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
	return Economy.enhance_request(stone_id, quantity, lucky, protect)


func _build_enhance() -> void:
	var targets := _forgeable_ids()
	if not targets.has(target_id) and not targets.is_empty():
		target_id = targets[0]
	var stones := PackedStringArray()
	for tier in range(1, Stones.MAX_TIER + 1):
		var id := Stones.key("enhance", tier)
		if Stones.count(profile, id) > 0:
			stones.append(id)
	if Stones.item(stone_id).get("family") != "enhance" or (Stones.count(profile, stone_id) == 0 and not stones.is_empty()):
		stone_id = stones[0] if not stones.is_empty() else Stones.key("enhance", 1)
	var owned := Stones.count(profile, stone_id)
	var most := maxi(1, mini(owned, Stones.MAX_ENHANCE_STONES))
	quantity = clampi(quantity, 1, most)
	if Stones.count(profile, lucky) == 0:
		lucky = ""
	if not lucky.is_empty():
		shown_luck = lucky
	elif Stones.count(profile, shown_luck) == 0:
		for charm_id: String in Stones.LUCKY_CHARMS:
			if Stones.count(profile, charm_id) > 0:
				shown_luck = charm_id
				break
	protect = protect and Stones.count(profile, Stones.PROTECT) > 0
	var preview := Economy.enhance_preview(profile, target_id, _enhance_request())
	var base: float = Economy.enhance_preview(profile, target_id,
		Economy.enhance_request(stone_id, quantity, "", protect)).chance
	var stone: Dictionary = Stones.item(stone_id)

	# Forge bench: charms on the left with their buy buttons, stones in a cross around the item.
	var left := S.panel(surface, Rect2(12, 52, 490, 262), S.SAND)
	charm_buttons.clear()
	buy_buttons.clear()
	for row in 2:
		var charm_id: String = [shown_luck, Stones.PROTECT][row]
		var price := Economy.charm_price(charm_id)
		var buy := S.button(left, Rect2(22, 10 if row == 0 else 226, 92, 26), "Mua · %d" % price, S.GOLD)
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
	for index in 3:
		var bounds: Rect2 = [Rect2(180, 8, 68, 68), Rect2(268, 94, 68, 68), Rect2(180, 180, 68, 68)][index]
		var filled := index < quantity and owned > 0
		var addable := not filled and index < mini(owned, Stones.MAX_ENHANCE_STONES)
		var cell := _slot(left, bounds, filled, _set_stone_slot.bind(index))
		cell.disabled = running or not (filled or addable)
		cell.tooltip_text = ("%s · bấm để bỏ bớt" % stone.name) if filled \
			else ("Bấm để thêm 1 viên" if addable else "Cần thêm %s" % stone.name)
		var color: Color = stone.color
		var shown := stone_id
		cell.draw.connect(func() -> void:
			if filled:
				S.material(cell, cell.size * 0.5 + Vector2(0, 2), 20, shown, color)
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
		13, Color("#a3473a") if miss < level else S.MUTED)
	var issue := Economy.enhance_problem(profile, target_id, _enhance_request())
	var issue_label := S.label(left, Rect2(350, 152, 128, 20), issue, 13, S.MUTED)
	issue_label.tooltip_text = issue
	issue_label.mouse_filter = Control.MOUSE_FILTER_PASS
	charm_buttons.append(_toggle(left, Rect2(350, 174, 128, 28), "Liên tục", continuous, true,
		func(on: bool) -> void: continuous = on))
	action_button = S.button(left, Rect2(350, 206, 128, 48), "Dừng" if running else "Cường hóa", S.GOLD)
	action_button.add_theme_font_size_override("font_size", 19)
	action_button.disabled = not running and not issue.is_empty()
	action_button.pressed.connect(_press_enhance)

	# Stock: equipment on top, enhancement stones and charms below, like the two Gunny bag grids.
	var right := S.panel(surface, Rect2(514, 52, 370, 262), S.SAND)
	S.label(right, Rect2(12, 3, 110, 22), "① Trang bị", 14)
	var item_hint := S.label(right, Rect2(122, 4, 236, 20), "Chọn món cần cường hóa", 13, S.MUTED)
	item_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	item_cells.clear()
	for index in 14:
		var bounds := Rect2(11 + index % 7 * 50, 26 + index / 7 * 50, 48, 48)
		if index >= targets.size():
			S.panel(right, bounds, S.PAPER, S.EDGE, 8)
			continue
		var id := targets[index]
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
	var prop_hint := S.label(right, Rect2(122, 130, 236, 20), "Bấm đá để thêm, bấm bùa để dùng", 13, S.MUTED)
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
		var chosen: bool = id == stone_id or id == lucky or (id == Stones.PROTECT and protect)
		var cell := _slot(right, bounds, chosen, _choose_prop.bind(id))
		cell.disabled = running
		cell.tooltip_text = definition.name if definition.tier > 0 else "%s: %s" % [definition.name, definition.effect]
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

	banner = S.label(left, Rect2(40, 98, 300, 60), "", 34, S.INK)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner.add_theme_font_override("font", BANNER_FONT)
	banner.add_theme_constant_override("outline_size", 8)
	banner.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	banner.add_theme_constant_override("shadow_offset_x", 2)
	banner.add_theme_constant_override("shadow_offset_y", 3)
	banner.add_theme_constant_override("shadow_outline_size", 8)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.visible = false


## Charm slot on the bench: a toggle that shows the caption, the charm and the stock left.
func _charm_slot(parent: Control, bounds: Rect2, charm_id: String, on: bool) -> Button:
	var stock := Stones.count(profile, charm_id)
	var charm: Dictionary = Stones.CHARMS[charm_id]
	var cell := _slot(parent, bounds, on, _toggle_charm.bind(charm_id))
	cell.disabled = running or stock == 0
	cell.tooltip_text = "%s: %s · còn %d" % [charm.name, charm.effect, stock]
	if charm_id in Stones.LUCKY_CHARMS:
		cell.tooltip_text += "\nMỗi lượt một bùa may; đổi loại ở lưới Đạo cụ"
	var caption: String = charm.caption
	cell.draw.connect(func() -> void:
		var typeface := cell.get_theme_default_font()
		cell.draw_string(typeface, Vector2(0, 17), caption, HORIZONTAL_ALIGNMENT_CENTER, cell.size.x, 13,
			S.INK if on else S.MUTED)
		S.material(cell, Vector2(cell.size.x * 0.5, 46), 18, charm_id, charm.color, stock == 0)
		cell.draw_string(typeface, Vector2(4, cell.size.y - 6), str(stock), HORIZONTAL_ALIGNMENT_RIGHT,
			cell.size.x - 8, 13, S.INK)
		if on:
			cell.draw_circle(Vector2(cell.size.x - 11, 30), 8, S.TEAL)
			cell.draw_string(typeface, Vector2(cell.size.x - 19, 35), "✓", HORIZONTAL_ALIGNMENT_CENTER, 16, 13, S.PAPER))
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
		item_cells[maxi(0, _forgeable_ids().find(target_id))].grab_focus()


func _choose_target(id: String) -> void:
	target_id = id
	_result = ""
	_build()
	(action_button if not action_button.disabled else item_cells[_forgeable_ids().find(id)]).grab_focus()


## A stone in the stock grid picks that tier; the chosen tier again adds one more stone.
func _choose_prop(id: String) -> void:
	if Stones.CHARMS.has(id):
		_toggle_charm(id)
		return
	if id == stone_id:
		quantity = mini(quantity + 1, mini(Stones.count(profile, id), Stones.MAX_ENHANCE_STONES))
	else:
		stone_id = id
		quantity = 1
	_result = ""
	_build()
	for cell in prop_cells:
		if cell.tooltip_text == Stones.item(id).name:
			cell.grab_focus()


## Bench stone slot: a filled slot gives stones back down to it, an empty one fills up to it.
func _set_stone_slot(index: int) -> void:
	quantity = maxi(1, index) if index < quantity else index + 1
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
	if running and not Economy.enhance_problem(profile, target_id, _enhance_request()).is_empty():
		running = false
	_build()
	if result == OK:
		_show_banner(success)
	if not action_button.disabled:
		action_button.grab_focus()
	if running:
		_repeat.start()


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


func _picker(parent: Control, bounds: Rect2) -> OptionButton:
	var button := OptionButton.new()
	button.position = bounds.position
	button.size = bounds.size
	button.fit_to_longest_item = false
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", S.INK)
	button.add_theme_color_override("font_hover_color", S.INK)
	button.add_theme_color_override("font_focus_color", S.INK)
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, UI.panel_style(Color.WHITE if state == "hover" else Bag.BAG_SLOT, Bag.BAG_SLOT_EDGE, 8))
	button.add_theme_stylebox_override("focus", Bag.bag_focus())
	parent.add_child(button)
	return button


func _fill_picker(button: OptionButton, ids: PackedStringArray, selected: String, title: Callable) -> void:
	for id in ids:
		button.add_item(title.call(id))
		button.set_item_metadata(button.item_count - 1, id)
	if not ids.is_empty():
		button.select(maxi(0, ids.find(selected)))


func _select_target(index: int) -> void:
	target_id = target_choice.get_item_metadata(index)
	_result = ""
	_build()
	target_choice.grab_focus()


func _select_stone(index: int) -> void:
	stone_id = stone_choice.get_item_metadata(index)
	_result = ""
	_build()
	stone_choice.grab_focus()


func _use_stone() -> void:
	var receipt := Profile.new_id()
	var result := Economy.use_stone(mode, target_id, stone_id, receipt)
	profile = Profile.load_profile()
	var entry := Economy.stone_receipt(profile, receipt)
	_result = "Thao tác đã lưu." if entry.get("success", false) else "%s thất bại. Trang bị giữ cấp hiện tại." % MODE_NAMES[mode]
	if result != OK:
		_result = Economy.stone_problem(profile, mode, target_id, stone_id)
		if _result.is_empty():
			_result = "Chưa lưu được giao dịch."
	changed.emit(profile)
	_build()


func _craft() -> void:
	var result := Economy.transact(Economy.Action.CRAFT)
	profile = Profile.load_profile()
	_result = "Đã ghép Kính Lam." if result == OK else Economy.problem(profile, Economy.Action.CRAFT)
	changed.emit(profile)
	_build()
