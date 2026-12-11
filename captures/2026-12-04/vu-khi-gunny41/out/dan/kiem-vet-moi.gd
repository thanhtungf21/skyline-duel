extends SceneTree
const Rules = preload("res://battle/match_rules.gd")
const Rig = preload("res://equipment/battle_avatar.gd")
const Catalog = preload("res://equipment/catalog.gd")
const OUT = "res://captures/2026-12-04/vu-khi-gunny41/out/dan/"
var arena
var overlay
class EffectLayer extends Node2D:
 var arena
 var tex: ImageTexture
 var reduced := false
 var effect_color := Color.WHITE
 func _process(_delta): queue_redraw()
 func _draw():
  if not arena or not arena.match_state: return
  for flight in arena.match_state.flights:
   if flight.ammo != Rules.Ammo.NORMAL: continue
   var point: Vector2 = flight.position
   var velocity: Vector2 = flight.velocity
   if reduced:
    draw_circle(point, 6, Color("#17284b"))
    draw_circle(point, 4, Color("#fff6d0"))
   else:
    draw_set_transform(point, velocity.angle(), Vector2.ONE)
    draw_texture_rect(tex, Rect2(-32,-10,40,20), false)
    draw_set_transform_matrix(Transform2D.IDENTITY)
  for blast in arena.blasts:
   var progress: float = 1.0 - blast.time / arena.IMPACT_DURATION
   var radius := 5.0 + progress * 16.0
   if reduced:
    draw_arc(blast.point, 10.0, 0.0, TAU, 24, effect_color, 2.0)
   else:
    draw_arc(blast.point, radius, 0.0, TAU, 24, effect_color, 2.0)
    for j in 6:
     var d := Vector2.from_angle(TAU * j / 6.0)
     draw_line(blast.point + d * radius, blast.point + d * (radius + 5.0), effect_color, 1.5, true)
func _initialize(): call_deferred("run")
func step(n):
 arena.set_physics_process(true)
 for i in n: await physics_frame
 arena.set_physics_process(false)
func capture(name):
 for size in [Vector2i(960,540),Vector2i(640,360)]:
  root.size=size
  arena.queue_redraw()
  overlay.queue_redraw()
  for i in 3: await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT+name+"-%d.png"%size.x))
 root.size=Vector2i(960,540)
func run():
 root.size=Vector2i(960,540)
 for weapon in ["cannon","lightning"]:
  for reduced in [false,true]:
   for use_pow in [false,true]:
    Rig.reduced_motion=reduced
    arena=load("res://battle/skyport.tscn").instantiate()
    arena.set_script(load("/tmp/skyline_trail_arena.gd"))
    arena.map_id=1
    arena.fair_mode=false
    var first=Catalog.starter()
    var second=Catalog.starter(1)
    first.weapon="weapon_"+weapon
    arena.fighter_loadouts.append(first)
    arena.fighter_loadouts.append(second)
    root.add_child(arena)
    await process_frame
    arena.set_physics_process(false)
    var file="phao-tia.png" if weapon=="cannon" else "sam-set-tia.png"
    var rect=Rect2i(500,0,1300,724) if weapon=="cannon" else Rect2i(420,0,1450,724)
    var img=Image.load_from_file(ProjectSettings.globalize_path(OUT+file))
    overlay=EffectLayer.new()
    overlay.arena=arena
    overlay.tex=ImageTexture.create_from_image(img.get_region(rect))
    arena.preview_projectile=overlay.tex
    arena.preview_kind=weapon
    overlay.reduced=reduced
    overlay.effect_color=Color("#ffbe38") if weapon=="cannon" else Color("#45e7ff")
    overlay.z_index=10
    overlay.visible=false
    arena.add_child(overlay)
    arena.match_state.wind=0.0
    arena.match_state.active=0
    if use_pow:
     arena.match_state.rage[0]=Rules.MAX_RAGE
     arena.match_state.rage_armed=true
    arena._snap_camera()
    arena.angle=45.0
    arena._start_charge(arena.ChargeSource.BUTTON)
    arena.power=0.45
    arena._release_charge(arena.ChargeSource.BUTTON)
    var suffix=("giam" if reduced else "thuong")+("-pow" if use_pow else "")
    await step(30)
    print("CHECK ",weapon," ",suffix," flights=",arena.match_state.flights.size()," id=",arena._volley_weapon())
    await capture("vet-moi-"+weapon+"-"+suffix+"-bay")
    arena.set_physics_process(true)
    for i in 400:
     await physics_frame
     if not arena.blasts.is_empty(): break
    arena.set_physics_process(false)
    print("CHECK ",weapon," ",suffix," impacts=",arena.blasts.size())
    await capture("vet-moi-"+weapon+"-"+suffix+"-cham")
    arena.queue_free()
    await process_frame
 Rig.reduced_motion=false
 quit()
