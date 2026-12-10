extends SceneTree
## SD-11 MB-12: the gender card in the bag's Props tab, locked before MB-6, usable with a second
## body, and its confirmation naming the male Set that comes off.
## Run: tools/capture-script.sh res://tools/captures/sd11_the_doi_gioi.gd <out_dir>
var out_dir := ""


func _save(name: String) -> void:
	root.size = Vector2i(960, 540)
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s.png" % [out_dir, name]
	root.get_texture().get_image().save_png(path)
	print("Saved ", path)


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	var Profile = load("res://equipment/profile.gd")
	var Catalog = load("res://equipment/catalog.gd")
	Profile.update(func(d: Dictionary) -> Error:
		d.stones.card_gender = 1
		return Profile._set_loadout(d, {"frame": "male", "outfit": "outfit_male_pilot", "hair": "hair_short"}))
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	lobby.player_menu.open("bag")
	var browser = lobby.player_menu.browser
	Catalog.PLAYABLE_FRAMES.assign(["male"])
	browser.show_owned("card_gender")
	await _save("01-the-khoa-mot-model")
	Catalog.PLAYABLE_FRAMES.assign(["male", "female"])
	browser.show_owned("card_gender")
	await _save("02-the-dung-duoc")
	browser._confirm_gender_change()
	await _save("03-hop-xac-nhan")
	browser.gender_confirmation.hide()
	browser._complete_gender_change()
	await _save("04-da-doi-gioi")
	quit()


func _initialize() -> void:
	_run.call_deferred()
