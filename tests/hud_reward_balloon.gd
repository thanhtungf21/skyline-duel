extends SceneTree
## SD-02 phase 4.4: reward balloon regression on the reworked HUD (minimap 4.1, camera 4.2, bag slots 4.3).
## A floating balloon has its own minimap mark, unlike P2 and the impact mark. A bullet that picks it clears
## the mark, plays the reward and frames the free slot for the seat that owns it, only on that seat's turns.
## Using the free item or playing again clears the frame and the reward line (Q7). Practice and a duel with
## items off never float a balloon nor frame a slot.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_reward_balloon.gd

const Profile = preload("res://equipment/profile.gd")
const Hud = preload("res://ui/match_hud.gd")
const Rules = preload("res://battle/match_rules.gd")
const UI = preload("res://ui/duel_ui.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Reward Balloon/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	var duel := await _arena(false, true)
	await _check_duel(duel)
	duel.queue_free()
	await _frames(2)
	var practice := await _arena(true, true)
	await _check_quiet(practice, "Practice")
	practice.queue_free()
	await _frames(2)
	var no_items := await _arena(false, false)
	await _check_quiet(no_items, "A duel with items off")
	no_items.queue_free()
	await _frames(2)
	_finish(1 if failed else 0)


func _arena(practice: bool, items: bool) -> Node:
	var arena: Node = load("res://battle/wind_temple.tscn").instantiate()
	arena.practice = practice
	arena.duel_items_enabled = items
	root.add_child(arena)
	await _frames(2)
	arena.intro_remaining = 0.0
	arena.match_state.wind = 0.0
	await _frames(2)
	return arena


func _check_duel(arena: Node) -> void:
	var hud: Hud = arena.hud
	var state: Rules = arena.match_state
	if state.active != 0:
		_pass_until(arena, 0)
	_check(_distance(Hud.BALLOON_MARK, UI.PLAYERS[1]) > 0.4 and _distance(Hud.BALLOON_MARK, Hud.MAP_SHOT) > 0.4,
		"The balloon mark colour is far from P2 and the white impact X")

	# The balloon floats on the start of a turn after damage; the arena blooms it and the minimap marks it.
	var spawned := false
	for attempt in 40:
		state._volley_path = _sky_path()
		state._spawn_balloon(10)
		if state.has_balloon():
			spawned = true
			break
	_check(spawned and state.balloon_spot_ok(state.balloon), "A damaging turn can float a balloon on a valid spot")
	arena._refresh_hud()
	await _frames(1)
	_check(hud.map_state == state and hud.map_state.has_balloon(), "The minimap draws the floating balloon")
	_check(hud.free_slot == null, "No slot glows before anyone picks the balloon")

	# P1 fires; the balloon is put on the bullet in flight so it is picked.
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.45
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	for frame in 4:
		await physics_frame
	_check(state.phase == Rules.Phase.FLIGHT and not state.flights.is_empty(), "P1's shot is in flight")
	if not state.flights.is_empty():
		state.balloon = state.flights[0].position
	for frame in 240:
		await physics_frame
		if not state.has_balloon():
			break
	_check(not state.has_balloon() and state.free_item[0] in Rules.BALLOON_REWARDS and state.free_item[1] == -1,
		"P1's bullet picks the balloon and P1 owns one free item")
	await _frames(1)
	_check(hud.balloon_rewards.size() == 1 and hud.balloon_rewards[0].item == state.free_item[0],
		"The HUD plays the reward for the picked item")
	await _settle(arena)
	_check(not hud.map_state.has_balloon(), "The minimap mark is gone after the pickup")
	_check(hud.balloon_rewards.is_empty(), "The reward line is gone by the next turn")

	# The frame follows the active seat: P2 holds nothing, P1 holds the reward.
	if state.active != 1:
		_pass_until(arena, 1)
	_check(hud.free_slot == null, "P2 sees no free slot while P1 holds the reward")
	state.free_item[1] = Rules.Item.PLUS_ONE
	arena._refresh_hud()
	_check(hud.free_slot == hud.item_buttons[Rules.Item.PLUS_ONE], "P2 sees its own free slot")
	state.free_item[1] = -1
	_pass_until(arena, 0)
	var item: int = state.free_item[0]
	var slot: Button = hud._combat_slot(item)
	state.stamina[0] = 0
	arena._refresh_hud()
	_check(hud.free_slot == slot and slot.is_visible_in_tree() and not slot.disabled
		and not (slot.get_child(0) as Control).dimmed and "Miễn thể lực" in slot.tooltip_text,
		"P1's free slot is framed, lit and usable at zero stamina")
	var frame := slot.get_global_rect()
	_check(Rect2(Vector2.ZERO, Vector2(960, 540)).encloses(frame.grow(3.0)), "The gold frame fits on screen")
	_check(hud._free_frame_shown(), "The gold frame is drawn")

	# A lock from another item hides the frame but keeps the reward; undoing is not possible, so use F then check.
	state.stamina[0] = state.stamina_cap(0)
	state.free_item[0] = Rules.Item.PLUS_TWO
	arena._refresh_hud()
	_key(arena, KEY_F)
	slot = hud.item_buttons[Rules.Item.PLUS_TWO]
	_check(state.item_used(Rules.Item.TELEPORT) and slot.disabled and (slot.get_child(0) as Control).locked,
		"Bay locks the free +2 with the padlock")
	_check(hud.free_slot == slot and not hud._free_frame_shown() and state.free_item[0] == Rules.Item.PLUS_TWO,
		"A locked free slot keeps its reward but hides the gold frame")
	await _fire(arena, 0.3)
	_pass_until(arena, 0)
	_check(state.free_item[0] == Rules.Item.PLUS_TWO and hud.free_slot == slot and hud._free_frame_shown(),
		"The reward is still there on P1's next turn")

	# Using the free item spends it and the frame goes.
	var stamina_before: int = state.stamina[0]
	_key(arena, KEY_1)
	_check(state.item_used(Rules.Item.PLUS_TWO) and state.free_item[0] == -1 and state.stamina[0] == stamina_before,
		"Key 1 uses the free +2 without stamina")
	_check(hud.free_slot == null and not hud._free_frame_shown(), "The frame goes once the free item is used")

	# Play again clears the balloon, the reward and any reward line still in the air.
	state.balloon = Vector2(480, 200)
	state.free_item[0] = Rules.Item.DAMAGE_30
	hud.play_balloon_reward(Vector2(480, 200), Rules.Item.DAMAGE_30, 0)
	arena._refresh_hud()
	arena._restart()
	await _frames(2)
	state = arena.match_state
	_check(not state.has_balloon() and state.free_item == PackedInt32Array([-1, -1]) and hud.free_slot == null
		and hud.balloon_rewards.is_empty() and not hud.map_state.has_balloon(),
		"Play again clears the balloon, the free item, the frame and the reward line")


## Practice and a duel without items: no balloon floats and no slot glows, even with a forced reward.
func _check_quiet(arena: Node, name: String) -> void:
	var hud: Hud = arena.hud
	var state: Rules = arena.match_state
	for attempt in 40:
		state._volley_path = _sky_path()
		state._spawn_balloon(10)
	_check(not state.has_balloon(), "%s never floats a balloon" % name)
	await _fire(arena, 0.45)
	_check(not state.has_balloon() and not hud.map_state.has_balloon(), "%s shows no balloon mark after a shot" % name)
	_check(hud.free_slot == null and not hud._free_frame_shown(), "%s frames no slot" % name)
	if arena.practice:
		state.free_item[state.active] = Rules.Item.PLUS_ONE
		arena._refresh_hud()
		_check(hud.free_slot == null, "Practice ignores a free item")


## A volley path sweeping the upper field, so some points are valid balloon spots on any map.
func _sky_path() -> PackedVector2Array:
	var path := PackedVector2Array()
	for x in range(80, 1900, 40):
		for y in range(60, 400, 40):
			path.append(Vector2(x, y))
	return path


func _distance(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


func _key(arena: Node, code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		arena._unhandled_key_input(event)
	arena._refresh_hud()


func _fire(arena: Node, power: float) -> void:
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = power
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _settle(arena)


func _settle(arena: Node) -> void:
	for frame in 1200:
		await physics_frame
		if arena.match_state.phase in [Rules.Phase.AIM, Rules.Phase.FINISHED] and arena.intro_remaining <= 0.0 \
				and arena.hud.balloon_rewards.is_empty():
			break
	arena.intro_remaining = 0.0
	arena._refresh_hud()


func _pass_until(arena: Node, seat: int) -> void:
	for attempt in 6:
		if arena.match_state.active == seat:
			break
		arena._pass_turn()
		arena.intro_remaining = 0.0
	arena._refresh_hud()


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: reward balloon mark, pickup, owner's free slot, cleared on use and play again, quiet in practice and without items (SD-02 4.4)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
