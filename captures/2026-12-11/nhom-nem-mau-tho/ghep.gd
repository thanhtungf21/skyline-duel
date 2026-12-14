extends SceneTree
## Bản mẫu THÔ nhổm khi ném, ghép trong Godot từ mảnh thật của MB-19 (không sửa code game):
## chân = nửa sau torso.png đứng yên; nửa thân trên, tay xa/gần, vật cầm, lu đeo lưng xoay quanh hông;
## đầu (StyleB.draw_head) bám theo cổ, ngửa HEAD_TILT phần góc thân. Hàng 0° phải trùng BattleRig thật.
## Chạy: tools/capture-script.sh res://captures/2026-12-11/nhom-nem-mau-tho/ghep.gd <thư mục này>
const Rig = preload("res://equipment/battle_avatar.gd")
const HandLayer = preload("res://equipment/hand_layer.gd")
const StyleB = preload("res://equipment/style_b_art.gd")
const Profile = preload("res://equipment/profile_avatar_art.gd")
const Catalog = preload("res://equipment/catalog.gd")

const SIZE := Vector2i(440, 340)
const ZOOM := 4.0
const FEET := Vector2(230, 300)
const FPS := 50.0
const IDLE := 0.30
const CHARGE := 0.80
const AFTER := 0.50
const PIVOT := Vector2(-8.75, 0.0)  # hông (đơn vị bản đồ, gốc ở chân)
const HEAD_TILT := 0.15
const MAX := [0, 30, 60, 75]
const OUTFITS := {"phi-cong": {"outfit": "outfit_male_pilot"}, "nhan-gia": {"outfit": "outfit_male_wind_ninja"}}

var stage: SubViewport
var board: Board
var out_dir := ""


class Board extends Node2D:
	var rig: Rig
	var real := false
	var options := {}
	var look: Dictionary
	var hand: Dictionary
	var timing: Vector3
	var charging := false
	var age := 0.0
	var angle := 0.0  # độ, dương = nhổm lên

	func _draw() -> void:
		var feet := FEET / ZOOM
		if real:
			rig.draw(self, feet, 1.0, 45.0, 1.0, options)
			return
		var tint := Color.WHITE
		var body: int = look.body
		var w0 := Transform2D(0.0, feet)
		var turn := Transform2D(0.0, PIVOT) * Transform2D(-deg_to_rad(angle), Vector2.ZERO) * Transform2D(0.0, -PIVOT)
		var up := w0 * turn
		var entry := HandLayer.frame("throw", "draw" if charging else "fire", age, timing.y)
		var travel: float = entry.weapon_travel
		draw_set_transform_matrix(Transform2D.IDENTITY)
		# Lu ở lưng (Lu Gạch thường giữ lu, chỉ rút một viên).
		rig._draw_carried(self, "brick", up, Transform2D(-0.25, StyleB.back_mount()), "pack", tint, 0.0)
		HandLayer.draw_arm(self, up, body, entry.id, "xa", tint)
		_torso(w0, up, body, tint)
		var held := {}
		if travel >= 0.0 and (charging or travel >= 1.0):
			held = HandLayer.held_art("brick", hand, false)
			if not entry.id in HandLayer.WIND_UP:
				HandLayer.draw_held(self, up, held, hand, entry, travel, tint)
		HandLayer.draw_arm(self, up, body, entry.id, "gan", tint)
		if float(entry.travel) == 1.0 and HandLayer.has_fingers(entry.id):
			HandLayer.draw_arm(self, up, body, entry.id, "ngon", tint)
		if entry.effect.begins_with("swing"):
			HandLayer.draw_effect(self, up, entry.effect, HandLayer.throw_release(), tint)
		var neck := StyleB.neck()
		var moved := turn * neck
		var head := w0 * Transform2D(0.0, moved) * Transform2D(-deg_to_rad(angle) * HEAD_TILT, Vector2.ZERO) \
			* Transform2D(0.0, -neck)
		StyleB.draw_head(self, Profile.battle_space(head), look, tint, 0.0, "")
		if not held.is_empty() and entry.id in HandLayer.WIND_UP:
			HandLayer.draw_held(self, up, held, hand, entry, travel, tint)
		draw_set_transform_matrix(Transform2D.IDENTITY)

	## torso.png tách ở hông: phần chân vẽ theo w0, phần trên theo up.
	func _torso(w0: Transform2D, up: Transform2D, body: int, tint: Color) -> void:
		var data: Dictionary = HandLayer.DATA.data
		var r: Array = data.torso_rect
		var rect := Rect2(r[0], r[1], r[2], r[3])
		var texture: Texture2D = load(HandLayer.ROOT + data.bodies[str(body)] + "/torso.png")
		var size := texture.get_size()
		var cut := (PIVOT.x - rect.position.x) / rect.size.x
		var back := Rect2(rect.position, Vector2(rect.size.x * cut, rect.size.y))
		var front := Rect2(rect.position + Vector2(back.size.x, 0), Vector2(rect.size.x - back.size.x, rect.size.y))
		draw_set_transform_matrix(w0)
		draw_texture_rect_region(texture, back, Rect2(Vector2.ZERO, Vector2(size.x * cut, size.y)), tint)
		draw_set_transform_matrix(up)
		draw_texture_rect_region(texture, front, Rect2(Vector2(size.x * cut, 0), Vector2(size.x * (1 - cut), size.y)), tint)
		draw_set_transform_matrix(Transform2D.IDENTITY)


func _initialize() -> void:
	call_deferred("_run")


static func ease01(u: float) -> float:
	u = clampf(u, 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)


## 0..1: nhổm từ lúc ngắm tới lấy đà, giữ qua nhả và theo đà, hạ xuống ở pha thu.
static func lift(t: float) -> float:
	if t < IDLE:
		return 0.0
	if t < IDLE + CHARGE:
		return ease01((t - IDLE - 0.12) / 0.16)
	return 1.0 - ease01((t - IDLE - CHARGE - 0.10) / 0.22)


func _run() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	stage = SubViewport.new()
	stage.size = SIZE
	stage.transparent_bg = true
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	board = Board.new()
	board.scale = Vector2.ONE * ZOOM
	board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	stage.add_child(board)
	var hand: Dictionary = Catalog.item("weapon_brick").hold.hand
	for name: String in OUTFITS:
		var loadout: Dictionary = OUTFITS[name].duplicate()
		loadout.weapon = "weapon_brick"
		for top in [-1, 30, 60, 75]:  # -1 = BattleRig thật để đối chiếu hàng 0°
			var tag := "that" if top < 0 else str(top)
			DirAccess.make_dir_recursive_absolute(out_dir.path_join("ghep/%s/%s" % [name, tag]))
			var frame := 0
			var t := 0.0
			while t < IDLE + CHARGE + AFTER - .0001:
				var rig := Rig.new(loadout, Color.WHITE)
				board.rig = rig
				board.real = top < 0
				board.look = Profile.look(loadout)
				board.hand = hand
				board.timing = rig._timing("brick")
				board.charging = t >= IDLE and t < IDLE + CHARGE
				board.age = t - IDLE if board.charging else (t - IDLE - CHARGE if t >= IDLE + CHARGE else 99.0)
				if t < IDLE:
					board.charging = false
					board.age = 99.0
				board.angle = maxf(top, 0) * lift(t)
				if board.real:
					if t < IDLE:
						rig._fire = 99.0
						board.options = {"charging": false, "pow": false, "hide_shadow": true}
					elif board.charging:
						rig._charge_age = board.age
						rig._draw_time = minf(board.age, board.timing.x)
						rig._fire = 99.0
						board.options = {"charging": true, "charge": board.age / CHARGE, "pow": false, "hide_shadow": true}
					else:
						rig._fire = board.age
						rig._fire_angle = 45.0
						board.options = {"charging": false, "pow": false, "hide_shadow": true}
				board.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				stage.get_texture().get_image().save_png(out_dir.path_join("ghep/%s/%s/%03d.png" % [name, tag, frame]))
				frame += 1
				t += 1.0 / FPS
			print(name, " ", tag, ": ", frame)
	quit(0)
