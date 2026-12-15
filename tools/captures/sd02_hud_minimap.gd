extends SceneTree

## SD-02 phase 4.1: minimap title (map name, V hint) and marks told apart by shape: P1 circle, P2 square,
## white shot dot, white impact X, balloon diamond, the seat on turn drawn on top and close seats spread.
## Shoots Đền Đỉnh Gió (aim, balloon + impact, shot in flight, seats together) and Đoàn Tàu Mây (aim), at
## 960×540 and 640×360, each with a 4× nearest crop of the minimap.
## Run with tools/capture-script.sh res://tools/captures/sd02_hud_minimap.gd [output-dir].
const Rules = preload("res://battle/match_rules.gd")
var out := ""
var arena: Node

func _save(name: String) -> void:
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		for i in 6:
			await physics_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.save_png("%s/%s-%d.png" % [out, name, size.x])
		var k: float = size.x / 960.0
		var crop := img.get_region(Rect2i(Vector2i(Vector2(785, 28) * k), Vector2i(Vector2(170, 120) * k)))
		crop.resize(crop.get_width() * 4, crop.get_height() * 4, Image.INTERPOLATE_NEAREST)
		crop.save_png("%s/%s-%d-map4x.png" % [out, name, size.x])
		print("Saved ", name, " ", size)

func _wait_aim() -> void:
	for i in 900:
		if arena.match_state.phase == Rules.Phase.AIM and arena.intro_remaining <= 0.0:
			return
		await physics_frame

func _run() -> void:
	out = OS.get_cmdline_user_args()[0]
	for scene in ["res://battle/wind_temple.tscn", "res://battle/skytrain.tscn"]:
		arena = load(scene).instantiate()
		root.add_child(arena)
		await _wait_aim()
		var tag: String = scene.get_file().get_basename()
		await _save(tag + "-01-ngam")
		if tag == "wind_temple":
			var s: Rules = arena.match_state
			s.balloon = Vector2(720, 300)
			s.impact = s.feet[1] + Vector2(-20, -10)
			s.has_impact = true
			await _save(tag + "-02-bong-diem-cham")
			s.fire(45.0, 0.6)
			for i in 40:
				await physics_frame
			await _save(tag + "-03-dan-bay")
			await _wait_aim()
			# Two seats almost on top of each other.
			s.feet[1] = s.feet[0] + Vector2(12, 0)
			await _save(tag + "-04-sat-nhau")
		arena.queue_free()
		await process_frame
	quit()

func _initialize() -> void:
	call_deferred("_run")
