extends SceneTree
## Measure actual rig pixels at scale 1 without shadows and with the preview texture filter.
const Rig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const CELL := Vector2i(86, 80)
const COLUMNS := 10
const FOOT := Vector2(43, 72)


class Grid extends Node2D:
	var rigs: Array = []

	func _draw() -> void:
		for i in rigs.size():
			var origin := Vector2(i % COLUMNS, i / COLUMNS) * Vector2(CELL)
			rigs[i].draw(self, origin + FOOT, 1.0, 26.0, 1.0, {"hide_shadow": true})


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var hats := [""]
	var hair := [""]
	for slot: String in ["hat", "hair"]:
		var list := hats if slot == "hat" else hair
		for item: Dictionary in Catalog.options(slot):
			if Catalog.can_equip(item.item_id):
				list.append(item.item_id)
		# Set pieces can be catalog entries outside options(slot).
		var registered: Dictionary = ProfileArt.HAT_IDS if slot == "hat" else ProfileArt.HAIR_IDS
		for id: String in registered:
			if not id in list and Catalog.can_equip(id):
				list.append(id)
	var grid := Grid.new()
	var keys := []
	for body: String in Catalog.PLAYABLE_FRAMES:
		for hat: String in hats:
			for hair_id: String in hair:
				if not Catalog.fits(hat, body) or not Catalog.fits(hair_id, body):
					continue
				var gear := Catalog.starter()
				gear.merge({"frame": body, "hair": hair_id, "hat": hat}, true)
				grid.rigs.append(Rig.new(Catalog.fitting_look(gear)))
				keys.append([body, hat, hair_id])
	var view := SubViewport.new()
	view.transparent_bg = true
	view.size = Vector2i(CELL.x * COLUMNS, CELL.y * ceili(float(keys.size()) / COLUMNS))
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	grid.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	view.add_child(grid)
	await process_frame
	await RenderingServer.frame_post_draw
	var im := view.get_texture().get_image()
	var data := []
	for i in keys.size():
		var offset := Vector2i(i % COLUMNS, i / COLUMNS) * CELL
		var top := CELL.y
		for y in range(int(FOOT.y)):
			var found := false
			for x in CELL.x:
				if im.get_pixelv(offset + Vector2i(x, y)).a > 40.0 / 255.0:
					found = true
					break
			if found:
				top = y
				break
		assert(top < CELL.y)
		data.append({"frame": keys[i][0], "hat": keys[i][1], "hair": keys[i][2], "height": FOOT.y - top})
	var file := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "  "))
	print("Measured ", data.size(), " rig configurations.")
	quit()
