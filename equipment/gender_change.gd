extends RefCounted
## Thẻ đổi giới (SD-11 MB-12), after DDTank 4.1 ChangeSexHandler (pnkl1999/DDTank41 @7fcb552,
## Game.Server/Packets/Client/ChangeSexHandler.cs): one card per change, and the server flips the
## sex and removes the card in the same call. Here the same profile write also takes off every worn
## item the new body cannot wear (MB-11 rule 4: it stays in the bag) and keeps a ledger receipt.
## A change to female also takes off the worn hair (it stays in the bag), so the empty hair slot
## shows the female default hair T1 (MB-6); the player can put any hair back on afterwards.
## No UI here, so a server can run the same rule later.

const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Stones = preload("res://equipment/forge_stones.gd")
const LootBox = preload("res://equipment/loot_box.gd")

const CARD := "card_gender"


## The card does something only once a second body is playable (female head B, MB-6).
static func enabled() -> bool:
	return Catalog.PLAYABLE_FRAMES.size() > 1


static func current(profile: Dictionary) -> String:
	return Catalog.frame(Profile.loadout(profile))


static func target(profile: Dictionary) -> String:
	return "female" if current(profile) == "male" else "male"


## Worn item IDs that the new body cannot wear, in slot order: the confirmation lists them.
static func removed(profile: Dictionary) -> PackedStringArray:
	var worn := Profile.loadout(profile)
	var body := target(profile)
	var result := PackedStringArray()
	for slot in Catalog.SLOTS:
		if worn.has(slot) and _comes_off(worn[slot], slot, body):
			result.append(worn[slot])
	return result


## Items the new body cannot wear come off, and so does the hair on the way to female (T1).
static func _comes_off(item_id: String, slot: String, body: String) -> bool:
	return not Catalog.fits(item_id, body) or (slot == "hair" and body == "female")


## Why the card cannot be used now, or "" when it can.
static func problem(profile: Dictionary) -> String:
	if not enabled() or target(profile) not in Catalog.PLAYABLE_FRAMES:
		return "Chưa mở đổi giới tính."
	if Stones.count(profile, CARD) < 1:
		return "Cần 1 Thẻ đổi giới."
	return ""


## `to` is the gender the player confirmed; a profile that changed since then is refused.
static func use(to: String, at := 0) -> Error:
	return Profile.update(_use.bind(to, at if at > 0 else int(Time.get_unix_time_from_system())))


static func _use(profile: Dictionary, to: String, at: int) -> Error:
	if not problem(profile).is_empty():
		return ERR_CANT_ACQUIRE_RESOURCE
	var from := current(profile)
	if target(profile) != to:
		return ERR_INVALID_DATA
	if profile.loadouts.is_empty() and Profile._set_loadout(profile, Catalog.profile_starter()) != OK:
		return ERR_INVALID_DATA
	var owned := {}
	for record in profile.items:
		if record is Dictionary and record.get("instance_id") is String and record.get("item_id") is String:
			owned[record.instance_id] = record.item_id
	var taken_off := PackedStringArray()
	for saved in profile.loadouts:
		if saved is not Dictionary or saved.get("slots") is not Dictionary:
			continue
		for slot: String in Catalog.SLOTS:
			if not saved.slots.has(slot):
				continue
			var item_id: String = owned.get(saved.slots[slot], "")
			if not item_id.is_empty() and _comes_off(item_id, slot, to):
				saved.slots.erase(slot)
				if item_id not in taken_off:
					taken_off.append(item_id)
				if slot == "outfit":
					saved.set_overlay = false
		saved.frame = to
	var entry := LootBox.settle(profile, "gender_change", {}, {CARD: -1}, at)
	entry.from = from
	entry.to = to
	entry.removed = Array(taken_off)
	return OK
