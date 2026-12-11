extends SceneTree
## MB-6 Gate B. When loaded with --script, this scene only changes in-memory preview rigs.

const BaseRig = preload("res://equipment/avatar_rig.gd")
const BattleRig = preload("res://equipment/battle_avatar.gd")
const Style = preload("res://equipment/style_b_art.gd")
const Maps = preload("res://battle/duel_map.gd")
const Base := "res://captures/2026-12-10/dau-nu-b/out/"
const FaceDir := Base + "mat-nu/ingame/"
const HairDir := Base + "toc-nu/ingame/"
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]
const KITS := [
	["khong-mu", "", "", "Không mũ"],
	["kinh-tron", "", "glasses_round", "Kính Tròn"],
	["phi-cong-kinh-tron", "hat_aviator", "glasses_round", "Phi công + Kính Tròn"],
	["ny-kinh-tron", "hat_cloud_cap", "glasses_round", "Mũ NY + Kính Tròn"],
]
const EXPRESSIONS := [["", "thường"], ["blink", "nhắm"], ["cry", "khóc"], ["sad", "buồn"]]

class FrontPreview extends BaseRig:
	var female_face: Texture2D
	var compare := false
	var caption := false

	func draw(canvas: CanvasItem, feet: Vector2, facing := 1.0, angle := REST_ANGLE,
			scale_factor := 1.0, options := {}) -> void:
		if compare:
			var offset := Vector2(18.0 * scale_factor, 0.0)
			var paired_scale := scale_factor * 0.78
			_draw_figure(canvas, feet - offset, facing, angle, paired_scale, options, false)
			_draw_figure(canvas, feet + offset, facing, angle, paired_scale, options, true)
			if caption:
				for i in range(2):
					var pos := feet + (-offset if i == 0 else offset) + Vector2(-31, 10)
					canvas.draw_string(ThemeDB.fallback_font, pos, ["Nam B", "Nữ B"][i],
						HORIZONTAL_ALIGNMENT_CENTER, 62, 12, Color("#432c23"))
			return
		_draw_figure(canvas, feet, facing, angle, scale_factor, options, female_face != null)

	func _draw_figure(canvas: CanvasItem, feet: Vector2, facing: float, angle: float,
			scale_factor: float, options: Dictionary, female: bool) -> void:
		var p := pose(feet, facing, angle, scale_factor, options)
		var look := _profile_look()
		if not female:
			look.hair = 0
		canvas.draw_set_transform_matrix(front_actor(p.world, p.root))
		for layer: Dictionary in Style.front_layers(look):
			var texture: Texture2D = female_face if female and layer.texture == Style.HEAD_FRONT else layer.texture
			if layer.region.has_area():
				canvas.draw_texture_rect_region(texture, layer.rect, layer.region, p.tint, false, true)
			else:
				canvas.draw_texture_rect(texture, layer.rect, false, p.tint)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


class SidePreview extends BattleRig:
	var expression := ""

	func _style_b_face(_p: Dictionary, _options: Dictionary) -> String:
		return expression


var _female_front: Texture2D
var _taken := 0


func _initialize() -> void:
	call_deferred("_run")


func _texture(path: String) -> Texture2D:
	var image := Image.load_from_file(ProjectSettings.globalize_path(path))
	assert(image != null and not image.is_empty(), path)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _register_head() -> void:
	_female_front = _texture(FaceDir + "head_female_front.png")
	var source := {
		Style.HEAD_SIDE: "head_female_side.png",
		Style.FACE_BLINK: "face_female_side_blink.png",
		Style.FACE_CRY: "face_female_side_cry.png",
		Style.FACE_SAD: "face_female_side_sad.png",
	}
	# Only the preview's female rig opts into this cache lookup.
	for key: Texture2D in source:
		Style._earless_side_faces[key] = _texture(FaceDir + source[key])
	var layers = Style.HeadLayers
	var entry: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HairDir + "layers-entry.json")).hair.hair_female_default
	entry.index = 51
	for view in ["side", "front"]:
		for key in ["texture", "under_hat"]:
			var path: String = HairDir + entry[view][key]
			entry[view][key] = path
			layers._textures[path] = _texture(path)
	layers.add("hair", "hair_female_default", entry)


func _gear(kit: Array, female: bool) -> Dictionary:
	var outfit := {
		"shirt": "piece_outfit_male_pilot_shirt",
		"pants": "piece_outfit_male_pilot_pants",
		"boots": "piece_outfit_male_pilot_boots",
		"weapon": "weapon_cannon",
		"hair": "hair_female_default" if female else "hair_short",
	}
	if not kit[1].is_empty():
		outfit.hat = kit[1]
	if not kit[2].is_empty():
		outfit.glasses = kit[2]
	return outfit


func _front(kit: Array, female: bool, pair := false) -> FrontPreview:
	var rig := FrontPreview.new(_gear(kit, female), Color.WHITE)
	rig.female_face = _female_front if female else null
	rig.compare = pair
	rig.caption = pair
	assert(Style.applies(rig._profile_look()) and rig._profile_look().body == 0)
	return rig


func _side(kit: Array, female: bool, expression: String) -> SidePreview:
	var rig := SidePreview.new(_gear(kit, female), Color.WHITE)
	rig.expression = expression
	rig.show_side_ear = not female
	assert(Style.applies(rig._profile_look()) and rig._profile_look().body == 0)
	return rig


func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_size = SIZES[0]
	root.min_size = Vector2i.ZERO
	_register_head()
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	var menu = lobby.player_menu
	for kit in KITS:
		menu.open("person")
		menu.person_rig = _front(kit, true, true)
		menu.portrait.queue_redraw()
		await _save(HairDir, "sanh-" + kit[0])
		menu.open("bag")
		menu.browser.draft = _gear(kit, false)
		menu.browser._refresh()
		menu.browser.rig = _front(kit, true, true)
		menu.browser.preview.queue_redraw()
		await _save(HairDir, "tui-" + kit[0])
		menu.close_page()
		menu.close_page()
	lobby.queue_free()
	await process_frame

	var arena = load("res://battle/arena.tscn").instantiate()
	arena.map_id = Maps.Id.SKYPORT
	arena.fighter_loadouts.assign([_gear(KITS[0], false), _gear(KITS[0], false)])
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.set_process(false)
	arena.match_state.feet = PackedVector2Array([Vector2(490, 621), Vector2(595, 621)])
	arena.match_state.active = 0
	arena.match_state.facing = Vector2(1.0, -1.0)
	arena.intro_turn = arena.match_state.turn
	arena.intro_remaining = 0.0
	arena.hud.show_turn_intro(0.0, 1.0, 0, false)
	arena._snap_camera()
	for kit in KITS:
		arena.hud.portraits[0] = _front(kit, true)
		arena.hud.portraits[1] = _front(kit, false)
		for exp in EXPRESSIONS:
			arena.rigs[0] = _side(kit, true, exp[0])
			arena.rigs[1] = _side(kit, false, exp[0])
			arena._refresh_hud()
			arena.queue_redraw()
			var suffix: String = "normal" if exp[0].is_empty() else exp[0]
			await _save(HairDir, "tran-%s-%s" % [kit[0], suffix])
	arena.queue_free()
	await process_frame

	var detail := Node2D.new()
	detail.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	detail.draw.connect(_draw_detail.bind(detail))
	root.add_child(detail)
	await _save(FaceDir, "bieu-cam-ngang")
	detail.queue_free()
	await process_frame

	var combos := Node2D.new()
	combos.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	combos.draw.connect(_draw_combos.bind(combos))
	root.add_child(combos)
	await _save(HairDir, "phoi-mu-va-kinh")
	print("MB-6: %d ảnh Godot" % _taken)
	quit()


func _draw_detail(canvas: Node2D) -> void:
	canvas.draw_rect(Rect2(0, 0, 960, 540), Color("#f0dfbb"))
	var font := ThemeDB.fallback_font
	var ink := Color("#2a2941")
	canvas.draw_string(font, Vector2(34, 42), "MB-6 · Biểu cảm ngang · Phi công B", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, ink)
	for row in range(2):
		canvas.draw_string(font, Vector2(30, 172 + row * 208), ["Nam B", "Nữ B F2 + T1"][row],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ink)
		for i in range(EXPRESSIONS.size()):
			var x := 209.0 + 203.0 * i
			var y := 215.0 + row * 208.0
			var rig := _side(KITS[0], row == 1, EXPRESSIONS[i][0])
			rig.draw(canvas, Vector2(x, y), 1.0, 35.0, 2.45, {"hide_shadow": true})
			canvas.draw_string(font, Vector2(x - 75, y + 28), EXPRESSIONS[i][1],
				HORIZONTAL_ALIGNMENT_CENTER, 150, 18, ink)


func _draw_combos(canvas: Node2D) -> void:
	canvas.draw_rect(Rect2(0, 0, 960, 540), Color("#eadcbc"))
	var font := ThemeDB.fallback_font
	var ink := Color("#2a2941")
	canvas.draw_string(font, Vector2(34, 37), "MB-6 · Phối mũ và kính · Phi công B", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, ink)
	for i in range(KITS.size()):
		var x := 122.0 + 236.0 * i
		canvas.draw_string(font, Vector2(x - 106, 69), KITS[i][3], HORIZONTAL_ALIGNMENT_CENTER, 212, 17, ink)
		for gender in range(2):
			var shift := -49.0 if gender == 0 else 49.0
			_front(KITS[i], gender == 1).draw(canvas, Vector2(x + shift, 261), 1.0, 26.0, 2.35, {"hide_shadow": true})
			_side(KITS[i], gender == 1, "").draw(canvas, Vector2(x + shift, 446), 1.0, 35.0, 1.55, {"hide_shadow": true})
			canvas.draw_string(font, Vector2(x + shift - 43, 478), ["Nam B", "Nữ B"][gender],
				HORIZONTAL_ALIGNMENT_CENTER, 86, 15, ink)


func _save(folder: String, stem: String) -> void:
	for size: Vector2i in SIZES:
		root.size = size
		for _frame in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		var path := ProjectSettings.globalize_path(folder) + "godot/%s-%d.png" % [stem, size.x]
		if image == null or image.get_size() != size or image.save_png(path) != OK:
			push_error("Không chụp được %s ở %s" % [path, size])
			quit(1)
			return
		_taken += 1
