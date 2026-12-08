extends SceneTree
var out_dir := ""
func _save(name: String, size: Vector2i) -> void:
	root.size = size
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [out_dir, name, size.x]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)
func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	var Profile = load("res://equipment/profile.gd")
	Profile.update(func(d: Dictionary) -> Error:
		d.wallet.bound = maxi(int(d.wallet.bound), 1000)
		return OK)
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	lobby.player_menu.open("shop")
	var shop = lobby.player_menu.shop
	await _save("01-noi-bat", Vector2i(960, 540))
	await _save("01-noi-bat", Vector2i(640, 360))
	shop.deal_rows[1].mouse_entered.emit()
	await _save("02-noi-bat-hover", Vector2i(960, 540))
	shop.deal_rows[1].mouse_exited.emit()
	shop._set_section("apparel")
	shop._pick("hat_aviator")
	shop._pick("hair_swept")
	shop.cards[1].mouse_entered.emit()
	await _save("03-trang-phuc-gio", Vector2i(960, 540))
	await _save("03-trang-phuc-gio", Vector2i(640, 360))
	shop.cards[1].mouse_exited.emit()
	shop._set_section("items")
	shop._pick("stone_enhance_1")
	shop._pick("stone_enhance_1")
	shop._pick("charm_lucky")
	shop.cards[2].focus_entered.emit()
	await _save("04-cuong-hoa", Vector2i(960, 540))
	shop.cards[2].focus_exited.emit()
	shop._set_section("weapon")
	await _save("05-vu-khi", Vector2i(960, 540))
	shop._ask_buy()
	await _save("06-xac-nhan", Vector2i(960, 540))
	await _save("06-xac-nhan", Vector2i(640, 360))
	shop._complete_purchase()
	await _save("07-da-mua", Vector2i(960, 540))
	quit()
func _initialize() -> void:
	_run.call_deferred()
