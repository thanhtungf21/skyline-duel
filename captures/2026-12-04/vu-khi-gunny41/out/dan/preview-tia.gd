extends SceneTree
const OUT = "res://captures/2026-12-04/vu-khi-gunny41/out/dan/"
class Board extends Node2D:
 var tex = []
 var bg: ImageTexture
 func _draw():
  draw_texture_rect(bg, Rect2(0,0,960,540), false, Color(1,1,1,0.45))
  draw_rect(Rect2(32,28,896,484),Color("#10223d"))
  draw_string(ThemeDB.fallback_font,Vector2(55,70),"DAN THUONG                         POW                       PHONG TO 4x",HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color.WHITE)
  var labels=["PHAO","LUU DAN","SAM SET"]
  for i in 3:
   var y=140+i*130
   draw_string(ThemeDB.fallback_font,Vector2(55,y-32),labels[i],HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color.WHITE)
   var sz=Vector2(30,16) if i!=1 else Vector2(15,18)
   draw_texture_rect(tex[i],Rect2(Vector2(160,y)-sz/2,sz),false)
   if i == 1:
    var bigger=Vector2(19,23)
    draw_texture_rect(tex[i],Rect2(Vector2(480,y)-bigger/2,bigger),false)
   else:
    for lane in 3:
     var pt=Vector2(475+lane*36,y+(lane-1)*20)
     draw_texture_rect(tex[i],Rect2(pt-sz/2,sz),false)
   draw_texture_rect(tex[i],Rect2(Vector2(765,y)-sz*2,sz*4),false)
func _initialize(): call_deferred("run")
func run():
 var board=Board.new()
 var files=["phao-tia.png","luu-dan.png","sam-set-tia.png"]
 var bounds=[Rect2i(500,0,1300,724),Rect2i(510,225,515,595),Rect2i(420,0,1450,724)]
 for i in 3:
  var img=Image.load_from_file(ProjectSettings.globalize_path(OUT+files[i]))
  board.tex.append(ImageTexture.create_from_image(img.get_region(bounds[i])))
 var bgimg=Image.load_from_file(ProjectSettings.globalize_path("res://captures/2026-12-04/sd07-hat-nhan/02-dan-dang-bay-960.png"))
 board.bg=ImageTexture.create_from_image(bgimg)
 root.add_child(board)
 for size in [Vector2i(960,540),Vector2i(640,360)]:
  root.size=size
  root.content_scale_size=Vector2i(960,540)
  board.queue_redraw()
  for i in 4: await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT+"preview-tia-%d.png"%size.x))
 quit()
