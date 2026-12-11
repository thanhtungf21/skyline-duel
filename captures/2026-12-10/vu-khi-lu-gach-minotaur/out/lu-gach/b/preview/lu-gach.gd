extends Node2D
## Lớp hình bản nháp. Luật và bản đồ lấy từ game; mọi sprite Lu Gạch nằm trong captures.
const StyleB = preload("res://equipment/style_b_art.gd")
const Profile = preload("res://equipment/profile_avatar_art.gd")
const Catalog = preload("res://equipment/catalog.gd")

var art: Dictionary
var m: Dictionary
var state
var shooter := 0
var pose := "nghi"
var progress := 0.0
var frame_time := 0.0
var aim := 37.0
var is_pow := false
var boost := false
var reduced := false
var marker_mode := ""
var recent_blast := {}
var blast_age := 0.0
var rounds := {}
var snapshots: Array[Dictionary] = []
var look_pilot: Dictionary
var look_target: Dictionary


func setup() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var pilot := Catalog.starter()
	pilot.erase("hat")
	pilot.erase("glasses")
	look_pilot = Profile.look(pilot)
	look_target = Profile.look({"outfit": "outfit_male_wind_ninja", "hair": "hair_short"})


func vec(data: Array) -> Vector2:
	return Vector2(data[0], data[1])


func _sprite(key: String, at: Vector2, anchor: Vector2, draw_size: Vector2,
		rotation := 0.0, facing := 1.0, tint := Color.WHITE) -> void:
	var texture: Texture2D = art[key]
	draw_set_transform(at, rotation, Vector2(facing, 1.0))
	draw_texture_rect(texture, Rect2(-anchor / texture.get_size() * draw_size, draw_size), false, tint)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _length(key: String, at: Vector2, anchor: Vector2, long_side: float,
		rotation := 0.0, facing := 1.0, tint := Color.WHITE) -> void:
	var size: Vector2 = art[key].get_size()
	_sprite(key, at, anchor, size * (long_side / maxf(size.x, size.y)), rotation, facing, tint)


func _body(key: String, feet: Vector2, facing: float) -> void:
	var z: float = m.p2.ty_le_lop
	_sprite(key, feet, vec(m.p2.chan_lop) * z, art[key].get_size() / z, 0.0, facing)


func _ground(feet: Vector2, facing: float, look: Dictionary, frame: int) -> void:
	var actor := Profile.battle_space(Transform2D(0.0, Vector2(facing, 1), 0.0, feet))
	StyleB.draw_body(self, actor, frame, false, Color.WHITE, look.get("body", 0))
	StyleB.draw_head(self, actor, look, Color.WHITE, 0.0, "")
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _carry(feet: Vector2, facing: float) -> void:
	var offset := vec(m.p2.eo_bo) if pose.begins_with("bo-") else vec(m.p2.eo)
	var turn := (.10 if pose == "bo-a" else .04) * facing if pose.begins_with("bo-") else 0.0
	_length("lu-deo", feet + offset * Vector2(facing, 1), vec(m["lu-deo"].neo), m["lu-deo"].canh_dai,
			turn, facing)


func _held(feet: Vector2, facing: float, hand_key: String) -> void:
	var offset := vec(m.p2.tay[hand_key])
	var rotation := 0.0
	var tint := Color.WHITE
	var key := "lu-pow" if is_pow else "gach"
	var move_key: Dictionary = m[key]
	if pose == "go":
		offset = vec(m.p2.eo).lerp(Vector2(4, -14), progress)
	if pose == "rung" and not reduced:
		rotation = sin(TAU * frame_time * 8.0) * deg_to_rad(4.0) * facing
		var heat := lerpf(.88, 1.0, progress)
		tint = Color(1, heat, heat)
	_length(key, feet + offset * Vector2(facing, 1), vec(move_key.nam), move_key.canh_dai_cam,
			rotation, facing, tint)


func _actor(feet: Vector2, facing: float) -> void:
	var key := "nghi"
	match pose:
		"rut":
			key = "rut"
		"go":
			key = "chuyen" if progress >= .45 else "rut"
		"giu", "rung":
			key = "giu"
		"nha", "bay":
			key = "nha"
	if marker_mode == "dau":
		_body("vung-dau", feet, facing)
		return
	var holds := pose in ["rut", "go", "giu", "rung"]
	if marker_mode == "vat":
		if holds:
			_held(feet, facing, key)
		else:
			_carry(feet, facing)
		return
	var show_pack := not is_pow or pose in ["nghi", "bo-a", "bo-b", "deo-lai"]
	if show_pack:
		_carry(feet, facing)
	if pose.begins_with("bo-"):
		_ground(feet, facing, look_pilot, 1 if pose == "bo-a" else 2)
		return
	var supports := is_pow and (pose in ["giu", "rung"] or (pose == "go" and progress >= .92))
	if supports:
		_body("tay-do-sau", feet, facing)
	_body("than-" + key, feet, facing)
	if holds:
		_held(feet, facing, key)
		if supports:
			_body("tay-do-truoc", feet, facing)
		_body("tay-" + key, feet, facing)


func flight_angle(velocity: Vector2, facing: float, age: float, profile: Dictionary) -> float:
	var direction := Vector2(velocity.x * facing, velocity.y).angle()
	var spin := 0.0 if reduced else TAU * age * float(profile.vong_giay)
	return (direction + deg_to_rad(float(profile.get("goc_sprite", 0.0))) + spin) * facing


func _payload(flight: Dictionary, facing: float, age: float) -> void:
	var key := "lu-pow" if is_pow else "gach"
	var profile: Dictionary = m[key]
	var length: float = profile.canh_dai_bay
	var at: Vector2 = flight.position
	var heading: Vector2 = flight.velocity.normalized()
	var tail := length * (1.95 if is_pow else 2.15) * (.55 if reduced else 1.0)
	tail *= minf(1.0, age / .10)
	if tail > 0.0:
		_sprite("vet-bay", at, Vector2(96, 4), Vector2(tail, maxf(1.3, length * .12)), heading.angle())
	if boost:
		# Khe vòng bên phải đứng yên trong màn hình, độc lập góc xoay viên gạch.
		draw_arc(at, length * .73, deg_to_rad(23), deg_to_rad(337), 32, Color("#ffe173"), 1.25, true)
	_length(key, at, vec(profile.xoay), length, flight_angle(flight.velocity, facing, age, profile), facing)


func _blast() -> void:
	var suffix := "pow" if is_pow else "thuong"
	var timeline: Array = m.nhip["no_" + suffix]
	if blast_age >= timeline.back():
		return
	var frame := 0
	while frame < 3 and blast_age >= float(timeline[frame + 1]):
		frame += 1
	var widths := [52, 61, 66, 71] if is_pow else [34, 43, 53, 59]
	var key := "no-%s-%d" % [suffix, frame]
	var size: Vector2 = art[key].get_size()
	_length(key, recent_blast.point, Vector2(size.x * .5, size.y), widths[frame])


func _sprite_grid() -> void:
	# Lưới đo alpha Godot ở cỡ 640, 2 dạng × 360° × 2 hướng; mỗi ô 24 px.
	for row in 36:
		var key := "gach" if row < 18 else "lu-pow"
		var facing := -1.0 if row % 18 >= 9 else 1.0
		var profile: Dictionary = m[key]
		for col in 40:
			var deg := col + (row % 9) * 40
			var at := Vector2(col * 24 + 12, row * 24 + 12)
			_length(key, at, vec(profile.xoay), float(profile.canh_dai_bay) * 2.0 / 3.0,
				deg_to_rad(deg) * facing, facing)


func _draw() -> void:
	if art.is_empty():
		return
	if marker_mode == "luoi":
		_sprite_grid()
		return
	var facing: float = state.facing[shooter]
	_actor(state.feet[shooter], facing)
	if not marker_mode.is_empty():
		return
	_ground(state.feet[1 - shooter], -facing, look_target, 0)
	for flight in snapshots:
		var time_since_launch: float = maxf(0.0, frame_time - float(rounds.get(flight.round, frame_time)))
		_payload(flight, facing, time_since_launch)
	if not recent_blast.is_empty():
		_blast()
