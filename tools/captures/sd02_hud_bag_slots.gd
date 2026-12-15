extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-02 phase 4.3, the room bag as the three dock slots, Khiên next
## to the built-in Bay (F), and the feedback line when a locked slot or key is pressed, on Đền Đỉnh Gió.
## P1 carries Băng + Bay, P2 carries nothing. Step 05 sets P1's built-in Bay to recharge (as after a freeze gives an
## extra turn) to show it next to a ready bought Bay.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_bag_slots.gd <output-dir>.

const Rules = preload("res://battle/match_rules.gd")
var out_dir := ""


func _init() -> void:
	_run.call_deferred()


func _save(name: String, size := Vector2i(640, 360)) -> void:
	root.size = size
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s-%d.png" % [out_dir, name, size.x])
	print("Saved ", name)


func _steps(count: int) -> void:
	for i in count:
		await physics_frame


func _dump(arena, tag: String) -> void:
	var hud = arena.hud
	var s = arena.match_state
	print("== ", tag, " · P", s.active + 1, " · feedback: ", hud.feedback_label.text)
	print("  F: ", hud.item_buttons[Rules.Item.TELEPORT].tooltip_text)
	print("  Khiên: ", hud.skill_buttons[0].tooltip_text)
	for slot in 3:
		print("  ô ", slot + 1, " disabled=", hud.bag_buttons[slot].disabled, ": ", hud.bag_buttons[slot].tooltip_text)


func _fire(arena, power: float) -> void:
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = power
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	for i in 900:
		await physics_frame
		if arena.match_state.phase == Rules.Phase.AIM and arena.intro_remaining <= 0.0:
			break


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fighter_loadouts.assign([{"weapon": "weapon_fruit"}, {"weapon": "weapon_grenade"}])
	arena.purchased_loadouts = [[Rules.Item.FREEZE, Rules.Item.TELEPORT, -1], []]
	root.add_child(arena)
	arena.match_state.wind = 0.0
	await _steps(200)
	_dump(arena, "01 P1 ngắm, túi Băng + Bay + trống")
	await _save("01-p1-tui")
	await _save("01-p1-tui", Vector2i(960, 540))
	arena._use_item(Rules.Item.TELEPORT)
	await _steps(20)
	_dump(arena, "02 P1 dùng Bay sẵn có (F)")
	await _save("02-p1-bay-san-co")
	await _fire(arena, 0.45)
	await _steps(60)
	_dump(arena, "03 P2 túi trống")
	await _save("03-p2-tui-trong")
	await _save("03-p2-tui-trong", Vector2i(960, 540))
	arena._use_bag(0)
	await _steps(10)
	_dump(arena, "04 P2 bấm ô trống")
	await _save("04-p2-bam-o-trong")
	await _fire(arena, 0.5)
	await _steps(60)
	# Turn order follows delay: P1's Bay cost may give P2 another turn first.
	while arena.match_state.active != 0:
		arena._pass_turn()
		await _steps(200)
	arena.match_state.teleport_ready_turn[0] = arena.match_state.turn + 1
	arena._use_item(Rules.Item.TELEPORT)
	await _steps(10)
	_dump(arena, "05 P1 Bay sẵn có đang hồi, bấm F")
	await _save("05-p1-f-dang-hoi")
	await _save("05-p1-f-dang-hoi", Vector2i(960, 540))
	arena._use_bag(1)
	await _steps(10)
	_dump(arena, "06 P1 dùng Bay mua")
	await _save("06-p1-dung-bay-mua")
	await _save("06-p1-dung-bay-mua", Vector2i(960, 540))
	quit()
