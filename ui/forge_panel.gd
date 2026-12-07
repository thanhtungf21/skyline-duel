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
	else:
		_build_stones()
	status = S.label(surface, Rect2(17, 320, 860, 30), _result, 14, Bag.BAG_MUTED)


func _switch(index: int) -> void:
	mode = index
	_result = ""
	_build()
	if not action_button.disabled:
		action_button.grab_focus()
	elif mode < MODE_NAMES.size() - 1:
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
		if not merge and (family == "enhance") != (mode == Economy.StoneAction.ENHANCE):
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
	stage.draw.connect(func() -> void: S.stone(stage, stage.size * 0.5, 30, stone.color))
	S.heading(right, Rect2(15, 9, 421, 34), MODE_NAMES[mode], 22).add_theme_color_override("font_color", Bag.BAG_TITLE)
	var record := Profile.item_record(profile, target_id)
	match mode:
		Economy.StoneAction.ENHANCE:
			var target := Catalog.item(target_id)
			var cap := Economy.enhancement_cap(target)
			var xp := Stones.enhancement_xp(record, cap)
			var next_xp := mini(Stones.LEVEL_XP[cap], xp + Stones.FORGE_XP[stone.tier - 1])
			var current_level := Stones.level_for_xp(xp, cap)
			var next_level := Stones.level_for_xp(next_xp, cap)
			S.label(right, Rect2(15, 52, 410, 24), "Cấp +%d  →  +%d  /  +%d" % [current_level, next_level, cap], 16)
			S.label(right, Rect2(15, 79, 410, 24), "%d → %d XP  ·  Tiêu 1 viên" % [xp, next_xp], 15)
			var effect := "+2 Thủ mỗi cấp"
			if target.get("slot_type") == "weapon":
				effect = "Sát thương %d  →  %d" % [Economy.weapon_damage(target, current_level), Economy.weapon_damage(target, next_level)]
				var loadout := {"weapon": target_id}
				var current := Economy.gear_stats(profile, loadout)
				var attributes := Economy.weapon_attributes(target, current_level)
				var next := Economy.weapon_attributes(target, next_level)
				var labels := ["Công", "Thủ", "Nhanh", "May"]
				var parts := PackedStringArray()
				for index in labels.size():
					var stat: String = Economy.ATTRIBUTE_KEYS[index]
					var value: int = current[stat]
					var change: int = next[stat] - attributes[stat]
					parts.append("%s %d%s" % [labels[index], value, " → %d" % (value + change) if change != 0 else ""])
				S.label(right, Rect2(15, 133, 424, 34), "%s  ·  %s\n%s  ·  %s" % [parts[0], parts[1], parts[2], parts[3]], 13)
			S.label(right, Rect2(15, 104, 410, 24), effect, 15)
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
	_result = "Thao tác đã lưu." if entry.get("success", false) else "Hợp thành thất bại. Trang bị giữ cấp hiện tại."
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
