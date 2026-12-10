extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): the shared figure frame (equipment/figure_stage.gd)
## at the real size of every screen that shows the player's figure, with the tallest headwear (the
## Chieftain) and each rank light. Writes sd11-khung-nhan-vat.png and prints, for each frame, whether
## anything is drawn outside its area (hat, body or light clipped by the frame).
## Run with tools/capture-script.sh res://tools/captures/sd11_khung_nhan_vat.gd [output-dir].
const Rig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Stage = preload("res://equipment/figure_stage.gd")

# Name, frame size, area inside the frame (labels and tags kept clear), allowed bleed per side.
const FRAMES := [
	["Túi", Vector2(177, 204), Rect2(0, 0, 177, 204), 0.0],
	["Thẻ Nhân vật", Vector2(159, 185), Rect2(0, 0, 159, 185), 0.0],
	["Cửa hàng", Vector2(138, 168), Rect2(0, 0, 138, 168), 0.0],
	["Phòng chờ, ghế lớn", Vector2(160, 302), Rect2(0, 30, 160, 212), 0.0],
	["Phòng chờ, ghế nhỏ", Vector2(158, 147), Rect2(0, 30, 158, 77), 0.0],
	["Phòng chờ, đối đầu", Vector2(108, 166), Rect2(-24, 0, 156, 166), 24.0],
]
const TIERS := [0, 1, 2, 3]
const GAP := 40.0
const BACKGROUND := Color(1, 0, 1)

var out_dir := ""


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		for cell in cells:
			var origin: Vector2 = cell.origin
			draw_rect(Rect2(origin, cell.size), Color("#fff6d8"))
			var area: Rect2 = cell.area
			var fit: Dictionary = Stage.layout(area)
			fit.feet += origin
			Stage.disc(self, fit, Color("#e8d9b0"), Color("#b09468"))
			Stage.draw(self, cell.rig, fit, cell.tier, {"hide_shadow": true})


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	RenderingServer.set_default_clear_color(BACKGROUND)
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(sheet)
	var gear := {"shirt": "shirt_pilot", "hat": "hat_chieftain", "hair": "hair_swept", "weapon": "weapon_cannon"}
	var width := 0.0
	var height := 0.0
	for row in FRAMES.size():
		var x := GAP
		for tier in TIERS:
			var frame: Array = FRAMES[row]
			var rig := Rig.new(Catalog.fitting_look(gear), Color.WHITE)
			rig.advance(0.4)
			var cell := {"origin": Vector2(x, GAP + row * 340.0), "size": frame[1], "area": frame[2],
				"rig": rig, "tier": tier, "bleed": frame[3], "name": frame[0]}
			sheet.cells.append(cell)
			x += frame[1].x + GAP
		width = maxf(width, x)
		height = GAP + (row + 1) * 340.0
	var size := Vector2i(int(width), int(height))
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = size
	root.size = size
	# Let the rank light settle on a lightning frame: sample a few times, keep the last.
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(out_dir.path_join("sd11-khung-nhan-vat.png"))
	var failed := false
	for cell in sheet.cells:
		var bounds := _bounds(image, Rect2i(Vector2i(cell.origin) - Vector2i(30, 30), Vector2i(cell.size) + Vector2i(60, 60)),
			Rect2i(Vector2i(cell.origin), Vector2i(cell.size)))
		var area: Rect2 = cell.area
		var inside := Rect2(cell.origin + area.position, area.size).grow(1.0)
		var tier: int = cell.tier
		# Outside the frame only the figure may never go (lightning may flash past on tier 3).
		var clipped: bool = bounds.size != Vector2i.ZERO and tier < 3 and \
			not inside.encloses(Rect2(bounds)) and cell.bleed == 0.0
		print("%-22s tier %d  drawn %s  area %s  %s" % [cell.name, tier, bounds, inside, "CLIPPED" if clipped else "ok"])
		failed = failed or clipped
	print("RESULT ", "FAIL" if failed else "PASS")
	quit(1 if failed else 0)


## Bounds of everything drawn (not background, not the plain panel colour) around one frame.
func _bounds(image: Image, search: Rect2i, frame: Rect2i) -> Rect2i:
	var low := Vector2i(1 << 20, 1 << 20)
	var high := Vector2i(-1, -1)
	var panel := Color("#fff6d8")
	for y in range(maxi(search.position.y, 0), mini(search.end.y, image.get_height())):
		for x in range(maxi(search.position.x, 0), mini(search.end.x, image.get_width())):
			var c := image.get_pixel(x, y)
			var plain := (absf(c.r - 1.0) < 0.02 and c.g < 0.02 and absf(c.b - 1.0) < 0.02) or c.is_equal_approx(panel)
			if plain:
				continue
			low = Vector2i(mini(low.x, x), mini(low.y, y))
			high = Vector2i(maxi(high.x, x), maxi(high.y, y))
	if high.x < 0:
		return Rect2i()
	return Rect2i(low, high - low + Vector2i.ONE)
