extends SceneTree
## SD-09 tích hợp: chụp hai sân ảnh trong battle/arena.tscn thật (HUD, minimap, nhân vật, parallax).
## Mỗi sân: camera P1, camera P2, giữa sân sau các hố của cổng B, cận hố. Ảnh 960 × 540 vào thư mục ra.
## Chạy: tools/capture-script.sh res://captures/2026-12-11/sd-09-map-goc/out/tich-hop/chup.gd <thư-mục-ra>

const Maps = preload("res://battle/duel_map.gd")
const HOLES := {
	Maps.Id.SKYTRAIN: [Vector4(719, 482, 25, 0), Vector4(624, 570, 17, 0), Vector4(761, 520, 28, 24),
		Vector4(1091, 610, 25, 0), Vector4(1122, 610, 25, 0)],
	Maps.Id.WIND_TEMPLE: [Vector4(800, 444, 25, 0), Vector4(792, 617, 17, 0), Vector4(779.19, 626.64, 25, 0),
		Vector4(877, 624, 25, 0), Vector4(1062, 540, 28, 24), Vector4(330, 560, 28, 24)],
}
const NAMES := {Maps.Id.SKYTRAIN: "tau", Maps.Id.WIND_TEMPLE: "den"}

var out_dir := ""
var started := false


func _process(_delta: float) -> bool:
	if not started:
		started = true
		_run()
	return false


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures/tich-hop")
	DirAccess.make_dir_recursive_absolute(out_dir)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(960, 540)
	root.min_size = Vector2i.ZERO
	root.size = Vector2i(960, 540)
	for map_id: Maps.Id in HOLES:
		var arena = load("res://battle/arena.tscn").instantiate()
		arena.map_id = map_id
		root.add_child(arena)
		await process_frame
		arena.set_physics_process(false)
		arena.intro_remaining = 0.0
		var name: String = NAMES[map_id]
		await _look(arena, Vector2(480, 540), name + "-1-p1")
		await _look(arena, Vector2(960, 540), name + "-2-p2")
		for hole: Vector4 in HOLES[map_id]:
			arena.match_state._cut_platform(Vector2(hole.x, hole.y), hole.z, hole.w)
		arena._redraw_map()
		await _look(arena, Vector2(720, 470), name + "-3-giua-sau-ho")
		var last: Vector4 = HOLES[map_id][-2]
		await _look(arena, Vector2(last.x, last.y), name + "-4-ho-thang" if map_id == Maps.Id.WIND_TEMPLE else name + "-4-ho")
		arena.queue_free()
		await process_frame
	print("SD-09 tích hợp: xong")
	quit()


func _look(arena, center: Vector2, stem: String) -> void:
	arena.camera_center = arena._clamp_center(center)
	arena._apply_camera()
	for _frame in 4:
		await process_frame
		arena.camera_center = arena._clamp_center(center)
		arena._apply_camera()
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(out_dir.path_join(stem + ".png"))
