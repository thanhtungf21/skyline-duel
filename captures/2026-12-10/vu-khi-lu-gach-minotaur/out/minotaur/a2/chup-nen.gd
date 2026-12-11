extends SceneTree

const Rules = preload("res://battle/match_rules.gd")
const Maps = preload("res://battle/duel_map.gd")
const Skyport = preload("res://battle/skyport_art.gd")
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")
const IMPACT := Vector2(196, 549)
const TARGET := Vector2(200, 549)


class LightningFlash extends Node2D:
	func _draw() -> void:
		WeaponArt.blast(self, "lightning", IMPACT, 0.24, 24.0, true, 0.12, false, false)


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var out := OS.get_cmdline_user_args()[0]
	var viewport := SubViewport.new()
	viewport.size = Vector2i(int(Maps.WIDTH), int(Maps.HEIGHT))
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)

	var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://equipment/catalog.json"))
	var lightning: Dictionary = {}
	for weapon: Dictionary in catalog.slots.weapon:
		if weapon.item_id == "weapon_lightning":
			lightning = weapon.combat
			break
	assert(not lightning.is_empty())
	var minotaur := {"id": "minotaur", "crater": 20.0, "pow_crater": 0.8, "shots": 1, "damage": 230, "pow": 1.5, "pierce": 0}
	var loadouts: Array[Dictionary] = [minotaur, {}]
	var state := Rules.new(11, Maps.Id.SKYPORT, false, true, 0, 0, loadouts)
	state.feet[1] = TARGET
	var art := Skyport.new()
	art.match_state = state
	viewport.add_child(art)
	await RenderingServer.frame_post_draw
	assert(viewport.get_texture().get_image().save_png(out.path_join("ben-may.png")) == OK)

	var output := {"impact": [IMPACT.x, IMPACT.y], "target": [TARGET.x, TARGET.y]}
	for variant: String in ["standard", "pow", "lightning"]:
		loadouts[0] = lightning if variant == "lightning" else minotaur
		state = Rules.new(11, Maps.Id.SKYPORT, false, true, 0, 0, loadouts)
		state.feet[1] = TARGET
		state.rage_armed = variant == "pow"
		state._apply_blast(IMPACT, 1.0, Rules.Ammo.NORMAL)
		var events := state.take_events()
		var blast: Array = events.filter(func(event: Dictionary) -> bool: return event.type == "blast")
		var fall: Array = events.filter(func(event: Dictionary) -> bool: return event.type == "fall")
		assert(blast.size() == 1 and blast[0].terrain_hit)
		var target_fall := fall.filter(func(event: Dictionary) -> bool: return event.player == 1)
		output[variant] = {
			"crater": blast[0].crater,
			"radius": blast[0].radius,
			"landing": [state.feet[1].x, state.feet[1].y],
			"out": not target_fall.is_empty() and target_fall[0].out,
		}
		art.match_state = state
		art.queue_redraw()
		await RenderingServer.frame_post_draw
		assert(viewport.get_texture().get_image().save_png(out.path_join("ben-may-" + variant + ".png")) == OK)
	viewport.add_child(LightningFlash.new())
	await RenderingServer.frame_post_draw
	assert(viewport.get_texture().get_image().save_png(out.path_join("ben-may-lightning-chop.png")) == OK)
	var metadata := FileAccess.open(out.path_join("ben-may.json"), FileAccess.WRITE)
	metadata.store_string(JSON.stringify(output, "\t") + "\n")
	metadata.close()
	quit()
