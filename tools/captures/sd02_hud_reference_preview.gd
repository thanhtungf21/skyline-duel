extends SceneTree

const Rules = preload("res://battle/match_rules.gd")


func _initialize() -> void:
	call_deferred("_run")


func _save(output: String, name: String, width: int) -> bool:
	root.size = Vector2i(width, width * 9 / 16)
	for frame in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [output, name, width]
	var result := root.get_texture().get_image().save_png(path)
	if result != OK:
		push_error("Could not save %s: %s" % [path, error_string(result)])
		return false
	print("Saved ", path)
	return true


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var output := args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	for frame in 120:
		await physics_frame
	var seat: int = arena.match_state.active
	arena.match_state.health[seat] = roundi(arena.match_state.max_hp[seat] * 0.72)
	arena.match_state.stamina[seat] = 180
	arena.match_state.rage[seat] = 65
	arena.match_state.aim_ticks = 477
	arena.hud.last_power = 0.36
	arena.hud.power_mark = 0.32
	for width in [960, 640]:
		if not await _save(output, "hud-noi-khoi", width):
			quit(1)
			return
	var loadouts: Array = [[], []]
	loadouts[seat] = [Rules.Item.FREEZE, Rules.Item.FREEZE, Rules.Item.TELEPORT]
	arena.match_state.purchased_items = true
	arena.match_state.item_charges[seat] = {Rules.Item.FREEZE: 2, Rules.Item.TELEPORT: 1}
	arena.hud.set_carried_loadouts(loadouts)
	arena.match_state.rage[seat] = Rules.MAX_RAGE
	arena._refresh_hud()
	if not await _save(output, "dao-cu-mua-kem", 960):
		quit(1)
		return
	arena.match_state.stamina[seat] = 0
	arena.last_shot = "Thể lực không đủ để di chuyển."
	arena._refresh_hud()
	quit(0 if await _save(output, "canh-bao-the-luc", 640) else 1)
