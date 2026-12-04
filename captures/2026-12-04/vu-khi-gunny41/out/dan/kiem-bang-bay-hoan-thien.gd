extends SceneTree
const Rules=preload("res://battle/match_rules.gd")
const Rig=preload("res://equipment/battle_avatar.gd")
const OUT="res://captures/2026-12-04/vu-khi-gunny41/out/dan/"
var arena
func _initialize(): call_deferred("run")
func snap(label):
 for size in [Vector2i(960,540),Vector2i(640,360)]:
  root.size=size
  arena.queue_redraw()
  for i in 3: await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT+label+"-%d.png"%size.x))
 root.size=Vector2i(960,540)
func start_scene(reduced: bool):
 Rig.reduced_motion=reduced
 arena=load("res://battle/skyport.tscn").instantiate()
 arena.set_script(load(OUT+"bang-bay-chat-lieu-arena.gd"))
 arena.map_id=1
 var ice=Image.load_from_file(ProjectSettings.globalize_path(OUT+"bang-tang-bang.png"))
 var wind=Image.load_from_file(ProjectSettings.globalize_path(OUT+"bay-may-bay-sprite.png"))
 arena.preview_ice=ImageTexture.create_from_image(ice.get_region(Rect2i(455,180,1340,400)))
 arena.preview_wind=ImageTexture.create_from_image(wind.get_region(Rect2i(360,260,1050,430)))
 root.add_child(arena)
 await process_frame
 arena.match_state.wind=0.0
 arena.match_state.active=0
 arena._snap_camera()
func shoot(item: int):
 arena._toggle_item(item)
 arena.angle=45.0
 arena._start_charge(arena.ChargeSource.BUTTON)
 arena.power=0.45
 arena._release_charge(arena.ChargeSource.BUTTON)
func run():
 root.size=Vector2i(960,540)
 for reduced in [false,true]:
  var suffix="giam" if reduced else "thuong"
  await start_scene(reduced)
  shoot(Rules.Item.FREEZE)
  for i in 300:
   await physics_frame
   if arena.match_state.frozen[1]>0: break
  arena.set_physics_process(false)
  print("CHECK ice frozen=",arena.match_state.frozen[1])
  await snap("hoan-thien-bang-giam-giu-"+suffix)
  var pos: Vector2=arena.match_state.feet[1]+Vector2(0,-10)
  arena.match_state._apply_blast(pos,1.0,Rules.Ammo.NORMAL)
  arena._consume_events()
  print("CHECK ice thaw=",arena.preview_log," left=",arena.match_state.frozen[1])
  await snap("hoan-thien-bang-vo-"+suffix)
  arena.queue_free()
  await process_frame
  await start_scene(reduced)
  shoot(Rules.Item.TELEPORT)
  for i in 300:
   await physics_frame
   if "teleport:ok" in arena.preview_log or "teleport:invalid" in arena.preview_log: break
  arena.set_physics_process(false)
  print("CHECK bay ",arena.preview_log)
  await snap("hoan-thien-bay-dap-"+suffix)
  arena.preview_effects.clear()
  arena.match_state.terrain = []
  arena.match_state._teleport_to(Vector2(500,100))
  arena._consume_events()
  print("CHECK bay no ground log=",arena.preview_log," effects=",arena.preview_effects.size())
  assert("teleport:invalid" in arena.preview_log and arena.preview_effects.is_empty())
  arena.queue_free()
  await process_frame
 Rig.reduced_motion=false
 quit()
