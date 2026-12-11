extends SceneTree

## Rương Thần Tài (SD-18 FC-1): table, ring draw, rising key cost, removal, receipts and saves. Run with:
## godot --headless --path . --script res://tests/fortune_chest.gd

const Chest = preload("res://equipment/fortune_chest.gd")
const LootBox = preload("res://equipment/loot_box.gd")
const Profile = preload("res://equipment/profile.gd")
const Shop = preload("res://equipment/shop.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Economy = preload("res://equipment/economy.gd")
const Catalog = preload("res://equipment/catalog.gd")

const CHEST := "chest_fortune"
const KEY := "key_fortune"

var failed := false


func _initialize() -> void:
	var lines := Chest.rewards(CHEST)
	var rare := 0
	for line: Dictionary in lines:
		var id: String = line.id
		rare += int(Chest.is_rare(line))
		_check(id in ["gold", "bound", "xp"] or not Stones.item(id).is_empty() or not Shop.offer(id).is_empty()
			or Catalog.item(id).get("special", false),
			"Reward %s is a known item" % id)
		_check(line.tier in ["common", "good", "rare"] and int(line.weight) > 0, "Reward %s has a tier and weight" % id)
	_check(lines.size() == 39 and rare == 15, "The table holds 39 lines, 15 rare (got %d, %d)" % [lines.size(), rare])
	# Chest-only special weapons (2026-12-11): Búa Minotaur and Boomerang, rare at weight 3 like the C4 stones.
	for weapon: String in ["weapon_minotaur", "weapon_boomerang"]:
		var found := lines.filter(func(line: Dictionary) -> bool: return line.id == weapon)
		_check(found.size() == 1 and Chest.is_rare(found[0]) and int(found[0].weight) == 3
			and Shop.offer(weapon).is_empty(), "%s is a rare chest line at weight 3 and not sold" % weapon)
		_check(Catalog.item(weapon).get("acquisition", "") == "chest"
			and Profile.item_record(Profile._starter_profile(), weapon).is_empty(),
			"A new guest does not start with the chest-only %s" % weapon)
	_check(Chest.key_of(CHEST) == KEY and Chest.max_spins(CHEST) == 8, "Eight spins with Chìa Thần Tài")

	# Shop: chest 100 Gold, key 40 Gold, both stacks in Đạo cụ; neither opens the loot box view.
	_check(Shop.list_price(CHEST) == 100 and Shop.list_price(KEY) == 40 and Shop.currency(KEY) == "gold"
		and Shop.is_stack(CHEST) and Shop.section_of(KEY) == "items", "The chest and key sell in Đạo cụ")
	_check(LootBox.is_box("box_lucky") and not LootBox.is_box(CHEST) and not LootBox.is_box(KEY),
		"Only the lucky box opens the loot box view")

	# Every ring has 18 distinct lines with at least two rare ones.
	var rng := RandomNumberGenerator.new()
	var ring_ok := true
	for seed in 300:
		rng.seed = seed
		var ring := Chest.draw_ring(CHEST, rng)
		var rares := 0
		var seen := {}
		for index in ring:
			seen[index] = true
			rares += int(Chest.is_rare(lines[index]))
		ring_ok = ring_ok and ring.size() == 18 and seen.size() == 18 and rares >= 2
	_check(ring_ok, "300 rings each hold 18 distinct lines and at least 2 rare")

	# Opening needs a chest, spends it and saves the ring.
	var profile := Profile._starter_profile()
	_check(Chest._open(profile, CHEST, "o0", 1) == ERR_CANT_ACQUIRE_RESOURCE, "No chest, no open")
	profile.stones[CHEST] = 2
	_check(Chest._open(profile, CHEST, "o1", 7) == OK and Stones.count(profile, CHEST) == 1
		and Chest.state(profile).ring.size() == 18 and profile.ledger.back().operation == "fortune_open",
		"Opening spends one chest and keeps the ring")
	_check(Chest._open(profile, CHEST, "o1", 7) == ERR_ALREADY_EXISTS, "Replaying the open receipt does nothing")
	_check(Chest._open(profile, CHEST, "o2", 8) == ERR_CANT_ACQUIRE_RESOURCE
		and not Chest.open_problem(profile, CHEST).is_empty(), "A second chest waits for the first")
	_check(is_equal_approx(_chance_sum(profile), 100.0), "Slot chances add up to 100%")

	# Spin k costs k keys, removes the slot and keeps the chances at 100%.
	_check(Chest._spin(profile, "s0", 0.5) == ERR_CANT_ACQUIRE_RESOURCE
		and Chest.spin_problem(profile).contains("cần 1"), "No key, no spin")
	profile.stones[KEY] = 36
	var keys_ok := true
	var removed_ok := true
	for spin in range(1, 9):
		var before := Stones.count(profile, KEY)
		var cost := Chest.next_cost(profile)
		keys_ok = keys_ok and cost == spin
		_check(Chest._spin(profile, "s%d" % spin, 0.37) == OK, "Spin %d works" % spin)
		keys_ok = keys_ok and Stones.count(profile, KEY) == before - spin
		var drop := Chest.spun(profile, "s%d" % spin)
		removed_ok = removed_ok and Chest.chance(profile, int(drop.slot)) == 0.0 \
			and int(drop.slot) not in Chest.remaining(profile) and Chest.remaining(profile).size() == 18 - spin
		if spin < 8:
			removed_ok = removed_ok and is_equal_approx(_chance_sum(profile), 100.0)
	_check(keys_ok and Stones.count(profile, KEY) == 0 and not profile.stones.has(KEY),
		"Spin k spends k keys, 36 in all, and the empty key stack leaves the profile")
	_check(removed_ok, "A won slot leaves the ring and the rest still add up to 100%")
	_check(Chest._spin(profile, "s9", 0.5) == ERR_CANT_ACQUIRE_RESOURCE
		and Chest.spin_problem(profile) == "Đã hết lượt quay", "No ninth spin")
	_check(Chest._spin(profile, "s3", 0.5) == ERR_ALREADY_EXISTS, "Replaying a spin receipt does nothing")
	_check(Chest._open(profile, CHEST, "o3", 9) == OK, "A finished chest makes room for the next one")

	# Rewards: experience, Xu khóa, a wearable, then the same wearable as Gold.
	profile = Profile._starter_profile()
	profile.stones[KEY] = 10
	var xp_before := int(profile.xp)
	_force(profile, _index_of(lines, "xp", 500))
	_check(Chest._spin(profile, "xp", 0.0) == OK and int(profile.xp) == xp_before + 500
		and profile.ledger.back().get("xp") == 500, "An experience slot adds to the character")
	var bound_before := Economy.balance(profile, "bound")
	_force(profile, _index_of(lines, "bound", 300))
	_check(Chest._spin(profile, "xu", 0.0) == OK and Economy.balance(profile, "bound") == bound_before + 300,
		"A Xu khóa slot reaches the wallet")
	_force(profile, _index_of(lines, "hat_aviator", 1))
	_check(Chest._spin(profile, "hat1", 0.0) == OK and Profile.owned_count(profile, "hat_aviator") == 1,
		"A wearable slot goes in the bag")
	var gold_before := Economy.balance(profile, "gold")
	_force(profile, _index_of(lines, "hat_aviator", 1))
	_check(Chest._spin(profile, "hat2", 0.0) == OK and int(Chest.spun(profile, "hat2").get("refund", 0)) == 150
		and Economy.balance(profile, "gold") == gold_before + 150 and Profile.owned_count(profile, "hat_aviator") == 1,
		"An owned wearable pays 150 Gold")
	_force(profile, _index_of(lines, "weapon_boomerang", 1))
	_check(Chest._spin(profile, "boom1", 0.0) == OK and Profile.owned_count(profile, "weapon_boomerang") == 1,
		"A chest weapon goes in the bag")
	gold_before = Economy.balance(profile, "gold")
	_force(profile, _index_of(lines, "weapon_boomerang", 1))
	_check(Chest._spin(profile, "boom2", 0.0) == OK and int(Chest.spun(profile, "boom2").get("refund", 0)) == 150
		and Economy.balance(profile, "gold") == gold_before + 150 and Profile.owned_count(profile, "weapon_boomerang") == 1,
		"An owned chest weapon pays 150 Gold")

	# The open ring survives a save, where JSON turns its numbers into floats.
	profile = Profile._starter_profile()
	profile.stones[CHEST] = 1
	profile.stones[KEY] = 3
	Chest._open(profile, CHEST, "save", 11)
	Chest._spin(profile, "save1", 0.2)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(profile))
	_check(Chest.is_active(saved) and Chest.next_cost(saved) == 2 and Chest.remaining(saved).size() == 17
		and is_equal_approx(_chance_sum(saved), 100.0), "A saved ring reads back with one slot won")
	_check(Chest._spin(saved, "save2", 0.9) == OK and Chest.remaining(saved).size() == 16, "Spinning goes on after a load")
	saved.fortune = {"chest": CHEST, "ring": "broken", "won": [], "spins": 0}
	_check(Chest.state(saved).is_empty() and not Chest.is_active(saved), "A broken ring reads as no open chest")

	# Ending early drops the remaining spins.
	_check(Chest._close(profile) == OK and Chest.state(profile).is_empty() and Chest._close(profile) == ERR_DOES_NOT_EXIST,
		"Ending a chest early clears it")

	if not failed:
		print("PASS: fortune chest table, ring, key cost, removal, rewards, receipts and saves")
	quit(int(failed))


func _chance_sum(profile: Dictionary) -> float:
	var total := 0.0
	for slot in Chest.remaining(profile):
		total += Chest.chance(profile, slot)
	return total


## Puts a one-slot ring in play so the next spin must land on `index`.
func _force(profile: Dictionary, index: int) -> void:
	profile.fortune = {"chest": CHEST, "ring": [index], "won": [], "spins": 0}


func _index_of(lines: Array, id: String, count: int) -> int:
	for index in range(lines.size()):
		if lines[index].id == id and int(lines[index].count) == count:
			return index
	return -1


func _check(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		push_error("FAIL: " + label)
