extends SceneTree
## Read-only Godot rehearsal over game screenshots. Coordinates are 960×540 logical pixels.

const SPAWN_TIMES := [0, 55, 118, 169, 280]
const HOVER_TIMES := [0, 400, 800, 1200, 1600]
const PICKUP_TIMES := [0, 55, 120, 265, 420]
const BURST_TIMES := [0, 28, 55, 91, 119]
const SOURCE_DIR := "res://captures/2026-12-14/bong-bay-thuong/out/source/"
const SPRITE_DIR := "res://captures/2026-12-14/bong-bay-thuong/out/ingame/sprites/"

class Preview extends Node2D:
	const CELL := 256
	const SPRITE_SIDE := 64.0
	const NEUTRAL_POSE := 6
	const BURST_MS := 120.0
	const FLIGHT_MS := 300.0
	const PERIOD_MS := 1600.0
	const HOVER_PX := 2.5
	const SLOT := Rect2(914.5, 320.5, 29, 31)
	const GOLD := Color("#ffcf65")
	const GUIDE := Color("#9af1df")
	const INK := Color("#161b36")

	var center := Vector2.ZERO
	var map_dot := Vector2.ZERO
	var stage := "spawn"
	var elapsed_ms := 0
	var window_scale := 1.0
	var background: Texture2D
	var balloon: Texture2D
	var flare: Texture2D
	var burst: Texture2D
	var map_marker: Texture2D
	var reward: Texture2D

	func paint_cell(texture: Texture2D, frame: int, pivot: Vector2, factor := 1.0, opacity := 1.0) -> void:
		var side := Vector2.ONE * SPRITE_SIDE * factor
		var dst := Rect2(pivot - side / 2.0, side)
		draw_texture_rect_region(texture, dst, Rect2(frame * CELL, 0, CELL, CELL), Color(1, 1, 1, opacity))

	func paint_between(texture: Texture2D, times: Array, time: float) -> void:
		for i in range(1, times.size()):
			if time <= times[i]:
				var blend := inverse_lerp(float(times[i - 1]), float(times[i]), time)
				paint_cell(texture, i - 1, center, 1.0, 1.0 - blend)
				paint_cell(texture, i, center, 1.0, blend)
				return

	func paint_pose(time: float) -> void:
		var phase := TAU * time / PERIOD_MS
		var pose := NEUTRAL_POSE + roundi(NEUTRAL_POSE * sin(phase))
		paint_cell(balloon, pose, center + Vector2(0, -sin(phase)*HOVER_PX))

	func paint_dot() -> void:
		var side := float(map_marker.get_width()) / window_scale
		draw_texture_rect(map_marker, Rect2(map_dot-Vector2.ONE*side/2.0, Vector2.ONE*side), false)

	func paint_pickup(time: float) -> void:
		if time == 0:
			paint_cell(balloon, NEUTRAL_POSE, center)
			return
		if time < BURST_MS:
			paint_between(burst, BURST_TIMES, time)
			return
		var t := clampf((time - BURST_MS) / FLIGHT_MS, 0, 1)
		var target := SLOT.get_center()
		var control := Vector2(690, 104)
		var icon_center := center.lerp(control, t).lerp(control.lerp(target, t), t)
		if t < 1.0:
			var side := lerpf(27.0, 19.0, t)
			draw_texture_rect(reward, Rect2(icon_center-Vector2.ONE*side/2.0, Vector2.ONE*side), false)
		else:
			draw_rect(SLOT.grow(2.0), Color(GOLD, 0.16), false, 1.0, true)
			draw_rect(SLOT.grow(1.0), Color(GOLD, 0.36), false, 1.0, true)
			draw_rect(SLOT, GOLD, false, 2.0, true)
		var label := "+ Tăng sát thương 30%"
		var at := center + Vector2(19, -24)
		var font := ThemeDB.fallback_font
		draw_string_outline(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, INK)
		draw_string(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GOLD)

	func _draw() -> void:
		if background == null:
			return
		draw_texture_rect(background, Rect2(0, 0, 960, 540), false)
		if stage != "pickup":
			paint_dot()
		match stage:
			"spawn":
				paint_between(flare, SPAWN_TIMES, elapsed_ms)
				var t := clampf((elapsed_ms - 55.0) / 225.0, 0, 1)
				var factor := 1.0 + 3.164*pow(t-1.0, 3) + 2.164*pow(t-1.0, 2)
				if factor > 0.001:
					paint_cell(balloon, NEUTRAL_POSE, center, factor)
			"hold":
				paint_pose(elapsed_ms)
			"hover":
				paint_pose(elapsed_ms)
				var area := Rect2(center-Vector2(15, 15), Vector2(30, 30))
				var pts := [area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)]
				for i in 4:
					draw_dashed_line(pts[i], pts[(i+1)%4], GUIDE, 1, 3)
				draw_line(center-Vector2(3, 0), center+Vector2(3, 0), GUIDE)
				draw_line(center-Vector2(0, 3), center+Vector2(0, 3), GUIDE)
			"pickup":
				paint_pickup(elapsed_ms)

var preview := Preview.new()
var output: String

func _initialize() -> void:
	call_deferred("_run")

func texture(path: String) -> ImageTexture:
	var image := Image.load_from_file(path)
	assert(image != null and not image.is_empty(), path)
	return ImageTexture.create_from_image(image)

func grab(stage: String, ms: int, size: Vector2i) -> Image:
	preview.stage = stage
	preview.elapsed_ms = ms
	preview.queue_redraw()
	for i in 2:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size() == size)
	return image

func save_image(image: Image, name: String) -> void:
	assert(image.save_png(output.path_join(name)) == OK, name)

func cut(image: Image, rect: Rect2, factor: float) -> Image:
	var pixel_rect := Rect2(rect.position * factor, rect.size * factor)
	return image.get_region(Rect2i(Vector2i(pixel_rect.position.round()), Vector2i(pixel_rect.size.round())))

func record_map(tag: String, stem: String, point: Vector2, marker: Vector2, size: Vector2i) -> void:
	root.size = size
	var factor := float(size.x) / 960.0
	preview.window_scale = factor
	preview.scale = Vector2.ONE * factor
	preview.center = point
	preview.map_dot = marker
	preview.background = texture(SOURCE_DIR.path_join("%s-%d.png" % [stem, size.x]))
	preview.map_marker = texture(SPRITE_DIR.path_join("dau-ban-do-%d.png" % (10 if size.x == 960 else 7)))
	var name := "%s-%d" % [tag, size.x]
	save_image(await grab("hold", 0, size), name + ".png")
	for sequence in [["spawn", SPAWN_TIMES], ["hover", HOVER_TIMES], ["pickup", PICKUP_TIMES]]:
		for ms in sequence[1]:
			var stage: String = sequence[0]
			if stage == "pickup":
				var source_name := "%s-dan-%03d-%d.png" % [tag, ms, size.x]
				preview.background = texture(SOURCE_DIR.path_join(source_name))
			var image := await grab(stage, ms, size)
			if stage == "pickup" and ms == 420:
				save_image(image, name + "-nhan-thuong.png")
			var crop := Rect2(point-Vector2(45, 42), Vector2(90, 84))
			if stage == "pickup":
				crop = Rect2(point-Vector2(44, 150), Vector2(950-point.x+44, 248))
			save_image(cut(image, crop, factor), "moc/%s-%s-%03d.png" % [name, stage, ms])
	print("Saved ", name)

func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	assert(DirAccess.make_dir_recursive_absolute(output.path_join("moc")) == OK)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.content_scale_size = Vector2i.ZERO
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	preview.balloon = texture(SPRITE_DIR.path_join("giot-tim.png"))
	preview.flare = texture(SPRITE_DIR.path_join("tia-va-vang.png"))
	preview.burst = texture(SPRITE_DIR.path_join("bung-no.png"))
	preview.reward = preload("res://art/items/illustrated/damage_30.png")
	root.add_child(preview)
	for size in [Vector2i(960, 540), Vector2i(640, 360)]:
		await record_map("cau-vong", "cau-vong-bo", Vector2(421, 226), Vector2(846, 76), size)
		await record_map("ben-may", "ben-may", Vector2(480, 275), Vector2(855, 90), size)
	quit()
