extends Control

const S = preload("res://ui/player_ui.gd")
const UI = preload("res://ui/duel_ui.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const GearRank = preload("res://equipment/gear_rank.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Level = preload("res://equipment/character_level.gd")
const Workshop = preload("res://ui/forge_panel.gd")
const ShopPanel = preload("res://ui/shop_panel.gd")
const EQUIPMENT = preload("res://ui/equipment.tscn")
## The bag script, for its SD-15 D8 palette (BAG_*) that the Person card shares.
const Bag = preload("res://ui/equipment.gd")
const Hud = preload("res://ui/lobby_hud.gd")
const Gate = preload("res://ui/feature_gate.gd")

signal page_changed(page: String)
signal profile_changed(profile: Dictionary)

## Bottom-right dock (SD-02 gate B round 2). Settings sits in the top-right gear instead.
const DOCK := [["bag", "bag", "Túi"], ["shop", "shop", "Cửa hàng"],
	["forge", "anvil", "Xưởng"]]
const CURRENCIES := [["gold", "Vàng"], ["premium", "Xu"], ["bound", "Xu khóa"]]
## Dock tiles after Xưởng for features not built yet (2026-12-15): used from anywhere once they exist,
## like the DDTank41 MainToolBar task and friend buttons. Locked, grey, and show "Sắp có" on hover or focus.
const SOON := [["quest", "scroll", "Nhiệm vụ"], ["friends", "friends", "Bạn bè"]]
## Right column: lobby-only modes that are not built yet. Locked through ui/feature_gate.gd like the
## SOON dock tiles: disabled, grey, "Sắp có" card on hover or focus, nothing on press.
const SIDE := [["event", "gift", "Sự kiện"], ["ranking", "trophy", "Xếp hạng"]]
const GRAYSCALE := preload("res://ui/grayscale.gdshader")
const NAVY := Color("#122a43")
const BRASS := Color("#dca85c")
## Share of the fitted size the character card draws its figure at (FigureStage.FIT_SHARE elsewhere).
const PERSON_SHARE := 1.0

## Waiting room (SD-02 phase 5): only the dock and its pages, no name plate, wallet, side column or
## gear; the room shows its own wallet and has Esc for leaving. Set before the node enters the tree.
var compact := false
## Where the Nhân vật tile stands; the other dock tiles follow it to the right.
var dock_origin := Vector2(512, 464)
const DOCK_STEP := 74.0
## Túi and Cửa hàng end at y 482 (equipment.gd BAG_WINDOW, shop_panel.gd); the dock stays on them in the
## strip below, shrunk so its captions fit, like the DDTank41 MainToolBar over its shop (SD-02, 2026-12-15).
const FULL_PAGES := ["bag", "shop"]
const FULL_DOCK_SCALE := 0.85
const FULL_DOCK_Y := 484.0
var current_page := "home"
## Open pages, bottom first. Every page is a modal over the lobby: closing one shows the page
## under it (Bag over Person, Workshop over Bag), and closing the last returns to the lobby as it was.
var page_stack: Array[String] = []
## Lobby control that had focus before the first page opened, given focus back on return.
var return_focus: Control
var profile: Dictionary
var browser: Control
## SD-16 shop, full screen like the bag.
var shop: ShopPanel
var dim: ColorRect
var content: Panel
var identity: Button
## Every HUD control lives here; pages are inserted just below it.
var hud_layer: Control
var person_tile: Button
var side_buttons := {}
var hint: Panel
var level_badge: Label
var person_rig: Rig
var portrait: Panel
var person_tier := 0
## Stat labels of the Person page, one per chip (SD-15 A1).
var stat_chips: Array[Label] = []
var wallet_chips: Array[Panel] = []
var wallet_values: Array[Label] = []
var toolbar := {}
var toolbar_panel: Panel
var workshop: Workshop
var workshop_item := ""
var guest_plate: Control
## Lobby name plate with level and a thin experience bar (SD-13 LV-4).
var guest_name: Label
var guest_xp: ProgressBar
var service_status: Label
var reduce_motion: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	profile = Profile.load_profile()
	Rig.reduced_motion = profile.get("reduced_motion", Rig.reduced_motion)

	dim = ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color("#122f2d", 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	# A click outside a covering page closes it, like any modal.
	dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			close_page())
	add_child(dim)
	dim.hide()
	browser = EQUIPMENT.instantiate()
	add_child(browser)
	browser.hide()
	browser.close_requested.connect(close_page)
	browser.profile_changed.connect(_accept_profile)
	browser.workshop_requested.connect(_open_workshop)
	browser.shop_requested.connect(_open_shop_item)
	shop = ShopPanel.new()
	add_child(shop)
	shop.hide()
	shop.close_requested.connect(close_page)
	shop.profile_changed.connect(_accept_profile)
	shop.bag_requested.connect(_show_owned)
	_build_header()
	_build_toolbar()
	_accept_profile(profile)
	if compact:
		_show("home")


func _build_header() -> void:
	hud_layer = Control.new()
	hud_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_layer)
	identity = Hud.bare_button(hud_layer, Rect2(10, 12, 64, 64), "Nhân vật")
	identity.tooltip_text = "Nhân vật"
	identity.draw.connect(_draw_identity)
	identity.pressed.connect(_toggle_person)
	for signal_name in ["mouse_entered", "mouse_exited", "focus_entered", "focus_exited"]:
		identity.connect(signal_name, identity.queue_redraw)
	level_badge = Hud.outlined(identity, Rect2(-4, 44, 24, 22), "1", 14, Hud.CREAM, 5)
	guest_plate = Control.new()
	guest_plate.position = Vector2(74, 14)
	guest_plate.size = Vector2(150, 44)
	guest_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(guest_plate)
	guest_name = Hud.outlined(guest_plate, Rect2(0, 0, 150, 28), "Khách P1", 18)
	guest_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	guest_xp = UI.meter(guest_plate, Rect2(0, 32, 120, 10), Color("#7ad46a"))
	guest_xp.add_theme_stylebox_override("background", Hud.style(Hud.GLASS, Hud.INK, 5))
	guest_xp.add_theme_stylebox_override("fill", Hud.style(Color("#7ad46a"), Color("#7ad46a"), 3, 2))
	guest_xp.mouse_filter = Control.MOUSE_FILTER_STOP
	for index in range(CURRENCIES.size()):
		var currency: Array = CURRENCIES[index]
		var chip := Panel.new()
		chip.position = Vector2(468 + 142 * index, 13)
		chip.size = Vector2(128, 26)
		chip.add_theme_stylebox_override("panel", Hud.style(Hud.GLASS, Color(1, 0.96, 0.86, 0.55), 13, 2, true))
		hud_layer.add_child(chip)
		wallet_chips.append(chip)
		var coin := Control.new()
		coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		coin.draw.connect(S.coin.bind(coin, Vector2(6, 13), currency[0], 14.0))
		chip.add_child(coin)
		var value := Hud.outlined(chip, Rect2(24, 0, 94, 26), "", 18, Hud.CREAM, 6)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		wallet_values.append(value)
	for index in range(SIDE.size()):
		var entry: Array = SIDE[index]
		var locked := not Gate.is_open(entry[0])
		var button := Hud.side_button(hud_layer, Vector2(918, 116 + 68 * index), entry[1], entry[2], locked)
		if locked:
			Gate.lock(button, entry[2])
			_grey_out(button)
		for signal_name in ["mouse_entered", "focus_entered"]:
			button.connect(signal_name, _show_hint.bind(button, entry[2]))
		for signal_name in ["mouse_exited", "focus_exited"]:
			button.connect(signal_name, _hide_hint.bind(button))
		side_buttons[entry[0]] = button
	hint = Hud.hint_card(hud_layer)


func _build_toolbar() -> void:
	toolbar_panel = Panel.new()
	toolbar_panel.position = dock_origin + Vector2(-14, 16)
	toolbar_panel.size = Vector2(DOCK_STEP * (DOCK.size() + SOON.size() + 1) + 12, 48)
	toolbar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toolbar_panel.add_theme_stylebox_override("panel", Hud.style(Color(0.08, 0.13, 0.2, 0.45), Color(1, 0.96, 0.86, 0.35), 14))
	hud_layer.add_child(toolbar_panel)
	hud_layer.move_child(toolbar_panel, 0)
	person_tile = Hud.dock_tile(hud_layer, dock_origin, "person", "Nhân vật")
	person_tile.toggle_mode = true
	person_tile.pressed.connect(_toggle_person)
	for index in range(DOCK.size()):
		var entry: Array = DOCK[index]
		var button := Hud.dock_tile(hud_layer, dock_origin + Vector2(DOCK_STEP * (index + 1), 0), entry[1], entry[2])
		button.toggle_mode = true
		button.pressed.connect(open_from_dock.bind(entry[0]))
		toolbar[entry[0]] = button
	for index in range(SOON.size()):
		var entry: Array = SOON[index]
		var at := dock_origin + Vector2(DOCK_STEP * (DOCK.size() + index + 1), 0)
		var button := Hud.dock_tile(hud_layer, at, entry[1], entry[2])
		if not Gate.is_open(entry[0]):
			Gate.lock(button, entry[2])
			_grey_out(button)
		toolbar[entry[0]] = button
	var settings := Hud.bare_button(hud_layer, Rect2(905, 6, 42, 42), "Cài đặt")
	settings.toggle_mode = true
	settings.tooltip_text = "Cài đặt"
	settings.draw.connect(func() -> void:
		var hot := Hud.is_hot(settings) or settings.button_pressed
		Hud.disc(settings, Vector2(21, 21), 20, Hud.GOLD if hot else Hud.BRASS, 2.0)
		Hud.disc(settings, Vector2(21, 21), 16, Color("#35536b"), 1.4)
		Hud.glyph(settings, "gear", Vector2(21, 21), 1.15))
	for signal_name in ["mouse_entered", "mouse_exited", "focus_entered", "focus_exited", "toggled"]:
		settings.connect(signal_name, settings.queue_redraw.unbind(1) if signal_name == "toggled" else settings.queue_redraw)
	settings.pressed.connect(open_from_dock.bind("settings"))
	toolbar["settings"] = settings
	# Tab and the arrows walk the dock left to right; a locked tile says why on hover or focus.
	var tiles := dock_tiles()
	for index in tiles.size():
		var tile: Button = tiles[index]
		if index > 0:
			tile.focus_previous = tile.get_path_to(tiles[index - 1])
			tile.focus_neighbor_left = tile.focus_previous
		if index < tiles.size() - 1:
			tile.focus_next = tile.get_path_to(tiles[index + 1])
			tile.focus_neighbor_right = tile.focus_next
		for signal_name in ["mouse_entered", "focus_entered"]:
			tile.connect(signal_name, _show_lock_reason.bind(tile))
		for signal_name in ["mouse_exited", "focus_exited"]:
			tile.connect(signal_name, _hide_hint.bind(tile))


## Nhân vật, Túi, Cửa hàng, Xưởng, then the locked Nhiệm vụ and Bạn bè, left to right.
func dock_tiles() -> Array[Button]:
	var tiles: Array[Button] = [person_tile]
	for entry in DOCK + SOON:
		tiles.append(toolbar[entry[0]])
	return tiles


## Black and white, caption included, for a feature that is not built yet.
static func _grey_out(button: Control) -> void:
	var material := ShaderMaterial.new()
	material.shader = GRAYSCALE
	button.material = material
	for child in button.get_children():
		if child is CanvasItem:
			child.use_parent_material = true


## Over a locked dock tile, the card above it carries the tile's tooltip (the reason it is locked).
func _show_lock_reason(tile: Button) -> void:
	if not tile.disabled or tile.tooltip_text.is_empty():
		return
	var width := Hud.hint_width(tile.tooltip_text)
	var anchor := tile.get_global_rect()
	hint.size = Vector2(width, 24)
	hint.global_position = Vector2(clampf(anchor.get_center().x - width / 2.0, 4.0, size.x - width - 4.0),
		anchor.position.y - 28.0).round()
	hint.get_node("Text").text = tile.tooltip_text
	hint.show()


## Normal place and size over the lobby, the room and the windowed pages; on Túi and Cửa hàng the
## dock keeps its x and moves down into the strip under the page at FULL_DOCK_SCALE.
func _place_dock(full_screen: bool) -> void:
	var scale := FULL_DOCK_SCALE if full_screen else 1.0
	# The left edge of the Nhân vật tile stays put; the rest of the dock shrinks towards it.
	var left := dock_origin.x - 12.0
	var top := FULL_DOCK_Y if full_screen else dock_origin.y
	toolbar_panel.position = Vector2(left - 2.0 * scale, top + 16.0 * scale)
	toolbar_panel.scale = Vector2.ONE * scale
	var tiles := dock_tiles()
	for index in tiles.size():
		tiles[index].position = Vector2(left + DOCK_STEP * index * scale, top)
		tiles[index].scale = Vector2.ONE * scale


func _draw_identity() -> void:
	var center := Vector2(32, 32)
	var hot := Hud.is_hot(identity) or current_page == "person"
	identity.draw_circle(center + Vector2(0, 2), 29, Hud.SHADOW, true, -1, true)
	Hud.disc(identity, center, 28, Hud.GOLD if hot else Hud.BRASS, 2.0)
	Hud.disc(identity, center, 23, Color("#9fd7ef"), 1.6)
	Hud.glyph(identity, "person", center + Vector2(0, 3), 1.7)
	Hud.disc(identity, Vector2(8, 54), 11, Color("#2f6fb5"), 2.0)


func _show_hint(button: Control, mode: String) -> void:
	var text := "Sắp có · %s" % mode
	var width := Hud.hint_width(text)
	var anchor := button.get_global_rect()
	hint.size = Vector2(width, 24)
	hint.global_position = Vector2(anchor.position.x - width - 2, anchor.position.y + 20).round()
	hint.get_node("Text").text = text
	hint.show()


func _hide_hint(button: Control) -> void:
	if not button.has_focus() and not button.is_hovered():
		hint.hide()


func open(page: String) -> void:
	if page == "home":
		page_stack.clear()
	elif page_stack.has(page):
		page_stack.resize(page_stack.find(page) + 1)
	else:
		if page_stack.is_empty():
			return_focus = get_viewport().gui_get_focus_owner()
		page_stack.append(page)
	_show(page)


## Dock and gear pages are peers: one replaces another, and only the Person card, which leaves the
## lobby in view, stays underneath. Links inside a page (Mở Túi, Mở Xưởng) stack with open().
func open_from_dock(page: String) -> void:
	# Pressing the tile of the page on top closes it, like its × (SD-02 phase 6).
	if page == current_page and not page_stack.is_empty():
		close_page()
		return
	if not page_stack.is_empty():
		var base := page_stack.slice(0, 1) if page_stack[0] == "person" and page != "person" else []
		if page_stack.has(page):
			base = page_stack.slice(0, page_stack.find(page))
		page_stack.assign(base)
	open(page)


## Closes the top page and shows the one under it, or the lobby when none is left.
func close_page() -> void:
	if not page_stack.is_empty():
		page_stack.pop_back()
	_show("home" if page_stack.is_empty() else page_stack[-1])


func _show(page: String) -> void:
	current_page = page
	_accept_profile(Profile.load_profile())
	for key in toolbar:
		toolbar[key].set_pressed_no_signal(key == page)
		toolbar[key].queue_redraw()
	var on_island := page in ["home", "person"]
	identity.visible = page == "home"
	guest_plate.visible = page == "home"
	var full_screen := page in FULL_PAGES
	for chip in wallet_chips:
		chip.visible = not full_screen
	for key in side_buttons:
		side_buttons[key].visible = on_island
	hint.hide()
	_place_dock(full_screen)
	person_tile.set_pressed_no_signal(page == "person")
	person_tile.queue_redraw()
	# The shop panel reaches the top edge; its × would sit under the gear.
	toolbar.settings.visible = page not in ["bag", "shop"]
	if compact:
		identity.visible = false
		guest_plate.visible = false
		toolbar.settings.visible = false
		for chip in wallet_chips:
			chip.visible = false
		for key in side_buttons:
			side_buttons[key].visible = false
	dim.visible = not on_island
	browser.hide()
	shop.hide()
	if is_instance_valid(content):
		remove_child(content)
		content.queue_free()
		content = null
	match page:
		"bag":
			browser.show_page(profile)
		"shop":
			shop.show_page(profile)
		"person":
			_build_person()
		"forge", "settings":
			_build_service(page)
	page_changed.emit(page)
	if page == "home" and is_instance_valid(return_focus) and return_focus.is_visible_in_tree() \
			and return_focus.focus_mode != Control.FOCUS_NONE:
		return_focus.grab_focus()
	if page == "home":
		return_focus = null


func _open_workshop(item_id: String) -> void:
	workshop_item = item_id
	open("forge")


func _open_shop_item(item_id: String) -> void:
	open("shop")
	shop.open_supply(item_id)


func _show_owned(item_id: String) -> void:
	open("bag")
	browser.show_owned(item_id)


func _toggle_person() -> void:
	if current_page == "person":
		close_page()
	else:
		open("person")


func _accept_profile(data: Dictionary) -> void:
	profile = data
	var xp := int(profile.get("xp", 0))
	var progress := Level.progress(xp)
	guest_name.text = "Khách P1"
	level_badge.text = str(Level.level_for_xp(xp))
	identity.set("accessibility_name", "Nhân vật · Khách P1 · Cấp %d" % Level.level_for_xp(xp))
	guest_xp.max_value = maxi(1, progress.y)
	guest_xp.value = guest_xp.max_value if progress.y == 0 else progress.x
	guest_xp.tooltip_text = "Tối đa" if progress.y == 0 else "KN %d / %d" % [progress.x, progress.y]
	for index in range(wallet_values.size()):
		var currency: Array = CURRENCIES[index]
		var amount := _format_balance(Economy.balance(profile, currency[0]))
		wallet_values[index].text = amount
		wallet_chips[index].tooltip_text = "%s %s" % [currency[1], amount]
		wallet_chips[index].set("accessibility_name", "%s %s" % [currency[1], amount])
	profile_changed.emit(data)


static func _format_balance(value: int) -> String:
	var digits := str(value)
	var result := ""
	while digits.length() > 3:
		result = "." + digits.right(3) + result
		digits = digits.left(digits.length() - 3)
	return digits + result


func _make_page(bounds: Rect2, title: String, bag_theme := false) -> Button:
	if bag_theme:
		return _make_bag_page(bounds, title)
	content = S.panel(self, bounds, S.PAPER, Color("#f5e6c7"), 14)
	move_child(content, hud_layer.get_index())
	content.mouse_filter = Control.MOUSE_FILTER_STOP
	S.heading(content, Rect2(18, 8, bounds.size.x - 83, 38), title)
	var back := S.button(content, Rect2(bounds.size.x - 48, 11, 34, 34), "×")
	back.set("accessibility_name", "Đóng")
	back.pressed.connect(close_page)
	return back


## SD-15: Person, Workshop and Settings in the bag's frame: tan wood, a striped awning with the title,
## a cream plate for the content and a red × (ui/wood_kit.gd).
func _make_bag_page(bounds: Rect2, title: String) -> Button:
	content = Bag.bag_window(self, bounds)
	move_child(content, hud_layer.get_index())
	content.draw.connect(func() -> void:
		content.draw_style_box(Bag.K.field_style(Bag.K.PAPER),
			Rect2(8, 48, content.size.x - 16, content.size.y - 56)))
	Bag.bag_title(content, title).add_theme_font_size_override("font_size", 22)
	var back := Bag.bag_close(content, "Đóng")
	back.pressed.connect(close_page)
	return back


func _build_person() -> void:
	# SD-15: same wood, parchment and gold as the bag window, so the card reads as its summary.
	# In the waiting room the dock sits bottom left, under where the card stands in the lobby: lift it clear.
	var back := _make_page(Rect2(22, 40 if compact else 76, 390, 398), "Nhân vật", true)
	var gear := Catalog.demo_loadout(Profile.loadout(profile))
	person_rig = Rig.new(Catalog.fitting_look(gear), UI.P1)
	person_rig.hidden = Profile.hidden_slots(profile)
	person_tier = GearRank.tier_of(profile, gear)
	portrait = S.panel(content, Rect2(16, 56, 159, 185), Bag.BAG_SLOT, Bag.BAG_SLOT_EDGE)
	portrait.clip_contents = true
	portrait.draw.connect(_draw_person)
	S.heading(content, Rect2(190, 54, 180, 30), "Khách P1", 19).add_theme_color_override("font_color", Bag.BAG_INK)
	# SD-15 B6 (Q3): a summary card. Every number comes from Economy.profile_summary, the same
	# call the bag's Character tab uses, so the two never disagree.
	var summary := Economy.profile_summary(profile, gear)
	var progress: Vector2i = summary.progress
	var level_text := S.label(content, Rect2(190, 84, 180, 24), "Cấp %d" % summary.level, 15, Bag.BAG_INK)
	level_text.text += " · KN tối đa" if progress.y == 0 else " · %d%%" % floori(100.0 * progress.x / progress.y)
	var xp_bar := UI.meter(content, Rect2(190, 110, 180, 8), Bag.BAG_GOLD)
	xp_bar.add_theme_stylebox_override("background", UI.panel_style(Bag.BAG_CHIP, Bag.BAG_TITLE_BAR, 4))
	xp_bar.max_value = maxi(1, progress.y)
	xp_bar.value = xp_bar.max_value if progress.y == 0 else progress.x
	xp_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	xp_bar.tooltip_text = "KN tối đa" if progress.y == 0 else "KN %d / %d" % [progress.x, progress.y]
	var combat: Dictionary = summary.combat
	# 2026-12-18: the same names, order and Lực chiến as the bag's totals plate (Bag.DERIVED,
	# Bag.TOTAL_STATS), so the two screens read alike. Chí mạng stays in the May mắn tooltip, as in the bag.
	var derived := {"power": str(summary.power), "damage": str(combat.damage),
		"armor": "%d%%" % roundi(combat.armor * 100), "max_hp": str(combat.get("max_hp", 0)), "stamina": str(summary.stamina)}
	var plaques := [["power", "Lực chiến", Bag.BAG_GOLD]] + Bag.DERIVED
	for index in range(plaques.size()):
		# Same coloured plaques as the bag's bars; Lực chiến first, in the bag's gold.
		var key: String = plaques[index][0]
		var row := Rect2(190, 124 + index * 24, 180, 22)
		var tint: Color = plaques[index][2] if key == "power" else S.STAT_TINTS[key]
		var style := UI.panel_style(tint, Color.TRANSPARENT, 5)
		style.content_margin_left = 8
		# Lực chiến: gold with dark ink, like the bag's gold box and the level badge.
		var ink := Bag.BAG_INK if key == "power" else S.WHITE
		var name := S.label(content, row, plaques[index][1], 15, ink)
		name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name.add_theme_stylebox_override("normal", style)
		var value := S.label(content, Rect2(row.position, row.size - Vector2(8, 0)), derived[key], 15, ink)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var stats: Dictionary = summary.stats
	stat_chips.clear()
	for index in range(Bag.TOTAL_STATS.size()):
		# Plain caption on the left and the total on the right: a read-only row, not a button.
		var key: String = Bag.TOTAL_STATS[index][0]
		var at := Vector2(16 + (index % 2) * 179, 254 + floori(index / 2.0) * 38)
		var chip := S.panel(content, Rect2(at, Vector2(173, 32)), Bag.BAG_SLOT, Bag.BAG_SLOT_EDGE, 6)
		var caption := S.label(chip, Rect2(12, 0, 96, 32), Bag.TOTAL_STATS[index][1], 15, Bag.BAG_MUTED)
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var value := S.label(chip, Rect2(100, 0, 61, 32), str(stats[key]), 16, Bag.BAG_INK)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		value.set_meta("caption", caption)
		stat_chips.append(value)
	var bag := Bag.bag_button(content, Rect2(16, 342, 175, 34), "Mở Túi", 15, true)
	bag.pressed.connect(func() -> void:
		open("bag")
		browser._set_bag_tab("clothes"))
	var settings := Bag.bag_button(content, Rect2(200, 342, 174, 34), "Cài đặt", 15)
	settings.pressed.connect(open.bind("settings"))
	back.grab_focus()


func _build_service(page: String) -> void:
	var back := _make_page(Rect2(16, 48, 928, 419), "Xưởng" if page == "forge" else "Cài đặt", true)
	if page == "forge":
		workshop = Workshop.new()
		workshop.position = Vector2(16, 50)
		workshop.initial_item = workshop_item
		workshop_item = ""
		workshop.changed.connect(_accept_profile)
		workshop.shop_requested.connect(_open_shop_item)
		content.add_child(workshop)
	else:
		var card := S.panel(content, Rect2(20, 62, 888, 112), Bag.BAG_SLOT, Bag.BAG_SLOT_EDGE)
		S.heading(card, Rect2(18, 12, 585, 35), "Giảm chuyển động", 21).add_theme_color_override("font_color", Bag.BAG_INK)
		S.label(card, Rect2(18, 48, 610, 38), "Giữ dáng đứng tĩnh và giảm rung, giật, chớp sáng.", 15, Bag.BAG_MUTED)
		reduce_motion = Bag.bag_button(card, Rect2(662, 34, 198, 44), _motion_label(), 15, true)
		reduce_motion.pressed.connect(_toggle_motion)
		service_status = S.label(content, Rect2(20, 190, 880, 32), "", 14, Bag.BAG_MUTED)
	back.grab_focus()


func _motion_label() -> String:
	return "Giảm chuyển động · %s" % ("Bật" if Rig.reduced_motion else "Tắt")


func _toggle_motion() -> void:
	var enabled := not Rig.reduced_motion
	if Profile.save_reduced_motion(enabled) != OK:
		service_status.text = "Không lưu được cài đặt."
		return
	Rig.reduced_motion = enabled
	_accept_profile(Profile.load_profile())
	reduce_motion.text = _motion_label()
	service_status.text = "Đã lưu cài đặt."


func _process(delta: float) -> void:
	if current_page == "person":
		person_rig.advance(delta)
		portrait.queue_redraw()


func _draw_person() -> void:
	# Same framing, parchment floor and rank light as the bag preview, but drawn at the full fitted
	# size so the figure stands about 70% of the portrait high (playtest 2026-12-14, SD-02).
	var fit := Stage.layout(Rect2(Vector2.ZERO, portrait.size), Stage.DEFAULT_MAX_SCALE, PERSON_SHARE)
	Stage.disc(portrait, fit, Bag.BAG_PARCH, Bag.BAG_SLOT_EDGE)
	Stage.draw(portrait, person_rig, fit, person_tier, {"hide_shadow": true})


func _unhandled_key_input(event: InputEvent) -> void:
	if current_page != "home" and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close_page()
