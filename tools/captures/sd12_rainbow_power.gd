extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): Rainbow test map and the Gunny 4.1 power strip.
## Run with tools/capture-script.sh res://tools/captures/sd12_rainbow_power.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
var out_dir := ""


func _save(name: String, size: Vector2i) -> void:
	root.size = size
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [out_dir, name, size.x]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var hub = load("res://ui/hub.tscn").instantiate()
	root.add_child(hub)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("01-phong-chon-cau-vong", size)
	hub.queue_free()
	await process_frame

	var arena = load("res://battle/rainbow.tscn").instantiate()
	arena.fighter_loadouts.assign([{"weapon": "weapon_fruit"}, {"weapon": "weapon_grenade"}])
	root.add_child(arena)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("02-cau-vong-mo-man", size)

	# Charging with a previous shot (grey) and a force mark set on the ruler.
	var state: Rules = arena.match_state
	state.turn = 3
	state.aim_ticks = 12 * roundi(1.0 / Rules.STEP)
	state.wind = -1.2
	state.last_aim_wind[state.active] = 0.4
	arena.hud.last_power = 0.78
	arena.hud.power_mark = 0.71
	arena.angle = 51.0
	arena._start_charge(arena.ChargeSource.BUTTON)
	for i in 78:
		await physics_frame
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await _save("03-tich-luc-co-vach", size)
	arena._release_charge(arena.ChargeSource.BUTTON)
	await _save("04-dang-bay", Vector2i(960, 540))

	# A crater on the arch apex shows the inner bands and the cloud.
	state._cut_platform(Vector2(480, 276), 34.0)
	state._cut_platform(Vector2(560, 286), 24.0)
	arena.get_node("Rainbow").queue_redraw()
	await _save("05-ho-tren-vom", Vector2i(960, 540))
	quit()


func _initialize() -> void:
	call_deferred("_run")
