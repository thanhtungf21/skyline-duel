extends RefCounted

const Catalog = preload("res://equipment/catalog.gd")
const PATH := "user://profile.json"
const BACKUP := PATH + ".bak"
const VERSION := 1
const ACTIVE_LOADOUT := "default"


static func load_profile() -> Dictionary:
	var primary := _read(PATH)
	var backup := _read(BACKUP)
	if _is_supported(primary):
		return primary
	if _is_supported(backup):
		return backup
	return _starter_profile()


static func loadout(profile: Dictionary) -> Dictionary:
	var owned := {}
	for record in profile.items:
		if record is Dictionary and record.get("instance_id") is String and record.get("item_id") is String:
			owned[record.instance_id] = record.item_id
	for saved in profile.loadouts:
		if saved is not Dictionary or saved.get("id") != profile.active_loadout_id or saved.get("slots") is not Dictionary:
			continue
		var result := {}
		for slot in Catalog.SLOTS:
			var instance_id: Variant = saved.slots.get(slot)
			if instance_id is String:
				var item_id: String = owned.get(instance_id, "")
				if Catalog.item(item_id).get("slot_type") == slot:
					result[slot] = item_id
		return result
	return Catalog.starter()


static func save_loadout(profile: Dictionary, draft: Dictionary) -> Error:
	var primary := _read(PATH)
	if _version(primary) > VERSION or (_version(primary) < 0 and _version(_read(BACKUP)) > VERSION):
		return ERR_UNAVAILABLE

	var ownership := {}
	for record in profile.items:
		if record is Dictionary and record.get("instance_id") is String and record.get("item_id") is String:
			ownership[record.item_id] = record.instance_id
	var slots := {}
	for slot: String in draft:
		var item_id: String = draft[slot]
		if not ownership.has(item_id) or Catalog.item(item_id).get("slot_type") != slot:
			return ERR_INVALID_DATA
		slots[slot] = ownership[item_id]
	var updated := profile.duplicate(true)
	for saved in updated.loadouts:
		if saved is Dictionary and saved.get("id") == updated.active_loadout_id:
			saved.slots = slots
			return _write(updated, primary)
	updated.active_loadout_id = ACTIVE_LOADOUT
	updated.loadouts.append({"id": ACTIVE_LOADOUT, "slots": slots})
	return _write(updated, primary)


static func _starter_profile() -> Dictionary:
	var items: Array[Dictionary] = []
	var slots := {}
	var starter := Catalog.starter()
	var crypto := Crypto.new()
	for slot in Catalog.SLOTS:
		for definition: Dictionary in Catalog.options(slot):
			var instance_id := _uuid(crypto)
			items.append({"instance_id": instance_id, "item_id": definition.item_id})
			if definition.item_id == starter[slot]:
				slots[slot] = instance_id
	return {
		"schema_version": VERSION,
		"active_loadout_id": ACTIVE_LOADOUT,
		"items": items,
		"loadouts": [{"id": ACTIVE_LOADOUT, "slots": slots}],
	}


static func _uuid(crypto: Crypto) -> String:
	var bytes := crypto.generate_random_bytes(16)
	bytes[6] = (bytes[6] & 0x0f) | 0x40
	bytes[8] = (bytes[8] & 0x3f) | 0x80
	var hex := bytes.hex_encode()
	return "%s-%s-%s-%s-%s" % [hex.substr(0, 8), hex.substr(8, 4), hex.substr(12, 4), hex.substr(16, 4), hex.substr(20)]


static func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK or parser.data is not Dictionary:
		return {}
	return parser.data


static func _version(data: Dictionary) -> int:
	var value: Variant = data.get("schema_version")
	return int(value) if value is int or value is float else -1


static func _is_supported(data: Dictionary) -> bool:
	return _version(data) == VERSION and data.get("items") is Array \
		and data.get("loadouts") is Array and data.get("active_loadout_id") is String


static func _write(data: Dictionary, primary: Dictionary) -> Error:
	if _is_supported(primary):
		var backup_result := _replace(BACKUP, primary)
		if backup_result != OK:
			return backup_result
	return _replace(PATH, data)


static func _replace(path: String, data: Dictionary) -> Error:
	var temporary := "%s.%s.tmp" % [path, _uuid(Crypto.new())]
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var result := file.get_error()
	file.close()
	if result == OK:
		result = DirAccess.rename_absolute(temporary, path)
	if result != OK:
		DirAccess.remove_absolute(temporary)
	return result
