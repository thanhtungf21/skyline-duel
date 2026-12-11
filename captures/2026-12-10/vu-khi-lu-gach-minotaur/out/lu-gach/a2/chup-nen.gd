extends SceneTree

const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const Skyport = preload("res://battle/skyport_art.gd")
const IMPACT := Vector2(196, 549)
const TARGET := Vector2(211, 549)


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var out := OS.get_cmdline_user_args()[0]
	var viewport := SubViewport.new()
	viewport.size = Vector2i(int(Maps.WIDTH), int(Maps.HEIGHT))
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://equipment/catalog.json"))
	var brick: Dictionary = {}
	for weapon: Dictionary in catalog.slots.weapon:
		if weapon.item_id == "weapon_brick":
			brick = weapon.combat
			break
	assert(not brick.is_empty())
	var loadouts: Array[Dictionary] = [brick.duplicate(), {}]
	var state := Rules.new(11, Maps.Id.SKYPORT, false, true, 0, 0, loadouts)
	state.feet[1] = TARGET
	var art := Skyport.new()
	art.match_state = state
	viewport.add_child(art)
	await RenderingServer.frame_post_draw
	assert(viewport.get_texture().get_image().save_png(out.path_join("ben-may.png")) == OK)

	var output := {"impact": [IMPACT.x, IMPACT.y], "target": [TARGET.x, TARGET.y]}
	for variant: String in ["standard", "pow"]:
		state = Rules.new(11, Maps.Id.SKYPORT, false, true, 0, 0, loadouts)
		state.feet[1] = TARGET
		state.rage_armed = variant == "pow"
		state._apply_blast(IMPACT, 1.0, Rules.Ammo.NORMAL)
		var events := state.take_events()
		var blast: Array = events.filter(func(event: Dictionary) -> bool: return event.type == "blast")
		var fall: Array = events.filter(func(event: Dictionary) -> bool: return event.type == "fall")
		assert(blast.size() == 1 and fall.size() == 1 and fall[0].player == 1)
		output[variant] = {
			"crater": blast[0].crater,
			"radius": blast[0].radius,
			"landing": [state.feet[1].x, state.feet[1].y],
			"out": fall[0].out,
		}
		if variant == "pow":
			art.match_state = state
			art.queue_redraw()
			await RenderingServer.frame_post_draw
			assert(viewport.get_texture().get_image().save_png(out.path_join("ben-may-ho.png")) == OK)
	var metadata := FileAccess.open(out.path_join("ben-may.json"), FileAccess.WRITE)
	metadata.store_string(JSON.stringify(output, "\t") + "\n")
	metadata.close()
	quit()
