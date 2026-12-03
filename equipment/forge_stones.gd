extends RefCounted
## Stone IDs are stable stack keys in the local profile.
const MAX_TIER := 5
const FORGE_XP := [5, 12, 24, 42, 70]
const ARMOR_MAX_LEVEL := 5
const WEAPON_MAX_LEVEL := 12
const LEVEL_XP := [0, 5, 17, 41, 83, 153, 237, 335, 447, 573, 713, 867, 1035]
const CHANCES := [100, 90, 75, 60, 45]
const FAMILIES := ["enhance", "attack", "defence", "agility", "luck"]
const NAMES := ["Đá cường hóa", "Đá Chu Tước", "Đá Huyền Vũ", "Đá Thanh Long", "Đá Bạch Hổ"]
const EFFECTS := ["Kinh nghiệm cường hóa", "Công", "Thủ", "Nhanh", "May mắn"]
const COLORS := [Color("#159d8b"), Color("#d96752"), Color("#6885c5"), Color("#6b9b45"), Color("#9d69b6")]
const MERGE_COUNT := 4


static func key(family: String, tier: int) -> String:
	return "stone_%s_%d" % [family, tier]


static func item(id: String) -> Dictionary:
	if not id.begins_with("stone_"):
		return {}
	var family := id.get_slice("_", 1)
	var tier := id.get_slice("_", 2).to_int()
	var index := FAMILIES.find(family)
	if index < 0 or tier < 1 or tier > MAX_TIER or id != key(family, tier):
		return {}
	var effect := "%d XP cường hóa" % FORGE_XP[tier - 1] if index == 0 else "+%d %s" % [tier * 2, EFFECTS[index]]
	return {"name": "%s cấp %d" % [NAMES[index], tier], "family": family, "tier": tier,
		"effect": effect, "color": COLORS[index], "kind": "material", "slot_type": "material"}


static func count(profile: Dictionary, id: String) -> int:
	return int(profile.get("stones", {}).get(id, 0))


static func starter() -> Dictionary:
	var stacks := {}
	for family: String in FAMILIES:
		stacks[key(family, 1)] = 8 if family == "enhance" else 4
	for tier in range(2, MAX_TIER + 1):
		stacks[key("enhance", tier)] = 1
	return stacks


static func enhancement_xp(record: Dictionary, max_level: int) -> int:
	var saved_level := clampi(int(record.get("enhance_level", 0)), 0, max_level)
	return clampi(int(record.get("enhance_xp", LEVEL_XP[saved_level])), 0, LEVEL_XP[max_level])


static func level_for_xp(xp: int, max_level: int) -> int:
	var level := 0
	while level < max_level and xp >= LEVEL_XP[level + 1]:
		level += 1
	return level
