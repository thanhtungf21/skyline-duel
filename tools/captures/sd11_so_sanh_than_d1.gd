extends SceneTree

## Capture scenario (docs/workflow/screenshots.md): compare front body lengths D1.2 (in game),
## D1.3 (temporary: D1.2 with the trousers stretched) and D1.4 under the style B head, on a sheet and
## on the lobby, bag and room intro. Candidate bodies are read at run time from captures/ into
## StyleB.front_body; nothing in art/ changes.
## Run with tools/capture-script.sh res://tools/captures/sd11_so_sanh_than_d1.gd [output-dir].
const PortraitRig = preload("res://equipment/avatar_rig.gd")
const StyleB = preload("res://equipment/style_b_art.gd")

const DIR := "res://captures/2026-12-04/phong-cach-b-demo/san-xuat/d1/"
const ORIGIN := Vector2(544, 1092)
# Name, body layer, boot soles on the 1705×2150 front canvas.
const VERSIONS := [
	["D1.2", "body_front_d12.png", 1714.0],
	["D1.3", "body_front_d13.png", 1787.0],
	["D1.4", "body_front_d14.png", 1877.0],
]
const PILOT := {"outfit": "outfit_male_pilot", "weapon": "weapon_cannon"}
const PILOT_CAP := {"outfit": "outfit_male_pilot", "hat": "hat_aviator", "weapon": "weapon_cannon"}
const PILOT_GLASSES := {"outfit": "outfit_male_pilot", "hat": "piece_outfit_male_pilot_hat",
	"glasses": "glasses_round", "weapon": "weapon_cannon"}
const SIZES := [Vector2i(960, 540), Vector2i(640, 360)]

var out_dir := ""
var bodies: Array[Texture2D] = []


func _initialize() -> void:
	call_deferred("_run")


func _use(index: int) -> void:
	StyleB.front_body = bodies[index]
	StyleB.front_body_origin = ORIGIN
	StyleB.front_sole_y = VERSIONS[index][2]


func _save(name: String, sizes: Array = SIZES) -> void:
	for size in sizes:
		root.size = size
		for frame in range(8):
			await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s-%d.png" % [out_dir, name, size.x]
		root.get_texture().get_image().save_png(path)
		print("Saved ", path)


func _redraw(node: Node) -> void:
	if node is CanvasItem:
		node.queue_redraw()
	for child in node.get_children():
		_redraw(child)


func _draw_sheet(sheet: Node2D, rigs: Array) -> void:
	sheet.draw_rect(Rect2(Vector2.ZERO, Vector2(960, 540)), Color("#9fd3f0"))
	sheet.draw_string(ThemeDB.fallback_font, Vector2(16, 22),
		"Thân nhìn thẳng: D1.2 (đang chạy) · D1.3 (tạm) · D1.4 — cỡ sảnh ×3,65; hàng dưới ×1,4",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#122436"))
	for look in range(rigs.size()):
		for version in range(VERSIONS.size()):
			_use(version)
			var x := 90.0 + look * 480.0 + version * 150.0
			var feet := Vector2(x, 340)
			sheet.draw_line(feet + Vector2(-60, 0), feet + Vector2(60, 0), Color("#3b5c74"), 1.0)
			rigs[look].draw(sheet, feet, 1.0, 26.0, 3.65, {"hide_shadow": true})
			rigs[look].draw(sheet, Vector2(x, 480), 1.0, 26.0, 1.4, {"hide_shadow": true})
			sheet.draw_string(ThemeDB.fallback_font, Vector2(x - 60, 362), VERSIONS[version][0],
				HORIZONTAL_ALIGNMENT_CENTER, 120, 12, Color("#122436"))
	_use(0)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if not args.is_empty() else "user://"
	for version in VERSIONS:
		var image := Image.load_from_file(ProjectSettings.globalize_path(DIR + version[1]))
		bodies.append(ImageTexture.create_from_image(image))

	var rigs := [PortraitRig.new(PILOT_CAP, Color.WHITE), PortraitRig.new(PILOT, Color.WHITE)]
	var sheet := Node2D.new()
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sheet.draw.connect(_draw_sheet.bind(sheet, rigs))
	root.add_child(sheet)
	await _save("01-bang")
	sheet.queue_free()

	var lobby = load("res://ui/lobby.tscn").instantiate()
	root.add_child(lobby)
	await process_frame
	for index in range(VERSIONS.size()):
		_use(index)
		_redraw(lobby)
		await _save("02-sanh-%s" % VERSIONS[index][0])
	lobby.player_menu.open("bag")
	lobby.player_menu.browser._set_bag_tab("clothes")
	for index in range(VERSIONS.size()):
		_use(index)
		_redraw(lobby)
		await _save("03-tui-%s" % VERSIONS[index][0])
	lobby.queue_free()
	await process_frame

	# The countdown runs into the match, so each version opens a fresh room.
	for index in range(VERSIONS.size()):
		_use(index)
		var hub = load("res://ui/hub.tscn").instantiate()
		hub.fighter_loadouts.assign([PILOT_GLASSES, PILOT_CAP])
		root.add_child(hub)
		await process_frame
		# Khiêu chiến countdown: the versus panel shows both fighters (P2 mirrored).
		hub._select_mode(2)
		hub.state.set_ready(1, true)
		hub._on_main_pressed()
		await _save("04-phong-gioi-thieu-%s" % VERSIONS[index][0])
		hub.queue_free()
		await process_frame
	_use(0)
	quit()
