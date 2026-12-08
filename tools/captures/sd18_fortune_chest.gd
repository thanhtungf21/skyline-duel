extends SceneTree
## SD-18 Rương Thần Tài: no chest (sample ring), a fresh ring, the light mid-spin, after five spins
## with a slot hovered, and a finished chest.
## Run: tools/capture-script.sh res://tools/captures/sd18_fortune_chest.gd <out_dir>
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
		d.wallet.gold = maxi(int(d.wallet.gold), 3000)
		d.stones.erase("chest_fortune")
		d.stones.erase("key_fortune")
		d.erase("fortune")
		return OK)
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	lobby.player_menu.open("shop")
	var shop = lobby.player_menu.shop
	shop._set_section("items")
	shop._set_chip("box")
	await _save("01-dao-cu-hom", Vector2i(960, 540))
	shop._pick("chest_fortune")
	var fortune = shop.fortune
	await _both("02-chua-co-ruong")
	Profile.update(func(d: Dictionary) -> Error:
		d.stones.chest_fortune = 2
		d.stones.key_fortune = 40
		return OK)
	fortune.refresh(Profile.load_profile())
	fortune._press_open()
	await create_timer(0.8).timeout
	await _both("03-vong-moi")
	fortune._press_spin()
	await create_timer(0.15).timeout
	await _save("04-dang-quay", Vector2i(960, 540))
	await create_timer(2.0).timeout
	for i in 4:
		fortune._press_spin()
		fortune._press_spin()
	await create_timer(0.5).timeout
	fortune.tiles[fortune.Chest.remaining(fortune.profile)[0]].mouse_entered.emit()
	await _both("05-sau-5-luot")
	for i in 3:
		fortune._press_spin()
		fortune._press_spin()
	await create_timer(0.5).timeout
	await _both("06-quay-du-8")
	quit()


func _initialize() -> void:
	_run.call_deferred()
