extends SceneTree

## SD-11 MB-22 A7: match HUD seat portraits cut from the chibi v2 (NV1) front figure.
## Each pair of looks goes on the two seats; saves the whole HUD at 960 and 640.
## Run: tools/capture-script.sh res://tools/captures/sd11_a7_chan_dung_hud.gd captures/<ngày>/a7

const MatchHud = preload("res://ui/match_hud.gd")

const PAIRS := [
	["01-nen", {"frame": "male"}, {"frame": "female"}],
	["02-phi-cong", {"frame": "male", "shirt": "shirt_pilot", "hair": "hair_short", "hat": "hat_aviator"},
		{"frame": "female", "shirt": "shirt_pilot", "hair": "hair_bob", "glasses": "glasses_round"}],
	["03-nv1", {"frame": "male", "shirt": "shirt_nv1_rider", "hair": "hair_nv1_undercut", "glasses": "glasses_nv1_shades"},
		{"frame": "female", "shirt": "shirt_nv1_cheerleader", "face": "face_nv1_cheer", "eyes": "eyes_nv1_blue"}],
	["04-mu-cao", {"frame": "male", "hat": "hat_chieftain", "hair": "hair_swept"},
		{"frame": "female", "hat": "hat_nv1_fullface", "shirt": "shirt_nv1_rider"}],
	["05-set", {"frame": "male", "outfit": "outfit_male_wind_ninja"},
		{"frame": "male", "outfit": "outfit_male_pilot"}],
]


func _initialize() -> void:
	call_deferred("_run")


func _save(output: String, name: String, width: int) -> bool:
	root.size = Vector2i(width, width * 9 / 16)
	for frame in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var path := "%s/%s-%d.png" % [output, name, width]
	var result := root.get_texture().get_image().save_png(path)
	if result != OK:
		push_error("Could not save %s: %s" % [path, error_string(result)])
		return false
	print("Saved ", path)
	return true


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var output := args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://captures")
	var arena = load("res://battle/wind_temple.tscn").instantiate()
	root.add_child(arena)
	for frame in 90:
		await physics_frame
	var hud = arena.hud
	var ok := true
	for pair: Array in PAIRS:
		hud.portraits = [MatchHud.portrait_look(pair[1]), MatchHud.portrait_look(pair[2])] as Array[Dictionary]
		arena._refresh_hud()
		_redraw(hud)
		for width in [960, 640]:
			ok = await _save(output, pair[0], width) and ok
	# Hidden hat: the bag's hide switch removes the hat from the portrait too.
	hud.portraits = [MatchHud.portrait_look({"frame": "male", "hat": "hat_aviator", "hair": "hair_short"},
			PackedStringArray(["hat"])), MatchHud.portrait_look({"frame": "female"})] as Array[Dictionary]
	_redraw(hud)
	ok = await _save(output, "06-an-mu", 960) and ok
	quit(0 if ok else 1)


func _redraw(node: Node) -> void:
	if node is CanvasItem:
		node.queue_redraw()
	for child in node.get_children():
		_redraw(child)
