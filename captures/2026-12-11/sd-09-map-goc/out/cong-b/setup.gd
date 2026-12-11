extends RefCounted

const Base = preload("res://battle/match_rules.gd")
const Rules = preload("preview_rules.gd")
const Catalog = preload("res://equipment/catalog.gd")
const OUTFITS := ["outfit_male_pilot", "outfit_female_courier"]
const WEAPONS := ["weapon_cannon", "weapon_fruit"]
const BRICK := "weapon_brick"


static func fresh(folder: String) -> Rules:
	var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("terrain.json")))
	var configs: Array[Dictionary] = [profile(WEAPONS[0]), profile(WEAPONS[1])]
	var rules := Rules.new(1, Rules.Maps.Id.ROOFTOP, false, true, 0, 0, configs)
	rules.terrain = []
	for layer in ["fore", "dead"]:
		for r: Array in source[layer]:
			var shape := Rect2(r[0], r[1], r[2], r[3])
			rules.terrain.append(shape)
			if layer == "dead":
				rules.indestructible[shape] = true
	rules.active = 0
	rules.wind = 0
	rules.facing[0] = 1.0
	rules.facing[1] = -1.0
	for seat in 2:
		var x := 200.0 if seat == 0 else 1240.0
		rules.feet[seat] = Vector2(x, rules._ground_below(x, 0.0))
	return rules


static func profile(id: String) -> Dictionary:
	var weapon := Catalog.item(id)
	var config: Dictionary = weapon.combat.duplicate(true)
	config.merge(weapon.get("hold", {}), true)
	config.crit = Base.crit_chance(Base.FAIR_LUCK, Base.FAIR_ATTACK)
	config.crit_mult = Base.crit_multiplier(Base.FAIR_LUCK)
	return config


static func prepare(rules: Rules, shot: Dictionary) -> void:
	rules.wind = shot.get("wind", 0.0)
	# Controlled starting positions for reproducible shots around the bridge/coupler.
	for key: String in shot.get("stage", {}):
		var seat := int(key)
		var spot: Array = shot.stage[key]
		rules.feet[seat] = Vector2(spot[0], rules._ground_below(spot[0], spot[1]))
	rules.facing[rules.active] = shot.get("facing", 1.0 if rules.active == 0 else -1.0)
	rules.weapons[rules.active] = profile(shot.get("weapon", WEAPONS[rules.active]))
