extends "res://battle/arena.gd"
var preview_projectile: ImageTexture
func _draw_projectile() -> void:
 var reduced: bool = Rig.reduced_motion
 var ammo = match_state.ammo
 var color := Color("#8cecff") if ammo == MatchRules.Ammo.FREEZE else Color("#8cf4cc")
 if not reduced:
  for index in range(1, trail.size()):
   var opacity := float(index + 1) / float(trail.size())
   for lane in trail[index]:
    if trail[index-1].has(lane):
     draw_line(trail[index-1][lane], trail[index][lane], Color(color,opacity*0.7), 1.6*opacity,true)
 for flight in match_state.flights:
  var point: Vector2 = flight.position
  var direction: Vector2 = flight.velocity.normalized()
  var normal := Vector2(-direction.y,direction.x)
  if reduced:
   draw_circle(point,6,Color("#17284b"))
   draw_circle(point,4,color)
  else:
   draw_set_transform(point,flight.velocity.angle(),Vector2.ONE)
   draw_texture_rect(preview_projectile,Rect2(-32,-10,40,20),false,Color(0.68,1.0,1.0,1.0))
   draw_set_transform_matrix(Transform2D.IDENTITY)
  if flight.ammo == MatchRules.Ammo.FREEZE:
   for i in 3:
    var axis := Vector2.from_angle(float(i)*PI/3.0)*5.0
    draw_line(point-axis,point+axis,Color.WHITE,1.3,true)
  elif flight.ammo == MatchRules.Ammo.TELEPORT:
   var p := PackedVector2Array([point+direction*7.0,point-direction*4.0+normal*4.0,point-direction*2.0,point-direction*4.0-normal*4.0])
   draw_colored_polygon(p,Color("#dcfff4"))
