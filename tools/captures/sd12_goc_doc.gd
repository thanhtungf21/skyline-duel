extends SceneTree

## SD-12 playtest 2026-12-15: angle readout on a slope. Stands the seat on turn on the Wind Temple stairs,
## facing up and down the slope on both stair flights, gun at 45°, and saves the frame at 960×540 and
## 640×360 plus a 2× crop of the dock dial.
## Run with tools/capture-script.sh res://tools/captures/sd12_goc_doc.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
## Dock dial area at 960×540.
const DIAL_CROP := Rect2i(0, 440, 120, 100)
var out_dir := ""
var arena: Node


func _save(name: String) -> void:
	for size in SIZES:
		root.size = size
		for frame in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		image.save_png(path)
		if size.x == 960:
			var dial := image.get_region(DIAL_CROP)
			dial.resize(DIAL_CROP.size.x * 2, DIAL_CROP.size.y * 2, Image.INTERPOLATE_NEAREST)
			dial.save_png("%s/%s-dong-ho.png" % [out_dir, name])
		print("Saved ", path)


func _stand(x: float, facing: float) -> void:
	arena.process_mode = Node.PROCESS_MODE_INHERIT
	var state: Rules = arena.match_state
	var seat := state.active
	state.feet[seat] = Vector2(x, state._ground_below(x, -INF))
	state.facing[seat] = facing
	arena.angle = 45.0
	print("x=%d facing %d: tilt %.1f°, gun 45° shoots at %s°" % [x, facing,
		rad_to_deg(state.ground_contact(seat).get_rotation()), state.shot_angle(seat, 45.0, facing)])
	arena._release_camera()
	for frame in 90:
		await physics_frame
	arena._refresh_hud()
	arena.queue_redraw()
	arena.process_mode = Node.PROCESS_MODE_DISABLED


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _wait_aim()
	arena.match_state.wind = 0.0
	var right := Rules.WIDTH - 362.0
	await _stand(362.0, 1.0)
	await _save("01-thang-trai-nhin-phai")
	await _stand(362.0, -1.0)
	await _save("02-thang-trai-nhin-trai")
	await _stand(right, -1.0)
	await _save("03-thang-phai-nhin-trai")
	await _stand(right, 1.0)
	await _save("04-thang-phai-nhin-phai")
	quit()


func _wait_aim() -> void:
	await physics_frame
	await physics_frame
	for frame in 240:
		if arena.match_state.phase == Rules.Phase.AIM and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			return
		await physics_frame


func _initialize() -> void:
	call_deferred("_run")
