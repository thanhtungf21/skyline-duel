extends SceneTree

## SD-11 Ẩn trang phục: the bag's Ẩn switches save at once, keep stats, persist for empty slots,
## hide looks on every rig and leave a Set's own hat on.
## Run: godot --headless --path . --script res://tests/bag_hide_slots.gd
const Profile = preload("res://equipment/profile.gd")
const Catalog = preload("res://equipment/catalog.gd")
const Economy = preload("res://equipment/economy.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const UI = preload("res://ui/duel_ui.gd")

var failures := 0


func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL: " + message)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var backup := FileAccess.get_file_as_string(Profile.PATH) if FileAccess.file_exists(Profile.PATH) else ""
	Profile.save_hidden_slots(PackedStringArray())
	var bag = load("res://ui/equipment.tscn").instantiate()
	root.add_child(bag)
	await process_frame
	bag.show_page(Profile.load_profile())
	await process_frame

	_check(bag.hide_checks.keys() == ["hat", "glasses", "outfit", "wing"], "The Ẩn block has Mũ, Kính, Set and Cánh")
	var before := Economy.profile_summary(bag.profile, Catalog.demo_loadout(bag.draft))
	bag.hide_checks.hat.button_pressed = true
	_check(Profile.hidden_slots(Profile.load_profile()) == PackedStringArray(["hat"]), "Ticking Mũ saves at once")
	_check(bag.rig.hidden.has("hat") and bag.rig.visible_art("hat").is_empty(), "The bag figure drops the hat")
	var after := Economy.profile_summary(bag.profile, Catalog.demo_loadout(bag.draft))
	_check(after.stats == before.stats and after.power == before.power, "Hiding keeps every stat and Lực chiến")

	# Cánh has no item yet: the switch still saves and stays on.
	bag.hide_checks.wing.button_pressed = true
	_check(Profile.hidden_slots(Profile.load_profile()) == PackedStringArray(["hat", "wing"]),
		"An empty slot keeps its switch, so gear worn later is hidden at once")
	bag.show_page(Profile.load_profile())
	_check(bag.hide_checks.wing.button_pressed and bag.hide_checks.hat.button_pressed
		and not bag.hide_checks.glasses.button_pressed, "Reopening the bag shows the saved switches")

	# A Set is its own look: hiding hats keeps the Set's hat; hiding the Set shows the clothes under it.
	var rig := Rig.new({"frame": "male", "outfit": "outfit_male_pilot", "hair": "hair_short", "hat": "hat_captain"}, UI.P1)
	var shown: Dictionary = rig._profile_look()
	rig.hidden = PackedStringArray(["hat"])
	var hat_hidden: Dictionary = rig._profile_look()
	_check(not shown.is_empty() and hat_hidden.get("hat") == shown.get("hat"), "Hiding Mũ leaves the Set's own hat")
	rig.hidden = PackedStringArray(["outfit"])
	_check(rig.visible_art("outfit").is_empty() and rig.pose(Vector2.ZERO).outfit.is_empty(),
		"Hiding Set draws the clothes under it")
	_check(Profile.hidden_slots({"hidden_slots": ["hat", "bogus", 3, "hat"]}) == PackedStringArray(["hat"]),
		"Unknown or repeated entries in the save are ignored")

	# The room and the profile card read the same list.
	var hub = load("res://ui/hub.tscn").instantiate()
	root.add_child(hub)
	await process_frame
	_check(hub.rigs[0].hidden == PackedStringArray(["hat", "wing"]) and hub.rigs[1].hidden.is_empty(),
		"The room hides P1's looks only")
	hub.queue_free()

	bag.hide_checks.hat.button_pressed = false
	bag.hide_checks.wing.button_pressed = false
	_check(Profile.hidden_slots(Profile.load_profile()).is_empty(), "Unticking shows the gear again")
	bag.queue_free()
	if backup.is_empty():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Profile.PATH))
	else:
		var file := FileAccess.open(Profile.PATH, FileAccess.WRITE)
		file.store_string(backup)
		file.close()
	if failures == 0:
		print("PASS: bag hide switches save at once, keep stats and reach every rig")
	quit(1 if failures > 0 else 0)
