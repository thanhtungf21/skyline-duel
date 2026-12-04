extends Control

const S = preload("res://ui/player_ui.gd")
const UI = preload("res://ui/duel_ui.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const Level = preload("res://equipment/character_level.gd")
const Workshop = preload("res://ui/forge_panel.gd")
const EQUIPMENT = preload("res://ui/equipment.tscn")

signal page_changed(page: String)
signal profile_changed(profile: Dictionary)

const DESTINATIONS := [["bag", "Túi"], ["shop", "Cửa hàng"], ["forge", "Xưởng"], ["settings", "Cài đặt"]]
const CURRENCIES := [["gold", "Vàng", 165], ["premium", "Xu", 150], ["bound", "Xu khóa", 181]]
const NAVY := Color("#122a43")
const BRASS := Color("#dca85c")

var current_page := "home"
var profile: Dictionary
var browser: Control
var dim: ColorRect
var content: Panel
var identity: Button
var header_plate: Panel
var person_rig: Rig
var portrait: Panel
## Stat labels of the Person page, one per chip (SD-15 A1).
var stat_chips: Array[Label] = []
var wallet_chips: Array[Panel] = []
var wallet_values: Array[Label] = []
var toolbar := {}
var toolbar_panel: Panel
var workshop: Workshop
var workshop_item := ""
var guest_plate: Panel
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
	add_child(dim)
	dim.hide()
	browser = EQUIPMENT.instantiate()
	add_child(browser)
	browser.hide()
	browser.close_requested.connect(open.bind("home"))
	browser.profile_changed.connect(_accept_profile)
	browser.workshop_requested.connect(_open_workshop)
	browser.bag_requested.connect(_show_owned)
	_build_header()
	_build_toolbar()
	_accept_profile(profile)


func _build_header() -> void:
	header_plate = S.panel(self, Rect2(0, 0, 960, 46), NAVY, BRASS, 8)
	var title := S.heading(header_plate, Rect2(26, 0, 360, 46), "Skyline Duel", 28)
	title.add_theme_color_override("font_color", S.WHITE)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	guest_plate = S.panel(self, Rect2(59, 92, 187, 33), NAVY, BRASS, 12)
	guest_name = S.heading(guest_plate, Rect2(0, 0, 187, 30), "Khách P1", 17)
	guest_name.add_theme_color_override("font_color", S.WHITE)
	guest_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guest_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	guest_xp = UI.meter(guest_plate, Rect2(14, 27, 159, 3), BRASS)
	identity = S.button(self, Rect2(51, 393, 204, 38), "Nhân vật", S.PAPER)
	identity.add_theme_font_override("font", S.SERIF)
	identity.add_theme_font_size_override("font_size", 17)
	identity.pressed.connect(_toggle_person)
	var x := 424
	for currency in CURRENCIES:
		var chip := S.panel(self, Rect2(x, 8, currency[2], 30), S.PAPER, BRASS, 9)
		wallet_chips.append(chip)
		var row := _centered_row(chip, 5)
		var icon := _icon_slot(row, 19)
		icon.draw.connect(S.coin.bind(icon, Vector2(9.5, 9.5), currency[0]))
		wallet_values.append(_row_label(row, "", 14, S.INK))
		x += currency[2] + 8


func _build_toolbar() -> void:
	toolbar_panel = S.panel(self, Rect2(0, 474, 960, 66), NAVY, BRASS, 10)
	for index in range(DESTINATIONS.size()):
		var entry: Array = DESTINATIONS[index]
		var button := S.button(toolbar_panel, Rect2(10 + 236 * index, 8, 232, 50), "", NAVY, S.WHITE, Color("#42627a"))
		button.toggle_mode = true
		button.set("accessibility_name", entry[1])
		button.add_theme_stylebox_override("pressed", UI.panel_style(Color("#23615d"), BRASS, 8))
		var row := _centered_row(button, 9)
		var icon := _icon_slot(row, 20)
		icon.draw.connect(S.icon.bind(icon, entry[0], Vector2(10, 10), BRASS))
		_row_label(row, entry[1], 20, S.WHITE).add_theme_font_override("font", S.SERIF)
		button.pressed.connect(open.bind(entry[0]))
		toolbar[entry[0]] = button


func _centered_row(parent: Control, separation: int) -> HBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(center)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", separation)
	center.add_child(row)
	return row


func _icon_slot(row: HBoxContainer, side: int) -> Control:
	var icon := Control.new()
	icon.custom_minimum_size = Vector2(side, side)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	return icon


func _row_label(row: HBoxContainer, value: String, points: int, color: Color) -> Label:
	var title := S.label(row, Rect2(), value, points, color)
	title.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return title


func open(page: String) -> void:
	current_page = page
	_accept_profile(Profile.load_profile())
	for key in toolbar:
		toolbar[key].set_pressed_no_signal(key == page)
	var on_island := page in ["home", "person"]
	identity.visible = page == "home"
	guest_plate.visible = page == "home"
	header_plate.visible = on_island
	for chip in wallet_chips:
		chip.visible = page != "bag"
	toolbar_panel.visible = page != "bag"
	dim.visible = not on_island
	browser.hide()
	if is_instance_valid(content):
		remove_child(content)
		content.queue_free()
		content = null
	match page:
		"bag", "shop":
			browser.show_page(page == "shop", profile)
		"person":
			_build_person()
		"forge", "settings":
			_build_service(page)
	page_changed.emit(page)


func _open_workshop(item_id: String) -> void:
	workshop_item = item_id
	open("forge")


func _show_owned(item_id: String) -> void:
	open("bag")
	browser.show_owned(item_id)


func _toggle_person() -> void:
	open("home" if current_page == "person" else "person")


func _accept_profile(data: Dictionary) -> void:
	profile = data
	var xp := int(profile.get("xp", 0))
	var progress := Level.progress(xp)
	guest_name.text = "Khách P1 · Cấp %d" % Level.level_for_xp(xp)
	guest_xp.max_value = maxi(1, progress.y)
	guest_xp.value = guest_xp.max_value if progress.y == 0 else progress.x
	guest_xp.tooltip_text = "Tối đa" if progress.y == 0 else "KN %d / %d" % [progress.x, progress.y]
	for index in range(wallet_values.size()):
		var currency: Array = CURRENCIES[index]
		wallet_values[index].text = "%s %s" % [_format_balance(Economy.balance(profile, currency[0])), currency[1]]
	profile_changed.emit(data)


static func _format_balance(value: int) -> String:
	var digits := str(value)
	var result := ""
	while digits.length() > 3:
		result = "." + digits.right(3) + result
		digits = digits.left(digits.length() - 3)
	return digits + result


func _make_page(bounds: Rect2, title: String) -> Button:
	content = S.panel(self, bounds, S.PAPER, Color("#f5e6c7"), 14)
	move_child(content, header_plate.get_index())
	content.mouse_filter = Control.MOUSE_FILTER_STOP
	S.heading(content, Rect2(18, 8, bounds.size.x - 83, 38), title)
	var back := S.button(content, Rect2(bounds.size.x - 48, 11, 34, 34), "×")
	back.set("accessibility_name", "Đóng")
	back.pressed.connect(open.bind("home"))
	return back


func _build_person() -> void:
	var back := _make_page(Rect2(22, 84, 390, 382), "Nhân vật")
	var gear := Catalog.demo_loadout(Profile.loadout(profile))
	person_rig = Rig.new(Catalog.fitting_look(gear), UI.P1)
	portrait = S.panel(content, Rect2(16, 54, 159, 185), S.MINT)
	portrait.clip_contents = true
	portrait.draw.connect(_draw_person)
	S.label(content, Rect2(190, 55, 180, 28), "Khách P1", 18)
	# SD-15 B6 (Q3): a summary card. Every number comes from Economy.profile_summary, the same
	# call the bag's Character tab uses, so the two never disagree.
	var summary := Economy.profile_summary(profile, gear)
	var progress: Vector2i = summary.progress
	var level_text := S.label(content, Rect2(190, 84, 180, 24), "Cấp %d" % summary.level, 15, S.INK)
	level_text.text += " · KN tối đa" if progress.y == 0 else " · %d%%" % floori(100.0 * progress.x / progress.y)
	var xp_bar := UI.meter(content, Rect2(190, 110, 180, 8), BRASS)
	xp_bar.max_value = maxi(1, progress.y)
	xp_bar.value = xp_bar.max_value if progress.y == 0 else progress.x
	xp_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	xp_bar.tooltip_text = "KN tối đa" if progress.y == 0 else "KN %d / %d" % [progress.x, progress.y]
	var combat: Dictionary = summary.combat
	var derived := [["Sát thương", str(combat.damage)], ["HP tối đa", str(combat.get("max_hp", 0))],
		["Thể lực", str(summary.stamina)], ["Chí mạng", "%d%%" % roundi(combat.crit * 100)]]
	for index in range(derived.size()):
		var row := Rect2(190, 128 + index * 26, 180, 24)
		S.label(content, row, derived[index][0], 15, S.MUTED)
		var value := S.label(content, row, derived[index][1], 15, S.INK)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var stats: Dictionary = summary.stats
	var points := [["Công", stats.attack], ["Thủ", stats.defence], ["Nhanh", stats.agility], ["May", stats.luck]]
	stat_chips.clear()
	for index in range(points.size()):
		var at := Vector2(16 + (index % 2) * 179, 254 + floori(index / 2.0) * 38)
		var chip := S.panel(content, Rect2(at, Vector2(173, 32)), S.SAND)
		var value := S.label(chip, Rect2(6, 0, 161, 32), "%s %d" % points[index], 15)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		stat_chips.append(value)
	var bag := S.button(content, Rect2(16, 334, 175, 33), "Mở Túi", S.GOLD)
	bag.pressed.connect(func() -> void:
		open("bag")
		browser._set_bag_tab("clothes"))
	var settings := S.button(content, Rect2(200, 334, 174, 33), "Cài đặt")
	settings.pressed.connect(open.bind("settings"))
	back.grab_focus()


func _build_service(page: String) -> void:
	var back := _make_page(Rect2(16, 48, 928, 419), "Xưởng" if page == "forge" else "Cài đặt")
	if page == "forge":
		workshop = Workshop.new()
		workshop.position = Vector2(16, 46)
		workshop.initial_item = workshop_item
		workshop_item = ""
		workshop.changed.connect(_accept_profile)
		content.add_child(workshop)
	else:
		var card := S.panel(content, Rect2(20, 82, 888, 112), S.SAND)
		S.heading(card, Rect2(18, 12, 585, 35), "Giảm chuyển động", 21)
		S.label(card, Rect2(18, 48, 610, 38), "Giữ dáng đứng tĩnh và giảm rung, giật, chớp sáng.", 15, S.MUTED)
		reduce_motion = S.button(card, Rect2(662, 34, 198, 44), _motion_label(), S.MINT)
		reduce_motion.pressed.connect(_toggle_motion)
		service_status = S.label(content, Rect2(20, 219, 880, 32), "", 14, S.MUTED)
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
	S.stage(portrait, portrait.size * 0.5, 58)
	person_rig.draw(portrait, Vector2(78, 168), 1.0, 25.0, 2.23)


func _unhandled_key_input(event: InputEvent) -> void:
	if current_page != "home" and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		open("home")
