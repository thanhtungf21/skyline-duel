extends "res://tests/support/smoke_base.gd"

## Battle smoke: match rules, the arena, HUD, controls, aim, items, rewards and practice, entered
## from the room the way a player does. Run after changing a match, the HUD, controls or weapons:
## godot --headless --path . --script res://tests/ui_smoke_battle.gd
## The lobby, bag, shop and room screens are in `tests/ui_smoke_client.gd`.

const DIRECT_HIT := 220
const P1_OPENING_SEED := 2


func _run() -> void:
	_check_skill_rules()
	_check_rage_rules()
	_check_temple_rules()
	_check_fixed_terrain_movement()
	_check_practice_rules()
	_check_volley_reactions()
	_check_round_aim()
	root.size = Vector2i(960, 540)
	await _check_admin_aim()
	await _check_camera_and_minimap()
	_check_consecutive_turn_intro()
	_dress_in_pilot_set()
	var opened: bool = await _open_main_scene()
	if not opened:
		return
	await _enter_room()
	await _check_default_demo_map()
	var room = current_scene
	# The client smoke leaves the room on Khiêu chiến at Wind Temple; start the duel from there.
	await _mouse_click(room.mode_buttons[2].get_global_rect().get_center())
	await _mouse_click(room.map_buttons[Maps.Id.WIND_TEMPLE].get_global_rect().get_center())
	var arena = await _play_from_room()
	_check(arena.name == "Arena", "Play opens the arena")
	_check(arena.rigs[0].pose(Vector2.ZERO).outfit == "outfit_male_pilot"
		and not arena.rigs[0]._profile_look().is_empty(),
		"The outfit saved in the bag reaches the arena")
	_check(arena.match_state.map_id == Maps.Id.WIND_TEMPLE and arena.get_node("WindTemple").visible,
		"Wind Temple selection loads matching rules and art")
	var shooter: int = arena.match_state.active
	_check(arena.hud.status_label.text.begins_with("Lượt 1/30  ·  P%d" % (shooter + 1)), "HUD announces the drawn opener and turn limit")
	var seat_hp: PackedInt32Array = arena.match_state.max_hp
	var level := Profile.character_level(Profile.load_profile())
	var p2_loadout: Dictionary = arena.fighter_loadouts[1].duplicate()
	p2_loadout.weapon = Catalog.weapon(p2_loadout).item_id
	var p2_stats := Economy.gear_stats({"items": []}, p2_loadout)
	_check(seat_hp[1] == Level.base_hp(level) + floori(p2_stats.defence / 10.0) + int(p2_stats.max_hp)
		and seat_hp[0] >= Level.base_hp(level), "Each seat's max HP comes from the P1 level, Defence and gear (SD-13)")
	_check(arena.hud.hp_labels[1].text == "%d / %d HP" % [seat_hp[1], seat_hp[1]], "HUD shows full HP")
	_check("hướng dẫn" in arena.hud.feedback_label.text, "The feedback line points new players to the guide")
	var toolbar: Panel = arena.hud.combat_panel
	var items: Array[Button] = arena.hud.item_buttons
	_check(toolbar.position.y > arena.hud.map_panel.get_rect().end.y
		and toolbar.get_global_rect().end.y <= arena.hud.help_button.get_global_rect().position.y,
		"The combat column fits below the minimap and above the bottom controls")
	var numbered_items := [Rules.Item.PLUS_TWO, Rules.Item.TRIPLE, Rules.Item.PLUS_ONE, Rules.Item.DAMAGE_50,
		Rules.Item.DAMAGE_40, Rules.Item.DAMAGE_30, Rules.Item.DAMAGE_20, Rules.Item.DAMAGE_10]
	var numbered_buttons: Array[Button] = [items[Rules.Item.PLUS_TWO], items[Rules.Item.TRIPLE], items[Rules.Item.PLUS_ONE],
		arena.hud.damage_buttons[1], arena.hud.damage_buttons[4], arena.hud.damage_buttons[0],
		arena.hud.damage_buttons[3], arena.hud.damage_buttons[2]]
	_check(items[Rules.Item.FREEZE] == null and arena.hud.bag_buttons.size() == 3
		and arena.hud.bag_buttons.all(func(slot: Button) -> bool: return slot.get_parent() == arena.hud.support_panel),
		"The lower group holds the three bag slots, not fixed items (SD-02 4.3)")
	var last_y := -1.0
	for slot in numbered_buttons.size():
		var button := numbered_buttons[slot]
		var shortcut: Label = button.get_child(1)
		_check(button.visible and button.position.y > last_y and shortcut.text == str(slot + 1),
			"Combat slot %d is labeled and in order" % (slot + 1))
		_check(button.size == Vector2(30, 30), "Combat slot %d uses a square frame" % (slot + 1))
		last_y = button.position.y
	_check(items[Rules.Item.TELEPORT].get_child(1).text == "F"
		and items[Rules.Item.TELEPORT].get_parent() == arena.hud.angle_dial.get_parent()
		and not items[Rules.Item.TELEPORT].get_global_rect().intersects(arena.hud.power_strip.get_global_rect())
		and not arena.hud.support_panel.get_global_rect().intersects(arena.hud.dock_bars[0].get_global_rect()),
		"Bay sits by the dial and the center tools fit beside the meters")
	var guard_rect: Rect2 = arena.hud.skill_buttons[Rules.Skill.GUARD].get_global_rect()
	_check(arena.hud.skill_buttons[Rules.Skill.GUARD].get_parent() == items[Rules.Item.TELEPORT].get_parent()
		and not guard_rect.intersects(items[Rules.Item.TELEPORT].get_global_rect())
		and not guard_rect.intersects(arena.hud.power_strip.get_global_rect()),
		"Khiên sits next to Bay on the left of the dock (SD-02 4.3)")
	var hotkeys := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8]
	for slot in hotkeys.size():
		_key(hotkeys[slot], true)
		_key(hotkeys[slot], false)
		var item: int = numbered_items[slot]
		var state: Rules = arena.match_state
		_check(state.item_used(item), "Digit %d uses the labeled item" % (slot + 1))
		var left := state.stamina[state.active]
		_key(hotkeys[slot], true)
		_key(hotkeys[slot], false)
		if item == Rules.Item.PLUS_ONE or item == Rules.Item.PLUS_TWO:
			_check(state.item_uses(item) == 2, "Digit %d uses +1/+2 a second time (SD-07 D7b)" % (slot + 1))
		else:
			_check(state.item_used(item) and state.stamina[state.active] == left,
				"Digit %d pressed again neither cancels nor refunds (SD-07)" % (slot + 1))
		state._clear_loadout()
		state.stamina[state.active] = state.stamina_cap(state.active)
		arena._refresh_hud()
	_key(KEY_9, true)
	_key(KEY_9, false)
	_check(not arena.match_state.item_used(Rules.Item.FREEZE), "Digit 9 does not select Freeze")
	var spawn := Maps.spawn(Maps.DEFAULT_MAP, shooter)
	var inward := 1 if shooter == 0 else -1
	var inward_key := KEY_RIGHT if shooter == 0 else KEY_LEFT
	_key(inward_key, true)
	await _frames(8)
	_key(inward_key, false)
	await _frames(2)
	var after_move: Vector2 = arena.match_state.feet[shooter]
	_check((after_move.x - spawn.x) * inward > 0
		and arena.match_state.stamina[shooter] < arena.match_state.stamina_cap(shooter),
		"Holding the inward arrow walks and spends stamina")
	await _frames(4)
	_check(arena.match_state.feet[shooter] == after_move, "Releasing the arrow stops movement")
	var outward_key := KEY_LEFT if shooter == 0 else KEY_RIGHT
	_key(outward_key, true)
	await _frames(6)
	_key(outward_key, false)
	_check((arena.match_state.feet[shooter].x - after_move.x) * inward < 0,
		"Holding the outward direction moves the active fighter")
	arena.match_state.stamina[shooter] = 0
	var stopped: Vector2 = arena.match_state.feet[shooter]
	arena._walk(inward)
	_check(arena.match_state.facing[shooter] == inward and arena.match_state.feet[shooter] == stopped,
		"Movement controls turn the fighter without walking at zero stamina")
	await _frames(1)
	_check(arena.hud.movement_warning.visible and not arena.hud.feedback_label.visible
		and arena.hud.feedback_label.text == "Thể lực không đủ để di chuyển.",
		"The HUD reports insufficient stamina when movement is attempted")
	arena._restart()
	await _frames(2)
	_check(arena.match_state.feet[shooter] == spawn
		and arena.hud.dock_bars[1].value == arena.match_state.stamina_cap(shooter), "Restart resets position and movement")
	# Restart draws a new first player at random; walk and read the HUD for whoever is up now.
	shooter = arena.match_state.active
	inward = 1 if shooter == 0 else -1
	arena.match_state.stamina[shooter] = Rules.ITEM_COSTS[Rules.Item.PLUS_ONE]
	arena._walk(inward)
	await _frames(1)
	_check("Hết thể lực cho +1, +2, x3." in arena.hud.feedback_label.text,
		"Walking below an item's cost names the items it priced out")
	_check("Thiếu 1 thể lực (còn 109, cần 110)" in arena.hud.item_buttons[Rules.Item.PLUS_ONE].tooltip_text,
		"A priced-out item says how much stamina is missing")
	# SD-07 reward balloon: minimap mark, free slot framed and lit, the reward line flies to the toolbar.
	arena.match_state.balloon = Vector2(480, 200)
	arena.match_state.free_item[shooter] = Rules.Item.DAMAGE_30
	arena.match_state.stamina[shooter] = 0
	arena._refresh_hud()
	var free_button: Button = arena.hud.damage_buttons[arena.hud.DAMAGE_ITEMS.find(Rules.Item.DAMAGE_30)]
	_check(arena.hud.free_slot == free_button and not free_button.disabled
		and not (free_button.get_child(0) as Control).dimmed and "Miễn thể lực" in free_button.tooltip_text,
		"The free balloon item stays usable at zero stamina and its slot is marked")
	arena.hud.play_balloon_reward(Vector2(480, 200), Rules.Item.DAMAGE_30, shooter)
	await _frames(2)
	_check(arena.hud.balloon_rewards.size() == 1, "A picked balloon plays its reward on the HUD")
	arena._restart()
	await _frames(2)
	_check(not arena.match_state.has_balloon() and arena.match_state.free_item[shooter] == -1,
		"Restart clears the balloon and the free item")
	arena._restart()
	await _wait_for_turn_controls(arena)
	shooter = arena.match_state.active
	arena.match_state.wind = 2.1

	var angle_before: float = arena.angle
	_key(KEY_UP, true)
	_key(KEY_UP, false)
	await _frames(2)
	_check(is_equal_approx(arena.angle, angle_before + 1.0) and arena.hud.angle_label.text == "%d°" % roundi(angle_before + 1.0),
		"Even a tap between frames adjusts and displays exactly one degree")
	_key(KEY_DOWN, true)
	await _frames(4)
	_check(is_equal_approx(arena.angle, angle_before), "Holding an arrow pauses 0.1 s after the first step (GM-17)")
	# 25 frames held (0.42 s): repeats every 0.04 s from 0.1 s, so about eight more degrees.
	await _frames(21)
	_key(KEY_DOWN, false)
	var repeated_angle: float = arena.angle
	await _frames(8)
	var turned: float = angle_before - repeated_angle
	_check(turned >= 7.0 and turned <= 9.0 and is_equal_approx(arena.angle, repeated_angle),
		"Held aim turns 1° per 0.04 s like DDTank41 and stops immediately at key release (got %s°)" % turned)
	var dial_transform: Transform2D = arena.hud.angle_dial.get_global_transform()
	var dial_point: Vector2 = arena.hud.ANGLE_CENTER + Vector2.from_angle(deg_to_rad(-58.0)) * Vector2(arena.hud.dial_facing, 1) * 19.0
	await _mouse_click(dial_transform * dial_point)
	_check(is_equal_approx(arena.angle, 58.0), "Clicking the dial sets the angle in the active seat's direction")
	_mouse(dial_transform * dial_point, true)
	var aim_drag := InputEventMouseMotion.new()
	aim_drag.position = dial_transform * (arena.hud.ANGLE_CENTER + Vector2.from_angle(deg_to_rad(-65.0)) * Vector2(arena.hud.dial_facing, 1) * 19.0)
	aim_drag.global_position = aim_drag.position
	aim_drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(aim_drag, true)
	_mouse(aim_drag.position, false)
	_check(is_equal_approx(arena.angle, 65.0), "Dragging the dial updates aim in whole degrees")
	_check("sang phải" in arena.hud.wind_label.text, "HUD describes positive wind direction")
	_check(arena.hud.vane_wind == 2.1 and not arena.hud.vane_has_previous,
		"The wind arrow shows the signed field wind and hides history on the first turn")
	_key(KEY_6, true)
	_key(KEY_6, false)
	await _frames(2)
	var thirty: int = Rules.ITEM_COSTS[Rules.Item.DAMAGE_30]
	_check(arena.hud.stamina_bars[shooter].value == arena.match_state.stamina_cap(shooter) - thirty, "The +30% shortcut spends stamina")
	await _mouse_click(arena.hud.damage_buttons[1].get_global_rect().get_center())
	var fifty: int = Rules.ITEM_COSTS[Rules.Item.DAMAGE_50]
	_check(arena.match_state.damage_items.size() == 2 and "×1,8" in arena.last_shot,
		"The +50% button stacks with +30% and reports the total multiplier")
	await _mouse_click(arena.hud.skill_buttons[Rules.Skill.GUARD].get_global_rect().get_center())
	_check(arena.hud.stamina_bars[shooter].value == arena.match_state.stamina_cap(shooter) - thirty - fifty - Rules.SKILL_COSTS[0],
		"The shield button spends stamina")
	_check("Khiên" in arena.hud.stamina_labels[shooter].text, "The HUD shows a shield when armed")
	_check(arena.hud.buff_panel.visible and arena.hud.buff_guard.visible
		and arena.hud.buff_items[Rules.Item.DAMAGE_30].visible and arena.hud.buff_items[Rules.Item.DAMAGE_50].visible,
		"The buff strip shows both damage items and Guard")
	var buffs: Rect2 = arena.hud.buff_panel.get_global_rect()
	var ruler: Rect2 = arena.hud.power_strip.get_global_rect()
	_check(is_equal_approx(buffs.position.x, ruler.position.x) and buffs.end.y < ruler.position.y,
		"The active buffs are aligned above the power ruler")

	arena.hud.restart_button.grab_focus()
	var aim_ticks: int = arena.match_state.aim_ticks
	_key(KEY_SPACE, true)
	await _frames(6)
	_check(arena.power > 0.0 and not arena.match_state.damage_items.is_empty(),
		"Holding Space charges power even when Restart has focus")
	_check("Đang tích lực" in arena.hud.status_label.text, "HUD shows charging state")
	_check(arena.match_state.aim_ticks == aim_ticks and arena.hud.countdown_caption.text == "Tạm dừng",
		"Keyboard charging pauses the aim clock and shows the pause on the HUD")
	_key(KEY_SPACE, false)
	await _frames(2)
	_check(arena.match_state.phase == Rules.Phase.FLIGHT, "Releasing Space launches the shot")
	_check(not arena.rigs[shooter].pose(Vector2.ZERO).weapon_art.is_empty()
		and arena.rigs[1 - shooter].pose(Vector2.ZERO).weapon_art.is_empty(),
		"The launch plays the attack pose only for the shooter")
	_check(not arena.hud.power_enabled, "Aim controls are disabled during flight")
	_check(arena.hud.buff_panel.visible, "The buff strip remains visible during the volley")
	_check(arena.hud.skill_buttons[0].disabled and arena.hud.damage_buttons[0].disabled,
		"Combat skills are disabled during flight")
	_check(arena.hud.last_power > 0.0 and is_equal_approx(arena.hud.last_power * 100.0, roundf(arena.hud.last_power * 100.0)),
		"The released power and its remembered value land on a whole percentage point")

	for frame in range(180):
		if arena.match_state.turn == 2:
			break
		await physics_frame
	_check(arena.match_state.turn == 2, "The shot resolves and passes the turn")
	await _wait_for_turn_controls(arena)
	_check("Lượt 2/30  ·  P%d" % (2 - shooter) in arena.hud.status_label.text, "HUD announces the new shooter")
	_check(arena.hud.power_enabled, "Aim controls are enabled for the next turn")
	_check(not arena.hud.buff_panel.visible, "The next seat starts with an empty buff strip")
	_check(not arena.hud.vane_has_previous and is_equal_approx(arena.match_state.last_aim_wind[shooter], 2.1),
		"The next player's first turn hides the other player's wind history")
	_check(arena.hud.get_node_or_null("fire") == null and not "fire" in arena.hud, "The HUD has no fire button")

	var strip_transform: Transform2D = arena.hud.power_strip.get_global_transform()
	var scale_rect: Rect2 = arena.hud.POWER_SCALE
	for mark in [0.0, 0.01, 0.63, 0.64, 1.0]:
		var ruler_point := strip_transform * Vector2(lerpf(scale_rect.position.x, scale_rect.end.x, mark), scale_rect.position.y + 1.0)
		await _mouse_click(ruler_point)
		_check(is_equal_approx(arena.hud.power_mark, mark) and arena.power == 0.0 and arena.match_state.phase == Rules.Phase.AIM,
			"The ruler sets the exact force mark %s without charging" % mark)
	var ruler_point := strip_transform * Vector2(scale_rect.position.x + scale_rect.size.x * 0.57, 4)
	_mouse(strip_transform * Vector2(scale_rect.get_center().x, 4), true)
	var drag := InputEventMouseMotion.new()
	drag.position = ruler_point
	drag.global_position = ruler_point
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(drag, true)
	_check(is_equal_approx(arena.hud.power_mark, 0.57), "Dragging updates the exact mark before release")
	_mouse(ruler_point, false)
	await _mouse_click(ruler_point, MOUSE_BUTTON_RIGHT)
	_check(arena.hud.power_mark < 0.0 and arena.power == 0.0, "Right click clears the mark without charging")
	aim_ticks = arena.match_state.aim_ticks
	_key(KEY_SPACE, true)
	await _frames(6)
	_check(arena.power > 0.0, "Holding Space charges power")
	_check(arena.match_state.aim_ticks == aim_ticks, "Charging pauses the aim clock")
	_key(KEY_SPACE, false)
	await _frames(2)
	_check(arena.match_state.phase == Rules.Phase.FLIGHT, "Releasing Space fires")

	arena._restart()
	await _wait_for_turn_controls(arena)
	shooter = arena.match_state.active
	_check(arena.match_state.turn == 1 and arena.hud.hp_bars[1].value == arena.match_state.max_hp[1], "Restart resets the match and HUD")
	_check(arena.hud.status_label.text.begins_with("Lượt 1/30  ·  P%d" % (shooter + 1)), "HUD shows the rematch opener")
	_check(arena.hud.stamina_bars[shooter].value == arena.match_state.stamina_cap(shooter) and arena.hud.last_power < 0.0,
		"Restart restores stamina and clears the previous power mark")
	arena.match_state.rage[shooter] = Rules.MAX_RAGE
	await _frames(2)
	_check(arena.hud.rage_bars[shooter].value == Rules.MAX_RAGE and not arena.hud.rage_button.disabled,
		"Full rage updates the meter and enables the button")
	await _mouse_click(arena.hud.rage_button.get_global_rect().get_center())
	_check(arena.match_state.rage_armed and arena.hud.buff_rage.visible, "The rage button arms the next shot and shows the buff")
	_check(arena.match_state.rage[shooter] == 0, "SD-07 D1: arming Pow empties the bar at once")
	_key(KEY_Q, true)
	_key(KEY_Q, false)
	await _frames(1)
	_check(arena.match_state.rage_armed and arena.hud.rage_button.disabled, "Q cannot cancel an armed Pow (SD-07)")
	_check(arena.hud.item_icons[Rules.Item.TRIPLE].locked and arena.hud.item_buttons[Rules.Item.TRIPLE].disabled
		and "Pow" in arena.hud.item_buttons[Rules.Item.TRIPLE].tooltip_text,
		"Pow locks x3: black and white with a padlock and a tooltip naming Pow")
	_check(not arena.hud.item_icons[Rules.Item.PLUS_ONE].locked and not arena.hud.item_buttons[Rules.Item.PLUS_ONE].disabled,
		"SD-07 D2: +1 stays usable after Pow")
	await _mouse_click(arena.hud.item_buttons[Rules.Item.PLUS_ONE].get_global_rect().get_center())
	_check(arena.hud.buff_items[Rules.Item.PLUS_ONE].is_visible_in_tree(),
		"Clicking +1 in the vertical toolbar updates the buff strip")
	await _mouse_click(arena.hud.item_buttons[Rules.Item.PLUS_ONE].get_global_rect().get_center())
	_check(arena.match_state.item_uses(Rules.Item.PLUS_ONE) == 2 and arena.hud.buff_panel.visible,
		"Clicking +1 again uses it a second time instead of clearing it (SD-07 D7b)")
	_check(arena.hud.item_buttons[Rules.Item.PLUS_ONE].disabled and not arena.hud.item_icons[Rules.Item.PLUS_ONE].locked
		and arena.hud.item_icons[Rules.Item.PLUS_TWO].locked, "A full +1/+2/x3 group locks the unused slots only")
	arena.match_state._clear_loadout()
	arena.match_state.rage_armed = false
	arena.match_state.stamina[shooter] = arena.match_state.stamina_cap(shooter)
	var bags := [[], []]
	bags[shooter] = [Rules.Item.TELEPORT, Rules.Item.FREEZE]
	arena.match_state.set_bags(bags)
	arena._refresh_hud()
	var fly_button: Button = arena.hud.item_buttons[Rules.Item.TELEPORT]
	var freeze_button: Button = arena.hud.bag_buttons[1]
	_check(freeze_button.is_visible_in_tree() and not freeze_button.disabled and arena.hud.bag_icons[1].item == Rules.Item.FREEZE
		and arena.hud.bag_icons[0].item == Rules.Item.TELEPORT and arena.hud.bag_empty_labels[2].visible,
		"Bag slots follow the room bag in order and an empty slot says Trống")
	await _mouse_click(freeze_button.get_global_rect().get_center())
	_check(arena.match_state.item_used(Rules.Item.FREEZE) and arena.match_state.bag_spent[shooter][1],
		"The bag slot uses carried Freeze")
	_check(arena.hud.bag_buttons[0].disabled and arena.hud.bag_icons[0].locked, "Freeze locks the bought Bay slot")
	await _mouse_click(arena.hud.bag_buttons[2].get_global_rect().get_center())
	_check(arena.last_shot.begins_with("Ô túi 3 · Trống"), "Clicking an empty bag slot says why")
	_key(KEY_1, true)
	_key(KEY_1, false)
	_check(arena.last_shot.begins_with("+2 · Không dùng cùng Băng"), "A locked number key says why on the feedback line")
	_check(fly_button.disabled and arena.hud.item_icons[Rules.Item.TELEPORT].locked
		and arena.hud.item_icons[Rules.Item.PLUS_ONE].locked, "Freeze locks Bay and +1")
	_key(KEY_F, true)
	_key(KEY_F, false)
	_check(arena.match_state.item_used(Rules.Item.FREEZE) and not arena.match_state.item_used(Rules.Item.TELEPORT),
		"F cannot swap a used Freeze for Bay")
	arena.match_state._clear_loadout()
	arena.match_state.stamina[shooter] = arena.match_state.stamina_cap(shooter)
	arena._refresh_hud()
	_key(KEY_F, true)
	_key(KEY_F, false)
	await _frames(1)
	_check(arena.match_state.item_used(Rules.Item.TELEPORT) and arena.hud.buff_items[Rules.Item.TELEPORT].is_visible_in_tree(),
		"F uses Bay and shows it above the power ruler")
	_check(arena.hud.dial_min == 0.0 and arena.hud.dial_max == 90.0, "Bay activates the expanded angle range")
	arena._advance_rigs()
	var bay_rig = arena.rigs[shooter]
	_check(bay_rig.fly_throw and bay_rig._hand().get("action") == "throw" and bay_rig._hand().has("held")
		and bay_rig._weapon_id() == Catalog.weapon(bay_rig.loadout).combat.id,
		"Bay throws the paper plane from the hand while the equipped weapon stays slung, like DDTank41")
	_key(KEY_F, true)
	_key(KEY_F, false)
	_check(arena.match_state.item_used(Rules.Item.TELEPORT), "F does not cancel a used Bay")
	# SD-07 D3 would carry Bay's stamina into the pass delay; start the pass checks from a plain loadout.
	arena.match_state._clear_loadout()
	arena.match_state.stamina[shooter] = arena.match_state.stamina_cap(shooter)
	arena._refresh_hud()
	arena.match_state.rage[shooter] = 0
	arena.match_state.wind = 2.1
	await _mouse_click(arena.hud.pass_button.get_global_rect().get_center())
	_check(arena.match_state.active == 1 - shooter and arena.match_state.turn == 2
		and arena.match_state.rage[shooter] == Rules.PASS_RAGE, "The pass button hands the turn over with rage")
	_check("bỏ lượt" in arena.last_shot, "The feedback line reports the pass")
	await _wait_for_turn_controls(arena)
	arena.match_state.wind = -3.4
	_key(KEY_P, true)
	_key(KEY_P, false)
	await _frames(2)
	_check(arena.match_state.active == shooter and arena.match_state.turn == 3, "P passes the turn too")
	_check(arena.hud.vane_has_previous and is_equal_approx(arena.hud.vane_previous, 2.1),
		"Hiệp trước compares against the same seat's previous playable turn")
	await _check_charge_cycle(arena)
	arena._restart()
	await _wait_for_turn_controls(arena)
	shooter = arena.match_state.active
	_check(arena.match_state.map_id == Maps.DEFAULT_MAP, "Restart keeps the selected map")
	_check(not arena.hud.help_open(), "The guide starts closed")
	_check(arena.hud.item_buttons[0].text.is_empty() and "Space" in arena.hud.power_strip.tooltip_text,
		"The compact HUD keeps input hints in tooltips")
	aim_ticks = arena.match_state.aim_ticks
	_key(KEY_SPACE, true)
	await _frames(3)
	_check(arena.power > 0.0, "A shot was charging before opening the guide")
	_key(KEY_H, true)
	_key(KEY_H, false)
	await process_frame
	_check(arena.hud.help_open(), "H opens the guide")
	_key(KEY_SPACE, false)
	var guide_angle: float = arena.angle
	var guide_feet: Vector2 = arena.match_state.feet[shooter]
	_key(KEY_RIGHT, true)
	_key(KEY_UP, true)
	_key(KEY_3, true)
	_key(KEY_3, false)
	await _mouse_click(arena.hud.power_strip.get_global_transform() * arena.hud.POWER_BAR.get_center())
	_key(KEY_RIGHT, false)
	_key(KEY_UP, false)
	_check(arena.angle == guide_angle and arena.match_state.feet[shooter] == guide_feet,
		"The open guide blocks keyboard aiming and movement")
	_check(arena.power == 0.0 and arena.match_state.phase == Rules.Phase.AIM and not arena.match_state.item_used(Rules.Item.PLUS_ONE),
		"Opening the guide cancels a charge and blocks firing and item shortcuts")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await process_frame
	_check(not arena.hud.help_open() and current_scene == arena, "Escape closes the guide before leaving")
	await _frames(3)
	_check(arena.match_state.aim_ticks < aim_ticks and arena.match_state.turn == 1,
		"Canceling the charge resumes the same turn clock")
	await _mouse_click(arena.hud.help_button.get_global_rect().get_center())
	_check(arena.hud.help_open(), "The ? button opens the guide")
	await _mouse_click(arena.hud.help_close.get_global_rect().get_center())
	_check(not arena.hud.help_open(), "The close button dismisses the guide")
	await _check_duel_reward(arena)
	_key(KEY_ESCAPE, true)
	for frame in range(4):
		await process_frame
		if is_instance_valid(current_scene) and current_scene.name == "Hub":
			break
	_check(is_instance_valid(current_scene) and current_scene.name == "Hub", "Escape returns to the hub")
	_key(KEY_ESCAPE, false)
	await _mouse_click(current_scene.map_buttons[Maps.Id.SKYTRAIN].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[0].get_global_rect().get_center())
	_check(current_scene.purchased_loadouts[0][0] == Rules.Item.FREEZE,
		"Clicking the Freeze icon adds it to P1's purchased slots")
	await _mouse_click(current_scene.purchase_buttons[0].get_global_rect().get_center())
	_check(current_scene.purchased_loadouts[0][0] == -1, "Clicking a carried icon removes it")
	await _mouse_click(current_scene.purchase_seat_buttons[1].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[1].get_global_rect().get_center())
	_check(current_scene.purchased_loadouts[1][0] == Rules.Item.TELEPORT, "The shop adds to the selected seat")
	await _mouse_click(current_scene.purchase_buttons[3].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_seat_buttons[0].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[0].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[0].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[0].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_shop_buttons[1].get_global_rect().get_center())
	_check("đầy" in current_scene.purchase_status.text and current_scene.purchased_loadouts[0].count(Rules.Item.FREEZE) == 3,
		"A full bag refuses another item and explains why")
	await _mouse_click(current_scene.purchase_buttons[1].get_global_rect().get_center())
	await _mouse_click(current_scene.purchase_buttons[2].get_global_rect().get_center())
	var empty_wallet := Profile.load_profile().duplicate(true)
	empty_wallet.wallet.gold = 0
	var ledger_size: int = empty_wallet.ledger.size()
	_check(Economy._buy_battle_items(empty_wallet, 1) != OK and empty_wallet.wallet.gold == 0
		and empty_wallet.ledger.size() == ledger_size, "Insufficient gold leaves the wallet and ledger unchanged")
	var gold_before: int = Economy.balance(Profile.load_profile(), "gold")
	arena = await _play_from_room()
	_check(Economy.balance(Profile.load_profile(), "gold") == gold_before - Economy.BATTLE_ITEM_PRICE
		and arena.match_state.item_charges[0].get(Rules.Item.FREEZE, 0) == 1,
		"Starting the match charges the selected item and carries one use")
	var freeze_slot: int = arena.match_state.bags[0].find(Rules.Item.FREEZE)
	if arena.match_state.active != 0:
		_check(arena.hud.bag_buttons.all(func(slot: Button) -> bool: return slot.disabled),
			"P2 does not see P1's purchased Freeze")
		await _mouse_click(arena.hud.pass_button.get_global_rect().get_center())
		await _wait_for_turn_controls(arena)
	var bought_freeze: Button = arena.hud.bag_buttons[freeze_slot]
	_check(arena.match_state.active == 0 and bought_freeze.is_visible_in_tree() and not bought_freeze.disabled,
		"P1's purchased Freeze appears when P1 can use it")
	await _mouse_click(bought_freeze.get_global_rect().get_center())
	_check(arena.match_state.item_used(Rules.Item.FREEZE), "The purchased Freeze button works after entering from the room")
	arena.match_state._clear_loadout()
	arena.match_state.stamina[0] = arena.match_state.stamina_cap(0)
	arena._refresh_hud()
	_check(arena.match_state.map_id == Maps.Id.SKYTRAIN and arena.get_node("Skytrain").visible,
		"Skytrain selection opens its own arena")
	_check(not arena.practice and "Chơi lại" in arena.hud.restart_button.tooltip_text, "Duel matches keep the duel HUD")
	_check(arena.hud.item_buttons[0].visible and not arena.hud.items_off_label.visible,
		"Standard combat items remain available")
	_key(KEY_3, true)
	_key(KEY_3, false)
	_key(KEY_F, true)
	_key(KEY_F, false)
	_check(not arena.match_state.item_used(Rules.Item.TELEPORT), "F respects the room item switch")
	_check(arena.match_state.can_use_item(Rules.Item.PLUS_ONE), "Standard combat items are available without purchase")
	_check(arena.match_state.can_use_item(Rules.Item.DAMAGE_30) and arena.hud.damage_buttons[0].visible,
		"Damage items stay available when match items are off")
	arena._restart()
	_check(arena.match_state.items_enabled and arena.match_state.item_charges[0].get(Rules.Item.FREEZE, 0) == 0,
		"Restart does not restore purchased items")
	_check(arena.hud.bag_empty_labels.all(func(label: Label) -> bool: return label.visible),
		"Restart clears the purchased Freeze slot")
	await _wait_for_turn_controls(arena)
	await _check_practice_flow()
	if not failed:
		print("PASS: battle — rules, aim, camera, room entry, movement, items, fire, skills, damage, HUD, restart, rewards, practice range and return paths")


## The arena should show the Set saved in the bag; a fresh profile wears none.
func _dress_in_pilot_set() -> void:
	var look := Profile.loadout(Profile.load_profile())
	look.frame = "male"
	look.outfit = "outfit_male_pilot"
	_check(Profile.save_loadout(Profile.load_profile(), look) == OK, "The battle fixture wears the Pilot Set")


## Lobby → Phòng chờ through the arena building, as a player enters.
func _enter_room() -> void:
	var lobby = await _scene()
	_check(lobby.name == "Lobby", "Game opens in the lobby")
	var arena: Button = current_scene.area_buttons["duel"]
	await _mouse_click(arena.get_global_rect().position + current_scene._info.duel.bounds.get_center() - arena.position)
	await _wait_for_scene("Hub")


func _check_charge_cycle(arena) -> void:
	arena._restart()
	await _wait_for_turn_controls(arena)
	arena.match_state.aim_ticks = 2
	_key(KEY_SPACE, true)
	var third_frames := roundi(arena.CHARGE_SECONDS / 3.0 / Rules.STEP)
	await _frames(third_frames)
	_check(absf(arena.power - 1.0 / 3.0) < 0.02 and not arena.charge_returning,
		"After a third of the charge time the power bar reaches one third")
	var peak_frames := roundi(arena.CHARGE_SECONDS / Rules.STEP)
	await _frames(peak_frames - third_frames + 20)
	_check(arena.charge_returning and arena.power > 0.0 and arena.power < 1.0 and arena.match_state.aim_ticks == 2,
		"A held charge rebounds from full power even when the turn clock is nearly out")
	var shown_power: float = arena.hud.power_value
	_key(KEY_SPACE, false)
	_check(arena.match_state.phase == Rules.Phase.FLIGHT and is_equal_approx(arena.hud.last_power, shown_power),
		"Releasing during rebound launches at the displayed power")

	arena._restart()
	await _wait_for_turn_controls(arena)
	var shooter: int = arena.match_state.active
	_key(KEY_SPACE, true)
	await _frames(peak_frames * 2 + 4)
	_check(arena.match_state.turn == 2 and arena.match_state.phase == Rules.Phase.AIM and arena.power == 0.0
		and arena.match_state.rage[shooter] == 0 and arena.match_state.flights.is_empty() and arena.hud.last_power < 0.0,
		"Returning to zero loses exactly one duel turn without a projectile or manual-pass rage")
	_key(KEY_SPACE, false)
	await _frames(4)
	_check(arena.match_state.turn == 2 and arena.match_state.phase == Rules.Phase.AIM,
		"Releasing the expired charge cannot fire on the new turn")
	await _check_ddtank_controls(arena)


## SD-12 GM-17: DDTank41 controls. Space alone charges in whole 1% steps (4.0 s to full), a click on the
## ruler only moves the mark, W/S turn like ↑/↓ (1° at once, then 25° a second after 0.1 s), A/D walk, and
## Space held while walking waits for the fighter to stop.
func _check_ddtank_controls(arena) -> void:
	arena._restart()
	await _wait_for_turn_controls(arena)
	_check(is_equal_approx(arena.CHARGE_SECONDS, 4.0), "The bar fills in 4.0 s (got %s)" % arena.CHARGE_SECONDS)
	_key(KEY_SPACE, true)
	var whole := true
	for frame in 50:
		await _frames(1)
		whole = whole and is_equal_approx(arena.power * 100.0, roundf(arena.power * 100.0))
	_check(whole and absf(arena.power - 0.20) <= 0.011, "Charging moves in whole percents, 1%% per 0.04 s (got %s after 50 frames)" % arena.power)
	_key(KEY_SPACE, false)
	await _frames(1)
	_check(arena.match_state.phase == Rules.Phase.FLIGHT and is_equal_approx(arena.hud.last_power * 100.0,
		roundf(arena.hud.last_power * 100.0)), "Space fires a whole percent")

	arena._restart()
	await _wait_for_turn_controls(arena)
	var bar: Vector2 = arena.hud.power_strip.get_global_transform() * arena.hud.POWER_BAR.get_center()
	_mouse(bar, true)
	await _frames(30)
	_check(arena.power == 0.0 and arena.charge_source == arena.ChargeSource.NONE and arena.hud.power_mark > 0.0,
		"Holding the mouse on the track sets the mark and does not charge")
	_mouse(bar, false)
	await _frames(2)
	_check(arena.match_state.phase == Rules.Phase.AIM, "Releasing the mouse on the track does not fire")

	var start: float = clampf(45.0, arena.match_state.min_angle(), arena.match_state.max_angle() - 20.0)
	arena._set_angle(start)
	_key(KEY_W, true)
	await _frames(1)
	_check(is_equal_approx(arena.angle, start + 1.0), "W turns the gun up 1° at once")
	await _frames(30)
	var held: float = arena.angle - start
	_check(held >= 10.0 and held <= 14.0, "Holding W turns about 25° a second after 0.1 s (got %s° in 0.5 s)" % held)
	_key(KEY_W, false)
	var top: float = arena.angle
	_key(KEY_S, true)
	_key(KEY_S, false)
	await _frames(1)
	_check(is_equal_approx(arena.angle, top - 1.0), "S turns the gun down 1°")

	var feet: Vector2 = arena.match_state.feet[arena.match_state.active]
	_key(KEY_D, true)
	await _frames(6)
	_check(arena.match_state.feet[arena.match_state.active] != feet, "D walks like →")
	_key(KEY_SPACE, true)
	await _frames(6)
	_check(arena.charge_source == arena.ChargeSource.NONE and arena.power == 0.0, "Space waits while the fighter walks")
	_key(KEY_D, false)
	await _frames(6)
	_check(arena.charge_source == arena.ChargeSource.KEYBOARD, "The held Space charges once the fighter stops")
	_key(KEY_SPACE, false)
	await _frames(2)


func _check_duel_reward(arena) -> void:
	var before := Profile.load_profile()
	arena._restart()
	arena.match_state.wind = 0.0
	arena.match_state.health[1 - arena.match_state.active] = 1
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.angle = 45.0
	arena.power = 0.48
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	for step in range(210):
		if arena.match_state.phase == Rules.Phase.FINISHED:
			break
		await physics_frame
	var hud = arena.hud
	_check(arena.match_state.phase == Rules.Phase.FINISHED and hud.reward_open()
		and hud.reward_title.text == "P%d thắng trận" % (arena.match_state.winner + 1)
		and hud.reward_cards.size() == 3 and hud.reward_cards[0].has_focus(),
		"An actual finishing shot opens the reward draw and focuses the first card")
	var unclaimed := Profile.load_profile()
	var shooter_won: bool = arena.match_state.winner == 0
	var level := Level.level_for_xp(int(before.get("xp", 0)))
	var expected_xp := Level.duel_xp(shooter_won, arena.match_state.damage_dealt[0], 1 if shooter_won else 0, level, level)
	_check(arena.reward_xp == expected_xp and int(unclaimed.xp) == int(before.get("xp", 0)) + expected_xp
		and arena.reward_xp_before == int(before.get("xp", 0)),
		"A finished duel credits P1's experience at once, without waiting for a card (SD-13)")
	_check(("+%d KN" % expected_xp) in hud.reward_xp_label.text, "The reward strip shows the experience just earned")
	hud.show_rewards(arena.match_state, Level.xp_for_level(13) - 5, 32)
	_check(hud.reward_xp_label.text.begins_with("Lên cấp 13!") and "HP %d → %d" % [Level.base_hp(12), Level.base_hp(13)]
		in hud.reward_xp_label.text and not hud.reward_xp_bar.visible, "A level-up names the new level and base HP")
	hud.show_rewards(arena.match_state, arena.reward_xp_before, arena.reward_xp)
	_check(Economy.grant_duel_xp(arena.reward_match_id, expected_xp) == ERR_ALREADY_EXISTS
		and int(Profile.load_profile().xp) == int(unclaimed.xp), "A duel's experience is credited only once")
	_check(Economy.balance(unclaimed, "gold") == Economy.balance(before, "gold")
		and int(unclaimed.glass_shards) == int(before.glass_shards), "Rewards wait for a card choice")
	for key in [KEY_ESCAPE, KEY_R, KEY_H]:
		_key(key, true)
		_key(key, false)
	_check(current_scene == arena and hud.reward_open() and not hud.help_open(),
		"Match shortcuts cannot dismiss the unclaimed reward draw")
	var gold := Economy.REWARD_GOLD + int(arena.reward_bonuses[1])
	await _mouse_click(hud.reward_cards[1].get_global_rect().get_center())
	var after := Profile.load_profile()
	_check("+%d Vàng" % gold in hud.reward_cards[1].text
		and not hud.reward_replay.disabled and not hud.reward_room.disabled
		and Economy.balance(after, "gold") == Economy.balance(before, "gold") + gold
		and int(after.glass_shards) == int(before.glass_shards) + Economy.REWARD_SHARDS,
		"The chosen card reveals the credited Gold and shard and enables navigation")
	await _mouse_click(hud.reward_cards[2].get_global_rect().get_center())
	_check(Economy.reward_duel(arena.reward_match_id) == ERR_ALREADY_EXISTS
		and Economy.balance(Profile.load_profile(), "gold") == Economy.balance(after, "gold"),
		"A second card and a replayed receipt cannot pay twice")
	var completed_id: String = arena.reward_match_id
	await _mouse_click(hud.reward_replay.get_global_rect().get_center())
	_check(not hud.reward_open() and arena.match_state.phase == Rules.Phase.AIM
		and arena.reward_match_id != completed_id, "Playing again resets the draw for the next duel")

	# Exercise the same end-of-match transition for a tie and a failed save.
	Profile.update(func(profile: Dictionary) -> Error:
		profile.wallet.gold = Profile.MAX_BALANCE
		return OK)
	arena.match_state.health[0] = 0
	arena.match_state.health[1] = 0
	arena.match_state.winner = -1
	arena.match_state.phase = Rules.Phase.FINISHED
	await process_frame
	await physics_frame
	await process_frame
	_check(hud.reward_open() and hud.reward_title.text == "Hòa trận", "A tie opens the same reward draw")
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await process_frame
	_check(hud.reward_cards[0].text == "Thử lưu lại" and hud.reward_cards[1].disabled
		and not hud.reward_room.disabled and hud.reward_replay.disabled,
		"A failed save allows retrying the same card or leaving the room")
	Profile.update(func(profile: Dictionary) -> Error:
		profile.wallet.gold = after.wallet.gold
		return OK)
	_key(KEY_ENTER, true)
	_key(KEY_ENTER, false)
	await process_frame
	_check(hud.reward_replay.has_focus() and int(Profile.load_profile().glass_shards) == int(after.glass_shards) + Economy.REWARD_SHARDS,
		"Enter retries the selected reward and focuses replay after a successful save")


## SD-12 GM-11: the camera frames the seat on turn, follows the shot, and the minimap frame and clicks move it.
func _check_camera_and_minimap() -> void:
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	var state: Rules = arena.match_state
	state.wind = 0.0
	var hud = arena.hud
	var view: Rect2 = arena.view_rect()
	_check(view.size == Maps.VIEW_SIZE and view.has_point(state.feet[state.active]), "The camera opens on the seat on turn")
	_check(arena.position == -view.position and hud.view_rect == view, "The world scrolls under a still HUD and the minimap frame matches")
	_check(not view.has_point(state.feet[1 - state.active]), "On the wide field the opponent starts outside the view")
	arena._toggle_peek()
	for step in 120:
		await physics_frame
	_check(arena.view_rect().has_point(state.feet[1 - state.active]), "V shows the opponent")
	arena._toggle_peek()
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = hud.MAP_AREA.position + Vector2(72, 40)
	hud._on_map_input(event)
	_check(arena.camera_manual and arena.camera_manual_center.is_equal_approx(Vector2(720, 400)),
		"A minimap click looks at the matching field point")
	for step in 120:
		await physics_frame
	_check(arena.view_rect().get_center().distance_to(Vector2(720, 400)) < 4.0, "The camera reaches the minimap point")
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	_check(not arena.camera_manual and not arena.camera_peek, "Charging brings the camera back to the shooter")
	arena.angle = 45.0
	arena.power = 0.6
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	var followed := true
	for step in 400:
		await physics_frame
		if state.phase != Rules.Phase.FLIGHT:
			break
		if step > 30 and not arena.view_rect().grow(40.0).has_point(state.projectile):
			followed = false
	_check(followed, "The camera keeps the shot in view")
	var shooter_after: int = state.active
	for step in 150:
		await physics_frame
	_check(arena.view_rect().has_point(state.feet[shooter_after]), "After the blast the camera moves to the next seat")
	arena.queue_free()
	await process_frame


func _check_admin_aim() -> void:
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _wait_for_turn_controls(arena)
	arena.match_state.wind = 0.0
	arena._set_angle(20.0)
	var button: Button = arena.hud.admin_aim_button
	_check(button != null and button.visible and not button.disabled, "The debug HUD exposes the aim calculator")
	if button != null:
		await _mouse_click(button.get_global_rect().get_center())
		# The default Sấm Sét's launch point includes the MB-21 ground sink.
		_check(arena.angle == 20.0 and arena.hud.power_mark == 0.57 and "Trúng thẳng" in arena.last_shot
			and arena.match_state.turn == 1 and arena.match_state.flights.is_empty(),
			"The admin button places the recommended angle and power mark without firing (got %s°, %s)"
				% [arena.angle, arena.hud.power_mark])
		arena._update_admin_path()
		_check(arena.admin_trace and arena.admin_path.size() > 2 and arena.admin_impact.is_finite(),
			"The admin calculator draws a red preview path to the predicted impact")
		arena._set_angle(35.0)
		var previous_end: Vector2 = arena.admin_impact
		arena._update_admin_path()
		_check(arena.admin_impact != previous_end, "The admin preview follows the angle")
	arena._set_angle(45.0)
	var shortcut := InputEventKey.new()
	shortcut.keycode = KEY_D
	shortcut.ctrl_pressed = true
	shortcut.shift_pressed = true
	shortcut.pressed = true
	root.push_input(shortcut)
	_check(arena.hud.power_mark == 0.48, "Ctrl+Shift+D calculates aim in a debug match (got %s)" % arena.hud.power_mark)
	arena.free()


func _check_volley_reactions() -> void:
	# On the temple with no wind, 45° at 48% hits the other seat and 20° at 40% hits the gate.
	var cases := [
		["Freeze hits", Rules.Item.FREEZE, 0, 45.0, 0.48, false, "P2 bị đóng băng"],
		["Freeze misses", Rules.Item.FREEZE, 0, 20.0, 0.40, true, "Băng trượt"],
		["P1 teleports", Rules.Item.TELEPORT, 0, 45.0, 0.48, false, "P1 đã bay tới chỗ mới"],
		["P2 teleports", Rules.Item.TELEPORT, 1, 45.0, 0.48, false, "P2 đã bay tới chỗ mới"],
		["P1 teleports under cooldown", Rules.Item.TELEPORT, 0, 45.0, 0.48, false, "P1 đã bay tới chỗ mới", true],
		["Normal shot hits", -1, 0, 45.0, 0.48, false, "P2 mất"],
		["Normal shot misses", -1, 0, 20.0, 0.40, true, "Chạm đá"],
		["Normal shot hits self", -1, 0, 80.0, 0.0, true, "P1 mất"],
		["Normal shot leaves the arena", -1, 0, 45.0, 1.0, true, "ra ngoài sân"],
	]
	for shot: Array in cases:
		var arena = load("res://battle/wind_temple.tscn").instantiate()
		root.add_child(arena)
		arena.set_physics_process(false)
		var shooter: int = shot[2]
		arena.match_state.active = shooter
		arena.match_state.wind = 0.0
		var bay_cooldown := shot.size() > 7
		if bay_cooldown:
			arena.match_state.delay[1 - shooter] = 10000
		if shot[0] == "Normal shot hits self":
			# SD-09: a 0% drop lands 29 px from the feet, past Sấm Sét's 26.4 px reach; Lựu Đạn's 47 px hole reaches it.
			arena.match_state.weapons[shooter].crater = 47.0
		if shot[1] >= 0:
			arena._use_item(shot[1])
		arena._start_charge(arena.ChargeSource.KEYBOARD)
		arena.angle = shot[3]
		arena.power = shot[4]
		arena._release_charge(arena.ChargeSource.KEYBOARD)
		var turn_before: int = arena.match_state.turn
		var bay_flash := false
		for _step in range(400):
			if arena.match_state.phase != Rules.Phase.FLIGHT:
				break
			arena._advance_shot()
			if not arena.teleport_visual.is_empty():
				# Bay lands at once like DDTank41: the shooter stands on the new spot and the turn has already passed.
				bay_flash = true
				_check(arena.match_state.phase == Rules.Phase.AIM and arena.match_state.turn == turn_before + 1
					and arena.teleport_visual.get("seat", -1) == shooter
					and arena.teleport_visual.get("to", Vector2.INF) == arena.match_state.feet[shooter],
					"%s moves the shooter and changes the turn on landing" % shot[0])
				arena.teleport_visual.age = arena.TELEPORT_FLASH_DURATION - Rules.STEP * 0.5
				arena._physics_process(Rules.STEP)
				_check(arena.teleport_visual.is_empty(), "%s clears the Bay flash on time" % shot[0])
		_check(arena.match_state.phase != Rules.Phase.FLIGHT and shot[6] in arena.last_shot,
			"%s resolves with the expected feedback" % shot[0])
		_check((arena.rigs[shooter]._shake == 0.0) == shot[5], "%s reacts according to the outcome" % shot[0])
		_check(arena.rigs[1 - shooter]._shake == INF, "%s never shakes the other seat" % shot[0])
		if shot[1] == Rules.Item.TELEPORT:
			_check(bay_flash, "%s flashes both Bay spots" % shot[0])
		if bay_cooldown:
			arena._refresh_hud()
			var bay: Button = arena.hud.item_buttons[Rules.Item.TELEPORT]
			_check(bay.disabled and "Hồi sau 1 lượt nữa" in bay.tooltip_text and arena.hud.item_icons[Rules.Item.TELEPORT].charges == 1,
				"Bay HUD reports the remaining cooldown on the slot and in its tooltip")
			arena._pass_turn()
			_check(not bay.disabled and arena.match_state.charges_left(Rules.Item.TELEPORT) == 1,
				"Bay HUD re-enables when the cooldown expires")
		arena.free()
	var teleport_arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(teleport_arena)
	teleport_arena.set_physics_process(false)
	_check(is_equal_approx(teleport_arena.TELEPORT_FLASH_DURATION, 0.3),
		"The Bay flash lasts 0.3 s and never holds the turn")
	teleport_arena.volley_shooter = 0
	var origin: Vector2 = teleport_arena.match_state.feet[0]
	teleport_arena.match_state.events.clear()
	teleport_arena.match_state.events.append({"type": "teleport", "from": origin, "to": origin, "ok": false})
	teleport_arena._consume_events()
	_check(teleport_arena.teleport_visual.is_empty(), "Blocked teleport produces no teleport visual")
	var reduced_before := Rig.reduced_motion
	Rig.reduced_motion = true
	teleport_arena.match_state.events.append({"type": "teleport", "from": origin, "to": origin + Vector2(100, 0), "ok": true})
	teleport_arena._consume_events()
	_check(teleport_arena.teleport_visual.is_empty() and not teleport_arena.rigs[0].is_flying(),
		"Reduced motion teleports immediately without flight or moving streaks")
	Rig.reduced_motion = reduced_before
	teleport_arena.free()


## SD-12 GM-14: ↑/↓ and the angle dial re-aim the rounds still waiting in a +1/+2 volley.
func _check_round_aim() -> void:
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.intro_remaining = 0.0
	var state: Rules = arena.match_state
	state.wind = 0.0
	arena._use_item(Rules.Item.PLUS_TWO)
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.angle = 50.0
	arena.power = 0.6
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	_check(state.next_round_pending() and "Viên 2/3" in arena.last_shot and arena.hud.dial_enabled,
		"A +2 volley announces the second round and keeps the angle dial live")
	var up := InputEventKey.new()
	up.keycode = KEY_UP
	up.pressed = true
	arena._input(up)
	up = up.duplicate()
	up.pressed = false
	arena._input(up)
	_check(is_equal_approx(state.next_round_angle(), 51.0) and is_equal_approx(arena.angle, 51.0)
		and "51°" in arena.last_shot, "↑ during the volley re-aims the next round by one degree")
	arena.hud.angle_selected.emit(55.0)
	_check(is_equal_approx(state.next_round_angle(), 55.0), "The angle dial re-aims the next round")
	var second_round_angle := NAN
	for _step in range(600):
		if state.phase != Rules.Phase.FLIGHT:
			break
		arena._physics_process(Rules.STEP)
		if is_nan(second_round_angle) and state.flights.any(func(flight: Dictionary) -> bool: return flight.round == 1):
			second_round_angle = state.next_round_angle()
			_check(state.flights.any(func(flight: Dictionary) -> bool: return flight.round == 0),
				"The second round leaves while the first is still airborne")
	_check(second_round_angle == 55.0, "The second round leaves at the re-aimed angle")
	_check(state.phase == Rules.Phase.AIM and arena.hud.dial_enabled and not state.next_round_pending(),
		"After the volley the dial belongs to the next aim phase")
	arena.queue_free()




func _check_practice_flow() -> void:
	current_scene._return_to_hub()
	await _wait_for_scene("Hub")
	var room = await _scene()
	_check(room.mode == 2 and room.selected_map == Maps.Id.SKYTRAIN, "Leaving a duel returns to the same tab and map")
	_check(room.duel_items_enabled, "Returning to the room keeps standard combat items available")
	await _mouse_click(room.mode_buttons[1].get_global_rect().get_center())
	_check(room.mode == 1 and room.play_button.text.begins_with("Vào phòng tập"), "The practice tab updates the room")
	_check(not room.setup.is_visible_in_tree(), "Purchased items are hidden in practice")
	await _mouse_click(room.map_buttons[Maps.Id.WIND_TEMPLE].get_global_rect().get_center())
	_check(room.map_title.text == "Đền Đỉnh Gió", "The practice briefing follows the map")
	await _mouse_click(current_scene.play_button.get_global_rect().get_center())
	await _wait_for_scene("Arena")
	var arena = await _scene()
	var hud = arena.hud
	_check(arena.practice and arena.match_state.practice, "The practice tab opens the practice range")
	_check(hud.player_titles[1].text == "Bia" and "Hồi bia" in hud.restart_button.tooltip_text,
		"The practice HUD shows the target and the reset button")
	_check(not hud.support_panel.visible and hud.damage_buttons[1].visible and hud.damage_buttons[4].visible
		and hud.skills_toggle.text == "Kỹ năng: Tắt",
		"Practice shows the damage ladder, hides duel support, and starts with skills off")
	_check(not hud.bag_buttons[0].is_visible_in_tree() and not hud.rage_button.visible,
		"Practice hides purchased items and Nộ")
	_check(hud.status_label.text.begins_with("Phòng tập  ·  Phát 1"), "The status counts the next shot")

	arena.match_state.wind = 0.0
	arena.match_state.weapons[0].crit = 0.0
	_key(KEY_SPACE, true)
	await _frames(roundi(arena.CHARGE_SECONDS / Rules.STEP) * 2 + 2)
	_key(KEY_SPACE, false)
	_check(arena.match_state.turn == 1 and arena.match_state.shots == 0 and arena.match_state.phase == Rules.Phase.AIM,
		"An expired practice charge neither fires nor changes the turn")
	var practice_weapon: Dictionary = arena.match_state.weapons[0]
	var practice_damage := roundi(float(practice_weapon.damage) * float(practice_weapon.attack_multiplier))
	await _practice_shot(arena, 45.0, 0.48)
	_check(arena.match_state.health[1] == Rules.MAX_HP - practice_damage and arena.match_state.active == 0, "A practice hit damages the target without passing the turn")
	_check(arena.ghost_path.size() > 10 and arena.ghost_label == "45° · Lực 48", "The previous trajectory is kept with its angle and power")
	_check("Trúng 1 / 1 phát" in hud.stamina_labels[1].text, "The target card counts hits")
	_check(("Bia mất %d HP" % practice_damage) in hud.feedback_label.text, "Feedback summarises the previous shot")
	# Review R2/R3: target numbers sit left of the HUD target card, and a critical practice line drops the aim to fit.
	# The card lives on the HUD layer; move it into field coordinates to compare with the number (GM-11 camera).
	var target_card: Rect2 = hud.player_cards[1].get_rect()
	target_card.position += arena.view_rect().position
	_check(arena.damage_popups.size() == 1 and arena.damage_popups[0].anchor.x + 50.0 < target_card.position.x,
		"Practice target numbers stay clear of the target card")
	arena.volley_notes.append("Bạo kích")
	arena._report_damage(Vector2i(0, practice_damage))
	_check(arena.last_shot == "Bia mất %d HP  ·  Bạo kích" % practice_damage and arena.volley_notes.is_empty(),
		"A critical practice hit keeps the feedback line short")
	var first_end: Vector2 = arena.ghost_path[arena.ghost_path.size() - 1]
	await _practice_shot(arena, 20.0, 0.40)
	var second_end: Vector2 = arena.ghost_path[arena.ghost_path.size() - 1]
	_check(second_end.distance_to(first_end) > 50.0 and second_end.x > 640.0 and second_end.x < 800.0,
		"The ghost switches to the latest resolved shot")
	_check("Chạm đá" in hud.feedback_label.text and hud.status_label.text.contains("Phát 3"), "A gate hit is identified and counted")

	var practice_controls: Array[Button] = [hud.skills_toggle, hud.damage_buttons[0], hud.wind_button]
	for index in range(practice_controls.size() - 1):
		_check(not practice_controls[index].get_global_rect().intersects(practice_controls[index + 1].get_global_rect()),
			"Practice tools have separate click areas")
	await _mouse_click(hud.skills_toggle.get_global_rect().get_center())
	_check(arena.match_state.skills_enabled and hud.skills_toggle.text == "Kỹ năng: Bật"
		and not hud.damage_buttons[0].disabled, "The skill switch turns the +30% item on")
	await _mouse_click(hud.wind_button.get_global_rect().get_center())
	_check(hud.feedback_label.text.begins_with("Đã đổi gió"), "The wind button rolls a new wind")
	_key(KEY_R, true)
	await _frames(2)
	_check(arena.match_state.health[1] == Rules.MAX_HP and arena.match_state.shots == 0 and arena.ghost_path.is_empty(),
		"Reset restores the target, counters and ghost")
	_key(KEY_ESCAPE, true)
	await _wait_for_scene("Hub")
	room = await _scene()
	_check(room.mode == 1 and room.selected_map == Maps.Id.WIND_TEMPLE and room.mode_buttons[1].button_pressed,
		"Leaving practice returns to the practice tab and map")
	_key(KEY_ESCAPE, true)
	await _wait_for_scene("Lobby")
	_check(is_instance_valid(current_scene) and current_scene.name == "Lobby", "Escape in the room returns to the lobby")


func _check_default_demo_map() -> void:
	var direct = load("res://battle/arena.tscn").instantiate()
	_check(direct.map_id == Maps.Id.WIND_TEMPLE, "Running the default arena scene opens Wind Temple")
	direct.free()
	var single_room = current_scene
	await _mouse_click(single_room.mode_buttons[2].get_global_rect().get_center())
	await _mouse_click(single_room.purchase_seat_buttons[1].get_global_rect().get_center())
	await _mouse_click(single_room.purchase_shop_buttons[0].get_global_rect().get_center())
	_check(single_room.purchased_loadouts[1][0] == Rules.Item.FREEZE and single_room.battle_item_count() == 1
		and single_room.wallet_label.text.ends_with("Trừ khi vào: %d" % Economy.BATTLE_ITEM_PRICE),
		"Khiêu chiến prices P2's Freeze before entering")
	await _mouse_click(single_room.mode_buttons[1].get_global_rect().get_center())
	_check(single_room.battle_loadouts().is_empty() and single_room.battle_item_count() == 0,
		"Phòng tập carries neither bag")
	await _mouse_click(single_room.mode_buttons[2].get_global_rect().get_center())
	_check(single_room.purchased_loadouts[1][0] == Rules.Item.FREEZE and single_room.battle_item_count() == 1,
		"Returning to Khiêu chiến brings P2's pick back")
	await _mouse_click(single_room.mode_buttons[0].get_global_rect().get_center())
	_check(single_room.battle_loadouts()[1].is_empty() and single_room.wallet_label.text.ends_with("Trừ khi vào: 0"),
		"Trận đơn drops P2's bag from the preview")
	var single_gold: int = Economy.balance(Profile.load_profile(), "gold")
	var duel = await _play_from_room()
	_check(Economy.balance(Profile.load_profile(), "gold") == single_gold
		and duel.match_state.item_charges[1].get(Rules.Item.FREEZE, 0) == 0
		and duel.purchased_loadouts[1].is_empty(),
		"Trận đơn charges nothing for P2's Khiêu chiến bag and gives P2 no bought Freeze (SD-02 1.4)")
	_check(duel.match_state.map_id == last_found_map and duel.get_node(duel.MAP_NODES[last_found_map]).visible,
		"Trận đơn plays the map the search found")
	duel._restart()
	_check(duel.match_state.map_id == last_found_map, "Restart keeps the found map")
	duel._return_to_hub()
	await _wait_for_scene("Hub")
	var room = await _scene()
	await _mouse_click(room.mode_buttons[1].get_global_rect().get_center())
	_check(room.map_buttons[Maps.Id.WIND_TEMPLE].button_pressed, "The practice room defaults to Wind Temple")
	await _mouse_click(room.play_button.get_global_rect().get_center())
	await _wait_for_scene("Arena")
	var drill = await _scene()
	_check(drill.practice and drill.match_state.map_id == Maps.Id.WIND_TEMPLE
		and drill.get_node("WindTemple").visible, "Starting practice without a map change plays Wind Temple")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait_for_scene("Hub")
	room = await _scene()
	await _mouse_click(room.mode_buttons[0].get_global_rect().get_center())


func _practice_shot(arena, angle: float, shot_power: float) -> void:
	arena.angle = angle
	arena.power = shot_power
	arena.charge_source = arena.ChargeSource.KEYBOARD
	var shots: int = arena.match_state.shots
	_key(KEY_SPACE, false)
	await _frames(2)
	_check(arena.match_state.shots == shots + 1, "Releasing fires a practice shot")
	for frame in range(240):
		if arena.match_state.phase == Rules.Phase.AIM:
			break
		await physics_frame
	await _frames(2)




func _check_consecutive_turn_intro() -> void:
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fair_mode = true
	root.add_child(arena)
	arena.set_physics_process(false)
	var state = arena.match_state
	var seat: int = state.active
	var before: int = state.turn
	state.delay[seat] = 0
	state.delay[1 - seat] = 100000
	_check(state.pass_turn() and state.active == seat and state.turn == before + 1,
		"Delay can give the same player another playable turn")
	arena._physics_process(Rules.STEP)
	_check(arena.hud.turn_intro.visible and arena.hud.turn_intro_label.text == "Đến lượt P%d!" % (seat + 1)
		and state.aim_ticks == Rules.AIM_TICKS and arena.intro_remaining > 0.0,
		"The same player sees the turn announcement before the clock starts")
	for tick in range(ceili(arena.TURN_INTRO_DURATION / Rules.STEP) + 1):
		arena._physics_process(Rules.STEP)
	_check(not arena.hud.turn_intro.visible and state.aim_ticks < Rules.AIM_TICKS,
		"The clock starts after the announcement")
	before = state.turn
	state.delay[seat] = 100000
	state.delay[1 - seat] = 0
	state.frozen[1 - seat] = 1
	_check(state.pass_turn() and state.active == seat and state.turn == before + 2,
		"A frozen opponent is skipped before the same player acts again")
	arena._physics_process(Rules.STEP)
	_check(arena.hud.turn_intro.visible and state.aim_ticks == Rules.AIM_TICKS,
		"A playable turn after a frozen skip gets an announcement and a full clock")
	arena.queue_free()




func _check_skill_rules() -> void:
	var baseline := Rules.new(P1_OPENING_SEED)
	var powered := Rules.new(P1_OPENING_SEED)
	var shielded := Rules.new(P1_OPENING_SEED)
	shielded.active = 1
	_check(shielded.use_skill(Rules.Skill.GUARD), "P2 can arm a shield")
	_resolve_shot(shielded, 55.0, 0.0)
	_check(shielded.active == 0 and shielded.guarding[1], "Shield stays armed on the opponent's turn")
	_check(powered.use_item(Rules.Item.DAMAGE_30), "P1 can boost their shot")
	_check(powered.use_skill(Rules.Skill.GUARD) and not powered.use_skill(Rules.Skill.GUARD),
		"A skill cannot spend its cost twice in one turn")
	for state: Rules in [baseline, powered, shielded]:
		state.wind = 2.1
		_resolve_shot(state, 45.0, 0.46)
	_check(powered.health[1] < baseline.health[1], "Boost raises actual damage")
	_check(shielded.health[1] > baseline.health[1], "Shield reduces actual damage")
	# The shield cost raised P2's delay, so P1 may play again before P2 returns.
	while shielded.active == 0 and shielded.phase == Rules.Phase.AIM:
		_resolve_shot(shielded, 80.0, 0.0)
	_check(not shielded.guarding[1] and shielded.stamina[1] == Rules.MAX_STAMINA,
		"Shield expires and stamina refills at the owner's next turn")
	_check(powered.damage_items.is_empty(), "Boost expires when the shot resolves")
	powered.stamina[powered.active] = Rules.SKILL_COSTS[Rules.Skill.GUARD] - 1
	_check(not powered.use_skill(Rules.Skill.GUARD), "A skill requires enough stamina")


func _check_temple_rules() -> void:
	for shooter in range(2):
		var low := Rules.new(1, Maps.DEFAULT_MAP)
		low.active = shooter
		low.wind = 0.0
		_resolve_shot(low, 20.0, 0.40)
		_check(low.has_impact and low.impact.x > 640.0 and low.impact.x < 800.0,
			"The gate stops shallow shots from both sides")
		_check(low.health[1 - shooter] == Rules.MAX_HP, "The gate keeps the opponent out of blast range")

		var high := Rules.new(1, Maps.DEFAULT_MAP)
		high.active = shooter
		high.wind = 0.0
		_resolve_shot(high, 45.0, 0.48)
		_check(high.has_impact and high.health[1 - shooter] < Rules.MAX_HP,
			"Both spawns damage the opponent with the same angle and power")
		var finish := Rules.new(1, Maps.DEFAULT_MAP)
		finish.active = shooter
		for shot in range(12):
			if finish.phase == Rules.Phase.FINISHED:
				break
			finish.wind = 0.0
			_resolve_shot(finish, 45.0, 0.48)
		_check(finish.phase == Rules.Phase.FINISHED and finish.winner != -1,
			"A full HP match can finish from either spawn")


func _check_rage_rules() -> void:
	var duel := Rules.new(P1_OPENING_SEED, Maps.DEFAULT_MAP)
	_no_crit(duel)
	_check(not duel.use_rage(), "Rage starts empty")
	duel.wind = 0.0
	_resolve_shot(duel, 45.0, 0.48)
	_check(duel.active == 1 and duel.rage[1] == DIRECT_HIT / Rules.RAGE_HP_PER_POINT and duel.rage[0] == Rules.SHOT_RAGE,
		"Taking opponent damage builds the receiver's rage")
	duel.rage[1] = Rules.MAX_RAGE
	_check(duel.use_rage() and duel.can_use_item(Rules.Item.DAMAGE_30), "Rage stacks with damage items")
	_check(not duel.use_rage() and duel.rage_armed and duel.rage[1] == 0, "Pow cannot be cancelled and spends the bar (SD-07)")
	_check(duel.use_skill(Rules.Skill.GUARD), "Rage can be combined with a shield")
	duel.wind = 0.0
	_resolve_shot(duel, 45.0, 0.48)
	_check(duel.health[0] == Rules.MAX_HP - roundi(Rules.BASE_DAMAGE * Rules.RAGE_DAMAGE_MULTIPLIER)
		and duel.rage[1] == Rules.SHOT_RAGE and not duel.rage_armed,
		"A rage shot consumes the charge and applies 20% bonus damage")
	duel.rage[0] = Rules.MAX_RAGE
	_check(duel.use_rage(), "A full bar arms rage")
	duel.wind = 0.0
	_resolve_shot(duel, 45.0, 1.0)
	_check(duel.rage[0] == Rules.SHOT_RAGE and not duel.rage_armed, "A rage shot also consumes charge when it misses")


func _check_fixed_terrain_movement() -> void:
	for shooter in range(2):
		var duel := Rules.new(1, Maps.DEFAULT_MAP)
		duel.active = shooter
		var inward := 1 if shooter == 0 else -1
		var spawn := Maps.spawn(Maps.DEFAULT_MAP, shooter)
		var shapes := duel.terrain.duplicate()
		# Spend stamina down to a 250-unit walk: it ends on the bridge before the gate (1440 field, GM-11).
		const WALK := 250
		duel.stamina[shooter] = WALK
		for step in range(ceili(WALK / Rules.MOVE_PER_STEP) + 30):
			duel.move_active(inward)
		var position := duel.feet[shooter]
		_check(position.y > spawn.y, "Walking down the stairs lowers the fighter")
		_check(absf(position.x - spawn.x) == WALK and duel.walk_left() == 0.0 and duel.stamina[shooter] == 0
			and not duel.can_move(), "Walking spends one stamina per unit and stops when stamina runs out")
		_check(duel.fighter(shooter).end.y == position.y and duel.muzzle() == position + duel.muzzle_offset(shooter) * Vector2(inward, 1),
			"Fighter collision and muzzle follow the new position")
		duel.wind = 0.0
		duel.fire(20.0, 0.40)
		duel.move_active(inward)
		_check(duel.feet[shooter] == position, "A fighter cannot move during flight")
		for step in range(240):
			if duel.phase != Rules.Phase.FLIGHT:
				break
			duel.advance_shot()
		_check(duel.terrain == shapes and duel.active != shooter
			and duel.walk_left() == duel.stamina_cap(duel.active) and duel.walk_spent == 0,
			"A shot leaves the geometry intact and refreshes movement for the next player")
		duel.active = shooter
		duel.stamina[shooter] = duel.stamina_cap(shooter)
		for step in range(200):
			duel.move_active(inward)
		var gate_side := 650.0 if shooter == 0 else 790.0
		_check(absf(duel.feet[shooter].x - gate_side) >= Rules.FIGHTER_SIZE.x / 2.0 and duel.walk_left() > 0.0,
			"The gate blocks walking without consuming unused movement")

	var edge := Rules.new(P1_OPENING_SEED)
	for step in range(240):
		edge.move_active(-1)
	_check(edge.fighter(0).position.x >= 0.0 and edge.feet[0].y == Maps.spawn(Maps.DEFAULT_MAP, 0).y,
		"The plateau edge stops a fighter")
	# Playtest 2026-12-14: fighters walk through each other like DDTank41.
	var crossing := Rules.new(P1_OPENING_SEED)
	crossing.feet[1] = crossing.feet[0] + Vector2(Rules.FIGHTER_SIZE.x + Rules.MOVE_PER_STEP, 0)
	crossing.move_active(1)
	crossing.move_active(1)
	_check(crossing.fighter(0).intersects(crossing.fighter(1))
		and crossing.stamina[0] == crossing.stamina_cap(0) - roundi(2.0 * Rules.MOVE_PER_STEP),
		"The fighter walks into the opponent's body instead of stopping at it")
	crossing.move_active(-1)
	_check(crossing.feet[0] == Maps.spawn(Maps.DEFAULT_MAP, 0) + Vector2(Rules.MOVE_PER_STEP, 0)
		and crossing.stamina[0] == crossing.stamina_cap(0) - roundi(3.0 * Rules.MOVE_PER_STEP),
		"Backtracking counts toward the same movement budget")
	var practice := Rules.new(1, Maps.DEFAULT_MAP, true)
	practice.move_active(1)
	_check(practice.feet[0] == Maps.spawn(Maps.DEFAULT_MAP, 0), "Practice stays on its original firing spot")


func _check_practice_rules() -> void:
	var drill := Rules.new(1, Maps.DEFAULT_MAP, true)
	_no_crit(drill)
	_check(not drill.skills_enabled and not drill.can_use_item(Rules.Item.DAMAGE_30),
		"Practice starts with skills off")
	drill.wind = 0.0
	_resolve_shot(drill, 45.0, 0.48)
	_check(drill.active == 0 and drill.phase == Rules.Phase.AIM and drill.turn == 1,
		"A practice shot keeps the same shooter without passing the turn")
	_check(drill.shots == 1 and drill.hits == 1 and drill.health[1] == Rules.MAX_HP - DIRECT_HIT,
		"A direct practice hit counts the shot, the hit and damages the target")
	_check(drill.rage[1] == 0 and not drill.use_rage(), "Practice has no rage mechanic")
	_check(drill.health[0] == Rules.MAX_HP and drill.wind == 0.0,
		"The shooter takes no damage and the wind holds between practice shots")
	_resolve_shot(drill, 20.0, 0.40)
	_check(drill.shots == 2 and drill.hits == 1 and drill.health[1] == Rules.MAX_HP - DIRECT_HIT,
		"A gate hit counts as a miss on the target")
	var hits_to_break := ceili(float(Rules.MAX_HP) / DIRECT_HIT)
	for shot in range(hits_to_break - 1):
		_resolve_shot(drill, 45.0, 0.48)
	_check(drill.health[1] == 0 and drill.shots_to_break == hits_to_break + 1 and drill.phase == Rules.Phase.AIM,
		"Breaking the target records the shot count and practice keeps going")
	_resolve_shot(drill, 80.0, 0.10)
	_check(drill.shots_to_break == hits_to_break + 1 and drill.shots == hits_to_break + 2, "Later shots keep the break record")
	drill.set_skills_enabled(true)
	_check(drill.use_item(Rules.Item.DAMAGE_30) and not drill.can_use_skill(Rules.Skill.GUARD),
		"Practice skills allow boost and leave out the shield")
	_resolve_shot(drill, 45.0, 0.48)
	_check(drill.damage_items.is_empty() and drill.stamina[0] == Rules.MAX_STAMINA,
		"Boost expires after the practice shot and stamina refills per shot")
	drill.reset_target()
	_check(drill.health[1] == Rules.MAX_HP and drill.shots == 0 and drill.hits == 0
		and drill.shots_to_break == 0 and drill.stamina[0] == Rules.MAX_STAMINA,
		"Reset restores the target and clears the counters")
	var duel := Rules.new(1)
	duel.reroll_wind()
	duel.reset_target()
	_check(duel.skills_enabled and duel.shots == 0, "Duel matches ignore practice commands")


func _resolve_shot(state: Rules, angle: float, power: float) -> void:
	state.fire(angle, power)
	for step in range(240):
		if state.phase != Rules.Phase.FLIGHT:
			return
		state.advance_shot()
	_check(false, "Shot should resolve within 240 simulation steps")


## Current scene after a change_scene_to_file; physics frames can tick before the swap lands.



## Critical hits can land in every mode (GM-9.5); exact damage checks turn them off.
func _no_crit(state: Rules) -> void:
	for config in state.weapons:
		config.crit = 0.0
