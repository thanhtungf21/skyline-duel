extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-12 GM-14, re-aiming +2 rounds in flight on Bến Mây.
## Run with tools/capture-script.sh res://tools/captures/sd12_gm14_round_aim.gd [output-dir];
## images land in the output dir (captures/<date>/ by default), never straight in screenshots/.
const Rules = preload("res://battle/match_rules.gd")

var out_dir := ""
var arena


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String, sizes := [Vector2i(960, 540), Vector2i(640, 360)]) -> void:
	for size in sizes:
		root.size = size
		arena.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)
	root.size = Vector2i(960, 540)


func _frames(count: int) -> void:
	arena.set_physics_process(true)
	for step in count:
		await physics_frame
	arena.set_physics_process(false)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	DirAccess.make_dir_recursive_absolute(out_dir)
	root.size = Vector2i(960, 540)
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(true)
	arena._restart()
	var state: Rules = arena.match_state
	state.wind = 0.0
	state.active = 0
	arena._snap_camera()
	await _frames(2)
	arena._toggle_item(Rules.Item.PLUS_TWO)
	arena.angle = 50.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.6
	arena._release_charge(arena.ChargeSource.KEYBOARD)

	# 1. First round airborne, the shooter has turned the dial to 55° for round 2.
	await _frames(20)
	arena.hud.angle_selected.emit(55.0)
	await _frames(2)
	await _save("01-chinh-goc-vien-2")

	# 2. Round 2 left at 55° while round 1 is still flying; the note moves on to round 3.
	await _frames(45)
	await _save("02-hai-vien-bay-chong")
	quit()
