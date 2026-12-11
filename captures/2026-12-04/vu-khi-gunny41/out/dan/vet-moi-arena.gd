extends "res://battle/arena.gd"
var preview_projectile: ImageTexture
var preview_kind := "cannon"
func _draw_projectile() -> void:
 var reduced: bool = Rig.reduced_motion
 var base := Color("#ff9d31") if preview_kind == "cannon" else Color("#59e9ff")
 if not reduced:
  for index in range(1, trail.size()):
   var alpha := float(index + 1) / float(trail.size())
   for lane in trail[index]:
    if not trail[index - 1].has(lane): continue
    var a: Vector2 = trail[index - 1][lane]
    var b: Vector2 = trail[index][lane]
    draw_line(a, b, Color(base, alpha * 0.60), 2.2 * alpha, true)
    if index % 3 == 0:
     draw_circle(b, 1.4 * alpha, Color("#fff5cf", alpha * 0.8))
 for flight in match_state.flights:
  if flight.ammo != MatchRules.Ammo.NORMAL:
   draw_circle(flight.position, 4.0, Color("#ffffff"))
   continue
  if reduced:
   draw_circle(flight.position, 6.0, Color("#17284b"))
   draw_circle(flight.position, 4.0, base)
   draw_circle(flight.position, 2.0, Color.WHITE)
  else:
   draw_set_transform(flight.position, flight.velocity.angle(), Vector2.ONE)
   draw_texture_rect(preview_projectile, Rect2(-32,-10,40,20), false)
   draw_set_transform_matrix(Transform2D.IDENTITY)
