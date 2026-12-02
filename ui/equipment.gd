extends Control

const S = preload("res://ui/player_ui.gd")
const UI = preload("res://ui/duel_ui.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Rig = preload("res://equipment/avatar_rig.gd")

signal close_requested
signal profile_changed(profile: Dictionary)
signal workshop_requested
signal wallet_requested
signal bag_requested(item_id: String)

const MATERIAL := "glass_shard"
const SHOP_FILTERS := [["all", "Tất cả", 63], ["apparel", "Trang phục", 90], ["glasses", "Kính", 55],
	["hair", "Tóc", 53], ["weapon", "Vũ khí", 65]]
const BAG_FILTERS := [["all", "Tất cả", 53], ["gear", "Trang bị", 65], ["fashion", "Thời trang", 75],
	["materials", "Nguyên liệu", 89], ["outfit", "Bộ đồ", 55]]
const SLOT_NAMES := {"hat": "Mũ", "shirt": "Áo", "glasses": "Kính", "hair": "Tóc", "weapon": "Vũ khí", "outfit": "Bộ đồ"}
const STAT_NAMES := {"attack": "Công", "defence": "Thủ", "agility": "Nhanh", "max_hp": "HP"}

var is_shop := false
var profile: Dictionary
var committed: Dictionary
var draft: Dictionary
var selected_id := ""
var page := 0
var category := "all"
var visible_ids := PackedStringArray()
var query := ""
var newest_first := true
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
var status: Label
var detail_action: Button
var secondary_action: Button
var save_button: Button
var cancel_button: Button
var close_button: Button
var sort_button: Button
var preview: Panel
var slots: Array[TextureRect] = []
var previous_page: Button
var next_page: Button
var page_label: Label
var confirmation: ConfirmationDialog
var pending_action: Economy.Action
var pending_item := ""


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


func show_page(shop: bool, data: Dictionary) -> void:
	var edited := draft != committed
	profile = data
	committed = Profile.loadout(profile)
	if not edited:
		draft = committed.duplicate()
	else:
		for slot in draft.keys():
			if not Profile.is_active(Profile.item_record(profile, draft[slot])):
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
	else:
		_refresh()
	if shop:
		close_button.grab_focus()
	else:
		filters[0].grab_focus()


func show_owned(item_id: String) -> void:
	category = "all"
	query = ""
	search.text = ""
	filters[0].set_pressed_no_signal(true)
	var index := _results().find(item_id)
	if index >= 0:
		page = floori(float(index) / cards.size())
		selected_id = item_id
		_refresh()
		cards[index % cards.size()].grab_focus()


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

	panel = S.panel(self, Rect2(16, 14, 928, 447), S.PAPER, Color("#f5e6c7"), 14)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	S.heading(panel, Rect2(17, 7, 370, 34), "Cửa hàng" if is_shop else "Túi đồ", 26)
	S.label(panel, Rect2(18, 39, 470, 21), "Thử ngoại hình trước khi mua" if is_shop else "Vật phẩm của Khách P1", 13, S.MUTED)
	close_button = S.button(panel, Rect2(882, 11, 32, 34), "×")
	close_button.set("accessibility_name", "Đóng")
	close_button.pressed.connect(close_requested.emit)

	if is_shop:
		_build_shop()
	else:
		_build_bag()
	confirmation = ConfirmationDialog.new()
	confirmation.title = "Xác nhận giao dịch"
	confirmation.get_ok_button().text = "Xác nhận"
	confirmation.get_cancel_button().text = "Hủy"
	confirmation.confirmed.connect(_complete_purchase)
	add_child(confirmation)
	_refresh()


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


func _build_bag() -> void:
	var worn := S.panel(panel, Rect2(16, 71, 235, 359), S.SAND)
	S.label(worn, Rect2(11, 5, 210, 26), "Đang mặc", 15)
	preview = S.panel(worn, Rect2(11, 33, 213, 188), S.MINT)
	preview.clip_contents = true
	preview.draw.connect(_draw_preview)
	for index in range(Catalog.SLOTS.size()):
		var slot: String = Catalog.SLOTS[index]
		var tile := S.panel(worn, Rect2(10 + index * 36, 234, 34, 51), S.CARD)
		slots.append(S.item_image(tile, Rect2(3, 4, 28, 28)))
		var label := S.label(tile, Rect2(0, 33, 34, 14), SLOT_NAMES[slot], 10, S.MUTED)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status = S.label(worn, Rect2(10, 286, 216, 26), "", 12, S.MUTED)
	cancel_button = S.button(worn, Rect2(10, 314, 78, 33), "Hủy")
	cancel_button.pressed.connect(_cancel)
	save_button = S.button(worn, Rect2(97, 314, 127, 33), "Lưu bộ đồ", S.GOLD)
	save_button.pressed.connect(_save)

	_build_filters(BAG_FILTERS, Vector2(265, 71))
	_add_search(Rect2(265, 109, 230, 31), "Tìm trong túi")
	sort_button = S.button(panel, Rect2(503, 109, 116, 31), "Tên A–Z")
	sort_button.pressed.connect(_toggle_sort)
	for index in range(20):
		_add_card(Rect2(265 + (index % 5) * 71, 151 + floori(index / 5.0) * 58, 64, 51))
	_add_pages(265, 619, 387)

	var detail := S.panel(panel, Rect2(632, 71, 280, 359), S.SAND)
	S.label(detail, Rect2(12, 5, 252, 26), "Chi tiết vật phẩm", 15)
	detail_stage = S.panel(detail, Rect2(12, 33, 256, 115), S.MINT)
	detail_stage.draw.connect(_draw_detail_stage)
	detail_icon = S.item_image(detail_stage, Rect2(65, 10, 126, 95))
	detail_name = S.heading(detail, Rect2(12, 151, 254, 32), "", 20)
	detail_type = S.label(detail, Rect2(12, 186, 254, 23), "", 13, S.MUTED)
	detail_value = S.label(detail, Rect2(12, 211, 254, 24), "", 14, S.PINE)
	detail_note = S.label(detail, Rect2(12, 237, 254, 24), "", 13, S.MUTED)
	detail_action = S.button(detail, Rect2(12, 270, 256, 35), "", S.GOLD)
	detail_action.pressed.connect(_activate)
	secondary_action = S.button(detail, Rect2(12, 313, 256, 34), "")
	secondary_action.pressed.connect(_secondary)


func _build_filters(definitions: Array, at: Vector2) -> void:
	var x := at.x
	var group := ButtonGroup.new()
	for item in definitions:
		var tab := S.button(panel, Rect2(x, at.y, item[2], 33), item[1])
		tab.toggle_mode = true
		tab.button_group = group
		tab.add_theme_stylebox_override("pressed", UI.panel_style(S.MINT, S.TEAL, 8))
		tab.add_theme_stylebox_override("hover_pressed", UI.panel_style(S.MINT, S.TEAL, 8))
		tab.set_pressed_no_signal(item[0] == category)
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
	page = 0
	_refresh()


func _set_query(value: String) -> void:
	query = value.strip_edges().to_lower()
	page = 0
	_refresh()


func _toggle_sort() -> void:
	newest_first = not newest_first
	_refresh()


func _change_page(offset: int) -> void:
	page += offset
	selected_id = ""
	_refresh()
	cards[0].grab_focus()


func _choose(index: int) -> void:
	var offset := page * cards.size() + index
	if offset < visible_ids.size():
		selected_id = visible_ids[offset]
		status.text = ""
		_refresh()


func _matches(definition: Dictionary) -> bool:
	if not query.is_empty() and not String(definition.name).to_lower().contains(query):
		return false
	match category:
		"all": return true
		"apparel": return definition.slot_type in ["hat", "shirt"]
		"gear": return definition.kind in ["stat_gear", "weapon"]
		"fashion": return definition.kind == "cosmetic"
		"materials": return definition.kind == "material"
	return definition.slot_type == category


func _results() -> PackedStringArray:
	var ids := PackedStringArray()
	if is_shop:
		for offer in Catalog.offers():
			if _matches(Catalog.item(offer.item_id)):
				ids.append(offer.item_id)
	else:
		for index in range(profile.items.size() - 1, -1, -1):
			var record: Variant = profile.items[index]
			if record is not Dictionary:
				continue
			var item_id: String = record.get("item_id", "")
			var definition := Catalog.item(item_id)
			if not definition.is_empty() and not ids.has(item_id) and _matches(definition):
				ids.append(item_id)
		if int(profile.glass_shards) > 0 and _matches(_definition(MATERIAL)):
			ids.insert(0, MATERIAL)
		if not newest_first:
			var sorted := Array(ids)
			sorted.sort_custom(func(a: String, b: String) -> bool:
				return String(_definition(a).name).nocasecmp_to(_definition(b).name) < 0)
			ids = PackedStringArray(sorted)
	return ids


func _definition(item_id: String) -> Dictionary:
	if item_id == MATERIAL:
		return {"name": "Mảnh kính", "kind": "material", "slot_type": "material"}
	return Catalog.item(item_id)


func _refresh() -> void:
	visible_ids = _results()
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
	if is_shop:
		_refresh_shop()
	else:
		_refresh_bag()
	preview.queue_redraw()


func _refresh_shop() -> void:
	var definition := _definition(selected_id)
	var offer := Catalog.offer(selected_id)
	rig.loadout = committed.duplicate()
	if not definition.is_empty():
		rig.loadout[definition.slot_type] = selected_id
	detail_name.text = definition.get("name", "Không tìm thấy vật phẩm")
	var days := int(offer.get("days", 0))
	detail_type.text = "" if offer.is_empty() else ("Hiệu lực %d ngày" % days if days > 0 else "Sở hữu vĩnh viễn")
	var issue := Economy.problem(profile, Economy.Action.BUY, selected_id)
	var owned := not Profile.item_record(profile, selected_id).is_empty()
	detail_note.text = "Xem và gia hạn trong Túi." if owned and days > 0 else ""
	if issue == "Thiếu Xu khóa":
		detail_note.text = "Thiếu Xu khóa · Đổi tại Nạp Xu"
	detail_action.visible = not offer.is_empty()
	detail_action.disabled = not issue.is_empty() and not owned and issue != "Thiếu Xu khóa"
	detail_action.text = "Mở Túi" if owned else ("Mở Nạp Xu" if issue == "Thiếu Xu khóa" else "Mua · %d Xu khóa" % int(offer.get("price", 0)))


func _refresh_bag() -> void:
	rig.loadout = draft
	for index in range(slots.size()):
		S.show_item(slots[index], Catalog.item(draft.get(Catalog.SLOTS[index], "")))
	var edited := committed != draft
	save_button.disabled = not edited
	cancel_button.disabled = not edited
	status.text = "Thay đổi chưa lưu" if edited else "Bộ đã lưu"
	sort_button.text = "Mới nhận" if newest_first else "Tên A–Z"
	var definition := _definition(selected_id)
	var record := Profile.item_record(profile, selected_id)
	var material := selected_id == MATERIAL
	var slot: String = definition.get("slot_type", "")
	var worn: bool = draft.get(slot) == selected_id
	var level := int(record.get("enhance_level", 0))
	detail_name.text = definition.get("name", "Không tìm thấy vật phẩm")
	if level > 0:
		detail_name.text += " +%d" % level
	S.show_item(detail_icon, definition)
	detail_stage.queue_redraw()
	detail_type.text = "" if definition.is_empty() else ("Nguyên liệu" if material else "%s · %s" % [SLOT_NAMES[slot], _duration(record)])
	detail_value.text = "Số lượng  %d" % int(profile.glass_shards) if material else _stats_text(definition)
	detail_note.text = "Dùng để ghép Kính Lam" if material else _compare(definition)
	var weapon: Dictionary = definition.get("combat", {})
	detail_value.tooltip_text = "" if weapon.is_empty() else (
		"Bán kính hố %d · Giảm sát thương %d%% · Nhanh %d · Chí mạng %d%% · Pow ×%.2f" % [
			weapon.crater, roundi(weapon.armor * 100), weapon.agi, roundi(weapon.crit * 100), weapon.pow])
	detail_action.visible = not definition.is_empty() and not material
	var renewable := record.has("expires_at") and Economy.price(Economy.Action.RENEW, selected_id) > 0
	var expired := not Profile.is_active(record)
	detail_action.disabled = expired and (not renewable or not Economy.problem(profile, Economy.Action.RENEW, selected_id).is_empty())
	detail_action.text = ("Gia hạn · %d Xu khóa" % Economy.price(Economy.Action.RENEW, selected_id)) if expired else ("Tháo" if worn else "Mặc")
	secondary_action.visible = material or selected_id == Economy.FORGE_ITEM or (renewable and not expired)
	secondary_action.disabled = renewable and not Economy.problem(profile, Economy.Action.RENEW, selected_id).is_empty()
	secondary_action.text = "Gia hạn · %d Xu khóa" % Economy.price(Economy.Action.RENEW, selected_id) if renewable else "Mở Xưởng"
	if renewable and Economy.problem(profile, Economy.Action.RENEW, selected_id) == "Thiếu Xu khóa":
		detail_note.text = "Thiếu Xu khóa · Đổi tại Nạp Xu"


func _stats_text(definition: Dictionary) -> String:
	if definition.is_empty() or definition.get("kind") == "cosmetic":
		return ""
	if definition.has("combat"):
		var weapon: Dictionary = definition.combat
		return "%d sát thương  ·  %d–%d°" % [weapon.damage, weapon.angles[0], weapon.angles[1]]
	var stats := Economy.gear_stats(profile, {definition.slot_type: selected_id})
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
		return "Phủ lên ngoại hình đang mặc"
	if definition.kind == "cosmetic":
		return "Trang trí"
	var changed := draft.duplicate()
	changed[definition.slot_type] = selected_id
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
		elif Economy.problem(profile, Economy.Action.BUY, selected_id) == "Thiếu Xu khóa":
			wallet_requested.emit()
		elif not selected_id.is_empty():
			_confirm(Economy.Action.BUY)
		return
	var record := Profile.item_record(profile, selected_id)
	if record.is_empty():
		return
	if not Profile.is_active(record):
		_confirm(Economy.Action.RENEW)
		return
	var slot: String = Catalog.item(selected_id).slot_type
	if draft.get(slot) == selected_id:
		draft.erase(slot)
	else:
		draft[slot] = selected_id
	rig.play_swap()
	_refresh()


func _secondary() -> void:
	if Profile.item_record(profile, selected_id).has("expires_at"):
		_confirm(Economy.Action.RENEW)
	else:
		workshop_requested.emit()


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
	if visible:
		rig.advance(delta)
		preview.queue_redraw()


func _draw_preview() -> void:
	var center := preview.size * 0.5
	S.stage(preview, center, 63)
	rig.draw(preview, Vector2(center.x, preview.size.y - 19), 1.0, 26.0, 2.43)


func _draw_detail_stage() -> void:
	S.stage(detail_stage, detail_stage.size * 0.5, 39)
	if selected_id == MATERIAL:
		S.shard(detail_stage, detail_stage.size * 0.5)


func _draw_card(card: Button, index: int) -> void:
	var offset := page * cards.size() + index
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
	elif item_id == MATERIAL:
		S.shard(card, card.size * 0.5 - Vector2(5, 0))
		_draw_mark(card, "×%d" % int(profile.glass_shards), S.TEAL)
	else:
		var record := Profile.item_record(profile, item_id)
		_draw_item(card, definition, card.size * 0.5, Vector2(49, 37))
		if not Profile.is_active(record):
			_draw_mark(card, "Hết hạn", Color("#944a3a"))
		elif draft.get(definition.slot_type) == item_id:
			_draw_mark(card, "✓", S.TEAL)
		elif int(record.get("enhance_level", 0)) > 0:
			_draw_mark(card, "+%d" % int(record.enhance_level), Color("#91602b"))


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
