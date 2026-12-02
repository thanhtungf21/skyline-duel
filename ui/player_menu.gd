extends Control

const S = preload("res://ui/player_ui.gd")
const UI = preload("res://ui/duel_ui.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")
const EQUIPMENT = preload("res://ui/equipment.tscn")

signal page_changed(page: String)
signal profile_changed(profile: Dictionary)
signal duel_requested

const DESTINATIONS := [["home", "Sảnh"], ["person", "Nhân vật"], ["bag", "Túi"],
	["shop", "Cửa hàng"], ["forge", "Xưởng"], ["topup", "Nạp Xu"], ["settings", "Cài đặt"]]
const CURRENCIES := [["gold", "Vàng", 100], ["premium", "Xu", 90], ["bound", "Xu khóa", 120]]
const SLOT_NAMES := {"hat": "Mũ", "shirt": "Áo", "glasses": "Kính", "hair": "Tóc", "weapon": "Vũ khí",
	"outfit": "Bộ đồ", "pants": "Quần", "boots": "Giày"}

var current_page := "home"
var profile: Dictionary
var browser: Control
var dim: ColorRect
var content: Panel
var identity: Button
var header_plate: Panel
var identity_rig: Rig
var person_rig: Rig
var portrait: Panel
var wallet_values: Array[Label] = []
var toolbar := {}
var toolbar_panel: Panel
var service_status: Label
var reduce_motion: Button
var service_buttons := {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	profile = Profile.load_profile()
	Rig.reduced_motion = profile.get("reduced_motion", Rig.reduced_motion)
	identity_rig = Rig.new(Profile.loadout(profile), UI.P1)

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
	browser.workshop_requested.connect(open.bind("forge"))
	browser.wallet_requested.connect(open.bind("topup"))
	browser.bag_requested.connect(_show_owned)
	browser.room_requested.connect(duel_requested.emit)
	_build_header()
	_build_toolbar()
	_accept_profile(profile)


func _build_header() -> void:
	header_plate = S.panel(self, Rect2(19, 12, 922, 61), S.PINE, Color("#54837a"), 13)
	var wordmark := S.heading(header_plate, Rect2(215, 7, 302, 44), "Skyline Duel", 28)
	wordmark.add_theme_color_override("font_color", S.WHITE)
	identity = S.button(self, Rect2(22, 15, 198, 55), "", S.PINE, S.WHITE, Color("#54837a"))
	identity.set("accessibility_name", "Khách P1 · Nhân vật")
	identity.draw.connect(_draw_identity)
	S.label(identity, Rect2(57, 7, 122, 22), "Khách P1", 17, S.WHITE)
	S.label(identity, Rect2(57, 30, 131, 17), "Hồ sơ trên thiết bị", 12, Color("#d1e5d7"))
	identity.pressed.connect(_toggle_person)

	var x := 568
	for currency in CURRENCIES:
		var chip := S.panel(self, Rect2(x, 30, currency[2], 29), Color("#f1e8d4"), S.EDGE, 8)
		chip.draw.connect(S.coin.bind(chip, Vector2(15, 14.5), currency[0]))
		wallet_values.append(S.label(chip, Rect2(29, 0, currency[2] - 31, 29), "", 13))
		x += currency[2] + 5


func _build_toolbar() -> void:
	var bar := S.panel(self, Rect2(111, 475, 738, 54), S.PINE, Color("#426d64"), 14)
	toolbar_panel = bar
	for index in range(DESTINATIONS.size()):
		var entry: Array = DESTINATIONS[index]
		var button := S.button(bar, Rect2(7 + 104 * index, 4, 100, 46), "", S.PINE, S.WHITE, S.PINE)
		button.toggle_mode = true
		button.set("accessibility_name", entry[1])
		button.add_theme_stylebox_override("pressed", UI.panel_style(Color("#34776b"), Color("#6a9d90"), 8))
		button.add_theme_stylebox_override("hover_pressed", UI.panel_style(Color("#3b8175"), Color("#75a797"), 8))
		var color := S.GOLD if entry[0] == "topup" else S.WHITE
		button.draw.connect(S.icon.bind(button, entry[0], Vector2(50, 15), color))
		var title := S.label(button, Rect2(0, 26, 100, 18), entry[1], 13, color)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.pressed.connect(open.bind(entry[0]))
		toolbar[entry[0]] = button
	toolbar.home.set_pressed_no_signal(true)


func open(page: String) -> void:
	current_page = page
	_accept_profile(Profile.load_profile())
	for key in toolbar:
		toolbar[key].set_pressed_no_signal(key == page)
	var on_island := page in ["home", "person"]
	identity.visible = on_island
	header_plate.visible = on_island
	for value in wallet_values:
		var chip := value.get_parent() as Control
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
		"forge", "topup", "settings":
			_build_service(page)
	page_changed.emit(page)


func _show_owned(item_id: String) -> void:
	open("bag")
	browser.show_owned(item_id)


func _toggle_person() -> void:
	open("home" if current_page == "person" else "person")


func _accept_profile(data: Dictionary) -> void:
	profile = data
	identity_rig.loadout = Profile.loadout(profile)
	for index in range(wallet_values.size()):
		var currency: Array = CURRENCIES[index]
		wallet_values[index].text = "%d %s" % [Economy.balance(profile, currency[0]), currency[1]]
	profile_changed.emit(data)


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
	var back := _make_page(Rect2(22, 84, 390, 354), "Nhân vật")
	var gear := Profile.loadout(profile)
	person_rig = Rig.new(gear, UI.P1)
	portrait = S.panel(content, Rect2(16, 54, 159, 185), S.MINT)
	portrait.clip_contents = true
	portrait.draw.connect(_draw_person)
	S.label(content, Rect2(190, 55, 180, 28), "Khách P1", 18)
	S.label(content, Rect2(190, 84, 180, 23), "Hồ sơ trên thiết bị", 13, S.MUTED)
	S.label(content, Rect2(190, 113, 180, 22), "Bộ đang mặc", 14, S.TEAL)
	var worn_slots := ["hat", "hair", "glasses", "shirt", "weapon", "outfit"]
	if gear.has("frame"):
		worn_slots = ["hat", "hair", "glasses", "shirt", "pants", "boots", "weapon"]
	for index in range(worn_slots.size()):
		var slot: String = worn_slots[index]
		var item := Catalog.item(gear.get(slot, ""))
		S.label(content, Rect2(190, 133 + index * 16, 181, 16),
			item.get("name", "%s · Trống" % SLOT_NAMES[slot]), 13, S.INK)
	var stats := Economy.gear_stats(profile, gear)
	S.label(content, Rect2(16, 245, 354, 19), "Chỉ số cộng từ trang bị", 12, S.MUTED)
	var points := [["Công", stats.attack], ["Thủ", stats.defence], ["Nhanh", stats.agility], ["HP", stats.max_hp]]
	for index in range(points.size()):
		var chip := S.panel(content, Rect2(16 + index * 91, 266, 84, 30), S.SAND)
		S.label(chip, Rect2(8, 0, 70, 30), "%s  +%d" % points[index], 13)
	var bag := S.button(content, Rect2(16, 307, 175, 33), "Mở Túi", S.GOLD)
	bag.pressed.connect(open.bind("bag"))
	var settings := S.button(content, Rect2(200, 307, 174, 33), "Cài đặt")
	settings.pressed.connect(open.bind("settings"))
	back.grab_focus()


func _build_service(page: String) -> void:
	service_buttons.clear()
	var titles := {"forge": "Xưởng", "topup": "Nạp và đổi Xu", "settings": "Cài đặt"}
	var back := _make_page(Rect2(16, 14, 928, 447), titles[page])
	service_status = S.label(content, Rect2(21, 391, 880, 35), "", 14, S.MUTED)
	match page:
		"forge":
			var forge_fee := -int(Economy.CHANGES[Economy.Action.FORGE].gold)
			var craft_fee := -int(Economy.CHANGES[Economy.Action.CRAFT].gold)
			_service_card(20, "Rèn Mũ Trinh sát", "Cấp +%d / +%d · +%d Thủ mỗi cấp" % [
				Economy.level(profile), Economy.MAX_ENHANCE, Economy.DEFENCE_PER_LEVEL],
				"Rèn · %d Vàng" % forge_fee, Economy.Action.FORGE, Economy.FORGE_ITEM)
			_service_card(468, "Ghép Kính Lam", "Mảnh kính %d / %d · Vĩnh viễn" % [
				int(profile.glass_shards), Economy.SHARDS_PER_CRAFT],
				"Ghép · %d Vàng" % craft_fee, Economy.Action.CRAFT, Economy.CRAFT_ITEM)
		"topup":
			S.label(content, Rect2(20, 49, 880, 21), "Nạp mô phỏng miễn phí trên thiết bị", 13, S.MUTED)
			var pack := int(Economy.CHANGES[Economy.Action.TOP_UP].premium)
			_service_card(20, "Gói %d Xu" % pack, "Mệnh giá thử %d.000 ₫" % int(Economy.TOP_UP_VND / 1000.0),
				"Nạp thử · +%d Xu" % pack, Economy.Action.TOP_UP)
			var exchange := Economy.CHANGES[Economy.Action.EXCHANGE]
			_service_card(468, "Đổi sang Xu khóa", "Dùng để mua trang phục và gia hạn",
				"Đổi %d Xu → %d Xu khóa" % [-int(exchange.premium), int(exchange.bound)], Economy.Action.EXCHANGE)
		"settings":
			var card := S.panel(content, Rect2(20, 82, 888, 112), S.SAND)
			S.heading(card, Rect2(18, 12, 585, 35), "Giảm chuyển động", 21)
			S.label(card, Rect2(18, 48, 610, 38), "Giảm nhún, lắc, giật và chớp sáng của chibi.", 15, S.MUTED)
			reduce_motion = S.button(card, Rect2(662, 34, 198, 44), _motion_label(), S.MINT)
			reduce_motion.pressed.connect(_toggle_motion)
	back.grab_focus()


func _service_card(x: int, title: String, subtitle: String, action_text: String,
		action: Economy.Action, item_id := "") -> void:
	var card := S.panel(content, Rect2(x, 80, 438, 290), S.SAND)
	var stage := S.panel(card, Rect2(14, 13, 410, 119), S.MINT)
	stage.draw.connect(func() -> void:
		var center := stage.size * 0.5
		S.stage(stage, center, 45)
		if item_id.is_empty():
			S.coin(stage, center, "premium" if action == Economy.Action.TOP_UP else "bound", 31)
	)
	if not item_id.is_empty():
		var image := S.item_image(stage, Rect2(121, 13, 167, 93))
		S.show_item(image, Catalog.item(item_id))
	S.heading(card, Rect2(14, 139, 414, 37), title, 24)
	S.label(card, Rect2(14, 177, 414, 24), subtitle, 15, S.MUTED)
	var issue := Economy.problem(profile, action)
	S.label(card, Rect2(14, 207, 414, 24), issue, 14, S.MUTED)
	var button := S.button(card, Rect2(14, 237, 410, 36), action_text, S.GOLD)
	button.disabled = not issue.is_empty()
	button.pressed.connect(_perform.bind(action))
	service_buttons[action] = button


func _perform(action: Economy.Action) -> void:
	var result := Economy.transact(action)
	open(current_page)
	if result == OK:
		service_status.text = "Đã lưu giao dịch."
	else:
		var issue := Economy.problem(profile, action)
		service_status.text = "Giao dịch chưa được lưu." if issue.is_empty() else issue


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
	if identity.visible:
		identity_rig.advance(delta)
		identity.queue_redraw()
	if current_page == "person":
		person_rig.advance(delta)
		portrait.queue_redraw()


func _draw_identity() -> void:
	identity.draw_circle(Vector2(28, 27), 20, S.MINT, true, -1, true)
	identity_rig.draw(identity, Vector2(27, 46), 1.0, 26.0, 0.63)
	identity.draw_polyline(PackedVector2Array([Vector2(179, 23), Vector2(183, 27), Vector2(187, 23)]),
		S.WHITE, 1.6, true)


func _draw_person() -> void:
	S.stage(portrait, portrait.size * 0.5, 58)
	person_rig.draw(portrait, Vector2(78, 168), 1.0, 25.0, 2.23)


func _unhandled_key_input(event: InputEvent) -> void:
	if current_page != "home" and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		open("home")
