extends Node2D
## Weapon placement editor (SD-11). Open tools/weapon_fit_editor.tscn and press F6, or run
## `godot --path . res://tools/weapon_fit_editor.tscn`. Drag the handles on the zoomed poses; the
## bottom strip loops draw, aim and fire at game size. Ctrl+S writes equipment/weapon_fit.json.
## Guide: docs/workflow/weapon-fit-editor.md

const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")

const BACKGROUND := Color("#9fd3f0")
const PANEL := Color("#b9e0f5")
const INK := Color("#122436")
const GROUND := Color("#3b5c74")
const OUTFIT := "outfit_male_pilot"
const ZOOM := 5.0
const MUZZLE := Vector2(31, -17)
const HANDLE_RADIUS := 7.0
const KNOB_REACH := 12.0
# Defaults the battle rig uses when a weapon has no hand or brace in the fit file.
const DEFAULT_HAND := {"barrel": Vector2(-0.64, 0.24), "staff": Vector2(-0.68, 0.07)}
const DEFAULT_BRACE := Vector2(-0.43, 0.20)
const CANNON_BRACE := Vector2(-0.31, 0.27)
const PANELS := [
	{"title": "1 · Đeo lưng", "travel": 0.0, "feet": Vector2(165, 345)},
	{"title": "2 · Đang rút", "travel": 0.5, "feet": Vector2(480, 345)},
	{"title": "3 · Cầm ngắm", "travel": 1.0, "feet": Vector2(795, 345)},
]
const HANDLES := {
	"mount": ["Điểm đeo", Color("#e8543f")],
	"mount_turn": ["Xoay khi đeo", Color("#e8543f")],
	"side": ["Điểm giữa", Color("#7c4dd6")],
	"side_turn": ["Xoay khi rút", Color("#7c4dd6")],
	"hand": ["Tay cầm", Color("#1f9d55")],
	"brace": ["Tay đỡ", Color("#d68a00")],
}

var ids: Array[String] = []
var current := 0
var angle := 40.0
var rigs: Array = []
var anim_rigs: Array = []
var probes: Array = []
var dragging := ""
var dirty := false
var message := ""
var clock := 0.0


func _ready() -> void:
	for item: Dictionary in Catalog.options("weapon"):
		if WeaponArt.ITEMS.has(item.get("weapon_id", "")):
			ids.append(item.weapon_id)
	Rig.reduced_motion = false
	_select(max(ids.find("lightning"), 0))


func _select(index: int) -> void:
	current = clampi(index, 0, ids.size() - 1)
	var look := Catalog.fitting_look({"outfit": OUTFIT, "weapon": "weapon_" + ids[current]})
	rigs.clear()
	anim_rigs.clear()
	probes.clear()
	for panel in PANELS:
		rigs.append(Rig.new(look, Color.WHITE, 0.0))
		probes.append({})
	for size in [1.0, 2.0, 2.0]:
		anim_rigs.append(Rig.new(look, Color.WHITE, 0.0))
	var angles: Array = Catalog.weapon(look).get("combat", {}).get("angles", [20, 70])
	angle = clampf(angle, angles[0], angles[1])
	queue_redraw()


func _id() -> String:
	return ids[current]


func _fit() -> Dictionary:
	if not WeaponArt.fit.has(_id()):
		WeaponArt.fit[_id()] = {}
	return WeaponArt.fit[_id()]


func _process(delta: float) -> void:
	clock += delta
	for rig in anim_rigs:
		rig.advance(delta)
	queue_redraw()


# --- Drawing -------------------------------------------------------------------------------

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(960, 540)), BACKGROUND)
	var item := WeaponArt.item(_id())
	_text(Vector2(14, 22), "Chỉnh súng: %s (%s)   ·   góc %d°   ·   cỡ %.1f   ·   lật khi đeo: %s%s" % [
		_id(), item.get("style", ""), int(angle), item.get("size", 0.0),
		"bật" if item.get("carry_flip", false) else "tắt", "   ·   CHƯA LƯU" if dirty else ""], 14)
	_text(Vector2(14, 42), "1–9 chọn súng · ←/→ góc ngắm · +/− cỡ · F lật khi đeo · Ctrl+S lưu · Ctrl+R đọc lại tệp · Del bỏ chỉnh của súng này", 11)
	for index in range(PANELS.size()):
		_draw_panel(index)
	_draw_strip()
	if message != "":
		_text(Vector2(14, 530), message, 12)


func _draw_panel(index: int) -> void:
	var panel: Dictionary = PANELS[index]
	var feet: Vector2 = panel.feet
	draw_rect(Rect2(feet + Vector2(-148, -290), Vector2(296, 320)), PANEL)
	draw_line(feet + Vector2(-140, 0), feet + Vector2(140, 0), GROUND, 1.0)
	_text(feet + Vector2(-140, -272), panel.title, 13)
	var rig = rigs[index]
	_pose(rig, panel.travel)
	probes[index].clear()
	rig.fit_probe = probes[index]
	rig.draw(self, feet, 1.0, angle, ZOOM, {"charging": true, "muzzle": MUZZLE, "hide_shadow": true})
	rig.fit_probe = null
	draw_set_transform_matrix(Transform2D.IDENTITY)
	for handle in _handles(index):
		var label: Array = HANDLES[handle.key]
		if handle.has("from"):
			draw_line(handle.from, handle.at, label[1], 1.5, true)
		draw_circle(handle.at, HANDLE_RADIUS + 1.5, Color.WHITE, true, -1.0, true)
		draw_circle(handle.at, HANDLE_RADIUS, label[1], true, -1.0, true)
		if dragging == handle.key:
			draw_arc(handle.at, HANDLE_RADIUS + 4.0, 0, TAU, 24, INK, 1.5, true)
	var legend := Vector2(feet.x - 142, feet.y + 22)
	for handle in _handles(index):
		_text(legend, "● " + HANDLES[handle.key][0], 11, HANDLES[handle.key][1])
		legend.x += 96


## Game-size loop: draw, hold, fire, return; at 1× and 2×, facing both ways.
func _draw_strip() -> void:
	var cycle := fmod(clock, 2.6)
	var spots := [[Vector2(120, 505), 1.0, 1.0], [Vector2(330, 505), 2.0, 1.0], [Vector2(560, 505), 2.0, -1.0]]
	_text(Vector2(14, 402), "Cỡ game ×1, ×2 và quay trái, lặp rút → ngắm → bắn", 11)
	for index in range(spots.size()):
		var rig = anim_rigs[index]
		var timing: Vector3 = rig._timing(_id())
		var charging := cycle < 1.4
		rig._draw_time = clampf(cycle / 0.8, 0.0, 1.0) * timing.x if charging else 0.0
		rig._fire = INF if charging else cycle - 1.4
		rig._fire_angle = angle
		var spot: Array = spots[index]
		draw_line(spot[0] + Vector2(-60, 0), spot[0] + Vector2(60, 0), GROUND, 1.0)
		rig.draw(self, spot[0], spot[2], angle, spot[1], {"charging": charging, "muzzle": MUZZLE,
			"hide_shadow": true})
		draw_set_transform_matrix(Transform2D.IDENTITY)


func _pose(rig, travel: float) -> void:
	var timing: Vector3 = rig._timing(_id())
	# smoothstep(0, T, T / 2) is 0.5, so these land exactly on the panel's travel.
	rig._draw_time = timing.x * travel
	rig._fire = INF
	rig.time = 0.0


func _text(at: Vector2, value: String, size: int, color := INK) -> void:
	draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


# --- Handles -------------------------------------------------------------------------------

## Screen positions of the handles shown on one panel, from the rig's last probe.
func _handles(index: int) -> Array:
	var probe: Dictionary = probes[index]
	if probe.is_empty():
		return []
	var item := WeaponArt.item(_id())
	var out := []
	match index:
		0:
			var carry: Transform2D = probe.carry_local
			var mount: Transform2D = probe.mount
			out.append({"key": "mount", "at": carry * mount.origin})
			out.append({"key": "mount_turn", "from": carry * mount.origin,
				"at": carry * (mount.origin + Vector2.from_angle(mount.get_rotation()) * KNOB_REACH)})
		1:
			if probe["style"] == "hip":
				return out  # Thrown from the hip: the hand picks it straight from the back.
			var local: Transform2D = probe.local
			var side: Transform2D = probe.side
			out.append({"key": "side", "at": local * side.origin})
			out.append({"key": "side_turn", "from": local * side.origin,
				"at": local * (side.origin + Vector2.from_angle(side.get_rotation()) * KNOB_REACH)})
		2:
			if probe["style"] in DEFAULT_HAND:
				var local: Transform2D = probe.local
				var front: Transform2D = probe.front
				var size: Vector2 = probe.size
				out.append({"key": "hand", "at": local * (front * (size * item.get("hand", _default_hand(probe))))})
				out.append({"key": "brace", "at": local * (front * (size * item.get("brace", _default_brace())))})
	return out


func _default_hand(probe: Dictionary) -> Vector2:
	return DEFAULT_HAND[probe["style"]]


func _default_brace() -> Vector2:
	return CANNON_BRACE if _id() == "cannon" else DEFAULT_BRACE


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = _pick(get_local_mouse_position()) if event.pressed else ""
	elif event is InputEventMouseMotion and dragging != "":
		_drag(get_local_mouse_position())
	elif event is InputEventKey and event.pressed:
		_key(event)


func _pick(point: Vector2) -> String:
	var best := ""
	var best_distance := HANDLE_RADIUS * 2.0
	for index in range(PANELS.size()):
		for handle in _handles(index):
			var distance: float = point.distance_to(handle.at)
			if distance < best_distance:
				best_distance = distance
				best = handle.key
	return best


func _drag(point: Vector2) -> void:
	var fit := _fit()
	match dragging:
		"mount", "mount_turn":
			var probe: Dictionary = probes[0]
			var default: Transform2D = probe.mount_default
			var at: Vector2 = probe.carry_local.affine_inverse() * point
			fit.merge({"mount_turn": default.get_rotation(), "mount_shift": Vector2.ZERO})
			if dragging == "mount":
				fit.mount_shift = at - default.origin
			else:
				fit.mount_turn = (at - (default.origin + fit.mount_shift)).angle()
		"side", "side_turn":
			var probe: Dictionary = probes[1]
			var default: Transform2D = probe.side_default
			var shoulder: Vector2 = probe.shoulder
			var at: Vector2 = probe.local.affine_inverse() * point
			fit.merge({"side_turn": default.get_rotation(), "side_shift": default.origin - shoulder})
			if dragging == "side":
				fit.side_shift = at - shoulder
			else:
				fit.side_turn = (at - (shoulder + fit.side_shift)).angle()
		"hand", "brace":
			var probe: Dictionary = probes[2]
			fit.merge({"hand": _default_hand(probe), "brace": _default_brace()})
			var at: Vector2 = probe.local.affine_inverse() * point
			var front: Transform2D = probe.front
			fit[dragging] = (front.affine_inverse() * at) / probe.size
	dirty = true
	message = ""


func _key(event: InputEventKey) -> void:
	var fit := _fit()
	if event.ctrl_pressed and event.keycode == KEY_S:
		_clean_empty()
		var error := WeaponArt.save_fit()
		dirty = error != OK
		message = "Đã lưu equipment/weapon_fit.json" if error == OK else "Lỗi lưu: %s" % error_string(error)
	elif event.ctrl_pressed and event.keycode == KEY_R:
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(WeaponArt.FIT_PATH)) == OK:
			WeaponArt.fit = WeaponArt._parse_fit(json.data)
			dirty = false
			message = "Đã đọc lại tệp, bỏ các chỉnh chưa lưu"
	elif event.keycode >= KEY_1 and event.keycode <= KEY_9:
		_select(event.keycode - KEY_1)
	elif event.keycode == KEY_LEFT or event.keycode == KEY_RIGHT:
		angle += -1.0 if event.keycode == KEY_LEFT else 1.0
		_select(current)
	elif event.keycode in [KEY_EQUAL, KEY_PLUS, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT]:
		var step := 0.5 if event.keycode in [KEY_EQUAL, KEY_PLUS, KEY_KP_ADD] else -0.5
		fit.size = maxf(WeaponArt.item(_id()).size + step, 4.0)
		dirty = true
	elif event.keycode == KEY_F:
		fit.carry_flip = not WeaponArt.item(_id()).get("carry_flip", false)
		dirty = true
	elif event.keycode == KEY_DELETE:
		WeaponArt.fit.erase(_id())
		dirty = true
		message = "Đã bỏ mọi chỉnh của %s (Ctrl+S để lưu)" % _id()


func _clean_empty() -> void:
	for id: String in WeaponArt.fit.keys():
		if WeaponArt.fit[id].is_empty():
			WeaponArt.fit.erase(id)
