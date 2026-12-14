extends SceneTree

## Waiting-room rules (docs/design/room-rework.md): roles, ready, empty team, search, countdown.
## Run with: godot --headless --path . --script res://tests/room_state.gd

const Room = preload("res://ui/room_state.gd")

var failed := false


func _initialize() -> void:
	_check_single()
	_check_challenge()
	_check_practice()
	if not failed:
		print("PASS: room roles, ready locks, empty team, search, cancel and countdown")
	quit(1 if failed else 0)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error("FAIL: " + message)


func _check_single() -> void:
	var room := Room.new(Room.Kind.SINGLE)
	_check(room.players() == [0] and room.seats[1].state == Room.Seat.OPEN and room.seats[3].state == Room.Seat.CLOSED,
		"Trận đơn seats the host, keeps one seat open and closes the rest")
	_check(room.can_start() and room.block_reason() == "", "A host alone can start Trận đơn")
	_check(not room.start() and room.phase == Room.Phase.SEARCHING, "Bắt đầu in Trận đơn starts searching")
	_check(not room.can_start() and not room.loadout_locked(0), "The host keeps the bag while searching")
	room.tick(1.2)
	_check(Room.clock(room.searched) == "00:01", "The search clock reads mm:ss")
	_check(room.cancel() and room.phase == Room.Phase.WAITING and room.searched == 0.0, "Hủy stops the search")
	room.start()
	room.search_seconds = 0.5
	_check(not room.tick(0.6) and room.phase == Room.Phase.COUNTDOWN and room.found_map in range(Room.MAP_COUNT),
		"A found match picks a map and counts down")
	_check(not room.cancel() and room.loadout_locked(0), "A found match cannot be cancelled and locks the bag")
	_check(not room.tick(2.0) and room.tick(1.1), "The countdown lasts three seconds")
	_check(Room.clock(65.0) == "01:05", "Minutes show past one minute")


func _check_challenge() -> void:
	var room := Room.new(Room.Kind.CHALLENGE)
	_check(room.players() == [0, 1] and Room.team_of(room.seat_of(1)) == 1 and room.open_seats() == 4,
		"Khiêu chiến opens 2v2 seats with P1 and P2 on opposite teams")
	_check(not room.can_start() and room.block_reason() == "Chờ P2 chuẩn bị · 1/2 sẵn sàng", "The host waits for the guest and says who")
	room.set_ready(1, true)
	_check(room.can_start() and room.loadout_locked(1) and not room.loadout_locked(0),
		"A ready guest unlocks Bắt đầu and locks the guest's bag only")
	_check(room.settings_changed() == [1] and not room.ready[1], "A host setting change un-readies guests")
	_check(room.switch_team(1) and room.team_size(1) == 0 and not room.ready[1], "Đổi đội moves the guest and resets ready")
	_check(room.players() == [0, 1] and room.seat_of(0) == 0 and room.block_reason() == "Đội Cam chưa có người",
		"Đổi đội moves the guest only, the head count stays two")
	room.set_ready(1, true)
	_check(not room.can_start() and room.block_reason() == "Đội Cam chưa có người", "An empty team blocks Bắt đầu")
	_check(room.move_player(1, 3) and room.team_size(1) == 1, "Clicking an open seat on the other team moves the guest")
	_check(room.toggle_seat(1) and room.seats[1].state == Room.Seat.CLOSED and not room.move_player(1, 1),
		"The host closes an empty seat and nobody can take it")
	_check(not room.toggle_seat(3), "An occupied seat cannot be closed")
	room.set_ready(1, true)
	room.start()
	_check(room.phase == Room.Phase.COUNTDOWN, "Khiêu chiến counts down without searching")
	room.set_ready(1, false)
	_check(room.phase == Room.Phase.WAITING, "A guest leaving ready halts the Khiêu chiến countdown")


func _check_practice() -> void:
	var room := Room.new(Room.Kind.PRACTICE)
	_check(room.players() == [0] and room.start(), "Practice launches at once")
