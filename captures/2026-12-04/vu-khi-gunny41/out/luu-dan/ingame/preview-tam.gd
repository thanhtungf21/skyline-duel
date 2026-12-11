extends SceneTree
const BattleRig = preload("res://equipment/battle_avatar.gd")
const IMAGE_PATH = "res://captures/2026-12-04/vu-khi-gunny41/out/luu-dan/ingame/luu-dan-sprite.png"
class DraftRig extends BattleRig:
 var texture: ImageTexture
 func _init(loadout: Dictionary, tint: Color):
  super(loadout, tint)
  var img = Image.load_from_file(ProjectSettings.globalize_path(IMAGE_PATH))
  texture = ImageTexture.create_from_image(img.get_region(Rect2i(395, 75, 745, 890)))
 func _weapon_size(_id: String) -> Vector2:
  return Vector2(13, 15.53)
 func _weapon_sprite(canvas: CanvasItem, _id: String, transform: Transform2D, pivot: Vector2, tint: Color) -> void:
  var size = _weapon_size(_id)
  var draw_transform = transform
  canvas.draw_set_transform_matrix(draw_transform)
  canvas.draw_texture_rect(texture, Rect2(-size * pivot, size), false, tint)
 func _mount(p: Dictionary, style: String) -> Transform2D:
  var base = super._mount(p, style)
  return Transform2D(-0.95, p.get("back_mount", base.origin) + Vector2(-1.0, -2.0))
 func _draw_action_unused(canvas: CanvasItem, p: Dictionary, local: Transform2D, id: String, style: String, transfer: Transform2D, travel: float, front: Transform2D, tip: Vector2, direction: Vector2, charging: bool, fired: bool) -> void:
  var size = _weapon_size(id)
  var settled = smoothstep(0.64, 1.0, travel)
  var pivot = Vector2(0.93, 0.48)
  var adjust = size * (pivot - Vector2(0.5, 0.55)) * (1.0 - settled)
  var render = transfer.translated_local(adjust)
  var grip = render * (size * Vector2(-0.58, 0.22))
  var support = render * (size * Vector2(-0.24, 0.08))
  var far_palm = p.far_palm.lerp(support, smoothstep(0.48, 0.84, travel))
  var near_palm = p.palm.lerp(grip, smoothstep(0.26, 0.52, travel))
  _draw_prone_arm(canvas, p, far_palm, true, p.tint.darkened(0.15))
  _weapon_sprite(canvas, id, local * render, pivot, p.tint)
  _draw_prone_arm(canvas, p, near_palm, false, p.tint)
  canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
 func _draw_carried(canvas: CanvasItem, id: String, local: Transform2D, mount: Transform2D, style: String, tint: Color) -> void:
  _weapon_sprite(canvas, id, local * mount, Vector2(0.5, 0.55), tint)
  _draw_strap(canvas, PackedVector2Array([Vector2(-1, -4), Vector2(0, 0), Vector2(1, 4)]), tint)
class Sheet extends Node2D:
 var rigs = []
 func _draw():
  draw_rect(Rect2(0,0,960,540), Color("#b5ddf3"))
  draw_rect(Rect2(0,420,960,120), Color("#92bc79"))
  for i in 8:
   var col = i % 4
   var row = i / 4
   var feet = Vector2(135+col*225,185+row*235)
   var face = 1.0 if row == 0 else -1.0
   var opts = {"charging": col == 1 or col == 2}
   rigs[i].draw(self, feet, face, 35.0, 2.0, opts)
   var labels = ["DEO", "RUT", "NGAM", "BAN"]
   draw_string(ThemeDB.fallback_font, feet + Vector2(-70,38), labels[col], HORIZONTAL_ALIGNMENT_CENTER, 140, 16, Color("#17284b"))
func _initialize():
 call_deferred("run")
func run():
 var sheet=Sheet.new()
 for i in 8:
  var rig=DraftRig.new({"outfit":"outfit_male_pilot", "hat":"hat_aviator", "weapon":"weapon_grenade"}, Color.WHITE)
  var col = i % 4
  if col == 1:
   rig.advance_weapon(0.13,true)
  if col == 2 or col == 3:
   for j in 30: rig.advance_weapon(0.02,true)
  if col == 3:
   rig.play_fire(35.0)
  sheet.rigs.append(rig)
 root.add_child(sheet)
 for size in [Vector2i(960,540),Vector2i(640,360)]:
  root.size=size
  root.content_scale_size=Vector2i(960,540)
  sheet.queue_redraw()
  for i in 4: await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/home/f1/Documents/dev/skyline-duel/captures/2026-12-04/vu-khi-gunny41/out/luu-dan/ingame/preview-deo-cheo-%d.png" % size.x)
 quit()
