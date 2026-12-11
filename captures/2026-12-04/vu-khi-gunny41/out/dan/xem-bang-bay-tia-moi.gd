extends SceneTree
const Rules=preload("res://battle/match_rules.gd")
const OUT="res://captures/2026-12-04/vu-khi-gunny41/out/dan/"
var arena
func _initialize(): call_deferred("run")
func snapshot(label):
 for size in [Vector2i(960,540),Vector2i(640,360)]:
  root.size=size
  arena.queue_redraw()
  for i in 3: await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT+label+"-%d.png"%size.x))
 root.size=Vector2i(960,540)
func run():
 root.size=Vector2i(960,540)
 arena=load("res://battle/skyport.tscn").instantiate()
 arena.set_script(load("/tmp/skyline_vet_bang_bay.gd"))
 arena.map_id=1
 var img=Image.load_from_file(ProjectSettings.globalize_path(OUT+"sam-set-tia.png"))
 arena.preview_projectile=ImageTexture.create_from_image(img.get_region(Rect2i(420,0,1450,724)))
 root.add_child(arena)
 await process_frame
 for case in [["bang",Rules.Item.FREEZE],["bay",Rules.Item.TELEPORT]]:
  arena.set_physics_process(true)
  arena._restart()
  arena.match_state.wind=0.0
  arena.match_state.active=0
  arena._snap_camera()
  arena._toggle_item(case[1])
  arena.angle=45.0
  arena._start_charge(arena.ChargeSource.BUTTON)
  arena.power=0.45
  arena._release_charge(arena.ChargeSource.BUTTON)
  for i in 30: await physics_frame
  arena.set_physics_process(false)
  print("CHECK ",case[0]," ammo=",arena.match_state.ammo," flights=",arena.match_state.flights.size())
  await snapshot(case[0]+"-tia-moi-dang-bay")
  arena.set_physics_process(true)
  for i in 300:
   await physics_frame
   if arena.match_state.phase != Rules.Phase.FLIGHT: break
  arena.set_physics_process(false)
  await snapshot(case[0]+"-tia-moi-sau-cham")
 quit()
