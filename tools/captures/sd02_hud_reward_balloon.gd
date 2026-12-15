extends SceneTree
## SD-02 phase 4.4: the reward balloon's free slot on the reworked dock, at 960×540 and 640×360.
## Đền Đỉnh Gió, no wind, P1 holds a free +2 from a balloon and a balloon floats for the minimap mark.
## Saves: 1 free +2 ready (gold frame), 2 after F (Bay locks +2), 3 P1's next turn with the reward kept.
## tools/capture-script.sh res://tools/captures/sd02_hud_reward_balloon.gd captures/<ngày>/sd02-4.4

const Rules = preload("res://battle/match_rules.gd")
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var arena: Node2D
var output: String


func _initialize() -> void:
	call_deferred("_run")


func _save(name: String) -> void:
	for size: Vector2i in SIZES:
		root.size = size
		arena.queue_redraw()
		for frame in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		assert(image.save_png("%s/%s-%d.png" % [output, name, size.x]) == OK)


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		arena._unhandled_key_input(event)


func _settle() -> void:
	for frame in 1200:
		await physics_frame
		if arena.match_state.phase == Rules.Phase.AIM and arena.intro_remaining <= 0.0:
			break
	arena.intro_remaining = 0.0


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	for frame in 3:
		await physics_frame
	arena.intro_remaining = 0.0
	var rules: Rules = arena.match_state
	rules.wind = 0.0
	while rules.active != 0:
		arena._pass_turn()
		arena.intro_remaining = 0.0
	rules.free_item[0] = Rules.Item.PLUS_TWO
	rules.balloon = Vector2(900, 200)
	arena.last_shot = "P1 nhặt bóng thưởng"
	arena._refresh_hud()
	await _save("1-mien-phi-san-sang")
	_key(KEY_F)
	arena._refresh_hud()
	await _save("2-bay-khoa-mien-phi")
	arena._start_charge(arena.ChargeSource.KEYBOARD)
	arena.power = 0.3
	arena._release_charge(arena.ChargeSource.KEYBOARD)
	await _settle()
	while rules.active != 0:
		arena._pass_turn()
		arena.intro_remaining = 0.0
	rules.balloon = Vector2(900, 200)
	arena._refresh_hud()
	await _save("3-luot-sau-van-giu")
	print("free item P1: %d" % rules.free_item[0])
	quit()
