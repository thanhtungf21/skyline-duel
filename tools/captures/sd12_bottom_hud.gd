extends SceneTree

## Capture the bottom toolbar in a duel and the practice range.
const Arena = preload("res://battle/wind_temple.tscn")
const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var output_dir: String
var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	output_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var arena = Arena.instantiate()
	root.add_child(arena)
	var state: Rules = arena.match_state
	state.aim_ticks = 12 * roundi(1.0 / Rules.STEP)
	state.health[state.active] = roundi(state.max_hp[state.active] * 0.82)
	arena._toggle_item(Rules.Item.PLUS_TWO)
	arena._toggle_item(Rules.Item.DAMAGE_30)
	state.rage[state.active] = Rules.MAX_RAGE
	arena._toggle_rage()
	arena.angle = 51.0
	arena.hud.last_power = 0.78
	arena.hud.power_mark = 0.71
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.63
	arena._refresh_hud()
	arena.set_physics_process(false)
	await _capture("01-doi-khang")
	arena.queue_free()
	await process_frame

	var practice = Arena.instantiate()
	practice.practice = true
	root.add_child(practice)
	practice._toggle_skills()
	practice._toggle_item(Rules.Item.DAMAGE_30)
	await _capture("02-phong-tap")
	practice.queue_free()
	await process_frame

	var items_off = Arena.instantiate()
	items_off.duel_items_enabled = false
	root.add_child(items_off)
	await _capture("03-tat-dao-cu")
	quit(1 if failed else 0)


func _capture(name: String) -> void:
	for dimensions in SIZES:
		root.size = dimensions
		for frame in range(4):
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [output_dir, name, dimensions.x]
		var error := root.get_texture().get_image().save_png(path)
		if error != OK:
			failed = true
			push_error("Cannot save %s: %s" % [path, error_string(error)])
		else:
			print("Saved ", path)
