extends SceneTree
## Đặt ảnh phác đầu bò cầm tay vào dải ném MB-19 thật (Phi công nam, Nhẫn Giả Gió), cạnh bản hiện tại.
## Chạy trong worktree có nhánh sd-11/minotaur-nem (cần hold.hand của Minotaur):
##   cp <tệp này> tools/captures/tmp_dau_bo_cam.gd
##   tools/capture-script.sh res://tools/captures/tmp_dau_bo_cam.gd <thư-mục-phac> ; rồi xóa tệp tạm.
## Thư mục ra chứa sẵn phac/p1-duoc.png, phac/p2-gon.png; ảnh ghi vào godot/.
const Rig = preload("res://equipment/battle_avatar.gd")
const HandLayer = preload("res://equipment/hand_layer.gd")
const Catalog = preload("res://equipment/catalog.gd")
const FONT = preload("res://art/fonts/baloo_extrabold.tres")
const SIZE := Vector2i(1920, 1080)
const ZOOM := 2.5
## [nhãn, ảnh (rỗng = dau_bo.png hiện tại), điểm nắm px]
const OPTIONS := [["Hiện tại (ảnh bay)", "", [70, 66]], ["P1 đuốc", "phac/p1-duoc.png", [62, 118]],
	["P2 gọn", "phac/p2-gon.png", [52, 78]]]
const STEPS := [["draw", 0.17, "Ngắm"], ["draw", 0.245, "Lấy đà 1"], ["draw", 0.6, "Lấy đà 2 · giữ"],
	["fire", 0.01, "Nhả 1"]]
const OUTFITS := [{"outfit": "outfit_male_pilot"}, {"outfit": "outfit_male_wind_ninja"}]

var board: Board


class Board extends Node2D:
	var cells: Array[Dictionary] = []
	var captions: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE) / scale), Color("#1d3040"))
		for caption: Dictionary in captions:
			draw_set_transform(caption.at, 0.0, Vector2.ONE / scale.x)
			draw_string(FONT, Vector2.ZERO, caption.text, HORIZONTAL_ALIGNMENT_LEFT, -1, caption.size,
				Color("#fff4da"))
			draw_set_transform_matrix(Transform2D.IDENTITY)
		for cell: Dictionary in cells:
			var hand: Dictionary = _hand()
			hand.held_pow = cell.held
			draw_line(cell.feet + Vector2(-30, 0), cell.feet + Vector2(30, 0), Color("#48616b"), 0.5)
			cell.rig.draw(self, cell.feet, 1.0, 45.0, 1.0, cell.options)

	static func _hand() -> Dictionary:
		for item: Dictionary in Catalog.DATA.data.slots.weapon:
			if item.item_id == "weapon_minotaur":
				return item.hold.hand
		return {}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var dir: String = OS.get_cmdline_user_args()[0]
	var stage := SubViewport.new()
	stage.size = SIZE
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	board = Board.new()
	board.scale = Vector2.ONE * ZOOM
	board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	stage.add_child(board)
	var base: Dictionary = Board._hand().held_pow.duplicate()
	board.captions.append({"at": Vector2(8, 14), "text": "Đầu bò cầm tay · phác hướng (ghép từ dau_bo.png, chưa phải ảnh cuối) · Pow · ×2,5", "size": 26})
	for col in STEPS.size():
		board.captions.append({"at": Vector2(150 + col * 130, 30), "text": STEPS[col][2], "size": 22})
	var row := 0
	for option: Array in OPTIONS:
		var held := base.duplicate()
		if option[1] != "":
			var path: String = "res://phac/" + option[1]
			var image := Image.load_from_file(dir + "/" + String(option[1]))
			image.generate_mipmaps()
			HandLayer._textures[path] = ImageTexture.create_from_image(image)
			held.texture = path
		held.grip = option[2]
		for outfit: Dictionary in OUTFITS:
			var top := 50.0 + row * 61.0
			board.captions.append({"at": Vector2(8, top + 8), "text": option[0], "size": 20})
			for col in STEPS.size():
				var step: Array = STEPS[col]
				var loadout := outfit.duplicate()
				loadout.weapon = "weapon_minotaur"
				var rig := Rig.new(loadout, Color.WHITE)
				var charging: bool = step[0] == "draw"
				if charging:
					rig._charge_age = step[1]
					rig._draw_time = minf(step[1], 0.23)
					rig._fire = 99.0
				else:
					rig._pow_held = true
					rig._fire = step[1]
					rig._fire_angle = 45.0
				board.cells.append({"rig": rig, "feet": Vector2(170 + col * 130, top + 52), "held": held,
					"options": {"charging": charging, "charge": 0.5, "pow": true}})
			row += 1
	board.queue_redraw()
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(dir + "/godot")
	stage.get_texture().get_image().save_png(dir + "/godot/dau-bo-cam-phac.png")
	print("ok")
	quit(0)
