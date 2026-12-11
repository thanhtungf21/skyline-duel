extends SceneTree
## Khung hình cho GIF Lựu Đạn: rút, giữ lực, thả, đạn bay, nổ. Thường (bom) và Pow (ngư lôi).
## Chạy: tools/capture-script.sh res://tools/captures/sd11_luu_dan_gif.gd captures/<ngày>/luu-dan-gif
## Ghép GIF: python3 captures/<ngày>/luu-dan-gif/ghep.py (script này tự ghi ghep.py cạnh khung).
const Rig = preload("res://equipment/battle_avatar.gd")
const WeaponArt = preload("res://equipment/battle_weapon_art.gd")
const Catalog = preload("res://equipment/catalog.gd")
const FONT = preload("res://art/fonts/baloo_extrabold.tres")

const SIZE := Vector2i(960, 540)
const FPS := 30.0
const ZOOM := 2.0
const CHARGE := 0.7
const GRAVITY := 260.0
const FEET := Vector2(60, 150)
const LAND_X := 230.0
const ANGLE := 45.0

var stage: SubViewport
var board: Board
var out_dir := ""


class Board extends Node2D:
	var rig: Rig
	var options := {}
	var shot := {}
	var trail: Array[Vector2] = []
	var blast := {}
	var title := ""
	var pow_shot := false

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE) / scale), Color("#1d3040"))
		draw_rect(Rect2(0, FEET.y, SIZE.x / scale.x, 200), Color("#3b5b4a"))
		draw_line(Vector2(0, FEET.y), Vector2(SIZE.x / scale.x, FEET.y), Color("#6f9a7e"), 1.0)
		draw_set_transform(Vector2(8, 16), 0.0, Vector2.ONE / scale.x)
		draw_string(FONT, Vector2.ZERO, title, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("#fff4da"))
		draw_set_transform_matrix(Transform2D.IDENTITY)
		rig.draw(self, FEET, 1.0, ANGLE, 1.0, options)
		for i in range(1, trail.size()):
			var alpha := float(i) / trail.size() * 0.9
			WeaponArt.flight_trail(self, "grenade", trail[i - 1], trail[i], alpha, false, 0.0, i, 0, i == trail.size() - 1, pow_shot)
		if not shot.is_empty():
			WeaponArt.shot(self, "grenade", shot.position, shot.velocity, 0, 1.0, pow_shot, false, false, shot.spin, false)
		if not blast.is_empty():
			WeaponArt.blast(self, "grenade", blast.point, blast.progress, 28.0, true, blast.age, false, pow_shot)
		if options.has("flash"):
			WeaponArt.launch_flash(self, "grenade", options.flash.point, options.flash.direction, options.flash.opacity,
				options.flash.age, false)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = ProjectSettings.globalize_path(args[0] if not args.is_empty() else "res://captures/luu-dan-gif")
	DirAccess.make_dir_recursive_absolute(out_dir)
	stage = SubViewport.new()
	stage.size = SIZE
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	board = Board.new()
	board.scale = Vector2.ONE * ZOOM
	board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	stage.add_child(board)
	for pow_shot: bool in [false, true]:
		await _clip(pow_shot)
	_write_assembler()
	quit(0)


func _clip(pow_shot: bool) -> void:
	var tag := "pow" if pow_shot else "thuong"
	var loadout := {"outfit": "outfit_male_pilot", "weapon": "weapon_grenade"}
	var rig := Rig.new(loadout, Color.WHITE)
	var timing: Vector3 = rig._timing("grenade")
	var launch := Vector2(Catalog.item("weapon_grenade").hold.launch_point[0], Catalog.item("weapon_grenade").hold.launch_point[1])
	var start := FEET + launch
	var flight := 2.0 * 0.0
	var velocity := Vector2(LAND_X - start.x, 0.0)
	# Parabola from the muzzle to LAND_X at ground level.
	var drop := FEET.y - start.y
	var vy := -150.0
	var airtime := (-vy + sqrt(vy * vy + 2.0 * GRAVITY * drop)) / GRAVITY
	velocity.x = (LAND_X - start.x) / airtime
	velocity.y = vy
	board.rig = rig
	board.pow_shot = pow_shot
	board.title = "Lựu Đạn · %s" % ("Pow (ngư lôi)" if pow_shot else "Thường (bom)")
	var frame := 0
	var dt := 1.0 / FPS
	# Phase 1: draw and hold with charge.
	var t := 0.0
	while t < CHARGE:
		rig._charge_age = t
		rig._draw_time = minf(t, timing.x)
		rig._fire = 99.0
		board.options = {"charging": true, "charge": t / CHARGE, "pow": pow_shot}
		await _shoot(tag, frame)
		frame += 1
		t += dt
	# Phase 2: release and flight.
	var age := 0.0
	var position := start
	var speed := velocity
	var spin := 0.0
	board.trail.clear()
	while true:
		rig._pow_held = pow_shot
		rig._fire = age
		rig._fire_angle = ANGLE
		board.options = {"charging": false, "charge": 0.0, "pow": pow_shot}
		if age < 0.12:
			board.options.flash = {"point": start, "direction": Vector2(cos(deg_to_rad(ANGLE)), -sin(deg_to_rad(ANGLE))),
				"opacity": 1.0 - age / 0.12, "age": age}
		board.shot = {"position": position, "velocity": speed, "spin": spin}
		await _shoot(tag, frame)
		frame += 1
		age += dt
		speed.y += GRAVITY * dt
		position += speed * dt
		spin += dt * 9.0
		board.trail.append(position)
		if board.trail.size() > 14:
			board.trail.pop_front()
		if position.y >= FEET.y:
			position.y = FEET.y
			break
	board.shot = {}
	# Phase 3: blast, then a short rest.
	var blast_age := 0.0
	var blast_len := 0.75 if pow_shot else 0.45
	while blast_age < blast_len + 0.1:
		rig._fire = age
		board.options = {"charging": false, "charge": 0.0, "pow": pow_shot}
		board.blast = {"point": position, "progress": minf(blast_age / blast_len, 1.0), "age": blast_age}
		await _shoot(tag, frame)
		frame += 1
		age += dt
		blast_age += dt
	board.blast = {}
	board.trail.clear()
	print("Đã ghi ", frame, " khung ", tag)


func _shoot(tag: String, frame: int) -> void:
	board.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	stage.get_texture().get_image().save_png(out_dir.path_join("%s-%03d.png" % [tag, frame]))


func _write_assembler() -> void:
	var file := FileAccess.open(out_dir.path_join("ghep.py"), FileAccess.WRITE)
	file.store_string("""import glob, sys, os
from PIL import Image
here = os.path.dirname(os.path.abspath(__file__))
for tag in ('thuong', 'pow'):
    frames = [Image.open(p).convert('RGB') for p in sorted(glob.glob(os.path.join(here, tag + '-*.png')))]
    frames = [f.quantize(128) for f in frames]
    frames[0].save(os.path.join(here, 'luu-dan-' + tag + '.gif'), save_all=True, append_images=frames[1:],
                   duration=33, loop=0, optimize=True)
    print(tag, len(frames))
""")
