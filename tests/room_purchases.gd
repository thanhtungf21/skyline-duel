extends SceneTree
## SD-02 1.4: what the room says it will charge is what leaves the wallet, and each seat enters the
## match with exactly the uses of the bag its mode carries. Every case starts a fresh room, presses
## Bắt đầu, and prints the wallet before/after and the bought uses per seat as the evidence record.
## Run: godot --headless --path . --script res://tests/room_purchases.gd

const Rules = preload("res://battle/match_rules.gd")
const Room = preload("res://ui/room_state.gd")
const Profile = preload("res://equipment/profile.gd")
const Economy = preload("res://equipment/economy.gd")

const SINGLE := 0
const PRACTICE := 1
const CHALLENGE := 2
const F := Rules.Item.FREEZE
const T := Rules.Item.TELEPORT
const N := Rules.Item.NUCLEAR
const START_GOLD := 1000

## name, mode, P1 picks, P2 picks, expected uses P1, expected uses P2 (empty = no bought items).
const CASES := [
	["Khiêu chiến · 0 món", CHALLENGE, [], [], {}, {}],
	["Khiêu chiến · 2 món P1", CHALLENGE, [F, T], [], {F: 1, T: 1}, {}],
	["Khiêu chiến · 1 món mỗi bên", CHALLENGE, [F], [N], {F: 1}, {N: 1}],
	["Khiêu chiến · 2 Băng P1", CHALLENGE, [F, F], [], {F: 2}, {}],
	["Trận đơn · túi P2 từ Khiêu chiến", SINGLE, [T], [F], {T: 1}, {}],
	["Trận đơn · chỉ túi P2", SINGLE, [], [F], {}, {}],
	["Phòng tập · cả hai túi", PRACTICE, [F], [N], {}, {}],
]

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel Purchases/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	print("| Ca | Báo trừ | Ví trước | Ví sau | Chênh | Lượt P1 | Lượt P2 |")
	print("| --- | --- | --- | --- | --- | --- | --- |")
	for entry: Array in CASES:
		await _run_case(entry)
	_finish(1 if failed else 0)


func _run_case(entry: Array) -> void:
	var title: String = entry[0]
	var mode: int = entry[1]
	Profile.update(func(profile: Dictionary) -> Error:
		profile.wallet.gold = START_GOLD
		return OK)
	change_scene_to_file("res://ui/hub.tscn")
	var room := await _wait_for("Hub")
	# Picks are made in Khiêu chiến, where both bags are open, then the room moves to the case's mode.
	room._select_mode(CHALLENGE)
	for seat in 2:
		room._select_purchase_seat(seat)
		for item: int in entry[2 + seat]:
			room._add_purchase(item)
	room._select_mode(mode)
	var announced := int(room.wallet_label.text.get_slice("Trừ khi vào: ", 1))
	var before := Economy.balance(Profile.load_profile(), "gold")
	if mode == CHALLENGE:
		room.guest_ready_button.pressed.emit()
	_check(not room.play_button.disabled, "%s: Bắt đầu is open (%s)" % [title, room.play_caption.text])
	room.play_button.pressed.emit()
	for frame in 240:
		if current_scene != room:
			break
		room.state.search_seconds = 0.0
		if room.state.phase == Room.Phase.COUNTDOWN:
			room.state.countdown = minf(room.state.countdown, 0.02)
		await process_frame
	var arena := await _wait_for("Arena")
	var after := Economy.balance(Profile.load_profile(), "gold")
	var uses: Array = [{}, {}]
	if arena.match_state.purchased_items:
		# SD-02 4.3: the arena keeps the bag slot by slot; count each bought item over its slots.
		for seat in 2:
			for item: int in arena.match_state.bags[seat]:
				if item >= 0:
					uses[seat][item] = uses[seat].get(item, 0) + 1
	print("| %s | %d | %d | %d | %d | %s | %s |" % [title, announced, before, after, before - after, _uses_text(uses[0]), _uses_text(uses[1])])
	_check(before - after == announced, "%s: the wallet drops by the announced %d" % [title, announced])
	for seat in 2:
		_check(_bought(uses[seat]) == entry[4 + seat],
			"%s: P%d enters with %s, expected %s" % [title, seat + 1, _uses_text(uses[seat]), _uses_text(entry[4 + seat])])
	_check(mode != PRACTICE or not arena.match_state.purchased_items, "%s: practice carries no bought items" % title)


## Bought uses only: drop items left at zero so {} compares equal to an empty bag.
func _bought(charges: Dictionary) -> Dictionary:
	var result := {}
	for item: int in charges:
		if int(charges[item]) > 0:
			result[item] = int(charges[item])
	return result


func _uses_text(charges: Dictionary) -> String:
	var names := {F: "Băng", T: "Bay", N: "Hạt nhân"}
	var parts: Array[String] = []
	for item: int in _bought(charges):
		parts.append("%s ×%d" % [names.get(item, str(item)), charges[item]])
	return "—" if parts.is_empty() else ", ".join(parts)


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
		print("PASS: room purchase preview, payment and carried uses agree in every mode (SD-02 1.4)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
