extends RefCounted
## Waiting-room state (SD-02 room rework, concept approved 2026-12-09, docs/design/room-rework.md).
## Roles, seats, ready flags and the search/countdown phases live here, apart from the UI, so the
## network room of SD-06 can feed the same model. The local build has two players on one machine:
## player 0 is the host, player 1 is the guest in Khiêu chiến and the matched opponent in Trận đơn.

signal changed

enum Kind { SINGLE, PRACTICE, CHALLENGE }
enum Phase { WAITING, SEARCHING, COUNTDOWN }
enum Seat { PLAYER, OPEN, CLOSED }

const SEATS := 4
const HOST := 0
const GUEST := 1
const COUNTDOWN_SECONDS := 3
## Simulated matchmaking time for the local Trận đơn, in seconds.
const SEARCH_MIN := 2.0
const SEARCH_MAX := 4.0
const TEAM_NAMES := ["Đội Xanh", "Đội Cam"]
const PLAYER_NAMES := ["P1", "P2"]

var kind := Kind.SINGLE
var phase := Phase.WAITING
## Each seat: {state: Seat, player: int (-1 when empty)}. Seats 0–1 are Đội Xanh, 2–3 Đội Cam.
var seats: Array[Dictionary] = []
var ready := [false, false]
## Seconds spent searching, shown as mm:ss.
var searched := 0.0
## Seconds until the match is found; tests may shorten it.
var search_seconds := 3.0
var countdown := 0.0
## Maps Trận đơn can land on: every Maps.Id (battle/duel_map.gd), Rooftop to Wind Temple.
const MAP_COUNT := 5
## Map chosen when Trận đơn finds a match; -1 until then.
var found_map := -1
var rng := RandomNumberGenerator.new()


func _init(room_kind := Kind.SINGLE) -> void:
	rng.randomize()
	set_kind(room_kind)


static func team_of(seat: int) -> int:
	return seat / 2


func set_kind(room_kind: Kind) -> void:
	kind = room_kind
	phase = Phase.WAITING
	found_map = -1
	ready = [false, false]
	seats.clear()
	for seat in SEATS:
		seats.append({"state": Seat.CLOSED, "player": -1})
	_sit(0, HOST)
	match kind:
		Kind.SINGLE:
			# Inviting a friend needs the network room (SD-06): the second seat waits, the rest stay shut.
			seats[1].state = Seat.OPEN
		Kind.CHALLENGE:
			seats[1].state = Seat.OPEN
			_sit(2, GUEST)
			seats[3].state = Seat.OPEN
	changed.emit()


func _sit(seat: int, player: int) -> void:
	seats[seat] = {"state": Seat.PLAYER, "player": player}


func seat_of(player: int) -> int:
	for seat in SEATS:
		if seats[seat].player == player:
			return seat
	return -1


func players() -> Array[int]:
	var result: Array[int] = []
	for seat in seats:
		if seat.player >= 0:
			result.append(seat.player)
	result.sort()
	return result


func guests() -> Array[int]:
	return players().filter(func(player: int) -> bool: return player != HOST)


func team_size(team: int) -> int:
	var count := 0
	for seat in [team * 2, team * 2 + 1]:
		if seats[seat].player >= 0:
			count += 1
	return count


func open_seats() -> int:
	return seats.filter(func(seat: Dictionary) -> bool: return seat.state != Seat.CLOSED).size()


func busy() -> bool:
	return phase != Phase.WAITING


## A ready guest's weapon and items stay as the host sees them; a countdown locks everyone.
func loadout_locked(player: int) -> bool:
	if phase == Phase.COUNTDOWN:
		return true
	return player != HOST and ready[player]


## Why the host cannot start yet, or "" when Bắt đầu is live. Shown under the main button.
func block_reason() -> String:
	if kind == Kind.CHALLENGE:
		for team in 2:
			if team_size(team) == 0:
				return "%s chưa có người" % TEAM_NAMES[team]
	var waiting := guests().filter(func(player: int) -> bool: return not ready[player])
	if not waiting.is_empty():
		var done := players().size() - waiting.size()
		return "Chờ %s chuẩn bị · %d/%d sẵn sàng" % [PLAYER_NAMES[waiting[0]], done, players().size()]
	return ""


func can_start() -> bool:
	return phase == Phase.WAITING and block_reason().is_empty()


func set_ready(player: int, on: bool) -> void:
	if player == HOST or seat_of(player) < 0 or ready[player] == on:
		return
	if phase == Phase.SEARCHING or (phase == Phase.COUNTDOWN and kind != Kind.CHALLENGE):
		return
	ready[player] = on
	# Khiêu chiến: a guest who stops being ready halts the countdown.
	if not on and phase == Phase.COUNTDOWN:
		phase = Phase.WAITING
	changed.emit()


## The host changed map, stat rule or room kind: guests confirm again. Returns who was reset.
func settings_changed() -> Array[int]:
	var reset: Array[int] = []
	for player in guests():
		if ready[player]:
			ready[player] = false
			reset.append(player)
	if not reset.is_empty():
		changed.emit()
	return reset


## Host presses Bắt đầu. Trận đơn starts searching; Khiêu chiến counts down; practice returns true
## to launch at once.
func start() -> bool:
	if not can_start():
		return false
	match kind:
		Kind.PRACTICE:
			return true
		Kind.SINGLE:
			phase = Phase.SEARCHING
			searched = 0.0
			search_seconds = rng.randf_range(SEARCH_MIN, SEARCH_MAX)
		Kind.CHALLENGE:
			_begin_countdown()
	changed.emit()
	return false


## Host presses Hủy while searching. A found match cannot be cancelled.
func cancel() -> bool:
	if phase != Phase.SEARCHING:
		return false
	phase = Phase.WAITING
	searched = 0.0
	changed.emit()
	return true


## The match could not load (the wallet cannot pay): back to waiting, seats and ready flags kept.
func abort() -> void:
	if phase == Phase.WAITING:
		return
	phase = Phase.WAITING
	searched = 0.0
	countdown = 0.0
	found_map = -1
	changed.emit()


func _begin_countdown() -> void:
	phase = Phase.COUNTDOWN
	countdown = COUNTDOWN_SECONDS


## Advance the clock. Returns true when the countdown ends and the match should load.
func tick(delta: float) -> bool:
	match phase:
		Phase.SEARCHING:
			searched += delta
			if searched >= search_seconds:
				found_map = rng.randi_range(0, MAP_COUNT - 1)
				_begin_countdown()
				changed.emit()
		Phase.COUNTDOWN:
			countdown -= delta
			if countdown <= 0.0:
				countdown = 0.0
				return true
	return false


## The guest takes an empty seat (the Khiêu chiến way to change team). Ready resets.
func move_player(player: int, seat: int) -> bool:
	if kind != Kind.CHALLENGE or busy() or seat < 0 or seat >= SEATS or seats[seat].state != Seat.OPEN:
		return false
	var from := seat_of(player)
	if from < 0:
		return false
	seats[from] = {"state": Seat.OPEN, "player": -1}
	_sit(seat, player)
	ready[player] = false
	changed.emit()
	return true


## Đổi đội: move to the first open seat on the other team.
func switch_team(player: int) -> bool:
	var from := seat_of(player)
	if from < 0:
		return false
	var other := 1 - team_of(from)
	for seat in [other * 2, other * 2 + 1]:
		if seats[seat].state == Seat.OPEN:
			return move_player(player, seat)
	return false


## Host opens or closes an empty seat in Khiêu chiến.
func toggle_seat(seat: int) -> bool:
	if kind != Kind.CHALLENGE or busy() or seats[seat].player >= 0:
		return false
	seats[seat].state = Seat.CLOSED if seats[seat].state == Seat.OPEN else Seat.OPEN
	changed.emit()
	return true


static func clock(seconds: float) -> String:
	var whole := int(seconds)
	return "%02d:%02d" % [whole / 60, whole % 60]
