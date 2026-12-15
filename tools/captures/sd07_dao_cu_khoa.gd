extends SceneTree

## SD-07 (2026-12-15): item slots after use — used slots stay selected, slots another used item locks
## turn black and white with a padlock. Saves the full frame and a 3× crop of the toolbars at both sizes.
## Run with tools/capture-script.sh res://tools/captures/sd07_dao_cu_khoa.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]


func _init() -> void:
	_run.call_deferred()


func _reset(arena: Node) -> void:
	var state: Rules = arena.match_state
	state._clear_loadout()
	state.rage_armed = false
	state.stamina[state.active] = state.stamina_cap(state.active)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out_dir: String = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var arena: Node = load("res://battle/arena.tscn").instantiate()
	root.add_child(arena)
	for frame in 30:
		await process_frame
	var state: Rules = arena.match_state
	var scenes := {
		"pow-cong-1": func() -> void:
			state.rage[state.active] = Rules.MAX_RAGE
			state.use_rage()
			state.use_item(Rules.Item.PLUS_ONE),
		"cong-1-cong-2": func() -> void:
			state.use_item(Rules.Item.PLUS_ONE)
			state.use_item(Rules.Item.PLUS_TWO),
		"bang": func() -> void:
			state.use_item(Rules.Item.FREEZE),
	}
	for size in SIZES:
		root.size = size
		for name: String in scenes:
			_reset(arena)
			scenes[name].call()
			arena._refresh_hud()
			for frame in 6:
				await process_frame
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			var path := "%s/dao-cu-khoa-%s-%d.png" % [out_dir, name, size.x]
			image.save_png(path)
			var tools: Rect2 = arena.hud.combat_panel.get_global_rect().merge(arena.hud.support_panel.get_global_rect())
			tools = (root.get_final_transform() * tools.grow(6)).intersection(Rect2(Vector2.ZERO, Vector2(size)))
			var crop := image.get_region(Rect2i(tools))
			crop.resize(crop.get_width() * 3, crop.get_height() * 3, Image.INTERPOLATE_NEAREST)
			crop.save_png(path.replace(".png", "-x3.png"))
			print("Saved ", path)
	quit()
