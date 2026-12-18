extends SceneTree

## Thẻ đổi giới (SD-11 MB-12): sale gate, card spend, hair taken off (Sets stay on since 2026-12-18), receipt. Run with:
## godot --headless --path . --script res://tests/gender_change.gd

const GenderChange = preload("res://equipment/gender_change.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Shop = preload("res://equipment/shop.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const ProfileArt = preload("res://equipment/profile_avatar_art.gd")

const CARD := GenderChange.CARD
const MALE_SET := "outfit_male_pilot"

var failed := false


func _initialize() -> void:
	# A build with only one playable model (as before MB-6) neither sells nor uses the card.
	Catalog.PLAYABLE_FRAMES.assign(["male"])
	_check_locked()
	Catalog.PLAYABLE_FRAMES.assign(["male", "female"])
	_check_shop()
	_check_change()
	print("FAIL" if failed else "PASS")
	quit(1 if failed else 0)


## With one playable model the card is neither sold nor usable.
func _check_locked() -> void:
	_check(Shop.is_stack(CARD) and Stones.item(CARD).family == "card", "The card is a stack item")
	_check(Shop.offer(CARD).is_empty(), "With one model the shop does not sell the card")
	var profile := Profile._starter_profile()
	profile.stones[CARD] = 1
	_check(GenderChange.problem(profile) == "Chưa mở đổi giới tính.", "With one model the card cannot be used")
	_check(GenderChange._use(profile, "female", 1) == ERR_CANT_ACQUIRE_RESOURCE and Stones.count(profile, CARD) == 1,
		"Using it anyway changes nothing")


func _check_shop() -> void:
	_check(Shop.list_price(CARD) == 100 and Shop.currency(CARD) == "premium" and Shop.section_of(CARD) == "items",
		"The card costs 100 Xu in Đạo cụ")


func _check_change() -> void:
	var profile := Profile._starter_profile()
	var look := {"frame": "male", "outfit": MALE_SET, "hair": "hair_short"}
	_check(Profile._set_loadout(profile, look) == OK, "The male profile wears the male Set")
	_check(GenderChange.current(profile) == "male" and GenderChange.target(profile) == "female",
		"A male character changes to female")
	_check(GenderChange.problem(profile) == "Cần 1 Thẻ đổi giới.", "Without a card the change is refused")
	profile.stones[CARD] = 1
	_check(GenderChange.problem(profile).is_empty(), "One card is enough")
	# Since 2026-12-18 a Set fits either model (designed_for), so only the hair comes off.
	_check(Array(GenderChange.removed(profile)) == ["hair_short"],
		"The confirmation lists only the hair (T1 takes its place)")

	var ledger: int = profile.ledger.size()
	_check(GenderChange._use(profile, "male", 5) == ERR_INVALID_DATA and Stones.count(profile, CARD) == 1
		and profile.ledger.size() == ledger, "A stale confirmation is refused without spending the card")
	_check(GenderChange._use(profile, "female", 5) == OK, "The change goes through")
	var worn := Profile.loadout(profile)
	_check(worn.get("frame") == "female", "The character is female")
	_check(worn.get("outfit") == MALE_SET and not worn.has("hair"), "The male Set stays on and the hair comes off")
	var bare := worn.duplicate()
	bare.erase("outfit")
	_check(ProfileArt.look(bare.merged(Catalog.clothing_parts("shirt_pilot"))).get("hair") == ProfileArt.HAIR_IDS[ProfileArt.FEMALE_DEFAULT_HAIR],
		"The empty hair slot shows the female default hair T1")
	_check(not Profile.item_record(profile, "hair_short").is_empty(), "The old hair stays in the bag")
	_check(not Profile.item_record(profile, MALE_SET).is_empty(), "The male Set is still owned")
	_check(not profile.stones.has(CARD), "The card is spent and its empty stack leaves the profile")
	var entry: Dictionary = profile.ledger.back()
	_check(entry.operation == "gender_change" and entry.from == "male" and entry.to == "female"
		and entry.removed == ["hair_short"] and entry.stones == {CARD: -1} and entry.time == 5,
		"The ledger keeps the receipt")
	_check(Profile._is_supported(profile), "The profile still reads back")

	_check(GenderChange._use(profile, "male", 6) == ERR_CANT_ACQUIRE_RESOURCE, "Changing back needs another card")
	profile.stones[CARD] = 1
	_check(GenderChange.removed(profile).is_empty(), "Nothing comes off on the way back")
	_check(GenderChange._use(profile, "male", 7) == OK and Profile.loadout(profile).get("frame") == "male",
		"A second card changes the character back")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
	print(("ok   " if condition else "FAIL ") + message)
