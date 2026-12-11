extends SceneTree

const Catalog = preload("res://equipment/catalog.gd")
const POSE_NAMES := ["quy", "bo", "bo-thap", "nam-ban"]


class PreviewRig extends "res://equipment/battle_avatar.gd":
	const REGIONS := [
		Rect2(40, 90, 305, 510), Rect2(370, 240, 535, 360),
		Rect2(940, 250, 600, 350), Rect2(1580, 250, 550, 350),
	]
	# Match the pilot reference's collar area and ground line at battle size.
	const ORIGINS := [Vector2(218, 579), Vector2(737, 579),
		Vector2(1329, 579), Vector2(1945, 579)]
	const ART_SCALE := 0.103
	var sheet: ImageTexture
	var frame_index := 0

	func _profile_look() -> Dictionary:
		return {"body": 0}

	func draw(canvas: CanvasItem, feet: Vector2, facing := 1.0, _angle := REST_ANGLE,
			scale_factor := 1.0, _options := {}) -> void:
		var unit := ART_SCALE * scale_factor
		var region: Rect2 = REGIONS[frame_index]
		var anchor: Vector2 = ORIGINS[frame_index]
		canvas.draw_set_transform(feet, 0.0, Vector2(facing, 1.0))
		canvas.draw_texture_rect_region(sheet, Rect2((region.position - anchor) * unit,
			region.size * unit), region, Color.WHITE, false, true)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var out_dir: String = OS.get_cmdline_user_args()[0]
	var source := Image.load_from_file(out_dir.path_join("shirt-chieftain-battle.png"))
	if source == null or source.is_empty():
		push_error("Missing preview sheet")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	var arena = load("res://battle/skyport.tscn").instantiate()
	arena.fighter_loadouts.assign([Catalog.starter(0), Catalog.starter(0)])
	root.add_child(arena)
	arena.set_physics_process(false)
	var proposal := PreviewRig.new()
	proposal.sheet = ImageTexture.create_from_image(source)
	arena.rigs[1] = proposal

	for size: Vector2i in [Vector2i(960, 540), Vector2i(640, 360)]:
		root.size = size
		for index in POSE_NAMES.size():
			proposal.frame_index = index
			arena.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var path := out_dir.path_join("godot-%d-%s.png" % [size.x, POSE_NAMES[index]])
			var frame := root.get_texture().get_image()
			if frame.get_size() != size or frame.save_png(path) != OK:
				push_error("Failed to save " + path)
				quit(1)
				return
			print(path)
	quit()
