extends SceneTree
## Unisex check (2026-12-18): the four unlocked pieces on both models via FigureStage.
const Catalog = preload("res://equipment/catalog.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const LOOKS := [
	{"frame": "male", "shirt": "shirt_nv1_rider"},
	{"frame": "female", "shirt": "shirt_nv1_rider"},
	{"frame": "male", "shirt": "shirt_nv1_cheerleader"},
	{"frame": "female", "shirt": "shirt_nv1_cheerleader"},
	{"frame": "male", "face": "face_nv1_cheer", "eyes": "eyes_nv1_blue", "shirt": "shirt_pilot"},
	{"frame": "female", "face": "face_nv1_cheer", "eyes": "eyes_nv1_blue", "shirt": "shirt_pilot"},
	{"frame": "female", "outfit": "outfit_male_pilot"},
	{"frame": "female", "outfit": "outfit_male_wind_ninja"},
]


const SETS := [
	{"frame": "male", "outfit": "outfit_male_pilot"},
	{"frame": "female", "outfit": "outfit_male_pilot"},
	{"frame": "male", "outfit": "outfit_male_wind_ninja"},
	{"frame": "female", "outfit": "outfit_male_wind_ninja"},
]


class Sheet extends Control:
	var looks: Array = LOOKS
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#efe6d4"))
		var step := size.x / looks.size()
		for index in looks.size():
			var look: Dictionary = looks[index]
			if look.has("shirt") and look.shirt == "shirt_pilot":
				look = Catalog.clothing_parts("shirt_pilot").merged(look)
			var rig = Rig.new(Catalog.fitting_look(look), Color.WHITE)
			Stage.draw(self, rig, {"feet": Vector2(index * step + step / 2, 560), "scale": 5.4})


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1066, 600)
	var sheet := Sheet.new()
	var args := OS.get_cmdline_user_args()
	if args.size() > 1 and args[1] == "sets":
		sheet.looks = SETS
	sheet.size = Vector2(1066, 600)
	root.add_child(sheet)
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var out: String = OS.get_cmdline_user_args()[0]
	assert(root.get_texture().get_image().save_png(out) == OK)
	quit()
