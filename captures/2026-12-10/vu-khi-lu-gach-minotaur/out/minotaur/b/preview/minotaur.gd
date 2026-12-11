extends Node2D
## Lớp hình bản nháp. Luật và bản đồ lấy từ game; mọi sprite Minotaur nằm trong captures.
const StyleB = preload("res://equipment/style_b_art.gd")
const Profile = preload("res://equipment/profile_avatar_art.gd")
const Catalog = preload("res://equipment/catalog.gd")
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")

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
var lightning := false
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
	var crawling := pose.begins_with("bo-")
	var offset := vec(m.p2.eo_bo if crawling else m.p2.eo)
	var tilt := float(m.p2.nghieng_deo)
	if crawling:
		tilt += 5.7 if pose == "bo-a" else 2.3
	var profile: Dictionary = m["bua-deo"]
	_length("bua-deo", feet + offset * Vector2(facing, 1), vec(profile.neo),
		profile.canh_dai, deg_to_rad(tilt) * facing, facing)


func _weapon_in_hand(key: String, hand: Vector2, tilt: float, facing: float, alpha := 1.0) -> void:
	var profile: Dictionary = m[key]
	_length(key, hand, vec(profile.nam), profile.canh_dai_cam,
		deg_to_rad(tilt) * facing, facing, Color(1, 1, 1, alpha))


func _held(feet: Vector2, facing: float, hand_key: String) -> void:
	var hand := feet + vec(m.p2.tay[hand_key]) * Vector2(facing, 1)
	match pose:
		"rut":
			_weapon_in_hand("bua", hand, m.p2.nghieng_rut, facing)
		"vung":
			_weapon_in_hand("bua", hand, -120.0, facing)
		"gio":
			_weapon_in_hand("bua", hand, -55.0, facing)
		"hoa":
			_weapon_in_hand("dau-bo-pow", hand, -32.0, facing, progress)
			_weapon_in_hand("bua", hand, -32.0, facing, 1.0 - progress)
		"giu":
			_weapon_in_hand("dau-bo-pow" if is_pow else "bua", hand, 0.0, facing)


func _actor(feet: Vector2, facing: float) -> void:
	var key := "nghi"
	match pose:
		"rut", "vung", "gio", "giu":
			key = pose
		"hoa":
			key = "gio"
		"nha", "bay":
			key = "nha"
	var holds := pose in ["rut", "vung", "gio", "hoa", "giu"]
	if marker_mode == "dau":
		_body("vung-dau", feet, facing)
		return
	if marker_mode == "vat":
		if holds:
			_held(feet, facing, key)
		else:
			_carry(feet, facing)
		return
	if pose in ["nghi", "bo-a", "bo-b", "deo-lai"]:
		_carry(feet, facing)
	if pose.begins_with("bo-"):
		_ground(feet, facing, look_pilot, 1 if pose == "bo-a" else 2)
		return
	_body("than-" + key, feet, facing)
	if holds:
		_held(feet, facing, key)
		_body("tay-" + key, feet, facing)
	if is_pow and pose in ["nha", "bay"] and frame_time < float(m.nhip.chem):
		var opacity := 1.0 - frame_time / float(m.nhip.chem)
		var at := feet + Vector2(25 * facing, -12)
		var cut_size: Vector2 = art["vet-chem"].get_size()
		_sprite("vet-chem", at, vec(m["vet-chem"].neo), cut_size * float(m["vet-chem"].ty_le),
			0.0, facing, Color(1, 1, 1, opacity))


func flight_angle(velocity: Vector2, facing: float, age: float, profile: Dictionary) -> float:
	var direction := Vector2(velocity.x * facing, velocity.y).angle()
	var spin := 0.0 if reduced else TAU * age * float(profile.vong_giay)
	return (direction + deg_to_rad(float(profile.get("goc_sprite", 0.0))) + spin) * facing


func _payload(flight: Dictionary, facing: float, age: float) -> void:
	var key := "dau-bo-pow" if is_pow else "bua"
	var profile: Dictionary = m[key]
	var length: float = profile.canh_dai_bay
	var at: Vector2 = flight.position
	var heading: Vector2 = flight.velocity.normalized()
	var tail := length * 1.65 * (.55 if reduced else 1.0)
	tail *= minf(1.0, age / .10)
	if tail > 0.0:
		var trail := "vet-bay-pow" if is_pow else "vet-bay-thuong"
		_sprite(trail, at, Vector2(96, 4), Vector2(tail, maxf(1.3, length * .12)), heading.angle())
	if boost:
		# Khe vòng bên phải đứng yên trong màn hình, độc lập góc xoay viên gạch.
		draw_arc(at, length * .66, deg_to_rad(28), deg_to_rad(334), 32, Color("#ffe173"), 1.25, true)
	_length(key, at, vec(profile.xoay), length, flight_angle(flight.velocity, facing, age, profile), facing)


func _blast() -> void:
	var suffix := "pow" if is_pow else "thuong"
	var timeline: Array = m.nhip["no_" + suffix]
	if blast_age >= timeline.back():
		return
	var frame := 0
	while frame < 3 and blast_age >= float(timeline[frame + 1]):
		frame += 1
	var widths := [32, 46, 55, 59] if is_pow else [31, 49, 55, 59]
	var key := "no-%s-%d" % [suffix, frame]
	var size: Vector2 = art[key].get_size()
	_length(key, recent_blast.point, Vector2(size.x * .5, size.y * .9), widths[frame])


func _sprite_grid() -> void:
	# Lưới đo alpha Godot ở cỡ 640, 2 dạng × 360° × 2 hướng; mỗi ô 24 px.
	for row in 36:
		var key := "bua" if row < 18 else "dau-bo-pow"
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
		if lightning:
			if blast_age < .46:
				WeaponArt.blast(self, "lightning", recent_blast.point, blast_age / .46,
					recent_blast.crater, recent_blast.terrain_hit, blast_age, false, false)
		else:
			_blast()
