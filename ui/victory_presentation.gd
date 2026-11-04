extends RefCounted

var registry: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/musketeer_presentation.json"))
var active: Dictionary = {}
var elapsed = 0.0

func resolve(f) -> Dictionary:
	var family: Dictionary = registry.families.get(f.config.get("family",""),{})
	if family.is_empty():
		return {"kind":"voice","sound":f.id+"_lead"}
	var form: String = f.musketeer.get("form","normal")
	var result: Dictionary = family.forms[form].duplicate()
	result.kind = family.kind
	result.form = form
	return result

func start(f) -> Dictionary:
	clear()
	active = resolve(f)
	return active

func clear() -> void:
	active.clear()
	elapsed = 0

func update(dt: float) -> void:
	elapsed += dt

func draw(v, wide: bool) -> void:
	if active.get("kind","") != "emote" or elapsed >= registry.bubbleDurationSeconds:
		return
	var entrance = clampf(elapsed/0.22,0,1)
	var exit = clampf((registry.bubbleDurationSeconds-elapsed)/0.22,0,1)
	var factor = (1-pow(1-entrance,3))*exit
	if factor <= 0:
		return
	var extent = (300 if wide else 225)*factor
	var center = Vector2(690,570) if wide else Vector2(540,610)
	var rect = Rect2(center-Vector2.ONE*extent/2,Vector2.ONE*extent)
	var border = v.style(Color("101c31"))
	border.border_color = Color("f5d478")
	border.set_border_width_all(5)
	v.draw_style_box(border,rect.grow(9))
	v.draw_colored_polygon(PackedVector2Array([center+Vector2(18,extent/2+7),center+Vector2(43,extent/2+32),center+Vector2(50,extent/2+7)]),Color("f5d478"))
	v.icon(active.texture,center,extent*0.9)
