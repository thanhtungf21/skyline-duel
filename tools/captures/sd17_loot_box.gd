extends SceneTree
## SD-17 Hòm may mắn: Đạo cụ › Hòm, the box view empty, after Mở 1 and after Mở 10 near pity.
## Run: tools/capture-script.sh res://tools/captures/sd17_loot_box.gd <out_dir>
var out_dir := ""
func _save(name: String, size: Vector2i) -> void:
	root.size = size
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [out_dir, name, size.x]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)
func _settle() -> void:
	await create_timer(1.3).timeout
func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	var Profile = load("res://equipment/profile.gd")
	Profile.update(func(d: Dictionary) -> Error:
		d.wallet.gold = maxi(int(d.wallet.gold), 2000)
		d.stones.erase("box_lucky")
		d.box_pity = {"box_lucky": 0}
		return OK)
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	lobby.player_menu.open("shop")
	var shop = lobby.player_menu.shop
	shop._set_section("items")
	shop._set_chip("box")
	shop.cards[0].focus_entered.emit()
	await _save("01-dao-cu-hom", Vector2i(960, 540))
	shop.cards[0].focus_exited.emit()
	shop._pick("box_lucky")
	await _save("02-hom-trong", Vector2i(960, 540))
	await _save("02-hom-trong", Vector2i(640, 360))
	Profile.update(func(d: Dictionary) -> Error:
		d.stones.box_lucky = 12
		return OK)
	shop.profile = Profile.load_profile()
	shop._refresh_box()
	shop._open_boxes(1)
	await _settle()
	await _save("03-mo-1", Vector2i(960, 540))
	Profile.update(func(d: Dictionary) -> Error:
		d.box_pity = {"box_lucky": 7}
		return OK)
	shop.profile = Profile.load_profile()
	shop._open_boxes(10)
	await _settle()
	shop.box_tiles[2].mouse_entered.emit()
	await _save("04-mo-10", Vector2i(960, 540))
	await _save("04-mo-10", Vector2i(640, 360))
	quit()
func _initialize() -> void:
	_run.call_deferred()
