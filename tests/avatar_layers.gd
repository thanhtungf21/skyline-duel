extends SceneTree

## Layer and pose checks for the SD-11 rig: every cut yields pieces, every hair survives every
## hat's cut, and each pose draws on a live canvas without script errors. Run with:
## godot --headless --path . --script res://tests/avatar_layers.gd

const Catalog = preload("res://equipment/catalog.gd")
const Economy = preload("res://equipment/economy.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const BattleRig = preload("res://equipment/battle_avatar.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")
const StyleArt = preload("res://equipment/style_b_art.gd")
const HeadLayers = preload("res://equipment/head_layers.gd")
const MatchRules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const HandLayer = preload("res://equipment/hand_layer.gd")
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_attach_rules()
	_check_round_glasses_fit()
	_check_layers()
	_check_hair_under_hats()
	_check_prone_ground_pose()
	_check_ground_sink()
	_check_idle_and_hit()
	await _check_b_frame_aspect()
	_check_weapon_transfer()
	_check_authored_profiles()
	_check_set_icons()
	_check_head_layer_table()
	await _check_stand_in_hat()
	await _check_poses()
	await _check_held_arm()
	if not failed:
		print("PASS: whole-figure Set icons, idle loop, crying, B frame aspect, head layer table, stand-in hat, layer cuts, hair under every hat, joint colours, poses, hide switches, attach rules and Round Glasses fit")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)


## A Set covers the head, so its Bag/Shop/Forge thumbnail is the whole figure; an Áo keeps the body cut.
func _check_set_icons() -> void:
	for outfit: String in ProfileArt.SETS:
		var icon := Catalog.icon(outfit)
		var shirt := Catalog.icon("shirt_pilot")
		_check(icon is ImageTexture and icon.get_size().y > Catalog.SET_ICON_HEIGHT * 0.9
			and icon.get_size().y <= Catalog.SET_ICON_HEIGHT,
			"A Set icon is the composed whole figure: %s" % outfit)
		_check(icon.get_size().y / icon.get_size().x > 1.4 * shirt.get_size().y / shirt.get_size().x,
			"A Set icon stands taller than the Áo body cut, head included: %s" % outfit)
		var image := icon.get_image()
		var top := image.get_region(Rect2i(0, 0, image.get_width(), int(image.get_height() * 0.3)))
		_check(top.get_used_rect().size.x > image.get_width() * 0.5, "The Set head fills the top of its icon: %s" % outfit)
	_check(Catalog.icon("shirt_pilot") is AtlasTexture, "An Áo icon stays the body cut")


func _check_authored_profiles() -> void:
	var style_b = load("res://equipment/style_b_art.gd")
	var hats := ["", "piece_outfit_male_pilot_hat", "piece_outfit_male_courier_hat",
		"piece_outfit_male_captain_hat", "hat_chieftain", "hat_cloud_cap"]
	for id: String in Catalog.HIDDEN_HATS:
		_check(not Catalog.can_equip(id) and not Catalog.playable_loadout({"hat": id}).has("hat"),
			"Hidden hats cannot appear in a playable loadout: %s" % id)
	for id: String in Catalog.HIDDEN_SETS:
		_check(not Catalog.can_equip(id) and not Catalog.playable_loadout({"outfit": id}).has("outfit")
			and Catalog.offer(id).is_empty(), "Hidden Sets cannot be worn or bought: %s" % id)
	_check(Catalog.can_equip("outfit_male_pilot") and Catalog.can_equip("outfit_male_wind_ninja"),
		"The Pilot and Nhẫn Giả Gió Sets stay available")
	_check(Catalog.can_equip("hat_cloud_cap") and Catalog.playable_loadout({"hat": "hat_cloud_cap"}).get("hat") == "hat_cloud_cap",
		"The NY cap remains available under the former cloud cap ID")
	_check(not Catalog.starter(1).has("hat"), "The second starter does not wear a hidden captain hat")
	_check(Catalog.can_equip("hat_chieftain") and Catalog.icon("hat_chieftain").get_size() == Catalog.SHEETS.hat_chieftain.get_size(),
		"The Chieftain headdress can be equipped and uses its approved front sprite as an icon")
	var hair := ["hair_short", "hair_bob", "hair_swept", "hair_tousled"]
	for index in range(hair.size()):
		var icon := Catalog.icon(hair[index]) as AtlasTexture
		_check(icon != null and icon.atlas == style_b.front_hair(index) and icon.region.has_area(),
			"The icon uses the matching registered front hair: %s" % hair[index])
	var glasses := ["glasses_round", "glasses_lam", "glasses_gala"]
	var shirts := ["shirt_pilot", "shirt_commander", "shirt_utility"]
	for index in range(shirts.size()):
		var gear := Catalog.clothing_parts(shirts[index])
		_check(Catalog.wears_clothing_parts(gear, shirts[index]), "An Áo resolves every stored body slot")
		for hat_index in range(hats.size()):
			for lens_index in range(glasses.size()):
				for hair_index in range(hair.size()):
					gear.merge({"hat": hats[hat_index], "hair": hair[hair_index], "glasses": glasses[lens_index]}, true)
					var expected := {"body": index, "hat": hat_index, "hair": hair_index, "glasses": lens_index}
					var rig := BattleRig.new(gear)
					_check(style_b.applies(expected) and rig._profile_look() == expected
						and Rig.new(gear)._profile_look() == expected,
						"The bag and arena resolve the same independent art slots")
					rig.hidden.append("hat")
					expected.hat = 0
					_check(rig._profile_look() == expected, "Hiding the hat leaves hair and glasses alone")
		gear.erase("boots")
		gear.hair = "hair_short"
		_check(not Catalog.wears_clothing_parts(gear, shirts[index]) and Rig.new(gear)._profile_look().is_empty(),
			"An incomplete saved kit falls back without replacing its loose pieces")
	_check(Rig.new({"frame": "male", "hair": "hair_ponytail", "glasses": "glasses_lam"}.merged(
		Catalog.clothing_parts("shirt_pilot")))._profile_look().is_empty(),
		"A retired hairstyle falls back instead of pairing with the B head")
	# A Set covers the head: the worn cap, hair and glasses never show through.
	var covered := Catalog.clothing_parts("shirt_pilot")
	covered.merge({"hat": "hat_cloud_cap", "hair": "hair_bob", "glasses": "glasses_gala"})
	var sets := {"outfit_male_pilot": {"body": 0, "hat": 1, "hair": 0, "glasses": -1},
		"outfit_male_captain": {"body": 1, "hat": 3, "hair": 2, "glasses": -1},
		"outfit_male_scout": {"body": 2, "hat": 0, "hair": 0, "glasses": -1},
		"outfit_male_wind_ninja": {"body": 3, "hat": 0, "hair": 4, "glasses": -1}}
	for outfit: String in sets:
		var gear := covered.merged({"outfit": outfit})
		_check(Rig.new(gear)._profile_look() == sets[outfit] and BattleRig.new(gear)._profile_look() == sets[outfit]
			and load("res://equipment/style_b_art.gd").applies(sets[outfit]),
			"%s shows its own head in the bag and the arena" % outfit)
		var rig := BattleRig.new(gear)
		rig.hidden.append("hat")
		# SD-11 (2026-12-16): a Set is one designed look, so hiding hats keeps the Set's own hat.
		_check(rig._profile_look().hat == sets[outfit].hat, "Hiding hats leaves the cap of %s" % outfit)
	_check(Rig.new(covered)._profile_look() == {"body": 0, "hat": 5, "hair": 1, "glasses": 2},
		"Without a Set the saved head pieces show again")
	_check(BattleRig.profile_ground_frame(0.0) == 0 and BattleRig.profile_ground_frame(0.55) == 1
		and BattleRig.profile_ground_frame(-0.55) == 2, "Both authored crawl keys map to their stride half")
	var StyleB = load("res://equipment/style_b_art.gd")
	_check(StyleB.applies(Rig.new({"outfit": "outfit_male_pilot"})._profile_look())
		and StyleB.applies(Rig.new({"outfit": "outfit_male_pilot", "hat": "hat_aviator", "hair": "hair_short"})._profile_look())
		and StyleB.applies(Rig.new(Catalog.starter())._profile_look()),
		"The Pilot kit with short hair, any glasses and no cap or the aviator cap (the starter) uses style B")
	_check(StyleB.applies(Rig.new({"outfit": "outfit_male_captain", "hat": "piece_outfit_male_captain_hat"})._profile_look())
		and StyleB.applies(Rig.new({"outfit": "outfit_male_scout"})._profile_look()),
		"The captain and scout bodies with their hats now draw on the B head")
	_check(not StyleB.applies(Rig.new({"frame": "male", "hair": "hair_ponytail"}.merged(
		Catalog.clothing_parts("shirt_pilot")))._profile_look())
		and not StyleB.applies(Rig.new({"frame": "female"})._profile_look())
		and not StyleB.applies({}), "Retired or unfitted pieces keep the authored atlas")
	var face_rig := BattleRig.new({"outfit": "outfit_male_pilot", "hat": "hat_aviator"})
	face_rig.time = 1.0 - face_rig.phase
	_check(face_rig._style_b_face({"expression": "", "tint": Color.WHITE}, {"low_health": true}) == ""
		and face_rig._style_b_face({"expression": "ko", "tint": Color.WHITE}, {}) == "blink",
		"Style B shuts the eyes when knocked out and has no low-health face")
	face_rig.play_hit(false, -1.0, 1.0)
	face_rig.advance_ground(BattleRig.CRY_TIME - 0.1, true, 0.0)
	_check(face_rig._style_b_face({"expression": "", "tint": Color.WHITE}, {}) == "cry",
		"Style B keeps crying after the hit reaction ends")
	face_rig.advance_ground(0.2, true, 0.0)
	_check(face_rig._style_b_face({"expression": "", "tint": Color.WHITE}, {}) != "cry",
		"Style B stops crying after %.1f s" % BattleRig.CRY_TIME)


## Every row of the model B head layer table (art/equipment/body/chuan/layers.json) is usable: the
## textures exist, the declared size is the texture at its scale, the crop stays on its head canvas,
## and no look number or catalog item is claimed twice.
func _check_head_layer_table() -> void:
	var table: Dictionary = HeadLayers.table()
	for slot: String in ["hair", "hat"]:
		var numbers := {}
		var items := {}
		for id: String in table[slot]:
			var look: Dictionary = table[slot][id]
			var number := int(look.index)
			_check(not numbers.has(number), "%s %s reuses look number %d" % [slot, id, number])
			numbers[number] = id
			_check(slot == "hair" or number != 0, "Hat %s does not take number 0 (no hat)" % id)
			for item: String in look.items:
				_check(not items.has(item), "%s item %s is claimed by %s and %s" % [slot, item, items.get(item), id])
				items[item] = id
				_check(HeadLayers.ids(slot).get(item, -1) == number, "%s maps %s to %d" % [slot, item, number])
			for view: String in HeadLayers.VIEWS:
				_check(look.has(view), "%s %s has a %s view" % [slot, id, view])
				if not look.has(view):
					continue
				var layer: Dictionary = look[view]
				var crop := HeadLayers.rect(slot, number, view)
				var canvas_rect := Rect2(Vector2.ZERO, HeadLayers.canvas(view))
				_check(canvas_rect.encloses(crop), "%s %s %s crop %s stays on its head canvas" % [slot, id, view, crop])
				for key: String in ["texture", "under_hat"]:
					if not layer.has(key):
						continue
					var path: String = HeadLayers.DIR + layer[key]
					_check(ResourceLoader.exists(path), "%s %s texture %s exists" % [slot, id, path])
					if ResourceLoader.exists(path):
						var size := (load(path) as Texture2D).get_size() * float(layer.scale)
						_check(size.is_equal_approx(crop.size), "%s %s %s size %s matches %s at scale %s"
							% [slot, id, key, crop.size, size, layer.scale])
	_check(HeadLayers.entry("hair", 0).has("side"), "The short hair (number 0) has an entry")


## A hat that exists only as images and a table row is worn and drawn: no drawing code names it.
func _check_stand_in_hat() -> void:
	var ny: Dictionary = HeadLayers.table().hat.hat_ny
	var stand_in := ny.duplicate(true)
	stand_in.index = 99
	stand_in.items = ["hat_stand_in"]
	stand_in.side.origin = [ny.side.origin[0] + 10, ny.side.origin[1]]
	HeadLayers.add("hat", "hat_stand_in", stand_in)
	var gear := Catalog.clothing_parts("shirt_pilot")
	gear.merge({"hat": "hat_stand_in", "hair": "hair_bob"})
	var look := ProfileArt.look(gear)
	_check(look.get("hat") == 99 and StyleArt.applies(look), "A table-only hat resolves to its number and draws on the B head")
	_check(HeadLayers.flag("hat", 99, "hair_under_hat") and HeadLayers.rect("hat", 99, "side").position == Vector2(ny.side.origin[0] + 10, ny.side.origin[1]),
		"The stand-in hat reads its flags and crop from its row")
	var canvas := Node2D.new()
	root.add_child(canvas)
	canvas.draw.connect(func() -> void:
		StyleArt.draw_head(canvas, Transform2D(0.0, Vector2(100, 100)), look, Color.WHITE, 0.0, "")
		StyleArt.draw_front(canvas, Transform2D(0.0, Vector2(200, 100)), look, Color.WHITE), CONNECT_ONE_SHOT)
	canvas.queue_redraw()
	await process_frame
	canvas.queue_free()
	HeadLayers.remove("hat", "hat_stand_in")
	_check(not ProfileArt.HAT_IDS.has("hat_stand_in") and ProfileArt.look(gear).is_empty(),
		"Removing the row retires the stand-in hat")


func _check_prone_ground_pose() -> void:
	for gear: Dictionary in [
		{"outfit": "outfit_male_pilot", "weapon": "weapon_cannon"},
		{"outfit": "outfit_female_courier", "weapon": "weapon_fruit"},
		{"frame": "male", "hat": "hat_aviator", "weapon": "weapon_lightning"},
	]:
		var rig := BattleRig.new(gear, Color.WHITE)
		for direction in [-1.0, 1.0]:
			var ground := rig._ground_options({})
			var idle := rig.pose(Vector2.ZERO, direction, 45.0, 1.0, ground)
			_check(idle.prone and idle.body.get_rotation() > 1.4 and idle.lift == 0.0,
				"Battle idle stays prone for a full Set or a modular outfit")
			rig.advance_ground(1.0 / 60.0, true, 5.0)
			var moving := rig.pose(Vector2.ZERO, direction, 45.0, 1.0, rig._ground_options({}))
			_check(moving.prone and absf(moving.stride) > 0.02, "Actual movement drives the prone stride")
			_check((moving.arm * moving.hand).is_equal_approx(moving.palm)
				and (moving.far_arm * (moving.hand * Vector2(-1, 1))).is_equal_approx(moving.far_palm),
				"Both textured arms reach their crawl contact points")
			var distance := rig._crawl_distance
			for tick in range(10):
				rig.advance_ground(1.0 / 60.0, true, 0.0)
			_check(rig._crawl_distance == distance and rig._ground_options({}).battle_pose == 2,
				"Blocked movement keeps the stride phase and settles into prone idle")
			var charging := rig._ground_options({"charging": true})
			_check(charging.rise == 0.0 and rig.pose(Vector2.ZERO, direction, 45.0, 1.0, charging).prone,
				"Charging stays low")
			rig.play_fire(45.0)
			rig.advance_ground(0.045, true, 0.0)
			_check(rig._ground_options({}).rise > 0.0, "A shot gives a short torso lift")
			rig.advance_ground(0.4, true, 0.0)


func _check_ground_sink() -> void:
	var duel := MatchRules.new(1, Maps.DEFAULT_MAP)
	var rig := BattleRig.new(Catalog.starter(), Color.WHITE)
	for seat in 2:
		var feet: Vector2 = duel.feet[seat]
		var contact := duel.ground_contact(seat)
		var hitbox := duel.fighter(seat)
		var options := rig._ground_options({"ground_contact": contact})
		var pose := rig.pose(feet, duel.facing[seat], 45.0, 1.0, options)
		var world: Transform2D = pose.world
		_check(world.origin.distance_to(contact * Vector2(0.0, 2.0)) <= 0.01,
			"Grounded sprite P%d sinks 2 units along the terrain normal" % (seat + 1))
		_check(pose.contact == contact and pose.drawn_feet == contact.origin,
			"The shadow retains the unshifted ground contact")
		_check(duel.ground_contact(seat) == contact and duel.fighter(seat) == hitbox
			and duel.feet[seat] == feet, "Visual sink leaves the rules' ground contact, hitbox and feet unchanged")
	var feet: Vector2 = duel.feet[0]
	var options := rig._ground_options({"ground_contact": duel.ground_contact(0)})
	rig.start_fall(feet - Vector2(0.0, 15.0), feet)
	var falling := rig.pose(feet, 1.0, 45.0, 1.0, options)
	_check(falling.world.origin == rig.visual_feet(feet), "A falling sprite does not sink")
	rig = BattleRig.new(Catalog.starter(), Color.WHITE)
	rig.start_fly(feet, feet + Vector2(30.0, 0.0))
	var flying := rig.pose(feet, 1.0, 45.0, 1.0, options)
	_check(flying.world.origin == rig.visual_feet(feet), "A flying sprite does not sink")


## MB-16: no breathing; the idle loop shakes the head once and blinks twice; a hit slides the lying
## body, shows pain and cries for CRY_TIME; model B frames only move, turn and scale evenly.
func _check_idle_and_hit():
	var idle := BattleRig.new(Catalog.starter(), Color.WHITE)
	var blinks := 0
	var turned := 0
	var was_blinking := false
	for step in range(int(BattleRig.IDLE_PERIOD * 100.0)):
		idle.time = step * 0.01 - idle.phase
		var blinking := idle.is_blinking(Color.WHITE)
		if blinking and not was_blinking:
			blinks += 1
		was_blinking = blinking
		if absf(idle.idle_head_turn()) > 0.01:
			turned += 1
	_check(blinks == 2, "The idle loop blinks twice (%d)" % blinks)
	_check(turned > 20 and turned * 0.01 < BattleRig.IDLE_SHAKE_TIME,
		"The idle loop shakes the head once, within %.2f s" % BattleRig.IDLE_SHAKE_TIME)
	for gear: Dictionary in [
		{"outfit": "outfit_male_pilot", "weapon": "weapon_cannon"},
		{"outfit": "outfit_female_courier", "weapon": "weapon_fruit"},
	]:
		var rig := BattleRig.new(gear, Color.WHITE)
		rig.advance_ground(1.0 / 60.0, true, 0.0)
		_check(not rig._ground_options({}).has("prone_breath"), "Lying idle does not breathe")
		var strength := []
		for crit in [false, true]:
			var hurt := BattleRig.new(gear, Color.WHITE)
			hurt.play_hit(true, -1.0, 1.0, crit)
			hurt.advance_ground(0.03, true, 0.0)
			var hit := hurt.pose(Vector2.ZERO, 1.0, 45.0, 1.0, hurt._ground_options({}))
			_check(hit.prone and hit.root.origin.x < -3.0 and hit.root.get_scale() == Vector2.ONE
				and hit.expression == "hurt", "A heavy hit slides the lying body back without squashing it")
			_check(hurt.is_crying() and absf(hurt.idle_head_turn()) == 0.0, "A hit cries instead of the idle shake")
			hurt.advance_ground(BattleRig.CRY_TIME, true, 0.0)
			_check(not hurt.is_crying(), "Crying ends after %.1f s" % BattleRig.CRY_TIME)
			strength.append(hit.hit)
		_check(strength[1] > strength[0], "A critical hit lands harder than a heavy one")
	var front := Rig.new(Catalog.starter(), Color.WHITE)
	front.start_fly(Vector2(0, 300), Vector2(200, 300))
	front.advance(0.05)
	var lifted := front.pose(Vector2(0, 300))
	_check(lifted.root.get_scale() != Vector2.ONE
		and Rig.front_actor(lifted.world, lifted.root).get_scale().is_equal_approx(lifted.world.get_scale()),
		"The front figure takes the root's turn and shift but not its squash")


## Model B body and head frames keep their aspect in every battle state (MB-16): the probe's carried
## transform is the plain one times a rotation and translation only.
func _check_b_frame_aspect() -> void:
	var canvas := Node2D.new()
	root.add_child(canvas)
	var states := [
		["idle", func(_r) -> void: pass, {}],
		["low health", func(_r) -> void: pass, {"low_health": true}],
		["crawl", func(r) -> void: r._walk = 1.0, {}],
		["heavy hit", func(r) -> void: r.play_hit(true, -1.0, 1.0), {}],
		["critical hit", func(r) -> void: r.play_hit(true, -1.0, 1.0, true), {}],
		["holding", func(r) -> void: r.advance_weapon(1.0, true), {"charging": true, "charge": 0.5}],
	]
	for state: Array in states:
		var rig := BattleRig.new(Catalog.starter(), Color.WHITE)
		state[1].call(rig)
		var worst := 0.0
		for step in range(40):
			var probe := {}
			rig.fit_probe = probe
			var options: Dictionary = state[2]
			canvas.draw.connect(func() -> void: rig.draw(canvas, Vector2(300, 300), 1.0, 45.0, 1.0, options),
				CONNECT_ONE_SHOT)
			canvas.queue_redraw()
			await process_frame
			var local: Transform2D = probe.local
			var carried: Transform2D = probe.carry_local
			var ratio := Vector2(carried.x.length() / local.x.length(), carried.y.length() / local.y.length())
			worst = maxf(worst, maxf(absf(ratio.x - 1.0), absf(ratio.y - 1.0)))
			rig.advance_ground(0.01, true, 0.0)
		_check(worst < 0.0001, "The model B frame keeps its aspect while %s (off by %.4f)" % [state[0], worst])
	canvas.queue_free()


func _check_weapon_transfer() -> void:
	var rig := BattleRig.new(Catalog.starter())
	var draw: float = rig._timing(rig._weapon_id()).x
	rig.advance_weapon(draw * 0.5, true)
	_check(is_equal_approx(rig._weapon_travel(true, false, false), 0.5),
		"A carried weapon moves through the shoulder on its way to the hand")
	rig.advance_weapon(draw * 0.5, false)
	_check(rig._weapon_travel(true, false, false) == 0.0, "Cancelling charge returns the weapon to its mount")
	rig.play_fire(45.0)
	rig.advance_ground(0.4, true, 0.0)
	_check(rig._weapon_travel(true, false, true) == 1.0, "The weapon stays in hand between extra shots")
	rig.play_fire(45.0)
	var timing: Vector3 = rig._timing(rig._weapon_id())
	rig.advance_ground(timing.y + timing.z * 0.5, true, 0.0)
	_check(is_equal_approx(rig._weapon_travel(true, true, false), 0.5), "The final shot returns the weapon through the shoulder")


## MB-18 P2, MB-19: every held gun (barrel, staff) is drawn by the hand layer and carries a launch point;
## it keeps its pose at every angle, and the rules launch from that point. Weapons that are not held keep
## the rules' fixed launch point.
func _check_held_arm() -> void:
	for item: Dictionary in Catalog.options("weapon"):
		var rig := BattleRig.new({"outfit": "outfit_male_pilot", "weapon": item.item_id}, Color.WHITE)
		var id := rig._weapon_id()
		var held: bool = BattleRig.WeaponArt.item(id).get("style", "barrel") in ["barrel", "staff"]
		var hold: Dictionary = item.get("hold", {})
		if held:
			_check(hold.has("hand") and hold.get("launch_point", []).size() == 2,
				"%s is a held gun with a hand layer and a launch point" % item.item_id)
		_check(not hold.has("pose") and not hold.has("muzzle_from_grip") and not hold.has("launch"),
			"%s carries no data of the old fist-turning hold" % item.item_id)
	var canvas := Node2D.new()
	root.add_child(canvas)
	for weapon: String in ["weapon_cannon", "weapon_grenade", "weapon_lightning", "weapon_brick",
			"weapon_minotaur", "weapon_boomerang"]:
		for facing: float in [1.0, -1.0]:
			for angle: float in [0.0, 15.0, 45.0, 65.0, 78.0, 90.0]:
				var rig := BattleRig.new({"outfit": "outfit_male_pilot", "weapon": weapon}, Color.WHITE)
				for step in range(30):
					rig.advance_weapon(0.02, true)
				var probe := {}
				rig.fit_probe = probe
				var feet := Vector2(300, 300)
				canvas.draw.connect(func() -> void: rig.draw(canvas, feet, facing, angle, 1.0,
					{"charging": true, "hide_shadow": true}), CONNECT_ONE_SHOT)
				canvas.queue_redraw()
				await process_frame
				var label := "%s facing %d at %d°" % [weapon, int(facing), int(angle)]
				var fixed: Dictionary = rig.fixed_pose()
				var hand := HandLayer.weapon(Catalog.weapon({"weapon": weapon}))
				if not hand.is_empty():
					# MB-19: 0.6 s into the charge the throw has wound up (N1), the gun aims.
					var ready := "nem_lay_da_2_nhom" if hand.action == "throw" else "ban_ngam"
					_check(probe.get("hand_layer", false) and probe.get("hand_frame", "") == ready,
						"%s draws the hand layer at %s (%s)" % [label, ready, probe.get("hand_frame")])
					var duel := MatchRules.new(1)
					duel.weapons[0] = Economy.weapon_config(rig.loadout)
					var launch: Vector2 = HandLayer.throw_release(0) if hand.action == "throw" else fixed.launch_point
					_check(fixed.get("launch_point") == launch, "%s avatar launches from %s" % [label, launch])
					_check(duel.muzzle_offset(0).distance_to(launch + Vector2(0.0, 2.0)) < 0.001,
						"%s launches from the hand layer's point %s" % [label, launch])
					continue
	canvas.queue_free()
	_check_hand_strips()
	_check_kneeling_throw()
	_check_minotaur_pow()
	await _check_boomerang()


## MB-19 strips and release timing N1: the throw draws, aims, then winds up while the power charges, and
## the release frame (round out at once) comes first after the trigger; the return ends on the chin rest.
func _check_hand_strips() -> void:
	var cases := [
		["throw", "draw", 0.05, "nem_rut"], ["throw", "draw", 0.20, "nem_ngam"],
		["throw", "draw", 0.24, "nem_lay_da_1"], ["throw", "draw", 2.0, "nem_lay_da_2"],
		["throw", "fire", 0.0, "nem_nha"], ["throw", "fire", 0.10, "nem_theo_da"],
		["throw", "fire", 0.20, "nem_rut"], ["throw", "fire", 0.30, "chong_cam"],
		["shot", "draw", 0.05, "ban_rut"], ["shot", "draw", 2.0, "ban_ngam"],
		["shot", "fire", 0.0, "ban_giat"], ["shot", "fire", 0.06, "ban_giu"],
		["shot", "fire", 0.12, "ban_rut"], ["shot", "fire", 0.20, "chong_cam"],
	]
	for case: Array in cases:
		var hold: float = BattleRig.MOTION["cannon" if case[0] == "throw" else "lightning"].y
		var entry := HandLayer.frame(case[0], case[1], case[2], hold, false, 3)
		_check(entry.get("id", "") == case[3], "%s %s at %.2f s shows %s (got %s)" % [case[0], case[1],
			case[2], case[3], entry.get("id")])
	_check(HandLayer.frame("throw", "fire", 0.0, 0.13).weapon_travel < 0.0,
		"The thrown item leaves the hand on the release frame")
	_check(HandLayer.frame("throw", "fire", 0.5, 0.13, true).id == "nem_theo_da",
		"A pending volley keeps the follow-through")


func _check_kneeling_throw() -> void:
	var cases := [
		["draw", 0.05, "nem_rut", "nam"],
		["draw", 0.20, "nem_ngam_nua", "nua"],
		["draw", 0.24, "nem_lay_da_1_nhom", "quy"],
		["draw", 0.26, "nem_lay_da_2_nhom", "quy"],
		["draw", 0.64, "nem_lay_da_2_nhom", "quy"],
		["fire", 0.00, "nem_nha_nhom", "quy"],
		["fire", 0.06, "nem_nha_nhom", "quy"],
		["fire", 0.10, "nem_theo_da_nhom", "quy"],
		["fire", 0.16, "nem_ngam_nua", "nua"],
		["fire", 0.21, "nem_rut", "nam"],
		["fire", 0.32, "chong_cam", "nam"],
	]
	for row: Array in cases:
		var frame := HandLayer.frame("throw", row[0], row[1], 0.13, false, 0)
		_check(frame.id == row[2] and frame.pose == row[3],
			"Pilot's %s at %.2f s shows %s in pose %s" % row)
	var release := HandLayer.frame("throw", "fire", 0.0, 0.13, false, 0)
	_check(release.weapon_travel < 0.0 and release.effect == "swing-1",
		"Pilot releases immediately at the first kneeling frame")
	var returning := HandLayer.frame("throw", "fire", 0.16, 0.13, false, 0)
	_check(returning.weapon_travel < 0.0, "Pilot keeps the hand empty on the first return frame")
	var gun := HandLayer.frame("shot", "draw", 0.6, 0.13, false, 0)
	_check(gun.id == "ban_ngam" and not gun.has("pose"), "Pilot's gun keeps the prone strip")
	_check(HandLayer.throw_release() == Vector2(15.0, -24.25), "The default throw release is the Pilot's")
	for row: Array in [["outfit_male_pilot", [15.0, -22.25]], ["outfit_male_wind_ninja", [21.4, -6.6]]]:
		var loadout := {"outfit": row[0], "weapon": "weapon_brick"}
		_check(Economy.weapon_config(loadout).launch_point == row[1], "%s Fair Lu Gạch release" % row[0])
		_check(Economy.weapon_combat({"items": []}, loadout).launch_point == row[1],
			"%s progression Lu Gạch release" % row[0])


## Búa Minotaur Pow (2026-12-11): the hammer reaches the fist at the end of the draw, then the held art is
## the upright bull head (dau_bo_cam.png, not the flying dau_bo.png), with a charge glow colour.
func _check_minotaur_pow() -> void:
	var hand := HandLayer.weapon(Catalog.weapon({"weapon": "weapon_minotaur"}))
	_check(is_equal_approx(HandLayer.reach("throw"), 0.23), "The throw reaches the fist at 0.23 s")
	_check(hand.get("pow_morph", false) and hand.has("pow_glow"), "Minotaur morphs and glows on a Pow")
	var art := HandLayer.held_art("minotaur", hand, true)
	var texture: Texture2D = art.texture
	_check(texture.resource_path.ends_with("minotaur/dau_bo_cam.png"),
		"Minotaur Pow holds the bull head drawn for the hand (%s)" % texture.resource_path)
	var length: float = maxf(texture.get_width(), texture.get_height()) * art.scale
	_check(absf(length - 24.0) < 0.1, "The held bull head is 24 battle units long (%.2f)" % length)
	var entry := HandLayer.frame("throw", "draw", 0.6, 0.13)
	var center := HandLayer.held_center(art, hand, entry, 1.0)
	_check(center.distance_to(HandLayer._point(entry.grip)) < length,
		"The Pow glow is centred on the bull head near the fist (%s)" % center)
	# The purple slash replaces the white swing on the Pow release and fades out over 0.12 s.
	var slash: Dictionary = hand.get("pow_slash", {})
	_check(String(slash.get("texture", "")).ends_with("minotaur/vet_chem.png")
		and is_equal_approx(float(slash.get("fade", 0.0)), 0.12),
		"Minotaur Pow release draws vet_chem.png for 0.12 s (%s)" % slash)
	if not slash.is_empty():
		var chord: float = HandLayer._texture_at(slash.texture).get_width() * float(slash.scale)
		_check(absf(chord - 32.1) < 0.5, "The purple slash spans the swing arc (%.1f units wide)" % chord)
		var at := HandLayer._point(slash.at)
		var swing: Array = HandLayer.DATA.data.effects["swing-1"]
		var swing_rect := Rect2(HandLayer.throw_release(3) + Vector2(swing[0], swing[1]), Vector2(swing[2], swing[3]))
		_check(swing_rect.has_point(at), "The purple slash is centred in the white swing it replaces (%s)" % at)


## Boomerang (2026-12-11): held at 60° on the throw strip; the Pow star is held 20° back and its lobes fly in over
## 0.25 s once the Boomerang reaches the fist. Flight, trail and blast draw for both forms.
func _check_boomerang() -> void:
	var hand := HandLayer.weapon(Catalog.weapon({"weapon": "weapon_boomerang"}))
	_check(hand.get("action", "") == "throw" and is_equal_approx(float(hand.get("angle", 0.0)), 60.0)
		and hand.get("pow_morph", false) and is_equal_approx(float(hand.get("pow_assemble", 0.0)), 0.25),
		"Boomerang throws at 60° and assembles its Pow over 0.25 s (%s)" % hand)
	var art := HandLayer.held_art("boomerang", hand, true)
	var texture: Texture2D = art.texture
	_check(texture.resource_path.ends_with("boomerang/boomerang_pow.png") and is_equal_approx(float(art.turn), -20.0),
		"Boomerang Pow holds the star turned -20° (%s, %s)" % [texture.resource_path, art.turn])
	var length: float = maxf(texture.get_width(), texture.get_height()) * art.scale
	_check(absf(length - 20.86) < 0.1, "The held Pow star is 20.86 battle units long (%.2f)" % length)
	_check(is_equal_approx(float(HandLayer.held_art("boomerang", hand, false).get("turn", 0.0)), 0.0),
		"The normal Boomerang keeps the hand angle")
	var combat: Dictionary = Catalog.weapon({"weapon": "weapon_boomerang"}).combat
	_check(not combat.has("pow_crater") and float(combat.crater) == 24.0, "Boomerang Pow digs the plain 24 crater")
	var canvas := Node2D.new()
	root.add_child(canvas)
	var drawn := []
	canvas.draw.connect(func() -> void:
		for pow_shot: bool in [false, true]:
			WeaponArt.shot(canvas, "boomerang", Vector2(100, 100), Vector2(120, -80), 0, 1.0, pow_shot, false, true,
				0.7, false)
			WeaponArt.trail_point(canvas, "boomerang", Vector2(90, 110), Vector2(100, 100), 0.5, 4, 9, 0, pow_shot,
				false, 0.3, false)
			for progress: float in [0.0, 0.3, 0.6, 0.99]:
				WeaponArt.blast(canvas, "boomerang", Vector2(200, 200), progress, 24.0, true, 0.2, false, pow_shot)
		drawn.append(true), CONNECT_ONE_SHOT)
	canvas.queue_redraw()
	await process_frame
	_check(drawn.size() == 1, "Boomerang flight, trail and blast draw in both forms")
	canvas.queue_free()


func _area(pieces: Array) -> float:
	var total := 0.0
	for piece: Dictionary in pieces:
		var points: PackedVector2Array = piece.points
		for index in range(points.size()):
			total += points[index].cross(points[(index + 1) % points.size()]) * 0.5
	return absf(total)


## Every piece of art follows its slot's attach rule: an anchor pixel that lands on a named
## skeleton anchor, a scale close to the rest of its slot, and the extra points its slot needs.
func _check_attach_rules() -> void:
	var art: Dictionary = Catalog.DATA.data.art
	var scales := {}
	for part: String in art:
		var definition: Dictionary = art[part]
		var rule := Catalog.attach_rule(part)
		_check(not rule.is_empty(), "%s matches an attach rule" % part)
		_check(definition.has("anchor") and definition.has("scale") and not definition.has("bounds"),
			"%s declares anchor and scale instead of absolute bounds" % part)
		if rule.is_empty() or not definition.has("anchor"):
			continue
		var anchor := Catalog.local_points(part, "anchor")[0]
		_check(anchor.distance_to(Catalog.skeleton_anchor(rule.anchor)) < 0.01,
			"%s anchor lands on skeleton %s" % [part, rule.anchor])
		var prefix := part.get_slice("_", 0)
		if prefix in ["base", "face"]:
			continue
		var item := Catalog.item(part)
		if prefix == "weapon" and item.has("combat"):
			var size := Catalog.bounds(part).size
			_check(is_equal_approx(maxf(size.x, size.y), float(item.carry_size)),
				"%s respects its approved carry size" % part)
			_check(definition.has("grip"), "%s declares where the hand holds it" % part)
			continue
		# The Chieftain and NY icons are Model B front sprites at the head layer density (layers.json
		# scale 2, SD-11 MB-20), unlike the shared legacy hat atlas.
		if not definition.sheet in ["hat_chieftain", "hat_ny"]:
			if not scales.has(prefix):
				scales[prefix] = []
			scales[prefix].append(float(definition.scale))
		if prefix == "weapon":
			_check(definition.has("grip"), "%s declares where the hand holds it" % part)
		if prefix == "hat":
			_check(definition.has("hair_cover"), "%s declares where it cuts the hair" % part)
	for prefix: String in scales:
		var values: Array = scales[prefix]
		values.sort()
		var middle: float = values[values.size() / 2]
		# Generated art varies a little; new art should use the slot's standard scale in the design doc.
		_check(values[0] > middle * 0.8 and values[-1] < middle * 1.2,
			"%s art is drawn at one scale (%.4f–%.4f)" % [prefix, values[0], values[-1]])


func _check_round_glasses_fit() -> void:
	# Centres measured on base.png and glasses.png independently of their attach points.
	var eye_pixels: Array[Vector2] = [Vector2(667, 400), Vector2(767, 394)]
	var lens_pixels: Array[Vector2] = [Vector2(212, 357), Vector2(348, 341)]
	var head := Catalog.DATA.data.art.base_head as Dictionary
	var glasses := Catalog.DATA.data.art.glasses_round as Dictionary
	var head_bounds := Catalog.bounds("base_head")
	var glasses_bounds := Catalog.bounds("glasses_round")
	var head_origin := Vector2(head.region[0], head.region[1])
	var glasses_origin := Vector2(glasses.region[0], glasses.region[1])
	# Allow for the stylised lens shape and perspective of the current sprite.
	for index in range(eye_pixels.size()):
		var eye := head_bounds.position + (eye_pixels[index] - head_origin) * float(head.scale)
		var lens := glasses_bounds.position + (lens_pixels[index] - glasses_origin) * float(glasses.scale)
		_check(lens.distance_to(eye) <= 4.5, "Round Glasses lens %d stays over its eye" % index)


## A Set drawn only on the model B sheets (Nhẫn Giả Gió) has no authored atlas art: playable looks
## are always the male frame, so the legacy rig never draws it.
func _b_only(option: Dictionary) -> bool:
	return option.slot_type == "outfit" and StyleArt.BODY_SHEETS.has(ProfileArt.SETS.get(option.item_id, -1))


func _check_layers() -> void:
	var parts := ["base_body", "base_head"]
	for slot in Catalog.SLOTS:
		for option: Dictionary in Catalog.options(slot):
			if not _b_only(option) and not option.get("avatar_only", false):
				parts.append(option.appearance_id)
	for part: String in parts:
		var layers := Catalog.layers(part)
		var full := Catalog.bounds(part).get_area()
		var total := 0.0
		for key: String in layers:
			total += _area(layers[key])
		_check(not layers.get("main", []).is_empty(), "%s keeps a main layer" % part)
		# Cuts only split the image: no hole is dropped and nothing is drawn twice.
		_check(absf(total - full) < full * 0.01, "%s layers cover its image once (%.1f of %.1f)" % [part, total, full])
		if layers.has("arm"):
			_check(Catalog.color(part, "joint_color").a > 0.0, "%s declares a joint colour" % part)
	for slot in ["hat"]:
		for option: Dictionary in Catalog.options(slot):
			if option.get("avatar_only", false):
				continue
			_check(not Catalog.local_points(option.appearance_id, "hair_cover").is_empty(),
				"%s declares where it cuts the hair" % option.appearance_id)
	_check(Catalog.layers("hair_ponytail").has("back"), "The ponytail hangs behind the head")
	_check(Catalog.layers("base_body").has("arm"), "The weapon arm is cut from the body")
	for option: Dictionary in Catalog.options("outfit"):
		if _b_only(option):
			continue
		var part: String = option.appearance_id
		var layers := Catalog.layers(part)
		_check(not layers.head.is_empty() and not layers.arm.is_empty(), "%s has a moving head and arm" % part)
		var rig := Rig.new({"outfit": option.item_id})
		var idle := rig.pose(Vector2.ZERO, -1.0)
		var shot := rig.pose(Vector2.ZERO, -1.0, 60.0, 1.0, {"aiming": true, "charging": true})
		var neck := Catalog.anchor(part, "neck")
		_check(idle.arm == idle.body and shot.arm != shot.body and (shot.head * neck).is_equal_approx(shot.body * neck),
			"%s rests both arms and keeps the neck joined when aiming" % part)
	_check(Catalog.layers("outfit_female_scout").has("back"), "The scout ponytail can move on its own")


func _check_hair_under_hats() -> void:
	for hair: Dictionary in Catalog.options("hair"):
		if hair.get("avatar_only", false):
			continue
		var polygons: Array[PackedVector2Array] = []
		for piece: Dictionary in Catalog.layers(hair.appearance_id).main:
			polygons.append(piece.points)
		for hat: Dictionary in Catalog.options("hat"):
			if hat.get("avatar_only", false):
				continue
			var cut := Catalog.subtract(polygons, Catalog.local_points(hat.appearance_id, "hair_cover"))
			var kept := 0.0
			for polygon in cut:
				kept += absf(_area([{"points": polygon}]))
				_check(not Geometry2D.triangulate_polygon(polygon).is_empty(),
					"%s under %s triangulates" % [hair.appearance_id, hat.appearance_id])
			_check(kept > 0.0, "%s still shows under %s" % [hair.appearance_id, hat.appearance_id])


func _check_weapon_poses() -> void:
	var rig := Rig.new({"weapon": "weapon_lightning", "shirt": "shirt_commander"})
	var idle := rig.pose(Vector2.ZERO)
	var aiming := rig.pose(Vector2.ZERO, -1.0, 60.0, 1.0, {"aiming": true})
	_check(idle.weapon_art.is_empty() and idle.arm == idle.body
		and aiming.weapon_art.is_empty() and aiming.arm == aiming.body,
		"Preview and angle adjustment leave the arm at rest with the sleeve")
	var charging := rig.pose(Vector2.ZERO, -1.0, 60.0, 1.0, {"charging": true})
	_check(charging.weapon_art == "weapon_lightning" and charging.arm != charging.body,
		"The equipped weapon is raised from the start of the charge")
	_check(rig.pose(Vector2.ZERO).weapon_art.is_empty(), "Cancelling the charge puts the weapon away")
	rig.play_fire(60.0)
	var firing := rig.pose(Vector2.ZERO)
	_check(firing.weapon_art == "weapon_lightning" and is_equal_approx(firing.weapon.get_rotation(), -deg_to_rad(60.0)),
		"The firing pose keeps the angle of the shot")
	for blocked in [{"frozen": true}, {"finished": true}]:
		_check(rig.pose(Vector2.ZERO, 1.0, 60.0, 1.0, blocked).weapon_art.is_empty(),
			"Frozen fighters and fighters on the results screen put their weapons away")
	rig.advance(Rig.FIRE_KICK + Rig.FIRE_RETURN)
	var recovery := rig.pose(Vector2.ZERO)
	_check(recovery.weapon_art.is_empty() and recovery.arm == recovery.body, "The arm returns to rest after recoil")
	rig.loadout.erase("weapon")
	_check(rig.visible_art("weapon").is_empty() and rig.pose(Vector2.ZERO).weapon_art.is_empty(),
		"An empty weapon slot has no preview art")
	rig.play_fire()
	_check(rig.pose(Vector2.ZERO).weapon_art == "weapon_lightning", "An empty slot still uses the default weapon, Sấm Sét")
	rig.advance(0.01, false)
	var down := rig.pose(Vector2.ZERO)
	_check(down.weapon_art.is_empty() and down.arm == down.body, "A KO ends the weapon pose")


func _check_poses() -> void:
	var canvas := Node2D.new()
	root.add_child(canvas)
	var loadouts := [Catalog.starter(), Catalog.starter(1), {"hair": "hair_ponytail", "hat": "hat_aviator"}, {}]
	var poses := [
		[{}, "", true], [{"aiming": true, "charging": true, "charge": 1.0}, "", true],
		[{}, "fire", true], [{}, "hit", true],
		[{}, "heavy", true], [{"frozen": true}, "", true], [{"low_health": true}, "item", true],
		[{"winner": true}, "", true], [{}, "fly", true], [{}, "", false],
	]
	for loadout: Dictionary in loadouts:
		for pose: Array in poses:
			var rig := Rig.new(loadout, Color.WHITE)
			match pose[1]:
				"fire": rig.play_fire()
				"hit": rig.play_hit(false, 1.0, -1.0)
				"heavy": rig.play_hit(true, -1.0, 1.0)
				"item": rig.play_item(Color.GOLD)
				"fly": rig.start_fly(Vector2(100, 300), Vector2(400, 300))
			for step in range(2 if pose[1] == "fire" else 12):
				rig.advance(0.03, pose[2], step % 2 == 0)
			canvas.draw.connect(func() -> void: rig.draw(canvas, Vector2(200, 300), -1.0, 60.0, 1.0, pose[0]),
				CONNECT_ONE_SHOT)
			canvas.queue_redraw()
			await process_frame
			_check(rig.alive == pose[2], "Rig tracks life for pose %s" % str(pose))
	# Head-bound parts follow the head bone; the hat follows its own bone pivoting on the brow.
	var mover := Rig.new(Catalog.starter().merged({"glasses": "glasses_round"}))
	mover.advance(0.3)
	mover.play_hit(true, 1.0, 1.0)
	mover.play_shake()
	mover.advance(0.05)
	var pose: Dictionary = mover.pose(Vector2(200, 300), -1.0, 70.0, 2.0, {"aiming": true})
	var head: Transform2D = pose.head
	var hat: Transform2D = pose.hat
	var brow := Catalog.skeleton_anchor("brow")
	_check(head.get_rotation() != 0.0, "Aim and shake turn the head")
	_check((hat * brow).distance_to(head * brow) <= 3.6, "The hat stays seated on the brow while it bounces")
	_check(absf(hat.get_rotation() - head.get_rotation()) <= Rig.HAT_TILT_LIMIT + 0.001, "The hat tilts within its limit")
	var eyes := Catalog.skeleton_anchor("eyes")
	var glasses := Catalog.local_points(Catalog.visible_art(mover.loadout, "glasses"), "anchor")[0]
	_check((head * glasses).distance_to(head * eyes) < 0.01, "Glasses sit on the eye line wherever the head turns")
	var dressed := Rig.new(Catalog.starter())
	dressed.hidden = PackedStringArray(["hat", "glasses", "weapon"])
	_check(dressed.visible_art("hat").is_empty() and dressed.visible_art("glasses").is_empty(),
		"Hidden hat and glasses are not drawn")
	_check(not dressed.visible_art("weapon").is_empty(), "Only decoration slots can be hidden")
	_check(Catalog.stats(dressed.loadout) == Catalog.stats(Catalog.starter()), "Hiding gear keeps its stats")
	_check_weapon_poses()
	var flyer := Rig.new(Catalog.starter())
	flyer.start_fly(Vector2(100, 300), Vector2(400, 300))
	flyer.advance(0.3)
	_check(flyer.visual_feet(Vector2(400, 300)).y < 300.0, "Flight lifts the fighter off the floor")
	for step in range(100):
		flyer.advance(0.02)
	_check(not flyer.is_flying() and flyer.visual_feet(Vector2(400, 300)) == Vector2(400, 300),
		"Flight lands on the rules' feet")
	canvas.queue_free()
