extends SceneTree

## Cổng B · Set Cầu Thủ. Run through tools/capture-script.sh with an isolated profile.
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const Nv1 = preload("res://equipment/nv1_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Room = preload("res://ui/room_state.gd")
const Item := "set_soccer_striker"
const Underneath := {"frame": "male", "shirt": "shirt_nv1_rider", "hat": "hat_aviator",
	"hair": "hair_swept", "weapon": "weapon_cannon"}

var output: String
var measurements := {}


func _initialize() -> void:
	call_deferred("_run")


func _check(result: bool, label: String) -> void:
	if not result:
		push_error(label)
		quit(1)
		assert(result, label)


func _save(name: String, width: int) -> void:
	root.size = Vector2i(width, width * 9 / 16)
	for frame in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image.get_width() == width, "Unexpected capture size")
	_check(image.save_png("%s/%s-%d.png" % [output, name, width]) == OK, "Save " + name)


func _record(name: String, node: Control, fit: Dictionary) -> void:
	var transform := node.get_global_transform_with_canvas()
	var feet: Vector2 = transform * fit.feet
	var box := node.get_global_rect()
	measurements[name] = {
		"rect": [box.position.x, box.position.y, box.size.x, box.size.y],
		"feet": [feet.x, feet.y],
		"px_per_source_px": fit.scale * Nv1.PIXEL,
	}


func _run() -> void:
	output = OS.get_cmdline_user_args()[0]
	root.size = Vector2i(960, 540)
	_check(Profile.update(func(data: Dictionary) -> Error:
		for id: String in [Item, Underneath.shirt, Underneath.hat, Underneath.hair, Underneath.weapon]:
			if Profile.owned_count(data, id) == 0:
				data.items.append(Profile.new_item(id))
		return OK) == OK, "Seed isolated inventory")
	_check(Profile.save_loadout(Profile.load_profile(), Underneath) == OK, "Save underlying gear")
	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	var menu = lobby.player_menu
	menu.open("bag")
	var bag = menu.browser
	bag._set_bag_tab("fashion")
	var index: int = bag.visible_ids.find(Item)
	_check(index >= 0, "Set appears in Túi")
	bag._choose(index)
	bag._activate(true)
	bag.detail_open = false
	bag._place_detail()
	var worn := Profile.loadout(Profile.load_profile())
	_check(worn == Underneath.merged({"outfit": Item}), "Equip and reload male profile")
	_check(Nv1.layers(worn, Catalog.avatar_items(worn)) == [{"layer": Item}], "One Set layer")
	_check(Catalog.battle_look(worn).get("outfit", "").is_empty(), "The Set is avatar-only")
	var bag_area := Rect2(Vector2.ZERO, bag.preview.size)
	var bag_fit := Stage.layout(bag_area, 4.0)
	bag_fit.scale = bag_fit.scale / Stage.FIT_SHARE * 0.97
	bag_fit.feet.y = bag_area.end.y - Stage.MARGIN - Stage.POOL_DEPTH * bag_fit.scale
	await _save("tui", 960)
	_record("tui", bag.preview, bag_fit)
	await _save("tui", 640)

	var across := worn.merged({"frame": "female"}, true)
	_check(Profile.save_loadout(Profile.load_profile(), across) == OK, "Change profile frame")
	_check(Profile.loadout(Profile.load_profile()) == across, "Reload female profile wearing Set")
	_check(Nv1.layers(across, Catalog.avatar_items(across)) == Nv1.layers(worn, Catalog.avatar_items(worn)),
		"Set layer is identical for both frames")
	bag.show_page(Profile.load_profile())
	bag._set_bag_tab("fashion")
	await _save("tui-khac-gioi", 960)

	_check(Profile.save_loadout(Profile.load_profile(), worn) == OK, "Restore male profile")
	bag.show_page(Profile.load_profile())
	bag._set_bag_tab("fashion")
	bag.hide_checks.outfit.button_pressed = true
	var hidden := Profile.hidden_slots(Profile.load_profile())
	_check(hidden.has("outfit") and Profile.loadout(Profile.load_profile()) == worn,
		"Hide Set without changing equipped gear")
	_check(Stage.gear(bag.rig) == Underneath, "Hide reveals underlying gear")
	await _save("tui-an-set", 960)
	bag.hide_checks.outfit.button_pressed = false
	_check(bag.unequip_slot("outfit"), "Unequip through Túi")
	_check(Profile.loadout(Profile.load_profile()) == Underneath, "Unequip restores all gear")

	menu.open("shop")
	var shop = menu.shop
	shop._set_section("apparel")
	shop._set_chip("outfit")
	shop._pick(Item)
	_check(shop.trial.get("outfit") == Item, "Try the Set in Cửa hàng")
	await _save("cua-hang", 960)
	_record("cua-hang", shop.preview, Stage.layout(Rect2(Vector2.ZERO, shop.preview.size)))
	await _save("cua-hang", 640)

	_check(Profile.save_loadout(Profile.load_profile(), worn) == OK, "Re-equip for Nhân vật")
	menu.open("person")
	await _save("nhan-vat", 960)
	_record("nhan-vat", menu.portrait, Stage.layout(Rect2(Vector2.ZERO, menu.portrait.size),
		Stage.DEFAULT_MAX_SCALE, menu.PERSON_SHARE))
	await _save("nhan-vat", 640)
	lobby.queue_free()
	await process_frame

	var hub = load("res://ui/hub.tscn").instantiate()
	root.add_child(hub)
	hub._select_mode(Room.Kind.CHALLENGE)
	# Add one comparison seat to the normal two-player local room, for these stills only.
	var male := {"frame": "male", "weapon": "weapon_lightning"}
	var female := {"frame": "female", "weapon": "weapon_lightning"}
	hub.fighter_loadouts[1] = male
	hub.fighter_loadouts.append(female)
	hub.rigs[1] = Rig.new(male, Color.WHITE)
	hub.rigs.append(Rig.new(female, Color.WHITE))
	hub.rank_tiers.append(0)
	hub.state.ready.append(false)
	hub.state._sit(1, 1)
	hub.state._sit(2, 2)
	hub._refresh()
	var weapon_badge: Control = hub.seat_cards[0].get_node("Weapon")
	var badge_y := weapon_badge.position.y
	weapon_badge.position.y -= hub.WEAPON_BADGE.y + 4
	await _save("phong-huy-hieu-cu", 960)
	weapon_badge.position.y = badge_y
	await _save("phong", 960)
	for seat in 3:
		var card: Panel = hub.seat_cards[seat]
		var height: float = card.size.y - hub.CARD_FOOT + hub.FIGURE_HEADROOM
		var area := Rect2(-40, -hub.FIGURE_HEADROOM, card.size.x + 80, height)
		_record("phong-%s" % ["set", "nam", "nu"][seat], card,
			Stage.layout(area, hub.FIGURE_MAX_SCALE, hub.FIGURE_SHARE))
	await _save("phong", 640)

	# Pháo wears a real +12 Nimbus in the room. The badge shows the weapon, separate from the figure.
	_check(Profile.update(func(data: Dictionary) -> Error:
		var record := Profile.item_record(data, Underneath.weapon)
		record.enhance_level = 12
		record.enhance_xp = Stones.LEVEL_XP[12]
		return OK) == OK, "Equip Pháo +12 for the weapon preview")
	hub._refresh_levels()
	await _save("vu-khi", 960)
	hub.queue_free()
	await process_frame

	var arena = load("res://battle/wind_temple.tscn").instantiate()
	arena.fighter_loadouts = [Profile.loadout(Profile.load_profile()), female] as Array[Dictionary]
	root.add_child(arena)
	for frame in 90:
		await physics_frame
	var hud = arena.hud
	_check(hud.portraits[0].get("outfit") == Item, "Actual match HUD uses the equipped Set")
	arena.match_state.active = 0
	arena._refresh_hud()
	await _save("hud-chan-dung", 960)
	var active: Rect2 = hud.shooter_frame.get_global_rect()
	measurements["hud-dang-ban"] = [active.position.x, active.position.y, active.size.x, active.size.y]
	var token: Rect2 = hud.seat_tokens[0].get_global_rect()
	measurements["hud"] = [token.position.x, token.position.y, token.size.x, token.size.y]
	var file := FileAccess.open(output.path_join("toa-do-render.json"), FileAccess.WRITE)
	_check(file != null, "Write measured viewport geometry")
	file.store_string(JSON.stringify(measurements, "  ") + "\n")
	file.close()
	print("PASS · equip, reload both frames, hide, unequip, shop fitting and match HUD")
	quit()
