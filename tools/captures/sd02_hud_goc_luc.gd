extends SceneTree

## SD-02 phase 2.3: angle and power on the bottom ruler. Shoots aiming with both marks (previous shot and
## the player's own mark), charging past the previous shot, charging with no marks, and the guide opened
## mid-charge, at 960×540 and 640×360, plus a crop of the ruler at each size.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_goc_luc.gd [output-dir].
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


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	await _wait_aim()
	arena.angle = 52.0
	arena.hud.last_power = 0.62
	arena.hud.power_mark = 0.48
	arena._refresh_hud()
	await _save("01-nham-hai-moc")

	_hold_charge(0.71)
	await _save("02-tich-qua-phat-truoc")

	arena.hud.last_power = -1.0
	arena.hud.power_mark = -1.0
	_hold_charge(0.33)
	await _save("03-tich-khong-moc")

	arena.hud.last_power = 0.62
	arena.hud.power_mark = 0.48
	_hold_charge(0.4)
	arena.process_mode = Node.PROCESS_MODE_INHERIT
	arena.hud.set_help_open(true)
	arena._refresh_hud()
	await _save("04-mo-huong-dan-khi-tich", [SIZES[0]])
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
