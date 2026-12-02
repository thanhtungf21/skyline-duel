extends SceneTree
## Isolated SD-11 fitting tool. Run without arguments to mix and match samples.

const BACKGROUND := Color("#111f30")
const PAPER := Color("#fff1d7")
const INK := Color("#352a29")
const GOLD := Color("#dcb679")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const TARGET_NECK := ProfileArt.TARGET_NECK
const HEAD_SCALE := ProfileArt.HEAD_SCALE
const BODY_SCALE_X := ProfileArt.BODY_SCALE_X
const SKULL := ProfileArt.SKULL
const NECK := ProfileArt.NECK
const EYE := ProfileArt.EYE
const EAR := ProfileArt.EAR
const WEAPON_MOUNT := ProfileArt.WEAPON_MOUNT
const HEAD := ProfileArt.HEAD
const HAIR := ProfileArt.HAIR
const GLASSES := ProfileArt.GLASSES
const WEAPON := ProfileArt.WEAPON
const HATS := ProfileArt.HATS
const OUTFITS := ProfileArt.OUTFITS
const POSES := ["Nằm chờ", "Bò A", "Bò B"]
const GROUPS := ["Áo", "Tóc", "Kính", "Mũ"]
const NAMES := [
	["Phi công", "Chỉ huy", "Trinh sát"],
	["Nâu rối", "Xanh vuốt", "Bạc xéo"],
	["Tròn vàng", "Vuông xanh", "Góc tím"],
	["Tháo mũ", "Phi công", "Bưu tá", "Chỉ huy"],
]

class Board extends Node2D:
	var layout := 0
	var gear := [0, 0, 0, 1]
	var current_pose := 0
	var facing := 1.0

	func label(at: Vector2, value: String, size: int, color: Color = PAPER) -> void:
		draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

	func _draw() -> void:
		match layout:
			0: draw_custom()
			1: draw_sheet(false)
			2: draw_sheet(true)

	func draw_custom() -> void:
		var size := get_viewport_rect().size
		draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND)
		label(Vector2(24, 40), "Phối đồ avatar", 29)
		var stage := Rect2(24, 142, size.x - 48, size.y - 168)
		var zoom := minf(stage.size.x / 350.0, (stage.size.y - 38.0) / 184.0)
		draw_cell(stage, current_pose, gear, facing, zoom, POSES[current_pose])

	func draw_sheet(hat_matrix: bool) -> void:
		draw_rect(Rect2(0, 0, 1440, 1050), BACKGROUND)
		var title := "Thử phối mũ với cả ba kiểu tóc" if hat_matrix else "Skyline Duel / Thử đổi Áo, Tóc, Kính và Mũ"
		var description := "Mỗi hàng dùng cùng tóc. Cả ba kính được thử dưới mỗi mũ." if hat_matrix \
			else "Trong mỗi cột, chỉ nhóm ghi ở đầu cột thay đổi. Cả hàng dùng cùng tư thế."
		label(Vector2(32, 51), title, 37)
		label(Vector2(34, 84), description, 21, GOLD)
		for column in range(4):
			var x := 32 + 348 * column
			label(Vector2(x, 128), NAMES[3][column] if hat_matrix else GROUPS[column], 25, GOLD)
			for sample in range(3):
				var cell := Rect2(x, 146 + sample * 292, 331, 274)
				if hat_matrix:
					var glasses := posmod(sample + column, 3)
					draw_cell(cell, sample, [sample, sample, glasses, column], -1.0 if column % 2 else 1.0, 0.91,
						NAMES[1][sample] + "  ·  " + NAMES[2][glasses])
				else:
					var look := [0, 0, 0, 0]
					look[column] = sample + 1 if column == 3 else sample
					draw_cell(cell, sample, look, 1.0, 0.91, NAMES[column][look[column]] + "  ·  " + POSES[sample])

	func draw_cell(cell: Rect2, pose: int, look: Array, direction: float, zoom: float, caption: String) -> void:
		draw_rect(cell, PAPER)
		label(cell.position + Vector2(16, 32), caption, 19, INK)
		var floor := cell.end.y - 23.0
		draw_line(Vector2(cell.position.x + 14, floor), Vector2(cell.end.x - 14, floor), GOLD, 2.0, true)
		var origin := Vector2(cell.get_center().x + direction * 45.0 * zoom, floor)
		draw_avatar(origin, pose, look, direction, zoom)

	func draw_avatar(origin: Vector2, pose: int, look: Array, direction: float, zoom: float) -> void:
		var actor := Transform2D(0.0, Vector2(direction, 1.0) * zoom, 0.0, origin)
		draw_set_transform_matrix(actor)
		ProfileArt.paint(self, ProfileArt.HEAD_ATLAS, WEAPON, Vector2(1326, 788),
			WEAPON_MOUNT, Vector2.ONE * 0.17, Color.WHITE)
		ProfileArt.draw_body(self, actor, look[0], pose, false, Color.WHITE)
		ProfileArt.draw_head(self, actor, {"hair": look[1], "glasses": look[2], "hat": look[3]}, Color.WHITE, 0.0)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var body := ProfileArt.BODY.get_image()
	var head := ProfileArt.HEAD_ATLAS.get_image()
	var scout := ProfileArt.SCOUT.get_image()
	var accessory := ProfileArt.ACCESSORIES.get_image()
	if body == null or head == null or scout == null or accessory == null \
			or not _verify_sources(body, head, scout, accessory):
		quit(1)
		return
	print("PASS: three samples per slot, nine collar/floor contacts, clear eye and glasses anchors")
	var args := OS.get_cmdline_user_args()
	if args == PackedStringArray(["--verify"]):
		quit()
		return
	if args.size() not in [0, 2, 4]:
		push_error("Pass no arguments, --verify, two PNG paths, or four PNG paths (two sheets, then 960 and 640)")
		quit(2)
		return
	var board := Board.new()
	board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(960, 540)
	root.min_size = Vector2i(640, 360)
	root.title = "Skyline Duel · Phối đồ avatar"
	root.add_child(board)
	root.size_changed.connect(board.queue_redraw)
	var controls := _add_controls(board)
	if args.is_empty():
		return
	for index in range(args.size()):
		board.layout = index + 1 if index < 2 else 0
		controls.visible = board.layout == 0
		root.size = [Vector2i(1440, 1050), Vector2i(1440, 1050), Vector2i(960, 540), Vector2i(640, 360)][index]
		if index >= 2:
			var selections := [2, 2, 2, 1, 1, 0] if index == 2 else [1, 1, 0, 3, 2, 1]
			for child in controls.get_children():
				var selector := child.get_child(1) as OptionButton
				var selection: int = selections[child.get_index()]
				selector.select(selection)
				selector.item_selected.emit(selection)
		board.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(args[index]) != OK:
			push_error("Could not save " + args[index])
			quit(1)
			return
		print("Saved ", args[index])
	quit()


func _add_controls(board: Board) -> HBoxContainer:
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	root.add_child(controls)
	controls.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	controls.offset_left = 24.0
	controls.offset_right = -24.0
	controls.offset_top = 57.0
	var labels := GROUPS + ["Tư thế", "Hướng"]
	var options := NAMES + [POSES, ["Phải", "Trái"]]
	for slot in range(labels.size()):
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		controls.add_child(column)
		var caption := Label.new()
		caption.text = labels[slot]
		column.add_child(caption)
		var selector := OptionButton.new()
		selector.fit_to_longest_item = false
		column.add_child(selector)
		for choice: String in options[slot]:
			selector.add_item(choice)
		selector.select(board.gear[slot] if slot < GROUPS.size() else 0)
		selector.item_selected.connect(_select.bind(board, slot))
	return controls


func _select(index: int, board: Board, slot: int) -> void:
	if slot < GROUPS.size():
		board.gear[slot] = index
	elif slot == GROUPS.size():
		board.current_pose = index
	else:
		board.facing = 1.0 if index == 0 else -1.0
	board.queue_redraw()


func _verify_sources(body: Image, head: Image, scout: Image, accessory: Image) -> bool:
	if OUTFITS.size() != 3 or HAIR.size() != 3 or GLASSES.size() != 3 or HATS.size() != 3:
		return false
	for index in range(OUTFITS.size()):
		var atlas := scout if index == 2 else body
		for frame: Array in OUTFITS[index]:
			var source: Rect2 = frame[0]
			var collar: Vector2 = frame[1]
			if not in_atlas(atlas, source) or not source.has_point(collar) or frame[2] <= collar.y \
					or frame[2] >= source.end.y or atlas.get_pixelv(Vector2i(collar)).a < 0.8 \
					or not _has_silhouette_near_floor(atlas, source, int(frame[2])):
				push_error("Invalid collar or floor: outfit %d, frame at %s" % [index, source.position])
				return false
	if not in_atlas(head, HEAD) or not in_atlas(head, WEAPON) or head.get_pixelv(Vector2i(EYE)).a < 0.8:
		return false
	for index in range(HAIR.size()):
		var atlas := accessory if index == 2 else head
		var item: Array = HAIR[index]
		var eye_in_hair: Vector2 = item[1] + (ProfileArt.head_point(EYE) - ProfileArt.head_point(SKULL) - item[3]) / item[2]
		if not in_atlas(atlas, item[0]) or atlas.get_pixelv(Vector2i(eye_in_hair)).a > 0.15:
			push_error("Hair covers the eye: %d at %s" % [index, eye_in_hair])
			return false
	for index in range(GLASSES.size()):
		var atlas := accessory if index == 2 else head
		var item: Array = GLASSES[index]
		var mount := ProfileArt.glasses_mount(index)
		var temple: Vector2 = item[2] - item[1]
		if not in_atlas(atlas, item[0]) or atlas.get_pixelv(Vector2i(item[1])).a > 0.15 \
				or not mount.origin.is_equal_approx(ProfileArt.head_point(EYE)) \
				or not (mount * temple).is_equal_approx(ProfileArt.head_point(EAR)):
			push_error("Glasses lens or temple does not fit: %d" % index)
			return false
	for hat: Array in HATS:
		var eye_in_hat: Vector2 = hat[1] + (ProfileArt.head_point(EYE) - ProfileArt.head_point(SKULL) - hat[3]) / hat[2]
		if not in_atlas(accessory, hat[0]) \
				or ((hat[0] as Rect2).has_point(eye_in_hat) and accessory.get_pixelv(Vector2i(eye_in_hat)).a > 0.15):
			push_error("Hat covers the eye: %s" % [hat[0]])
			return false
	return true


func in_atlas(atlas: Image, source: Rect2) -> bool:
	return Rect2(Vector2.ZERO, atlas.get_size()).encloses(source)


func _has_silhouette_near_floor(atlas: Image, source: Rect2, floor: int) -> bool:
	for y in range(floor - 3, floor + 1):
		for x in range(int(source.position.x), int(source.end.x)):
			if atlas.get_pixel(x, y).a >= 0.8:
				return true
	return false
