extends SceneTree

## SD-02 phase 2.1: wind and turn clock on the top HUD. Shoots the wind right, left, calm and a
## fractional level, with and without the same seat's previous wind, the clock at 20, 19 and 5 s,
## while charging, in flight and right after a timeout, at 960×540 and 640×360.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_gio_dong_ho.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
var out_dir := ""
var arena: Node


func _save(name: String, sizes := SIZES) -> void:
	for size in sizes:
		root.size = size
		for frame in 6:
			await physics_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _clock(seconds: int) -> void:
	# A few frames pass before the shot, so start just under the whole second.
	arena.match_state.aim_ticks = seconds * 60 - 1


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	for frame in 4:
		await process_frame
	var state: Rules = arena.match_state

	# Turn 1: no previous wind for this seat yet.
	await _wait_aim()
	state.wind = 2.1
	_clock(20)
	await _save("01-gio-phai-chua-co-hiep-truoc-20s")

	# Turn 3: the opening seat sees its own turn-1 wind.
	state.wind = -0.7
	state.pass_turn()
	state.wind = 0.1
	state.pass_turn()
	await _wait_aim()
	state.wind = -1.3
	_clock(19)
	await _save("02-gio-trai-so-le-hiep-truoc-19s")
	state.wind = 0.0
	_clock(5)
	await _save("03-gio-lang-hiep-truoc-5s")

	# Charging pauses the clock; the shot then flies.
	await _wait_aim()
	state.wind = 0.9
	_clock(12)
	_key(KEY_SPACE, true)
	for frame in 10:
		await physics_frame
	await _save("04-tich-luc-tam-dung", [SIZES[0]])
	_key(KEY_SPACE, false)
	for frame in 3:
		await physics_frame
	await _save("05-dan-bay", [SIZES[0]])
	for frame in 240:
		if state.phase == Rules.Phase.AIM:
			break
		await physics_frame

	# Timeout: the clock runs out and the turn passes.
	await _wait_aim()
	state.aim_ticks = 2
	for frame in 6:
		await physics_frame
	await _save("06-het-gio", [SIZES[0]])
	quit()


func _wait_aim() -> void:
	for frame in 240:
		if arena.match_state.phase == Rules.Phase.AIM and arena.hud.power_enabled and arena.intro_remaining <= 0.0:
			return
		await physics_frame


func _initialize() -> void:
	call_deferred("_run")
