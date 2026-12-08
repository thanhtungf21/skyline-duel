extends SceneTree

## Lực chiến theo DDTank41 `GamePlayer.UpdateFightPower()`. Run with:
## godot --headless --path . --script res://tests/combat_power.gd

const Economy = preload("res://equipment/economy.gd")

var failed := false


func _initialize() -> void:
	_check(Economy.fight_power(400, 220.0, 0.0, 510) == 633, "Standard tube +0 at level 1 gives 633")
	_check(Economy.fight_power(650, 706.0, 0.0, 500) == 6281, "Cannon +12 gives 6281")
	_check(Economy.fight_power(0, 100.0, 100.0, 0) == 45, "Armor counts 3.5 times its cube")
	_check(Economy.fight_power(-5000, 220.0, 0.0, 0) == 0, "Power never goes negative")

	var fresh := {"items": [], "xp": 0}
	var base := Economy.combat_power(fresh, {"weapon": "weapon_standard"})
	_check(base == 633, "Fresh profile with the standard tube matches the formula (got %d)" % base)
	var forged := {"items": [{"item_id": "weapon_standard", "enhance_level": 12, "enhance_xp": 1035}], "xp": 0}
	var strong := Economy.combat_power(forged, {"weapon": "weapon_standard"})
	_check(strong == 5824, "Standard tube +12 raises the number to 5824 (got %d)" % strong)
	_check(Economy.profile_summary(forged, {"weapon": "weapon_standard"}).power == strong,
		"The bag summary shows the same power")
	if not failed:
		print("PASS: fight power formula, profile power, bag summary")
	quit(int(failed))


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
