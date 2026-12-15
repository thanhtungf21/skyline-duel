extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): SD-02 phase 4 evidence on Đền Đỉnh Gió, no wind, at 960×540 and
## 640×360. P1 carries Băng + Bay from the room, P2 carries nothing. Steps: 01 P1 aims, 02 V looks at the opponent,
## 03 P1 uses the bought Băng slot (the items it locks show the padlock), 04 the shell in flight, 05 the impact,
## 06 back on P1's turn with a reward balloon floating and a free +2 framed in gold.
## Also saves the 640 frames from step 03 to the impact as `ban-ghi-640/NNN.png` for a replay GIF.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_pha4_bang_chung.gd <output-dir>.

const Rules = preload("res://battle/match_rules.gd")
## Power that lands the Băng shell on P2 from P1's spot at 45°, no wind.
const POWER := 0.48
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var out_dir := ""
var arena: Node2D
var recording := false
var frame_index := 0


func _init() -> void:
	_run.call_deferred()


func _image() -> Image:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func _save(name: String) -> void:
	for size: Vector2i in SIZES:
		root.size = size
		var image: Image = await _image()
		image.save_png("%s/%s-%d.png" % [out_dir, name, size.x])
	root.size = SIZES[1]
	print("Saved ", name, " · feedback: ", arena.hud.feedback_label.text)


## One replay frame at 640, taken every few physics steps while recording.
func _record() -> void:
	if not recording:
		return
	root.size = SIZES[1]
	var image: Image = await _image()
	image.save_png("%s/ban-ghi-640/%03d.png" % [out_dir, frame_index])
	frame_index += 1


func _step(count: int) -> void:
	for i in count:
		arena._physics_process(Rules.STEP)
	arena._refresh_hud()


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		arena._unhandled_key_input(event)
	arena._refresh_hud()


func _hold(frames: int) -> void:
	for i in frames:
		await _record()


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out_dir + "/ban-ghi-640")
	arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fighter_loadouts.assign([{"weapon": "weapon_fruit"}, {"weapon": "weapon_grenade"}])
	arena.purchased_loadouts = [[Rules.Item.FREEZE, Rules.Item.TELEPORT, -1], []]
	root.add_child(arena)
	root.size = SIZES[1]
	for i in 3:
		await physics_frame
	arena.set_physics_process(false)
	var rules: Rules = arena.match_state
	rules.wind = 0.0
	while rules.active != 0:
		arena._pass_turn()
	arena.intro_remaining = 0.0
	arena.angle = 45.0
	_step(90)
	await _save("01-p1-ngam")

	_key(KEY_V)
	_step(60)
	await _save("02-xem-doi-thu")
	_key(KEY_V)
	_step(60)

	recording = true
	await _hold(6)
	arena.hud.bag_requested.emit(0)
	arena._refresh_hud()
	await _hold(8)
	await _save("03-dung-bang-mua-o-khoa")

	arena._start_charge(arena.ChargeSource.KEYBOARD)
	for i in 14:
		arena.power = minf(POWER, arena.power + 0.035)
		_step(2)
		await _record()
	arena.power = POWER
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	var saved_flight := false
	for i in 400:
		_step(3)
		await _record()
		if not saved_flight and rules.phase == Rules.Phase.FLIGHT and i >= 12:
			recording = false
			await _save("04-dan-bay")
			recording = true
			saved_flight = true
		if rules.flights.is_empty() or rules.phase != Rules.Phase.FLIGHT:
			break
	_step(2)
	await _hold(10)
	recording = false
	await _save("05-diem-cham")

	for i in 300:
		_step(4)
		if rules.phase == Rules.Phase.AIM:
			break
	while rules.active != 0:
		arena._pass_turn()
	arena.intro_remaining = 0.0
	rules.balloon = Vector2(900, 200)
	rules.free_item[0] = Rules.Item.PLUS_TWO
	arena.last_shot = "P1 nhặt bóng thưởng"
	_step(60)
	await _save("06-bong-thuong-mien-phi")
	print("replay frames: ", frame_index)
	quit()
