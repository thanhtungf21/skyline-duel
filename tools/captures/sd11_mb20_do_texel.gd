extends SceneTree

## SD-11 MB-20 bước 2: measure how many source texels land on one screen pixel for every texture the
## rigs draw, on a 1920×1080 window (the 960×540 canvas doubled). A probe shader on the canvas writes,
## per pixel, the texel/pixel ratio (from UV derivatives) and the source texture size; the script
## groups pixels by texture size. Two scenes: battle (BattleRig at scale 1.0, holding and prone) and
## the bag preview (AvatarRig through FigureStage at its largest scale, 3.88). Writes texel.json and
## prints, per texture size, the smallest ratio over every scene: a texture can shrink by that ratio
## divided by the target without losing detail anywhere it is shown.
## Run with tools/capture-script.sh res://tools/captures/sd11_mb20_do_texel.gd [output-dir].
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Stage = preload("res://equipment/figure_stage.gd")

const PROBE := """
shader_type canvas_item;
void fragment() {
	vec4 color = texture(TEXTURE, UV);
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 texel = UV * size;
	float ratio = max(length(dFdx(texel)), length(dFdy(texel)));
	COLOR = vec4(ratio, size.x, size.y, color.a > 0.5 ? 1.0 : 0.0);
}
"""
const OUTFITS := ["outfit_male_pilot", "outfit_male_scout", "outfit_male_courier", "outfit_male_mechanic",
	"outfit_male_captain", "outfit_male_wind_ninja", "outfit_female_pilot", "outfit_female_scout",
	"outfit_female_courier", "outfit_female_mechanic", "outfit_female_captain"]
const HATS := ["hat_cloud_cap", "hat_scout", "hat_compass", "hat_aviator", "hat_captain", "hat_chieftain"]
const HAIRS := ["hair_short", "hair_ponytail", "hair_tousled", "hair_bob", "hair_swept", "hair_silver"]
const GLASSES := ["glasses_round", "glasses_angular", "glasses_oval", "glasses_gala", "glasses_red",
	"glasses_lam", "glasses_mist"]
const WEAPONS := ["weapon_standard", "weapon_brass", "weapon_clay", "weapon_silver", "weapon_coil",
	"weapon_brick", "weapon_grenade", "weapon_cannon", "weapon_dart", "weapon_medicine", "weapon_arsenal",
	"weapon_lightning", "weapon_tv", "weapon_fruit"]
const BAG_SCALE := 3.88

var out_dir := ""
var stats := {}


class Sheet extends Node2D:
	var cells: Array[Dictionary] = []

	func _draw() -> void:
		for cell in cells:
			if cell.stage:
				Stage.draw(self, cell.rig, {"feet": cell.feet, "scale": cell.scale}, 0, cell.options)
			else:
				cell.rig.draw(self, cell.feet, cell.facing, 45.0, cell.scale, cell.options)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	RenderingServer.set_default_clear_color(Color(0, 0, 0, 0))
	root.use_hdr_2d = true
	root.transparent_bg = true
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = Vector2i(960, 540)
	root.size = Vector2i(1920, 1080)
	var sheet := Sheet.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var material := ShaderMaterial.new()
	material.shader = Shader.new()
	material.shader.code = PROBE
	sheet.material = material
	root.add_child(sheet)
	var looks := _looks()
	# Battle: eight rigs a row, 90 canvas units apart so the probe sees each layer unoccluded.
	for pose in ["hold", "prone"]:
		for start in range(0, looks.size(), 24):
			sheet.cells.clear()
			for index in range(start, mini(start + 24, looks.size())):
				var slot := index - start
				var rig := BattleRig.new(looks[index], Color.WHITE)
				if pose == "hold":
					rig.time = 0.8
					for step in range(30):
						rig.advance_weapon(0.02, true)
				else:
					rig.advance_ground(0.5, true, 0.0)
				sheet.cells.append({"stage": false, "rig": rig, "feet": Vector2(60 + (slot % 8) * 115, 140 + (slot / 8) * 170),
					"facing": 1.0, "scale": 1.0, "options": {}})
			await _measure(sheet, "battle-" + pose)
	# Bag preview: the figure at its largest, three a screen, side and front.
	for front in [false, true]:
		for start in range(0, looks.size(), 3):
			sheet.cells.clear()
			for index in range(start, mini(start + 3, looks.size())):
				var options := {"hide_shadow": true}
				if front:
					options.front = true
				sheet.cells.append({"stage": true, "rig": Rig.new(Catalog.fitting_look(looks[index]), Color.WHITE),
					"feet": Vector2(160 + (index - start) * 320, 500), "scale": BAG_SCALE, "options": options})
			await _measure(sheet, "bag-front" if front else "bag-side")
	_report()
	quit()


func _looks() -> Array[Dictionary]:
	var looks: Array[Dictionary] = []
	for index in range(OUTFITS.size()):
		looks.append({"outfit": OUTFITS[index], "weapon": WEAPONS[index % WEAPONS.size()]})
	for index in range(HATS.size() * HAIRS.size()):
		looks.append({"shirt": "shirt_pilot", "hat": HATS[index % HATS.size()], "hair": HAIRS[index / HATS.size()],
			"glasses": GLASSES[index % GLASSES.size()], "weapon": WEAPONS[(index + 3) % WEAPONS.size()]})
	for index in range(HAIRS.size()):
		looks.append({"shirt": "shirt_pilot", "hair": HAIRS[index], "weapon": WEAPONS[(index + 11) % WEAPONS.size()]})
	return looks


func _measure(sheet: Sheet, scene: String) -> void:
	sheet.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	for y in range(0, image.get_height(), 2):
		for x in range(0, image.get_width(), 2):
			var pixel := image.get_pixel(x, y)
			if pixel.a < 0.99 or pixel.g < 2.0:
				continue
			var key := "%dx%d" % [roundi(pixel.g), roundi(pixel.b)]
			if not stats.has(key):
				stats[key] = {}
			if not stats[key].has(scene):
				stats[key][scene] = []
			stats[key][scene].append(pixel.r)


func _report() -> void:
	var rows := {}
	for key: String in stats:
		var row := {}
		var low := INF
		for scene: String in stats[key]:
			var values: Array = stats[key][scene]
			values.sort()
			var p10: float = values[int(values.size() * 0.1)]
			row[scene] = {"p10": p10, "p50": values[values.size() / 2], "pixels": values.size()}
			low = minf(low, p10)
		row["min_p10"] = low
		rows[key] = row
	var keys := rows.keys()
	keys.sort_custom(func(a, b): return rows[a].min_p10 > rows[b].min_p10)
	for key in keys:
		var parts := PackedStringArray()
		for scene in rows[key]:
			if scene != "min_p10":
				parts.append("%s p10 %.2f p50 %.2f (%d)" % [scene, rows[key][scene].p10, rows[key][scene].p50, rows[key][scene].pixels])
		print("%-10s min %.2f | %s" % [key, rows[key].min_p10, " · ".join(parts)])
	var file := FileAccess.open(out_dir.path_join("texel.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(rows, "  "))
