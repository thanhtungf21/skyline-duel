extends SceneTree

const Catalog = preload("res://equipment/catalog.gd")
const Nv1 = preload("res://equipment/nv1_avatar.gd")
const Rig = preload("res://equipment/avatar_rig.gd")
const Stage = preload("res://equipment/figure_stage.gd")
const ITEMS := {
	"hair_swept": "hair", "hair_tousled": "hair",
	"glasses_lam": "glasses", "glasses_gala": "glasses",
	"hat_captain": "hat", "hat_chieftain": "hat", "hat_cloud_cap": "hat",
}

class CurrentFigure extends Control:
	var rig: RefCounted

	func _draw() -> void:
		Stage.draw(self, rig, {"feet": Vector2(400, 1735), "scale": 1.0 / Nv1.PIXEL})


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var output := OS.get_cmdline_user_args()[0]
	assert(OS.get_environment("XDG_DATA_HOME").begins_with("/tmp/"))
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.transparent_bg = true
	root.size = Vector2i(800, 1200)
	assert(root.size == Vector2i(800, 1200))
	for id: String in ITEMS:
		for gender in ["male", "female"]:
			var look := Catalog.fitting_look({"frame": gender, ITEMS[id]: id})
			assert(look.get(ITEMS[id]) == id)
			var figure := CurrentFigure.new()
			figure.rig = Rig.new(look, Color.WHITE)
			root.add_child(figure)
			for frame in 6:
				await process_frame
			await RenderingServer.frame_post_draw
			var snapshot := root.get_texture().get_image()
			assert(snapshot.get_size() == Vector2i(800, 1200))
			assert(snapshot.save_png(output.path_join("%s-%s.png" % [id, gender])) == OK)
			figure.free()
	quit()
