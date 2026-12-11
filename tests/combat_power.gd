extends SceneTree

## Lực chiến theo DDTank41 `GamePlayer.UpdateFightPower()`. Run with:
## godot --headless --path . --script res://tests/combat_power.gd

const Economy = preload("res://equipment/economy.gd")
const MatchRules = preload("res://battle/match_rules.gd")

var failed := false


func _initialize() -> void:
	_check(Economy.fight_power(400, 220.0, 0.0, 510) == 633, "A 400-point weapon at +0 and level 1 gives 633")
	_check(Economy.fight_power(650, 706.0, 0.0, 500) == 6281, "Cannon +12 gives 6281")
	_check(Economy.fight_power(0, 100.0, 100.0, 0) == 45, "Armor counts 3.5 times its cube")
	_check(Economy.fight_power(-5000, 220.0, 0.0, 0) == 0, "Power never goes negative")

	var fresh := {"items": [], "xp": 0}
	var base := Economy.combat_power(fresh, {"weapon": "weapon_lightning"})
	_check(base == 629, "Fresh profile with Sấm Sét (418 points) matches the formula (got %d)" % base)
	var forged := {"items": [{"item_id": "weapon_lightning", "enhance_level": 12, "enhance_xp": 1035}], "xp": 0}
	var strong := Economy.combat_power(forged, {"weapon": "weapon_lightning"})
	_check(strong == 5901, "Sấm Sét +12 raises the number to 5901 (got %d)" % strong)
	_check(Economy.profile_summary(forged, {"weapon": "weapon_lightning"}).power == strong,
		"The bag summary shows the same power")
	# SD-16: every hat and shirt gives Hộ giáp 60 and each wearable +5 to the four stats.
	const Catalog = preload("res://equipment/catalog.gd")
	var dressed := {"weapon": "weapon_lightning", "hat": "hat_aviator", "shirt": "shirt_commander", "hair": "hair_swept"}
	var gear := Catalog.stats(dressed)
	_check(gear.guard == 120 and gear.attack == 15 and gear.luck == 15 and gear.max_hp == 0,
		"Hat and shirt add 60 Hộ giáp each; three wearables add +5 to each stat")
	var summary := Economy.profile_summary(fresh, dressed)
	var expected := Economy.fight_power(418 + 60, 220.0, 120.0, summary.combat.max_hp)
	_check(summary.power == expected and summary.power > base,
		"Hộ giáp raises Lực chiến (got %d, want %d)" % [summary.power, expected])
	var defence := int(summary.stats.defence)
	_check(summary.combat.guard == 120.0 and summary.combat.defence == float(defence)
		and is_equal_approx(summary.combat.armor, MatchRules.damage_reduction(120.0, defence)),
		"Hộ giáp and Thủ both reach the match as 4.1 armour layers")
	var g := 0.95 * 120.0 / 620.0
	_check(is_equal_approx(MatchRules.damage_reduction(120.0, 0.0), g)
		and is_equal_approx(MatchRules.damage_reduction(120.0, 100.0), g + MatchRules.armor_layer(100.0, 600.0) * (1.0 - g))
		and MatchRules.damage_reduction(0.0, 0.0) == 0.0,
		"Hộ giáp and Thủ stack as two layers; empty armour removes nothing")
	if not failed:
		print("PASS: fight power formula, profile power, bag summary, Hộ giáp")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
