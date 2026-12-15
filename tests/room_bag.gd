extends SceneTree
## SD-02 1.3: P1 fights with the weapon worn in the gear bag and P2 with Sấm Sét. With no weapon worn,
## Bắt đầu stays locked in every mode and the hint line says where to equip one. The carry bag reads
## empty, picked, full and locked apart: a fourth pick changes nothing, and slot numbers are positions.
## Run: godot --headless --path . --script res://tests/room_bag.gd

const Room = preload("res://ui/room_state.gd")
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Rules = preload("res://battle/match_rules.gd")
const Hub = preload("res://ui/hub.gd")

const SINGLE := 0
const PRACTICE := 1
const CHALLENGE := 2

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Room Bag/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	await _check_weapons()
	await _check_bag_slots()
	await _check_locked_bag()
	await _check_no_weapon()
	_finish(1 if failed else 0)


func _open_room() -> Node:
	change_scene_to_file("res://ui/hub.tscn")
	var room := await _wait_for("Hub")
	if not room.has_method("_select_mode"):
		# hub.gd failed to load: stop here instead of passing over script errors.
		_check(false, "hub.gd did not load")
		_finish(1)
		await create_timer(10.0).timeout
	return room


func _check_weapons() -> void:
	var room := await _open_room()
	room._select_mode(CHALLENGE)
	await process_frame
	var worn: String = Catalog.demo_loadout(Profile.loadout(Profile.load_profile())).get("weapon", "")
	_check(not worn.is_empty() and room.fighter_loadouts[0].get("weapon") == worn, "P1 fights with the worn weapon")
	_check(room.fighter_loadouts[1].get("weapon") == "weapon_lightning", "P2 fights with Sấm Sét")
	var tips: Array = []
	for card: Control in room.seat_cards:
		if card.visible and card.get_node("Weapon").visible:
			tips.append(card.get_node("Weapon").tooltip_text)
	var p1_name: String = Catalog.item(worn).get("name", "")
	var p2_name: String = Catalog.item("weapon_lightning").get("name", "")
	_check(tips.has("%s · đổi trong Túi" % p1_name), "P1's card names the worn weapon: %s" % [tips])
	_check(tips.has("%s · vũ khí mặc định của P2" % p2_name) and p2_name == "Sấm Sét", "P2's card names Sấm Sét: %s" % [tips])


func _check_bag_slots() -> void:
	var room := await _open_room()
	room._select_mode(CHALLENGE)
	await process_frame
	var slot_one: Button = room.purchase_buttons[0]
	_check(room.bag_count_label.text == "Mang vào trận · 0/3 món" and slot_one.text == "+"
		and slot_one.tooltip_text.begins_with("Ô 1/3 túi P1 · trống")
		and slot_one.get("accessibility_name") == "Ô 1/3 túi P1: trống", "An empty slot reads as empty, numbered by position")
	room._add_purchase(Rules.Item.FREEZE)
	_check(room.purchased_loadouts[0] == [Rules.Item.FREEZE, -1, -1] and slot_one.text == ""
		and slot_one.get_node("Icon").texture != null and slot_one.tooltip_text == "Ô 1/3 túi P1 · Băng · bấm để bỏ"
		and room.bag_count_label.text == "Mang vào trận · 1/3 món", "A pick fills the first slot and reads as picked")
	room._add_purchase(Rules.Item.TELEPORT)
	room._add_purchase(Rules.Item.NUCLEAR)
	var full := [Rules.Item.FREEZE, Rules.Item.TELEPORT, Rules.Item.NUCLEAR]
	_check(room.purchased_loadouts[0] == full and room.bag_count_label.text == "Mang vào trận · 3/3 · đầy"
		and room.bag_count_label.get_theme_color("font_color") == room.Bag.BAG_ORANGE
		and room.purchase_status.text == "Túi P1 đã đầy · bấm ô đang mang để bỏ bớt."
		and _shop_dimmed(room, true), "A full bag says so before the fourth pick")
	var due: String = room.wallet_label.text
	room._add_purchase(Rules.Item.FREEZE)
	_check(room.purchased_loadouts[0] == full and room.wallet_label.text == due
		and room.purchase_status.text == "Túi P1 đã đầy · bấm ô đang mang để bỏ bớt.", "A fourth pick changes nothing")
	room._remove_purchase(0, 1)
	_check(room.purchased_loadouts[0] == [Rules.Item.FREEZE, -1, Rules.Item.NUCLEAR]
		and room.bag_count_label.text == "Mang vào trận · 2/3 món"
		and _shop_dimmed(room, false)
		and room.purchase_status.text.begins_with("Bấm món để thêm"), "Taking one out frees its slot and the shop")
	room._add_purchase(Rules.Item.TELEPORT)
	_check(room.purchased_loadouts[0] == full and room.purchase_buttons[1].get("accessibility_name") == "Ô 2/3 túi P1: Bay",
		"The next pick fills the freed position")


func _check_locked_bag() -> void:
	var room := await _open_room()
	room._select_mode(CHALLENGE)
	await process_frame
	room.purchase_seat_buttons[1].pressed.emit()
	room._add_purchase(Rules.Item.FREEZE)
	_check(room.bag_title.text == "Túi của P2" and room.purchased_loadouts[1] == [Rules.Item.FREEZE, -1, -1]
		and room.bag_count_label.text == "Mang vào trận · 1/3 món", "P2's bag is its own")
	room.guest_ready_button.pressed.emit()
	await process_frame
	room._add_purchase(Rules.Item.NUCLEAR)
	room._remove_purchase(1, 0)
	_check(room.bag_lock.visible and room.bag_lock_text.text == "P2 đã chuẩn bị\nHủy chuẩn bị để đổi"
		and room.bag_lock.mouse_filter == Control.MOUSE_FILTER_STOP
		and room.purchased_loadouts[1] == [Rules.Item.FREEZE, -1, -1], "Ready P2's bag is locked and says how to change it")
	room.purchase_seat_buttons[0].pressed.emit()
	_check(not room.bag_lock.visible, "P1's bag stays open while P2 is ready")


func _check_no_weapon() -> void:
	var profile := Profile.load_profile()
	var draft := Profile.loadout(profile)
	draft.erase("weapon")
	_check(Profile.save_loadout(profile, draft) == OK, "The test profile takes the weapon off")
	var room := await _open_room()
	_check(not room.fighter_loadouts[0].has("weapon"), "With no weapon worn P1 has none in the room")
	for kind in [SINGLE, CHALLENGE, PRACTICE]:
		room._select_mode(kind)
		if kind == CHALLENGE:
			room.guest_ready_button.pressed.emit()
		await process_frame
		_check(room.play_button.disabled and room.play_caption.text == Hub.NO_WEAPON
			and room.hint_label.text.replace("\n", " ") == Hub.NO_WEAPON_HELP.replace("\n", " ") and room.play_button.tooltip_text == Hub.NO_WEAPON_HELP,
			"Mode %d locks Bắt đầu and says where to equip a weapon" % kind)
		room._on_main_pressed()
		_check(room.state.phase == Room.Phase.WAITING and room.toast.visible, "Mode %d does not start without a weapon" % kind)
	_check(Hub.NO_WEAPON_HELP.contains("Túi") and Hub.NO_WEAPON_HELP.contains("Trang bị"),
		"The hint points to the gear bag (the dock's Túi), not the room's item bag")


## The shop dims and its tooltips point at the full bag exactly when the viewed bag is full.
func _shop_dimmed(room: Node, full: bool) -> bool:
	for shop: Button in room.purchase_shop_buttons:
		if (shop.modulate.a < 1.0) != full or shop.tooltip_text.begins_with("Túi P1 đã đầy") != full:
			return false
	return true


func _wait_for(scene_name: String) -> Node:
	for frame in 120:
		await process_frame
		if is_instance_valid(current_scene) and current_scene.name == scene_name and not current_scene.is_queued_for_deletion():
			return current_scene
	_check(false, "Scene %s did not open" % scene_name)
	return current_scene


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: room weapons, missing weapon and carry slots read apart (SD-02 1.3)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
