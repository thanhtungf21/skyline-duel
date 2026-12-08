extends SceneTree
## SD-17/SD-18: the lucky box, the fortune chest and its key in the bag's Props tab, under Tất cả and Hòm.
## Run: tools/capture-script.sh res://tools/captures/sd18_bag_boxes.gd <out_dir>
var out_dir := ""


func _save(name: String, size: Vector2i) -> void:
	root.size = size
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [out_dir, name, size.x]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)


func _both(name: String) -> void:
	await _save(name, Vector2i(960, 540))
	await _save(name, Vector2i(640, 360))


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	var Profile = load("res://equipment/profile.gd")
	Profile.update(func(d: Dictionary) -> Error:
		d.stones.box_lucky = 3
		d.stones.chest_fortune = 1
		d.stones.key_fortune = 12
		return OK)
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	lobby.player_menu.open("bag")
	var browser = lobby.player_menu.browser
	browser.show_owned("chest_fortune")
	await _both("01-tat-ca-ruong")
	browser._set_filter("boxes")
	browser.show_owned("key_fortune")
	browser._set_filter("boxes")
	await _both("02-loc-hom-chia")
	browser.show_owned("box_lucky")
	browser._set_filter("boxes")
	await _save("03-hom-may-man", Vector2i(960, 540))
	quit()


func _initialize() -> void:
	_run.call_deferred()
