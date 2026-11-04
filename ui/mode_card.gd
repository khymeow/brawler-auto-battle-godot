extends Button
const Palette = preload("res://ui/arena_theme.gd")
var face: Font
var bold: Font
var portrait: Texture2D
var description = ""
var accent = Palette.GOLD
var number = "01"

func _ready() -> void:
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		add_theme_color_override(key,Color(0,0,0,0))
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)

func _draw() -> void:
	if face == null:
		return
	var rect = Rect2(Vector2.ZERO,size)
	draw_style_box(Palette.box(Palette.RAISED if is_hovered() else Palette.PANEL,accent if is_hovered() or has_focus() else Palette.INK,4,8),rect)
	draw_style_box(Palette.box(accent,accent,0,3,false),Rect2(0,22,6,size.y-44))
	var thumb = Rect2(26,22,114,size.y-44)
	draw_style_box(Palette.box(accent.darkened(0.74),accent.darkened(0.48),1,15,false),thumb)
	if portrait != null:
		var extent = thumb.size.y*0.95
		var image_size = portrait.get_size()*extent/maxf(portrait.get_width(),portrait.get_height())
		draw_texture_rect(portrait,Rect2(thumb.get_center()-image_size/2,image_size),false)
	draw_line(Vector2(5,4),Vector2(size.x-5,4),accent.darkened(0.3),4,true)
	draw_string_outline(bold,Vector2(171,66),text,HORIZONTAL_ALIGNMENT_LEFT,-1,42,5,Palette.INK)
	draw_string(bold,Vector2(171,66),text,HORIZONTAL_ALIGNMENT_LEFT,-1,42,Palette.PAPER)
	draw_string(face,Vector2(173,113),description,HORIZONTAL_ALIGNMENT_LEFT,-1,25,Palette.MUTED)
	draw_string(bold,Vector2(size.x-115,42),number,HORIZONTAL_ALIGNMENT_LEFT,-1,20,accent)
	var p = Vector2(size.x-59,size.y/2+13)
	draw_polyline(PackedVector2Array([p+Vector2(-8,-12),p,p+Vector2(-8,12)]),accent,5,true)
