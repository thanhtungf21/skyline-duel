extends SceneTree

const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
var out_dir: String


func _save(name: String) -> void:
	for width in [960, 640]:
		root.size = Vector2i(width, width * 9 / 16)
		for frame in 5:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, width]
		assert(root.get_texture().get_image().save_png(path) == OK)
		print("Saved ", path)


func _steps(count: int) -> void:
	for frame in count:
		await physics_frame


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	change_scene_to_file("res://ui/hub.tscn")
	await scene_changed
	var room = current_scene
	room._select_mode(room.Mode.CHALLENGE)
	room._select_map(Maps.Id.SKYPORT)
	room._set_fair_mode(true)
	room._add_purchase(Rules.Item.FREEZE)
	room._add_purchase(Rules.Item.TELEPORT)
	room.state.set_ready(1, true)
	await _save("01-khieu-chien-da-chon-mon")
	room._on_main_pressed()
	room.state.countdown = 0.01
	await scene_changed
	var arena = current_scene
	await _steps(70)
	await _save("02-p1-dau-luot")
	arena._start_charge(arena.ChargeSource.BUTTON)
	await _steps(45)
	await _save("03-p1-tich-luc")
	arena._release_charge(arena.ChargeSource.BUTTON)
	await _steps(18)
	await _save("04-dan-bay")
	for frame in 600:
		if arena.match_state.phase == Rules.Phase.AIM and arena.match_state.active == 1:
			break
		await physics_frame
	await _steps(70)
	await _save("05-p2-dau-luot")
	# Set a legible comparison state for the wind widget. The other captures use live rules.
	arena.match_state.wind = -1.2
	arena.match_state.last_aim_wind[arena.match_state.active] = 0.7
	await _save("06-gio-so-sanh")
	quit()


func _initialize() -> void:
	call_deferred("_run")
