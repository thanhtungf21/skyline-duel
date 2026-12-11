extends SceneTree

## Đoàn Tàu Mây hướng B: ghép lớp sân (mau-b/) với hai nhân vật trận thật ở điểm đứng, cỡ chơi 1:1.
## Chạy: tools/capture-script.sh res://captures/2026-12-11/sd-09-map-goc/out/skytrain/a/chup-nhan-vat.gd
## Ghi mau-b/san-nhan-vat.png (1440 x 810). Chân lấy từ do-luot.json của huong-b (MatchRules).

const BattleRig = preload("res://equipment/battle_avatar.gd")
const DIR := "res://captures/2026-12-11/sd-09-map-goc/out/skytrain/a/"
const GEAR := [
	{"outfit": "outfit_male_pilot", "weapon": "weapon_cannon"},
	{"outfit": "outfit_female_courier", "weapon": "weapon_fruit"},
]


class Field extends Node2D:
	var back: Array[Texture2D] = []
	var front: Array[Texture2D] = []
	var rigs: Array = []
	var feet: Array = []

	func _draw() -> void:
		for t in back:
			draw_texture(t, Vector2.ZERO)
		for i in rigs.size():
			rigs[i].draw(self, feet[i], 1.0 if i == 0 else -1.0, 40.0, 1.0, {})
		for t in front:
			draw_texture(t, Vector2.ZERO)


func _initialize() -> void:
	call_deferred("_run")


func _tex(name: String) -> Texture2D:
	var image := Image.load_from_file(ProjectSettings.globalize_path(DIR + "mau-b/" + name))
	return ImageTexture.create_from_image(image)


func _run() -> void:
	var report: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + "huong-b/do-luot.json"))
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1440, 810)
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var field := Field.new()
	field.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	field.back = [_tex("troi.png"), _tex("nen-cung.png"), _tex("dat.png"), _tex("trang-tri.png")]
	field.front = [_tex("may-gan.png")]
	for i in 2:
		var rig := BattleRig.new(GEAR[i], Color.WHITE)
		rig.advance_ground(0.2, true, 0.0)
		field.rigs.append(rig)
		field.feet.append(Vector2(report.spawns[i][0], report.spawns[i][1]))
	viewport.add_child(field)
	for frame in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path(DIR + "mau-b/san-nhan-vat.png")
	viewport.get_texture().get_image().save_png(path)
	print("Saved ", path)
	quit()
