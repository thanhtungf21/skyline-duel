extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-09 breakable Bến Mây floor and falls.
## Run with tools/capture-script.sh res://tools/captures/sd09_terrain_fall.gd [output-dir];
## images land in the output dir (captures/<date>/ by default), never straight in screenshots/.
const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")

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


func _look_at(point: Vector2) -> void:
	arena.camera_manual = true
	arena.camera_manual_center = point
	arena.camera_center = arena._clamp_center(point)
	arena._apply_camera()


## Carve through the rules, as a blast would, and hand the events to the arena for its effects.
func _carve(point: Vector2, radius: float) -> void:
	var state: Rules = arena.match_state
	state._cut_platform(point, radius)
	arena._consume_events()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	DirAccess.make_dir_recursive_absolute(out_dir)
	root.size = Vector2i(960, 540)
	arena = load("res://battle/skyport.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	arena.set_physics_process(false)
	var state: Rules = arena.match_state
	state.active = 0
	state._volley_shooter = 0
	var p2: Vector2 = state.feet[1]

	# 1. Craters in the main floor between the platforms: the deck shows the holes and the struts stop at them.
	_carve(Vector2(560.0, Maps.SKYPORT_Y), 40.0)
	_carve(Vector2(880.0, Maps.SKYPORT_Y + 30.0), 46.0)
	_carve(Vector2(880.0, Maps.SKYPORT_Y + 90.0), 46.0)
	_look_at(Vector2(760.0, 560.0))
	await _frames(2)
	await _save("01-ho-tren-san", [Vector2i(960, 540), Vector2i(640, 360)])

	# 2. A crater under P2 on the right platform: P2 drops into the hole and keeps HP.
	_look_at(p2 + Vector2(0, -60))
	_carve(p2 + Vector2(0, 10), 40.0)
	await _frames(6)
	await _save("02-dang-roi-xuong-ho")
	await _frames(40)
	await _save("03-dap-day-ho")

	# 3. Dig on until nothing holds P2: it falls out of the map and the duel ends with "Rơi khỏi sân".
	var feet: Vector2 = state.feet[1]
	for y in range(int(feet.y), 860, 50):
		state._cut_platform(Vector2(feet.x, y), 40.0)
	arena._consume_events()
	await _frames(8)
	await _save("04-roi-khoi-san", [Vector2i(960, 540), Vector2i(640, 360)])
	state._end_volley()
	await _frames(90)
	await _save("05-ket-qua-roi", [Vector2i(960, 540), Vector2i(640, 360)])
	quit()
