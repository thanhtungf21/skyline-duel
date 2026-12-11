extends SceneTree
## Bản cổng A của chup-phac.gd. Đọc mốc từ moc.json và chỉ thay texture trong bộ nhớ.
const Rig = preload("res://equipment/battle_avatar.gd")
const HandLayer = preload("res://equipment/hand_layer.gd")
const Catalog = preload("res://equipment/catalog.gd")
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")
const STEPS := [["draw", 0.17, "nem_ngam"], ["draw", 0.245, "nem_lay_da_1"],
	["draw", 0.6, "nem_lay_da_2"], ["fire", 0.01, "nem_nha"]]
const OUTFITS := ["outfit_male_pilot", "outfit_male_wind_ninja"]


class Board extends Node2D:
	var hand: Dictionary
	var variants: Array[Dictionary] = []
	var upright := false

	func _draw() -> void:
		var normal_angle: float = hand.angle
		var original: Dictionary = hand.held_pow
		for row in variants.size():
			hand.held_pow = variants[row]
			for outfit in OUTFITS.size():
				for step_idx in STEPS.size():
					var step: Array = STEPS[step_idx]
					var charging: bool = step[0] == "draw"
					var rig := Rig.new({"outfit": OUTFITS[outfit], "weapon": "weapon_minotaur"}, Color.WHITE)
					rig._pow_held = true
					rig._charge_age = step[1] if charging else 0.0
					rig._draw_time = minf(step[1], 0.23) if charging else 0.0
					rig._fire = 99.0 if charging else step[1]
					rig._fire_angle = 45.0
					var entry := HandLayer.frame(hand.action, step[0], step[1], 0.13)
					assert(entry.id == step[2])
					hand.angle = -float(entry.swivel) if upright and row in [1, 2, 3] and step_idx in [1, 2] else normal_angle
					var feet := Vector2(177 + 100 * (outfit * STEPS.size() + step_idx), 154 + 75 * row)
					var options := {"charging": charging, "charge": 0.5, "pow": true, "hide_shadow": true}
					rig.draw(self, feet, 1.0, 45.0, 1.0, options)
					if not charging:
						# Draw the real Pow projectile at a shared illustrative position just after release.
						WeaponArt.minotaur_shot(self, feet + Vector2(36, -23), Vector2(1, -1), true, false, 0.0, false)
		hand.held_pow = original
		hand.angle = normal_angle


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var dir: String = OS.get_cmdline_user_args()[0]
	var specs: Array = JSON.parse_string(FileAccess.get_file_as_string(dir + "/moc.json"))
	var hand: Dictionary
	for item: Dictionary in Catalog.DATA.data.slots.weapon:
		if item.item_id == "weapon_minotaur":
			hand = item.hold.hand
			break
	assert(hand.has("held_pow"))
	var variants: Array[Dictionary] = [hand.held_pow]
	for spec: Dictionary in specs:
		var path: String = dir + "/" + spec.file
		var image := Image.load_from_file(path)
		assert(image != null and not image.is_empty())
		image.generate_mipmaps()
		HandLayer._textures[path] = ImageTexture.create_from_image(image)
		variants.append({"texture": path, "grip": spec.grip, "scale": spec.scale})
	var blank := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	HandLayer._textures["transparent"] = ImageTexture.create_from_image(blank)
	variants.append({"texture": "transparent", "grip": [0, 0], "scale": 1.0})
	for width in [960, 640]:
		for upright in [false, true]:
			var stage := SubViewport.new()
			stage.size = Vector2i(width, width * 9 / 16)
			stage.transparent_bg = true
			stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			root.add_child(stage)
			var board := Board.new()
			board.hand = hand
			board.variants = variants
			board.upright = upright
			board.scale = Vector2.ONE * width / 960.0
			board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			stage.add_child(board)
			await RenderingServer.frame_post_draw
			var file := "%s/raw-%d-%s.png" % [dir, width, "upright" if upright else "xoay"]
			assert(stage.get_texture().get_image().save_png(file) == OK)
			stage.queue_free()
	print("Đã chụp 4 tờ Godot.")
	quit()
