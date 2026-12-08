extends SceneTree
## SD-17, SD-18 lid pop: the lucky box and the fortune chest frozen at several moments of the pop,
## one strip per box, each frame cropped to the stage.
## Run: tools/capture-script.sh res://tools/captures/sd17_lid_pop.gd <out_dir>
const S = preload("res://ui/player_ui.gd")
const TIMES := [0.0, 0.06, 0.12, 0.16, 0.22, 0.28, 0.37]
var out_dir := ""


func _frame(canvas: Control) -> Image:
	canvas.queue_redraw()
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var rect := Rect2i(canvas.get_global_rect())
	return root.get_texture().get_image().get_region(rect)


func _strip(frames: Array, name: String) -> void:
	var first: Image = frames[0]
	var strip := Image.create(first.get_width() * frames.size(), first.get_height(), false, first.get_format())
	for index in frames.size():
		strip.blit_rect(frames[index], Rect2i(Vector2i.ZERO, first.get_size()), Vector2i(first.get_width() * index, 0))
	var path := "%s/%s.png" % [out_dir, name]
	strip.save_png(path)
	print("Saved ", path)


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(960, 540)
	var Profile = load("res://equipment/profile.gd")
	Profile.update(func(d: Dictionary) -> Error:
		d.wallet.gold = maxi(int(d.wallet.gold), 2000)
		d.stones.box_lucky = 5
		d.stones.chest_fortune = 2
		d.stones.key_fortune = 40
		d.erase("fortune")
		return OK)
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	lobby.player_menu.open("shop")
	var shop = lobby.player_menu.shop
	shop._set_section("items")
	shop._set_chip("box")
	shop._pick("box_lucky")
	shop._open_boxes(1)
	shop.set_process(false)
	var frames := []
	for t in TIMES:
		shop._box_pop = t
		frames.append(await _frame(shop.box_art))
	await _strip(frames, "01-hom-nap-bat")
	shop.set_process(true)
	shop._close_box()

	shop._pick("chest_fortune")
	var fortune = shop.fortune
	fortune.refresh(Profile.load_profile())
	fortune.open_button.pressed.emit()
	fortune.spin_button.pressed.emit()
	fortune.set_process(false)
	frames = []
	for t in TIMES:
		fortune._pop = t
		frames.append(await _frame(fortune.board))
	await _strip(frames, "02-ruong-nap-bat")
	quit()


func _initialize() -> void:
	_run.call_deferred()
