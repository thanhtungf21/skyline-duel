extends Control

const UI = preload("res://ui/duel_ui.gd")
const ARENA := "res://battle/arena.tscn"

var play_button: Button


func _ready() -> void:
	UI.label(self, Rect2(42, 74, 450, 75), "Skyline Duel", 56)
	UI.label(self, Rect2(45, 158, 420, 34), "Đấu tọa độ 1v1", 25, UI.P1)
	UI.label(self, Rect2(45, 202, 420, 28), "Hai người chơi thay phiên trên cùng thiết bị.", 18, UI.MUTED)
	play_button = UI.button(self, Rect2(45, 262, 244, 58), "Vào trận", true)
	play_button.pressed.connect(_start_match)
	play_button.grab_focus()

	var guide := UI.panel(self, Rect2(45, 365, 870, 125))
	UI.label(guide, Rect2(22, 12, 200, 26), "Cách chơi", 20)
	UI.label(guide, Rect2(22, 48, 430, 25), "↑ / ↓  hoặc  − / +   Chỉnh góc bắn", 18, UI.MUTED)
	UI.label(guide, Rect2(22, 79, 810, 25), "Giữ Space hoặc nút Bắn để tích lực, rồi thả. Xem chiều gió trước mỗi lượt.", 18, UI.MUTED)


func _start_match() -> void:
	get_tree().change_scene_to_file(ARENA)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#101e2b"))
	draw_rect(Rect2(500, 78, 415, 244), Color("#172f3e"))
	for x in range(520, 915, 30):
		draw_line(Vector2(x, 78), Vector2(x, 322), Color("#243c4b"))
	for y in range(98, 322, 30):
		draw_line(Vector2(500, y), Vector2(915, y), Color("#243c4b"))
	draw_line(Vector2(500, 281), Vector2(915, 281), UI.EDGE, 2)
	draw_rect(Rect2(548, 244, 27, 37), UI.P1)
	draw_rect(Rect2(838, 244, 27, 37), UI.P2)
	draw_rect(Rect2(680, 230, 52, 51), UI.EDGE)
	for index in range(13):
		var along := index / 12.0
		var point := Vector2(574.0 + 265.0 * along, 241.0 - sin(PI * along) * 109.0)
		draw_circle(point, 4.0 if index == 6 else 2.0, UI.P1)
