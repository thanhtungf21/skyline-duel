extends SceneTree
var out_dir := ""
const BASE := {"shirt": "shirt_pilot", "pants": "piece_outfit_male_pilot_pants",
	"boots": "piece_outfit_male_pilot_boots", "hair": "hair_short", "glasses": "glasses_round", "weapon": "weapon_cannon"}
const PAIRS := [["piece_outfit_male_courier_hat", "hat_cloud_cap"], ["hat_chieftain", "piece_outfit_male_pilot_hat"],
	["hat_aviator", "hat_captain"]]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	for index in PAIRS.size():
		var a := BASE.duplicate(); a.hat = PAIRS[index][0]
		var b := BASE.duplicate(); b.hat = PAIRS[index][1]
		var arena = load("res://battle/skyport.tscn").instantiate()
		arena.fighter_loadouts.assign([a, b])
		root.add_child(arena)
		root.size = Vector2i(1920, 1080)
		for i in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/arena-%d.png" % [out_dir, index])
		arena.queue_free()
		await process_frame
	quit()
