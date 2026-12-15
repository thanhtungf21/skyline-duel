extends SceneTree

## Phản hồi chơi thử 2026-12-14 · bò qua lỗ hổng: P1 walks right from x 150 on the temple plateau into a crater dug
## at x 210, captured after a number of 1 px steps, plus the Skytrain car gap. Full view and 3× zoom.
const Temple = preload("res://battle/wind_temple.tscn")
const Train = preload("res://battle/skytrain.tscn")
const Rules = preload("res://battle/match_rules.gd")
const ZOOM := 3
## [scene, crater radius (0 = none), start x, steps]
const CASES := [
	[Temple, 17.0, 150.0, 48], [Temple, 17.0, 150.0, 60],
	[Temple, 24.0, 150.0, 42], [Temple, 24.0, 150.0, 60], [Temple, 24.0, 150.0, 200],
	[Temple, 47.0, 150.0, 30], [Temple, 47.0, 150.0, 60], [Temple, 47.0, 150.0, 200],
	[Train, 0.0, 280.0, 22],
]

var output_dir: String
var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	output_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	root.size = Vector2i(960, 540)
	for index in CASES.size():
		var case: Array = CASES[index]
		var arena = case[0].instantiate()
		root.add_child(arena)
		var state: Rules = arena.match_state
		var radius: float = case[1]
		if radius > 0.0:
			state._cut_platform(Vector2(210, 470), radius)
		var start: float = case[2]
		state.active = 0
		state.stamina[0] = 9999
		state.feet[0] = Vector2(start, state._ground_below(start, -INF))
		state.facing[0] = 1.0
		for step in case[3]:
			state.move_active(1)
		arena._consume_events()
		arena._redraw_map()
		arena._look_at_point(state.feet[0])
		for frame in range(30):
			await process_frame
		arena.set_physics_process(false)
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var name := "%02d-%s-r%d-buoc%d" % [index + 1, "tau" if case[0] == Train else "den", radius, case[3]]
		_save(image, name + "-toan-canh-960.png")
		var canvas: Transform2D = arena.get_global_transform_with_canvas()
		var feet: Vector2 = canvas * state.feet[0]
		var crop := Rect2i(Vector2i(feet) - Vector2i(60, 70), Vector2i(120, 100))
		crop = crop.intersection(Rect2i(Vector2i.ZERO, image.get_size()))
		if crop.size.x >= 10 and crop.size.y >= 10:
			var part := image.get_region(crop)
			part.resize(crop.size.x * ZOOM, crop.size.y * ZOOM, Image.INTERPOLATE_NEAREST)
			_save(part, name + "-phong-to.png")
		print("%s feet %s rotation %.1f°" % [name, state.feet[0], rad_to_deg(state.ground_contact(0).get_rotation())])
		arena.queue_free()
		await process_frame
	quit(1 if failed else 0)


func _save(image: Image, name: String) -> void:
	var path := "%s/%s" % [output_dir, name]
	if image.save_png(path) != OK:
		failed = true
		push_error("Cannot save " + path)
	else:
		print("Saved ", path)
