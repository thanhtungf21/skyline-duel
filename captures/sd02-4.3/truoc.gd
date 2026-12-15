extends SceneTree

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
	print("== ", tag, " P", s.active + 1, " phase ", s.phase, " stamina ", s.stamina[s.active], " feedback: ", hud.feedback_label.text)
	for item in [Rules.Item.FREEZE, Rules.Item.TELEPORT, Rules.Item.NUCLEAR, Rules.Item.PLUS_TWO, Rules.Item.DAMAGE_50]:
		var b = hud.item_buttons[item] if hud.item_buttons[item] != null else hud.damage_buttons[hud.DAMAGE_ITEMS.find(item)]
		print("  ", hud.ITEM_TITLES[item], " disabled=", b.disabled, " pressed=", b.button_pressed, " charges=", s.charges_left(item), " tip=", b.tooltip_text)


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
	arena.purchased_loadouts = [[Rules.Item.FREEZE, Rules.Item.TELEPORT], []]
	root.add_child(arena)
	arena.hud.set_carried_loadouts(arena.purchased_loadouts)
	arena.match_state.wind = 0.0
	await _steps(200)
	_dump(arena, "01 P1 ngam")
	await _save("01-p1-ngam")
	await _save("01-p1-ngam", Vector2i(960, 540))
	arena._toggle_item(Rules.Item.TELEPORT)
	await _steps(20)
	_dump(arena, "02 P1 chon Bay")
	await _save("02-p1-chon-bay")
	await _fire(arena, 0.45)
	await _steps(60)
	_dump(arena, "03 P2 tui trong")
	await _save("03-p2-tui-trong")
	await _save("03-p2-tui-trong", Vector2i(960, 540))
	arena._toggle_item(Rules.Item.FREEZE)
	arena._toggle_item(Rules.Item.TELEPORT)
	await _steps(10)
	_dump(arena, "04 P2 bam Bang va Bay bi khoa")
	await _save("04-p2-bam-o-khoa")
	await _fire(arena, 0.5)
	await _steps(60)
	_dump(arena, "05 P1 Bay dang hoi, con luot mua")
	await _save("05-p1-bay-hoi-con-mua")
	await _save("05-p1-bay-hoi-con-mua", Vector2i(960, 540))
	arena._toggle_item(Rules.Item.TELEPORT)
	await _steps(10)
	_dump(arena, "06 P1 dung luot mua")
	await _save("06-p1-dung-luot-mua")
	quit()
