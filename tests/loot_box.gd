extends SceneTree

## Hòm may mắn (SD-17): drop table, pity, refunds and receipts. Run with:
## godot --headless --path . --script res://tests/loot_box.gd

const LootBox = preload("res://equipment/loot_box.gd")
const Profile = preload("res://equipment/profile.gd")
const Shop = preload("res://equipment/shop.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const Economy = preload("res://equipment/economy.gd")

const BOX := "box_lucky"

var failed := false


func _initialize() -> void:
	var lines := LootBox.rewards(BOX)
	var total := 0
	var rare := 0
	for index in range(lines.size()):
		total += int(lines[index].weight)
		if lines[index].get("rare", false):
			rare += int(lines[index].weight)
		var id: String = lines[index].id
		_check(id == "gold" or not Stones.item(id).is_empty() or not Shop.offer(id).is_empty(),
			"Reward %s is a known item" % id)
	_check(total == 1000, "Weights add up to 1000 (got %d)" % total)
	_check(rare == 80, "Rare lines hold 8%% (got %d‰)" % rare)
	var shown := 0.0
	for index in range(lines.size()):
		shown += LootBox.chance(BOX, index)
	_check(is_equal_approx(shown, 100.0), "Shown chances add up to 100%")

	# The shop sells the box for 120 Gold in Đạo cụ, as a stack.
	_check(Shop.is_stack(BOX) and Shop.section_of(BOX) == "items", "The box is a stack in Đạo cụ")
	_check(Shop.list_price(BOX) == 120 and Shop.currency(BOX) == "gold", "The box costs 120 Gold")

	# Rolls land on the expected lines; a forced roll only hits rare lines.
	_check(LootBox.roll_index(lines, 0.0, false) == 0, "Roll 0 lands on the first line")
	_check(LootBox.roll_index(lines, 0.9999, false) == lines.size() - 1, "Roll near 1 lands on the last line")
	for value in [0.0, 0.3, 0.6, 0.9999]:
		_check(lines[LootBox.roll_index(lines, value, true)].get("rare", false), "Forced roll %.2f is rare" % value)

	# Opening spends the boxes, grants the drop and writes one ledger line with the receipt.
	var profile := Profile._starter_profile()
	profile.stones[BOX] = 3
	var stones_before := Stones.count(profile, "stone_enhance_1")
	_check(LootBox._open(profile, BOX, 1, "r1", [0.0] as Array[float]) == OK, "Opening one box works")
	_check(LootBox.count(profile, BOX) == 2, "One box is spent")
	_check(Stones.count(profile, "stone_enhance_1") == stones_before + 3, "The first line pays 3 enhance stones")
	_check(profile.ledger.back().operation == "box_open" and LootBox.opened(profile, "r1").size() == 1,
		"The ledger keeps the drop under the receipt")
	_check(LootBox._open(profile, BOX, 1, "r1", [0.0] as Array[float]) == ERR_ALREADY_EXISTS
		and LootBox.count(profile, BOX) == 2, "Replaying a receipt opens nothing")
	_check(LootBox._open(profile, BOX, 3, "r2", [0.0, 0.0, 0.0] as Array[float]) == ERR_CANT_ACQUIRE_RESOURCE,
		"Opening more boxes than owned is refused")
	_check(not LootBox.problem(profile, BOX, 11).is_empty(), "At most 10 boxes per press")

	# Pity: nine misses in a row make the tenth open rare.
	profile = Profile._starter_profile()
	profile.stones[BOX] = 10
	var misses: Array[float] = []
	for index in 10:
		misses.append(0.0)
	_check(LootBox._open(profile, BOX, 10, "pity", misses) == OK, "Opening ten boxes works")
	var drops := LootBox.opened(profile, "pity")
	_check(drops.size() == 10 and not drops[8].rare and drops[9].rare and drops[9].pity,
		"The tenth open is a guaranteed rare")
	_check(LootBox.misses(profile, BOX) == 0, "A rare resets the pity counter")
	_check(not profile.stones.has(BOX), "An empty box stack leaves the profile")

	# A wearable the player already owns pays refund Gold instead of a second copy.
	profile = Profile._starter_profile()
	profile.stones[BOX] = 2
	var hat_roll := _roll_for(lines, "hat_aviator")
	var gold_before := Economy.balance(profile, "gold")
	_check(LootBox._open(profile, BOX, 2, "hat", [hat_roll, hat_roll] as Array[float]) == OK, "Two hats open")
	drops = LootBox.opened(profile, "hat")
	_check(Profile.owned_count(profile, "hat_aviator") == 1, "The first hat goes in the bag")
	_check(not drops[0].has("refund") and int(drops[1].get("refund", 0)) == 150, "The second hat pays 150 Gold")
	_check(Economy.balance(profile, "gold") == gold_before + 150, "The refund reaches the wallet")

	# A Set drop also grants its pieces, like buying it.
	profile = Profile._starter_profile()
	profile.stones[BOX] = 1
	_check(LootBox._open(profile, BOX, 1, "set", [_roll_for(lines, "outfit_male_wind_ninja")] as Array[float]) == OK
		and Shop.owned(profile, "outfit_male_wind_ninja"), "A Set drop lands in the bag")

	if not failed:
		print("PASS: loot box table, pity, refunds and receipts")
	quit(int(failed))


## A roll value that lands in the middle of the first line with this id.
func _roll_for(lines: Array, id: String) -> float:
	var start := 0
	for line: Dictionary in lines:
		if line.id == id:
			return (start + int(line.weight) * 0.5) / 1000.0
		start += int(line.weight)
	return 0.0


func _check(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		push_error("FAIL: " + label)
