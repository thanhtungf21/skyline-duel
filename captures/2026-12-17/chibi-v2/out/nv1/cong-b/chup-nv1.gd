extends SceneTree

## Renders real avatar screens under Xvfb with preview-only rigs and an isolated user directory.
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
const LOOKS := ["nam-kinh", "nam-mu", "nu"]

var output := ""
var failed := false
var looks: Dictionary[String, PreviewRig] = {}


class PreviewRig extends "res://equipment/avatar_rig.gd":
	var texture: Texture2D
	var alpha_box := Rect2i()


	func draw(canvas: CanvasItem, feet: Vector2, _facing := 1.0, _angle := REST_ANGLE,
			scale_factor := 1.0, _options := {}) -> void:
		# All outfits use the same face scale and source floor. The cheerleader keeps the jump height.
		var scale := scale_factor * 59.0 / 1380.0
		var offset := (Vector2(alpha_box.position) - Vector2(600, 1560)) * scale
		canvas.draw_texture_rect(texture, Rect2(feet + offset, Vector2(alpha_box.size) * scale), false)


func _initialize() -> void:
	_run.call_deferred()


func _load_looks(source: String) -> bool:
	for name in LOOKS:
		var image := Image.load_from_file(source.path_join("%s.png" % name))
		if image == null or image.get_size() != Vector2i(1200, 1800):
			return false
		var rig := PreviewRig.new()
		rig.alpha_box = image.get_used_rect()
		var cropped := image.get_region(rig.alpha_box)
		cropped.generate_mipmaps()
		rig.texture = ImageTexture.create_from_image(cropped)
		looks[name] = rig
	return true


func _save(screen: String) -> void:
	for size in SIZES:
		root.size = size
		for frame in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		var path := output.path_join("%s-%d.png" % [screen, size.x])
		if shot == null or shot.get_size() != size or shot.save_png(path) != OK:
			push_error("Invalid capture: %s" % path)
			failed = true
		else:
			print("Saved ", path)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not _load_looks(args[0]):
		push_error("Expected the preview folder with the three NV1 PNG files.")
		quit(1)
		return
	output = args[0]
	var lobby: Control = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	var menu = lobby.player_menu
	menu.open("person")
	for name in LOOKS:
		menu.person_rig = looks[name]
		menu.portrait.queue_redraw()
		await _save("nhan-vat-%s" % name)
	menu.open("bag")
	for name in LOOKS:
		menu.browser.rig = looks[name]
		menu.browser.preview.queue_redraw()
		await _save("tui-%s" % name)
	lobby.queue_free()
	await process_frame

	var hub: Control = load("res://ui/hub.tscn").instantiate()
	hub.mode = 2
	root.add_child(hub)
	await process_frame
	hub.rigs[0] = looks["nam-kinh"]
	hub.rigs[1] = looks["nu"]
	await _save("phong-nam-kinh-va-nu")
	hub.rigs[0] = looks["nam-mu"]
	await _save("phong-nam-mu-va-nu")
	hub.queue_free()
	await process_frame
	quit(1 if failed else 0)
