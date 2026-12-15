extends SceneTree

## Phản hồi chơi thử 2026-12-14 · bò trên dốc: both seats on the temple's mirrored stairs, full view and zoom.
const Arena = preload("res://battle/wind_temple.tscn")
const Rules = preload("res://battle/match_rules.gd")
const SPOTS := [354.0, 410.0]
const ZOOM := 3

var output_dir: String
var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	output_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	root.size = Vector2i(960, 540)
	for index in SPOTS.size():
		var arena = Arena.instantiate()
		root.add_child(arena)
		var state: Rules = arena.match_state
		var x: float = SPOTS[index]
		state.feet[0] = Vector2(x, state._ground_below(x, -INF))
		state.feet[1] = Vector2(Rules.WIDTH - x, state._ground_below(Rules.WIDTH - x, -INF))
		state.facing[0] = 1.0
		state.facing[1] = -1.0
		state.active = 0
		arena._look_at_point(state.feet[0])
		for frame in range(30):
			await process_frame
		arena.set_physics_process(false)
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		_save(image, "%02d-x%d-toan-canh-960.png" % [index + 1, x])
		var canvas: Transform2D = arena.get_global_transform_with_canvas()
		for seat in 2:
			var feet: Vector2 = canvas * state.feet[seat]
			var crop := Rect2i(Vector2i(feet) - Vector2i(60, 70), Vector2i(120, 100))
			crop = crop.intersection(Rect2i(Vector2i.ZERO, image.get_size()))
			if crop.size.x < 10 or crop.size.y < 10:
				print("Seat %d off screen at %s" % [seat + 1, feet])
				continue
			var part := image.get_region(crop)
			part.resize(crop.size.x * ZOOM, crop.size.y * ZOOM, Image.INTERPOLATE_NEAREST)
			_save(part, "%02d-x%d-p%d-phong-to.png" % [index + 1, x, seat + 1])
		print("x=%d P1 %.1f° P2 %.1f°" % [x, rad_to_deg(state.ground_contact(0).get_rotation()),
			rad_to_deg(state.ground_contact(1).get_rotation())])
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
