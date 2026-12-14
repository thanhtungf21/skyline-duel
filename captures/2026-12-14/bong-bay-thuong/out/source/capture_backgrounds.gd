extends SceneTree

const Rules = preload("res://battle/match_rules.gd")
const Catalog = preload("res://equipment/catalog.gd")
const RainbowBackground = preload("rainbow_background.gd")

var arena: Node2D
var output: String

func _initialize() -> void:
	call_deferred("_run")

func _save(tag: String, size: Vector2i) -> void:
	root.size = size
	arena.queue_redraw()
	for frame in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size() == size)
	assert(image.save_png("%s/%s-%d.png" % [output, tag, size.x]) == OK)

func _capture(is_rainbow: bool) -> void:
	var scene_path := "res://battle/rainbow.tscn" if is_rainbow else "res://battle/skyport.tscn"
	arena = load(scene_path).instantiate()
	var rainbow := arena.get_node("Rainbow")
	if is_rainbow:
		rainbow.set_script(RainbowBackground)
	arena.fair_mode = false
	var first := Catalog.starter()
	first.weapon = "weapon_cannon" if is_rainbow else "weapon_lightning"
	arena.fighter_loadouts.append(first)
	arena.fighter_loadouts.append(Catalog.starter(1))
	root.add_child(arena)
	await process_frame
	arena.match_state.wind = 0.0
	arena.match_state.active = 0
	arena._snap_camera()
	arena.angle = 45.0
	arena._start_charge(arena.ChargeSource.BUTTON)
	arena.power = 0.50 if is_rainbow else 0.36
	arena._release_charge(arena.ChargeSource.BUTTON)
	var steps := 20 if is_rainbow else 30
	for frame in steps:
		await physics_frame
	arena.set_physics_process(false)
	if OS.get_environment("PICKUP_ONLY") == "1":
		await _capture_pickup(is_rainbow, rainbow)
		arena.queue_free()
		await process_frame
		return
	print("Capture offset: ", arena.position, " shell: ", arena.match_state.flights[0].position)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		if is_rainbow:
			for mode in 3:
				rainbow.decor_mode = mode
				for layer in rainbow.get_children():
					if layer is Node2D:
						layer.queue_redraw()
				await _save(["cau-vong-cu", "cau-vong-thu-nho", "cau-vong-bo"][mode], size)
		else:
			await _save("ben-may", size)
	arena.queue_free()
	await process_frame

func _capture_pickup(is_rainbow: bool, rainbow: Node2D) -> void:
	var anchor := Vector2(421, 226) if is_rainbow else Vector2(480, 275)
	var hitbox := Rect2(anchor - Vector2(15, 15), Vector2(30, 30))
	var camera_offset := arena.position
	var camera_center: Vector2 = arena.camera_center
	if is_rainbow:
		rainbow.decor_mode = 2
		for layer in rainbow.get_children():
			if layer is Node2D:
				layer.queue_redraw()

	# Hold the screenshot camera. The arena itself advances its real projectile and trail.
	var crossed := false
	for step in 30:
		if arena.match_state.flights.is_empty():
			break
		var projectile: Vector2 = arena.match_state.flights[0].position + camera_offset
		if hitbox.has_point(projectile):
			print("Preview crossing: ", projectile, " in ", hitbox)
			crossed = true
			break
		arena._physics_process(Rules.STEP)
	assert(crossed, "The real shot must cross the proposed pickup box in both capture scenes")
	# Reuse the volley hold. Stop stepping at impact, before Arena releases the hold on its next tick.
	var rules: Rules = arena.match_state
	rules.settle_hold = true
	var start := 0
	var impact_ms := -1
	for ms in [0, 55, 120, 265, 420]:
		var step_idx := roundi(ms / (1000.0 * Rules.STEP))
		for step in range(start, step_idx):
			if rules.flights.is_empty():
				break
			arena._physics_process(Rules.STEP)
			if rules.flights.is_empty():
				impact_ms = roundi((step + 1) * Rules.STEP * 1000)
		start = step_idx
		assert(rules.active == 0 and rules.phase == Rules.Phase.FLIGHT, "Pickup capture must stay on P1")
		var hud = arena.hud
		assert(hud.active_seat == 0 and hud.active_name.text.begins_with("P1"))
		assert(not hud.turn_intro.visible and not hud.countdown.visible and not hud.pass_button.visible)
		if ms == 420:
			# Refresh only the reward icon and keep the source HUD's layout and all other dimmed icons.
			var reward_index: int = hud.DAMAGE_ITEMS.find(Rules.Item.DAMAGE_30)
			var reward_icon: Control = hud.damage_buttons[reward_index].get_child(0)
			assert(reward_icon.dimmed)
			reward_icon.set_dimmed(false)
			print("Pickup HUD P1 at ", ms, " ms. Impact since crossing: ", impact_ms,
				" ms (-1 if still flying)")
		arena.camera_center = camera_center
		arena.position = camera_offset
		var tag := ("cau-vong" if is_rainbow else "ben-may") + "-dan-%03d" % ms
		for size in [Vector2i(960, 540), Vector2i(640, 360)]:
			await _save(tag, size)


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	await _capture(true)
	await _capture(false)
	quit()
