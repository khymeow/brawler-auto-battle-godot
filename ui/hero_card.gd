extends Button

const Palette = preload("res://ui/arena_theme.gd")
var hero_id = ""
var hero_name = ""
var subtitle = ""
var portrait: Texture2D
var chosen = false
var accent = Palette.BLUE
var face: Font
var bold: Font
var hover_amount = 0.0

func _ready() -> void:
	# Keep Button.text for accessibility and the existing selection contract.
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		add_theme_color_override(key,Color(0,0,0,0))
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)

func _process(dt: float) -> void:
	var next = move_toward(hover_amount,1.0 if is_hovered() else 0.0,dt*8)
	if next != hover_amount:
		hover_amount = next
		queue_redraw()

func label(value: String, p: Vector2, font_size: int, color: Color, strong: bool = false, centered: bool = false) -> void:
	var use = bold if strong else face
	if centered:
		p.x -= use.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x/2
	if strong:
		draw_string_outline(use,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,4,Palette.INK)
	draw_string(use,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)

func _draw() -> void:
	if face == null:
		return
	var k = size.y/230.0
	var border = Palette.GOLD if chosen else (accent if is_hovered() or has_focus() else Palette.LINE)
	var fill = Palette.RAISED if is_hovered() else Palette.PANEL
	draw_style_box(Palette.box(fill,border,5 if chosen else 3,roundi(8*k)),Rect2(Vector2.ZERO,size))
	if size.x/size.y > 1.6:
		var center = Vector2(size.y*0.43,size.y*0.5)
		if portrait != null:
			var extent = size.y*0.77
			var dimensions = portrait.get_size()*extent/maxf(portrait.get_width(),portrait.get_height())
			draw_texture_rect(portrait,Rect2(center-dimensions/2-Vector2(0,4*hover_amount),dimensions),false)
		var x = size.y*0.84
		draw_line(Vector2(x-24,35),Vector2(x-24,size.y-35),Palette.LINE,1)
		label(Palette.role(hero_id),Vector2(x,size.y*0.26),28,accent)
		label(hero_name,Vector2(x,size.y*0.52),42,Palette.PAPER,true)
		label(subtitle,Vector2(x,size.y*0.74),23,Palette.MUTED)
		if chosen:
			var badge = Vector2(size.x-36,35)
			draw_circle(badge,16,Palette.GOLD)
			draw_polyline(PackedVector2Array([badge+Vector2(-7,0),badge+Vector2(-1,6),badge+Vector2(8,-6)]),Palette.INK,4,true)
		return
	draw_rect(Rect2(16*k,17*k,4*k,22*k),accent)
	label(Palette.role(hero_id),Vector2(30,33)*k,roundi(18*k),accent)
	var center = Vector2(size.x/2,size.y*0.46)
	var extent = size.y*0.48
	if portrait != null:
		var image_size = portrait.get_size()*extent/maxf(portrait.get_width(),portrait.get_height())
		var lift = -3*k*hover_amount
		draw_texture_rect(portrait,Rect2(center-image_size/2+Vector2(0,lift),image_size),false)
	draw_line(Vector2(22*k,size.y*0.73),Vector2(size.x-22*k,size.y*0.73),Palette.LINE,1*k)
	label(hero_name,Vector2(size.x/2,size.y*0.87),roundi(26*k),Palette.PAPER,true,true)
	if not subtitle.is_empty():
		label(subtitle,Vector2(size.x/2,size.y*0.96),roundi(15*k),Palette.MUTED,false,true)
	if chosen:
		var badge = Vector2(size.x-25*k,27*k)
		draw_circle(badge,13*k,Palette.GOLD)
		draw_polyline(PackedVector2Array([badge+Vector2(-6,0)*k,badge+Vector2(-1,5)*k,badge+Vector2(7,-5)*k]),Palette.INK,3*k,true)
