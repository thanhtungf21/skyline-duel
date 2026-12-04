extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("probe args: ", OS.get_cmdline_user_args())
	quit()
