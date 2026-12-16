extends SceneTree
## SD-02 phase 4.3: the room bag becomes the three dock slots, in order, one use per slot, empty slots say so.
## Khiên sits next to the built-in Bay (F). A bought Bay is its own slot and leaves F's recharge alone. Pressing a
## slot or key that cannot be used says why on the feedback line, short enough to fit it. The buff strip follows
## use, charge, flight and the turn change. Plan scenario: P1 carries Băng + Bay, P2 carries nothing.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_item_bag.gd

const Profile = preload("res://equipment/profile.gd")
const Hud = preload("res://ui/match_hud.gd")
const Rules = preload("res://battle/match_rules.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Item Bag/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	var arena: Node = load("res://battle/wind_temple.tscn").instantiate()
	arena.purchased_loadouts = [[Rules.Item.FREEZE, Rules.Item.TELEPORT, -1], []]
	root.add_child(arena)
	await _frames(2)
	arena.intro_remaining = 0.0
	arena.match_state.wind = 0.0
	await _frames(2)
	await _check_match(arena)
	await _check_restart(arena)
	arena.queue_free()
	await _frames(2)
	_finish(1 if failed else 0)


func _check_match(arena: Node) -> void:
	var hud: Hud = arena.hud
	var state: Rules = arena.match_state
	if state.active != 0:
		_pass_until(arena, 0)
	_check(state.bags[0] == [Rules.Item.FREEZE, Rules.Item.TELEPORT, -1] and state.bags[1] == [-1, -1, -1],
		"The arena takes both room bags slot by slot")
	_check(hud.bag_icons[0].visible and hud.bag_icons[0].item == Rules.Item.FREEZE
		and hud.bag_icons[1].item == Rules.Item.TELEPORT and not hud.bag_icons[2].visible
		and hud.bag_empty_labels[2].visible and hud.bag_empty_labels[2].text == "Trống",
		"P1's slots show Băng, Bay and an empty slot that says Trống")
	_check(not hud.bag_buttons[0].disabled and not hud.bag_buttons[1].disabled and hud.bag_buttons[2].disabled,
		"Carried slots are ready, the empty one is off")
	var fly: Button = hud.item_buttons[Rules.Item.TELEPORT]
	var guard: Button = hud.skill_buttons[Rules.Skill.GUARD]
	_check(fly.get_parent() == guard.get_parent() and guard.position.x > fly.position.x
		and not guard.get_global_rect().intersects(fly.get_global_rect())
		and guard.get_global_rect().end.x < hud.power_strip.get_global_rect().position.x - 20.0,
		"Khiên sits right of Bay (F) and clear of the ruler and its label")
	_check(hud.item_icons[Rules.Item.TELEPORT].charges == -1 and "Sẵn sàng" in fly.tooltip_text,
		"A ready built-in Bay shows no count; its tooltip says ready")

	# F uses the built-in Bay; the bought Bay slot is not spent and names what was used.
	_key(arena, KEY_F)
	_check(state.item_used(Rules.Item.TELEPORT) and not state.bag_spent[0][1] and fly.button_pressed
		and not hud.bag_buttons[1].button_pressed, "F spends the built-in Bay, not the bought slot")
	_check(hud.bag_buttons[1].disabled and "Bay sẵn có" in hud.bag_buttons[1].tooltip_text,
		"The bought Bay slot says the built-in Bay was used this turn")
	_check(hud.buff_items[Rules.Item.TELEPORT].visible and hud.buff_panel.visible, "Using Bay shows it on the buff strip")
	_check(hud.bag_buttons[0].disabled and hud.bag_icons[0].locked, "Bay locks the Băng slot with the padlock")
	await _click(hud.bag_buttons[0])
	_check_feedback(arena, "Băng · Không dùng cùng Bay.", "A click on a locked slot says why")
	_key(arena, KEY_1)
	_check_feedback(arena, "+2 · Không dùng cùng Bay.", "A locked number key says why")
	await _click(hud.bag_buttons[2])
	_check_feedback(arena, "Ô túi 3 · Trống. Mua ở Phòng chờ trước trận.", "A click on the empty slot says why")
	_key(arena, KEY_Q)
	_check(arena.last_shot.begins_with("Nộ · "), "A locked Nộ says why")

	await _fire(arena, 0.45)
	_check(not hud.buff_panel.visible or not hud.buff_items[Rules.Item.TELEPORT].visible,
		"The buff strip clears on the next turn")
	if state.active != 1:
		_pass_until(arena, 1)
	_check(hud.bag_empty_labels.all(func(label: Label) -> bool: return label.visible)
		and hud.bag_buttons.all(func(slot: Button) -> bool: return slot.disabled),
		"P2's empty bag shows three Trống slots, all off")
	_check(not fly.disabled and hud.item_icons[Rules.Item.TELEPORT].charges == -1, "P2 still has the built-in Bay")
	_key(arena, KEY_4)
	_check(state.item_used(Rules.Item.DAMAGE_50), "P2 can still use the numbered items")
	await _click(hud.bag_buttons[0])
	_check_feedback(arena, "Ô túi 1 · Trống. Mua ở Phòng chờ trước trận.", "P2's empty slot says why")
	_pass_until(arena, 0)

	# Back to P1 with the built-in Bay recharging (as after a freeze gives an extra turn).
	state.teleport_ready_turn[0] = state.turn + 1
	arena._refresh_hud()
	_check(fly.disabled and hud.item_icons[Rules.Item.TELEPORT].charges == 1 and "Hồi sau 1 lượt nữa" in fly.tooltip_text,
		"A recharging built-in Bay shows the turns left on its slot and tooltip")
	_check(not hud.bag_buttons[1].disabled, "The bought Bay slot stays usable while F recharges")
	_key(arena, KEY_F)
	_check_feedback(arena, "Bay sẵn có · Hồi sau 1 lượt nữa.", "F during the recharge says why")
	var ready_turn: int = state.teleport_ready_turn[0]
	await _click(hud.bag_buttons[1])
	_check(state.bag_spent[0][1] and state.ammo == Rules.Ammo.TELEPORT and state.teleport_ready_turn[0] == ready_turn,
		"The bought Bay slot is spent and F's recharge is unchanged")
	_check(hud.bag_buttons[1].button_pressed and not fly.button_pressed and hud.buff_items[Rules.Item.TELEPORT].visible,
		"The used bag slot takes the selected style, F does not")
	_check(arena.last_shot.begins_with("Đã dùng Bay mua"), "The feedback names the bought Bay")
	await _click(hud.bag_buttons[1])
	_check_feedback(arena, "Bay · Đã dùng ô này trong lượt này.", "A second click on the used slot says why")
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena._refresh_hud()
	_check(hud.buff_items[Rules.Item.TELEPORT].visible, "The buff strip keeps Bay while charging")
	arena.power = 0.4
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	arena._refresh_hud()
	_check(state.phase == Rules.Phase.FLIGHT and hud.buff_items[Rules.Item.TELEPORT].visible,
		"The buff strip keeps Bay in flight")
	await _settle(arena)
	if state.active != 0:
		_pass_until(arena, 0)
	_check(hud.bag_icons[1].charges == 0 and hud.bag_buttons[1].disabled
		and "lượt trước" in hud.bag_buttons[1].tooltip_text, "A spent slot stays faded with 0 on later turns")
	_check(not hud.bag_buttons[0].disabled, "The unused Băng slot is ready again on P1's next turn")


func _check_feedback(arena: Node, expected: String, message: String) -> void:
	var label: Label = arena.hud.feedback_label
	_check(arena.last_shot == expected and label.text == expected, "%s (got '%s')" % [message, arena.last_shot])
	var font := label.get_theme_font("font")
	var width := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
	_check(width <= label.size.x, "%s: fits the feedback line (%d/%d px)" % [message, width, label.size.x])


func _key(arena: Node, code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		arena._unhandled_key_input(event)


func _click(button: Button) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = button.size * 0.5
	if button.disabled:
		button.gui_input.emit(event)
	else:
		button.pressed.emit()
	await _frames(1)


func _fire(arena: Node, power: float) -> void:
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = power
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _settle(arena)


func _settle(arena: Node) -> void:
	for frame in 1200:
		await physics_frame
		if arena.match_state.phase == Rules.Phase.AIM and arena.intro_remaining <= 0.0:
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


## SD-12 GM-8c: Chơi lại starts with empty bags; bought items are not handed out again.
func _check_restart(arena: Node) -> void:
	arena._restart()
	await _frames(2)
	var state: Rules = arena.match_state
	_check(state.bags[0] == [-1, -1, -1] and state.bags[1] == [-1, -1, -1]
		and arena.hud.bag_empty_labels[0].visible and arena.hud.bag_buttons[0].disabled,
		"Chơi lại does not hand out the bought items again")


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: room bag slots, Khiên by Bay, bought Bay apart from F, blocked presses say why (SD-02 4.3), no refill on Chơi lại (GM-8c)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
