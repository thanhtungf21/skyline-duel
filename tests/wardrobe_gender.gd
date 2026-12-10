extends SceneTree

## SD-11 MB-11: Set gender in the catalog, the wear rule, and saving a look for each model.
## Run: godot --headless --path . --script res://tests/wardrobe_gender.gd
const Catalog = preload("res://equipment/catalog.gd")
const Profile = preload("res://equipment/profile.gd")
const Wardrobe = preload("res://equipment/wardrobe_art.gd")

var failures := 0


func _initialize() -> void:
	_check_catalog()
	_check_rule()
	_check_playable()
	_check_saving()
	if failures == 0:
		print("PASS wardrobe_gender: Set gender data, wear rule, playable looks, saving refuses the other model's Set")
	quit(failures)


func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL " + message)


func _check_catalog() -> void:
	for definition: Dictionary in Catalog.options("outfit"):
		var id: String = definition.item_id
		var want := "female" if id.begins_with("outfit_female_") else "male"
		_check(Catalog.gender(id) == want, "%s declares gender %s" % [id, want])
		_check(Catalog.GENDER_NAMES.has(Catalog.gender(id)), "%s has a shown gender name" % id)
		# Option A of MB-6: the Set covers the head, its pieces fit the one shared body.
		for part: Dictionary in Wardrobe.parts(definition):
			_check(Catalog.gender(part.item_id).is_empty(), "%s fits both models" % part.item_id)
	for slot: String in ["shirt", "hat", "glasses", "hair", "weapon"]:
		for definition: Dictionary in Catalog.options(slot):
			_check(Catalog.gender(definition.item_id).is_empty(), "%s fits both models" % definition.item_id)


func _check_rule() -> void:
	_check(Catalog.fits("outfit_male_pilot", "male") and not Catalog.fits("outfit_male_pilot", "female"),
		"A male Set fits only the male model")
	_check(Catalog.fits("outfit_female_pilot", "female") and not Catalog.fits("outfit_female_pilot", "male"),
		"A female Set fits only the female model")
	_check(Catalog.fits("shirt_pilot", "male") and Catalog.fits("shirt_pilot", "female"), "A shirt fits both")
	_check(Catalog.frame({"frame": "female"}) == "male" and Catalog.frame({}) == "male",
		"Until MB-6 a female profile is drawn on the male model")


func _check_playable() -> void:
	var look := {"frame": "female", "outfit": "outfit_male_pilot", "hair": "hair_short"}
	_check(Catalog.playable_loadout(look).get("outfit") == "outfit_male_pilot"
		and Catalog.playable_loadout(look).frame == "male", "Without a female head the profile keeps its male Set")
	Catalog.PLAYABLE_FRAMES.append("female")
	var female := Catalog.playable_loadout(look)
	_check(female.frame == "female" and not female.has("outfit") and female.get("hair") == "hair_short",
		"A female model drops the male Set and keeps the shared hair")
	var shirt := Catalog.playable_loadout(Catalog.clothing_parts("shirt_pilot").merged({"frame": "female"}))
	_check(shirt.get("shirt") == "shirt_pilot" and shirt.has("pants") and shirt.has("boots"),
		"A female model wears the Pilot shirt with its pants and boots")
	_check(Catalog.fitting_look(look).frame == "female", "The front look keeps the female model")
	Catalog.PLAYABLE_FRAMES.erase("female")


func _check_saving() -> void:
	var profile := {"items": [], "loadouts": [], "active_loadout_id": "default"}
	for id in ["outfit_male_pilot", "hair_short"]:
		profile.items.append(Profile.new_item(id))
	var male := {"frame": "male", "outfit": "outfit_male_pilot", "hair": "hair_short"}
	_check(Profile._set_loadout(profile, male) == OK, "A male profile saves the male Set")
	Catalog.PLAYABLE_FRAMES.append("female")
	var female := {"frame": "female", "outfit": "outfit_male_pilot", "hair": "hair_short"}
	_check(Profile._set_loadout(profile, female) == ERR_INVALID_DATA, "A female profile cannot save a male Set")
	_check(Profile._set_loadout(profile, {"frame": "female", "hair": "hair_short"}) == OK,
		"A female profile saves the shared hair")
	Catalog.PLAYABLE_FRAMES.erase("female")
