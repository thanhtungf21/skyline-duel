extends SceneTree
const OUT = "res://captures/2026-12-04/vu-khi-gunny41/out/dan/"
class Board extends Node2D:
 var sprites: Array[ImageTexture] = []
 var bg: ImageTexture
 var mode := 0
 var phase := 0
 var reduced := false
 func _draw():
  draw_texture_rect(bg, Rect2(0, 0, 960, 540), false)
  var color := Color("#ffc84b") if mode == 0 else Color("#42dfff")
  var title := ("PHAO" if mode == 0 else "SAM SET") + (" / GIAM CHUYEN DONG" if reduced else " / POW BA VIEN")
  draw_rect(Rect2(12, 80, 270, 32), Color(0.03, 0.09, 0.18, 0.85))
  draw_string(ThemeDB.fallback_font, Vector2(20, 102), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
  var progress: float = [0.0, 0.38, 0.72, 1.0][phase]
  for lane in 3:
   var offset := float(lane - 1)
   var position := Vector2(225 + progress * 500, 350 - sin(progress * PI) * (110 + offset * 22) + offset * 12 * progress)
   if phase < 3:
    if reduced:
     draw_circle(position, 5, Color("#17284b"))
     draw_circle(position, 3, color)
     draw_circle(position, 1.5, Color.WHITE)
    else:
     var size := Vector2(45, 25)
     draw_texture_rect(sprites[mode], Rect2(position - size * Vector2(0.80, 0.50), size), false)
   else:
    if reduced:
     draw_arc(position, 9, 0, TAU, 24, color, 2.0)
    else:
     draw_circle(position, 5, Color.WHITE)
     draw_arc(position, 12, 0, TAU, 24, color, 2.0)
     for ray in 8:
      var d := Vector2.from_angle(TAU * ray / 8.0)
      draw_line(position+d*14, position+d*21, color, 2.0)
func _initialize(): call_deferred("run")
func run():
 var board=Board.new()
 for entry in [["phao-tia.png",Rect2i(500,0,1300,724)],["sam-set-tia.png",Rect2i(420,0,1450,724)]]:
  var img=Image.load_from_file(ProjectSettings.globalize_path(OUT+entry[0]))
  board.sprites.append(ImageTexture.create_from_image(img.get_region(entry[1])))
 var background=Image.load_from_file(ProjectSettings.globalize_path("res://captures/2026-12-04/sd07-hat-nhan/02-dan-dang-bay-960.png"))
 board.bg=ImageTexture.create_from_image(background)
 root.add_child(board)
 for size in [Vector2i(960,540),Vector2i(640,360)]:
  root.size=size
  root.content_scale_size=Vector2i(960,540)
  for mode in 2:
   board.mode=mode
   for reduced in [false,true]:
    board.reduced=reduced
    for phase in 4:
     board.phase=phase
     board.queue_redraw()
     for i in 3: await process_frame
     await RenderingServer.frame_post_draw
     var suffix = "giam" if reduced else "pow"
     root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT+"bay-%d-%s-%d-%d.png"%[mode,suffix,phase,size.x]))
 quit()
