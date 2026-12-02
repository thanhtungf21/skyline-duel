extends Control

const UI = preload("res://ui/duel_ui.gd")
const Chibi = preload("res://battle/chibi_art.gd")
const ARENA := "res://battle/arena.tscn"

var play_button: Button


func _ready() -> void:
	var entry := UI.panel(self, Rect2(28, 49, 421, 357), Color("#162539", 0.96))
	UI.label(entry, Rect2(27, 27, 360, 24), "ĐẤU TỌA ĐỘ 1V1", 16, UI.P1)
	UI.label(entry, Rect2(24, 53, 371, 67), "Skyline Duel", 55)
	UI.label(entry, Rect2(28, 128, 355, 50), "Hai người luân phiên trên cùng thiết bị.", 17, UI.MUTED)
	play_button = UI.button(entry, Rect2(27, 192, 365, 56), "Vào trận  →", true)
	play_button.pressed.connect(_start_match)
	play_button.grab_focus()
	UI.label(entry, Rect2(28, 264, 365, 24), "↑ / ↓  Chỉnh góc     ·     Space  Giữ, thả để bắn", 15, UI.MUTED)
	UI.label(entry, Rect2(28, 298, 365, 25), "1  Tăng sát thương     ·     2  Bật khiên", 15, UI.MUTED)

	var footer := UI.panel(self, Rect2(28, 454, 904, 60))
	UI.label(footer, Rect2(16, 8, 257, 44), "Mái nhà lúc hoàng hôn", 20)
	UI.label(footer, Rect2(305, 8, 576, 44),
		"Xem hướng gió và bản đồ sân trước khi chọn góc, lực bắn.", 16, UI.MUTED)


func _start_match() -> void:
	get_tree().change_scene_to_file(ARENA)


func _draw() -> void:
	var left := Vector2(592, 427)
	var right := Vector2(851, 427)
	for index in range(15):
		var progress := index / 14.0
		var point := left.lerp(right, progress) + Vector2(0, -81 - sin(PI * progress) * 123)
		draw_circle(point, 4.5 if index == 7 else 2.5, Color("#fff0e6", 0.72), true, -1, true)
	Chibi.draw_fighter(self, left, 1.0, UI.P1, 47.0, Vector2.ZERO, true, 2.15)
	Chibi.draw_fighter(self, right, -1.0, UI.P2, 35.0, Vector2.ZERO, true, 2.15)
