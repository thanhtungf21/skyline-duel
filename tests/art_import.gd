extends SceneTree

## SD-11 MB-20: every PNG drawn shrunk in the world (equipment, weapons, item icons) is imported with
## mipmaps, so all layers filter the same way under TEXTURE_FILTER_LINEAR_WITH_MIPMAPS. Godot imports
## new PNGs with mipmaps off: a new file must turn them on in its .import. Run with:
## godot --headless --path . --script res://tests/art_import.gd
## Fix: set mipmaps/generate=true in the listed .import files, then run godot --headless --import.

const ROOTS := ["res://art/equipment", "res://art/items"]

var missing: PackedStringArray = []


func _initialize() -> void:
	var count := 0
	for root_dir in ROOTS:
		count += _scan(root_dir)
	for path in missing:
		push_error("Mipmaps off: %s" % path)
	if missing.is_empty():
		print("PASS: %d PNG imports under art/equipment and art/items generate mipmaps" % count)
	quit(int(not missing.is_empty()))


func _scan(dir_path: String) -> int:
	var count := 0
	for sub in DirAccess.get_directories_at(dir_path):
		count += _scan(dir_path.path_join(sub))
	for file in DirAccess.get_files_at(dir_path):
		if not file.ends_with(".png.import"):
			continue
		count += 1
		var settings := ConfigFile.new()
		var path := dir_path.path_join(file)
		if settings.load(path) != OK or not settings.get_value("params", "mipmaps/generate", false):
			missing.append(path)
	return count
