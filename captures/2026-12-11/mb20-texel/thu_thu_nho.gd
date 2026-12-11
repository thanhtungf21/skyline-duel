extends SceneTree

## MB-20 bước 2, thử nghiệm: mỗi texture vẽ ở đúng cỡ trong trận (tỉ lệ đo bằng sd11_mb20_do_texel.gd),
## trái là ảnh gốc + mipmap GPU, phải là ảnh thu nhỏ trước bằng Lanczos về 2 texel/pixel + mipmap.
## Cửa sổ 1920×1080, vẽ thẳng pixel màn hình (không stretch) để đúng tỉ lệ đo.

# Đường dẫn, tỉ lệ texel/pixel đo được trong trận ở 1080p.
const CASES := [
	["res://art/equipment/body/chuan/head_side.png", 5.54],
	["res://art/equipment/body/chuan/hair_tousled_side.png", 5.54],
	["res://art/equipment/body/chuan/hat_side.png", 5.54],
	["res://art/equipment/body/chuan/hat_captain_side.png", 11.09],
	["res://art/equipment/body/chuan/hat_chieftain_front.png", 16.72],
	["res://art/equipment/body/chuan/glasses_round_side.png", 5.54],
	["res://art/equipment/arsenal/tv.png", 4.90],
	["res://art/equipment/arsenal/brick.png", 4.54],
]
const TARGET := 2.0

var out_dir := ""


class Board extends Node2D:
	var items: Array[Dictionary] = []

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 1920, 1080), Color("#9fd3f0"))
		for item in items:
			draw_texture_rect(item.texture, item.rect, false)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	root.size = Vector2i(1920, 1080)
	var board := Board.new()
	board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(board)
	var x := 20.0
	for case in CASES:
		var original: Texture2D = load(case[0])
		var ratio: float = case[1]
		var display: Vector2 = Vector2(original.get_size()) / ratio
		var image := original.get_image()
		image.decompress()
		image.clear_mipmaps()
		var small := image.duplicate()
		var shrunk_size := Vector2i((Vector2(image.get_size()) / ratio * TARGET).round())
		small.resize(shrunk_size.x, shrunk_size.y, Image.INTERPOLATE_LANCZOS)
		small.generate_mipmaps()
		var shrunk := ImageTexture.create_from_image(small)
		board.items.append({"texture": original, "rect": Rect2(Vector2(x, 40), display)})
		board.items.append({"texture": shrunk, "rect": Rect2(Vector2(x, 40 + display.y + 20), display)})
		print("%s %s -> %s, hiện %s px" % [case[0].get_file(), image.get_size(), shrunk_size, display.round()])
		x += display.x + 30
	board.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out_dir.path_join("thu-thu-nho.png"))
	quit()
