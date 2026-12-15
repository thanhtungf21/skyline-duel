extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-07 D7 Nuclear, from a real shot on Bến Mây.
## Run with tools/capture-script.sh res://tools/captures/sd07_nuclear.gd [output-dir];
## images land in the output dir (captures/<date>/ by default), never straight in screenshots/.
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")

var out_dir := ""
var arena


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String, sizes := [Vector2i(960, 540)]) -> void:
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


func _prepare() -> void:
	arena.set_physics_process(true)
	arena._restart()
	var state: Rules = arena.match_state
	state.wind = 0.0
	state.active = 0
	arena._snap_camera()
	arena._toggle_item(Rules.Item.NUCLEAR)


func _fire() -> void:
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.45
	arena._release_charge(arena.ChargeSource.KEYBOARD)


## Run until the Nuclear blast starts on screen.
func _until_impact() -> void:
	arena.set_physics_process(true)
	for step in 600:
		await physics_frame
		if not arena.nuke_fx.is_empty():
			break
	arena.set_physics_process(false)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	DirAccess.make_dir_recursive_absolute(out_dir)
	root.size = Vector2i(960, 540)
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await process_frame

	# 1. Nuclear chosen: pressed in the item column, shown in the active strip, feedback line names it.
	_prepare()
	await _frames(2)
	await _save("01-chon-hat-nhan", [Vector2i(960, 540), Vector2i(640, 360)])

	# 2. Shell in flight with its red warning glow.
	_fire()
	await _frames(40)
	await _save("02-dan-dang-bay")

	# 3–6. Impact: flash during the hit-stop, shockwave, fireball and cloud, then the crater and the fall.
	await _until_impact()
	await _save("03-chop-sang")
	await _frames(14)
	await _save("04-song-xung-kich")
	await _frames(22)
	await _save("05-may-nam", [Vector2i(960, 540), Vector2i(640, 360)])
	await _frames(60)
	await _save("06-ho-va-roi", [Vector2i(960, 540), Vector2i(640, 360)])

	# 7. Reduced motion: no shake, soft flash, a still ring at the damage radius.
	Rig.reduced_motion = true
	_prepare()
	_fire()
	await _until_impact()
	await _frames(12)
	await _save("07-giam-chuyen-dong")
	Rig.reduced_motion = false
	quit()
