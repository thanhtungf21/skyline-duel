extends SceneTree

## SD-12 GM-17: the power ruler drawn after DDTank41 `EnergyView` (direction A). Shoots the states of the
## DDTank41 reference sheet (empty, previous shot and mark, charging under and past the previous shot, full),
## then a fighter on the Wind Temple stairs whose aim arc turns with the body tilt, at 960×540 and 640×360,
## plus a crop of the ruler at each size.
## Run with tools/capture-script.sh res://tools/captures/gm17_thanh_luc.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
## Dock band at 960×540 holding the angle dial and the power ruler.
const RULER_CROP := Rect2i(0, 430, 960, 110)
var out_dir := ""
var arena: Node


func _save(name: String, sizes := SIZES) -> void:
	for size in sizes:
		root.size = size
		for frame in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		image.save_png(path)
		var factor: float = size.x / 960.0
		var crop := Rect2i(Vector2i(Vector2(RULER_CROP.position) * factor), Vector2i(Vector2(RULER_CROP.size) * factor))
		image.get_region(crop).save_png("%s/%s-thuoc-%d.png" % [out_dir, name, size.x])
		print("Saved ", path)


## Freezes the arena with the seat on turn charging at the given power, so the shot holds still.
func _hold_charge(value: float) -> void:
	arena.process_mode = Node.PROCESS_MODE_INHERIT
	arena.charge_source = arena.ChargeSource.KEYBOARD
	arena.power = value
	arena._refresh_hud()
	arena.process_mode = Node.PROCESS_MODE_DISABLED


func _idle(previous: float, mark: float) -> void:
	arena.process_mode = Node.PROCESS_MODE_INHERIT
	arena.charge_source = arena.ChargeSource.NONE
	arena.power = 0.0
	arena.hud.last_power = previous
	arena.hud.power_mark = mark
	arena._refresh_hud()
	arena.process_mode = Node.PROCESS_MODE_DISABLED


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _wait_aim()
	arena.angle = 52.0
	_idle(-1.0, -1.0)
	await _save("01-luot-dau-trong")
	_idle(0.55, 0.62)
	await _save("02-phat-truoc-va-moc")
	_hold_charge(0.30)
	await _save("03-tich-duoi-phat-truoc")
	_hold_charge(0.70)
	await _save("04-tich-qua-phat-truoc")
	_hold_charge(1.0)
	await _save("05-tich-day")
	_idle(0.55, 0.62)
	await _stand_on_slope()
	await _save("06-dung-bac-thang-vong-ngam-xoay")
	quit()


## Moves the seat on turn onto the steepest standing spot the rules find, so the aim arc shows the tilt.
func _stand_on_slope() -> void:
	arena.process_mode = Node.PROCESS_MODE_INHERIT
	var state: Rules = arena.match_state
	var seat := state.active
	var best := state.feet[seat]
	var steepest := 0.0
	for x in range(80, int(Rules.WIDTH) - 80, 4):
		var y := state._ground_below(float(x), 0.0)
		if not is_finite(y):
			continue
		state.feet[seat] = Vector2(x, y)
		var tilt := absf(state.ground_contact(seat).get_rotation())
		if tilt > steepest and tilt < 0.6:
			steepest = tilt
			best = state.feet[seat]
	state.feet[seat] = best
	state.facing[seat] = 1.0 if state.ground_contact(seat).get_rotation() < 0.0 else -1.0
	print("Slope spot ", best, " tilt ", rad_to_deg(state.ground_contact(seat).get_rotation()),
		"° · gun 52° shoots at ", state.shot_angle(seat, 52.0, state.facing[seat]), "°")
	arena._release_camera()
	for frame in 90:
		await physics_frame
	arena._refresh_hud()
	arena.queue_redraw()
	arena.process_mode = Node.PROCESS_MODE_DISABLED


func _wait_aim() -> void:
	await physics_frame
	await physics_frame
	for frame in 240:
		if arena.match_state.phase == Rules.Phase.AIM and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			return
		await physics_frame


func _initialize() -> void:
	call_deferred("_run")
