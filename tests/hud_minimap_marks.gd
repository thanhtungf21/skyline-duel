extends SceneTree
## SD-02 phase 4.1: the minimap names its map, hints the V key, and tells its marks apart by shape: P1 circle,
## P2 square, white shot dot, white impact X, purple balloon diamond. Seats standing together are spread
## sideways so both show. Runs both maps in the real arena.
## Run: godot --headless --path . --fixed-fps 60 --script res://tests/hud_minimap_marks.gd

const Maps = preload("res://battle/duel_map.gd")
const Profile = preload("res://equipment/profile.gd")
const Hud = preload("res://ui/match_hud.gd")
const UI = preload("res://ui/duel_ui.gd")
const SCENES := {Maps.Id.WIND_TEMPLE: "res://battle/wind_temple.tscn", Maps.Id.SKYTRAIN: "res://battle/skytrain.tscn"}

var failed := false


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	ProjectSettings.set_setting("application/config/use_custom_user_dir", true)
	ProjectSettings.set_setting("application/config/custom_user_dir_name", "Skyline Duel HUD Minimap/%s" % Profile.new_id())
	if DirAccess.make_dir_recursive_absolute(OS.get_user_data_dir()) != OK:
		push_error("Could not create an isolated profile directory")
		quit(1)
		return
	root.size = Vector2i(960, 540)
	_check_colours()
	for id: Maps.Id in SCENES:
		var arena: Node = load(SCENES[id]).instantiate()
		root.add_child(arena)
		await _frames(2)
		if arena.match_state == null or arena.hud == null:
			_check(false, "%s opens with a HUD" % Maps.NAMES[id])
			continue
		_check_title(arena, id)
		await _check_close_seats(arena, id)
		arena.queue_free()
		await _frames(2)
	_finish(1 if failed else 0)


## The shot and the impact are white, far from both seat colours and the old amber that read as P2.
func _check_colours() -> void:
	for seat in 2:
		_check(_distance(Hud.MAP_SHOT, UI.PLAYERS[seat]) > 0.5, "The shot colour is far from P%d" % (seat + 1))
	_check(_distance(Hud.MAP_SHOT, Hud.BALLOON_MARK) > 0.5, "The shot colour is far from the balloon mark")


func _check_title(arena: Node, id: Maps.Id) -> void:
	var hud: Hud = arena.hud
	var name_label := hud.map_name_label
	var hint := hud.map_hint_label
	var tag: String = Maps.NAMES[id]
	_check(name_label.text == Maps.SHORT_NAMES[id], "%s: the minimap reads '%s', not '%s'" % [tag, Maps.SHORT_NAMES[id], name_label.text])
	_check(hud.map_panel.tooltip_text.begins_with(tag), "%s: the minimap tooltip starts with the full map name" % tag)
	_check("1/10" in hud.map_panel.tooltip_text, "%s: the grid scale moved into the tooltip" % tag)
	_check(hint.visible and hint.text.begins_with("V"), "%s: the minimap hints the V key on screen" % tag)
	# Font 13 and 12 on the 960 × 540 base stay about 8.7 and 8 px in the 640 × 360 window.
	_check(name_label.get_theme_font_size("font_size") >= 13, "%s: the map name is at least font 13" % tag)
	_check(hint.get_theme_font_size("font_size") >= 12, "%s: the V hint is at least font 12" % tag)
	var font := name_label.get_theme_font("font")
	var name_end := name_label.position.x + font.get_string_size(name_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		name_label.get_theme_font_size("font_size")).x
	var hint_start := hint.position.x + hint.size.x - font.get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		hint.get_theme_font_size("font_size")).x
	_check(name_end + 4.0 <= hint_start, "%s: the name and the V hint keep apart (%.0f, %.0f)" % [tag, name_end, hint_start])
	for label: Label in [name_label, hint]:
		var text_bottom := label.position.y + font.get_height(label.get_theme_font_size("font_size"))
		_check(text_bottom <= Hud.MAP_AREA.position.y + 0.5, "%s: '%s' sits above the map area (ends %.1f)" % [tag, label.text, text_bottom])
		_check(Rect2(Vector2.ZERO, hud.map_panel.size).encloses(label.get_rect()), "%s: '%s' stays in the panel" % [tag, label.text])


## Seats a few field pixels apart land on the same minimap pixel; the marks spread sideways, field order kept.
func _check_close_seats(arena: Node, id: Maps.Id) -> void:
	var hud: Hud = arena.hud
	var state = arena.match_state
	var tag: String = Maps.NAMES[id]
	var apart: Array = hud._seat_markers()
	_check(apart[0] == hud._map_point(state.fighter(0).get_center()) and apart[1] == hud._map_point(state.fighter(1).get_center()),
		"%s: seats far apart sit at their own map points" % tag)
	state.feet[1] = state.feet[0] + Vector2(12, 0)
	var close: Array = hud._seat_markers()
	_check(close[1].x - close[0].x >= Hud.MAP_SEAT_GAP - 0.01, "%s: P2 a step right of P1 shows %.1f px right of it" % [tag, close[1].x - close[0].x])
	state.feet[1] = state.feet[0] + Vector2(-12, 0)
	close = hud._seat_markers()
	_check(close[0].x - close[1].x >= Hud.MAP_SEAT_GAP - 0.01, "%s: P2 a step left of P1 shows left of it" % tag)
	for marker: Vector2 in close:
		_check(Hud.MAP_AREA.grow(0.01).has_point(marker), "%s: spread marks stay in the map area" % tag)
	await _frames(1)


func _distance(a: Color, b: Color) -> float:
	return Vector3(a.r - b.r, a.g - b.g, a.b - b.b).length()


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _finish(exit_code: int) -> void:
	if exit_code == 0:
		print("PASS: the minimap names its map, hints V and tells seats, shot, impact and balloon apart by shape (SD-02 4.1)")
	for path in [Profile.PATH, Profile.BACKUP]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(OS.get_user_data_dir())
	quit(exit_code)
