extends RefCounted
# Presentation constants only. No combat or session state lives here.
const INK = Color("0b1625")
const PANEL = Color("152b3c")
const RAISED = Color("203d50")
const LINE = Color("38566a")
const PAPER = Color("f4f3df")
const MUTED = Color("9ab6c4")
const BLUE = Color("64d8e9")
const RED = Color("ff8f7a")
const GOLD = Color("ffcd68")
const GREEN = Color("a6d985")

static func box(fill: Color, border: Color = LINE, width: int = 2, radius: int = 18, shadow: bool = true) -> StyleBoxFlat:
	var result = StyleBoxFlat.new()
	result.bg_color = fill
	result.border_color = border
	result.set_border_width_all(width)
	result.set_corner_radius_all(radius)
	result.set_content_margin_all(16)
	if shadow:
		result.shadow_color = Color(0.015,0.035,0.06,0.42)
		result.shadow_size = 7
		result.shadow_offset = Vector2(0,6)
	return result

static func button(control: Button, font: Font, size: int, primary: bool = false) -> void:
	control.add_theme_font_override("font",font)
	control.add_theme_font_size_override("font_size",size)
	control.add_theme_color_override("font_color",INK if primary else PAPER)
	control.add_theme_color_override("font_hover_color",INK if primary else PAPER)
	control.add_theme_color_override("font_pressed_color",INK)
	control.add_theme_color_override("font_disabled_color",MUTED.darkened(0.35))
	control.add_theme_stylebox_override("normal",box(GOLD if primary else PANEL,GOLD.lightened(0.15) if primary else LINE,2,16))
	control.add_theme_stylebox_override("hover",box(GOLD.lightened(0.12) if primary else RAISED,GOLD if primary else BLUE,3,16))
	control.add_theme_stylebox_override("pressed",box(GOLD.darkened(0.12) if primary else BLUE,GOLD if primary else BLUE,3,16,false))
	control.add_theme_stylebox_override("focus",box(Color(0,0,0,0),PAPER,3,16,false))
	control.add_theme_stylebox_override("disabled",box(INK,LINE.darkened(0.3),2,16,false))
	control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

static func role(id: String) -> String:
	return {"shelly":"近距爆发","edgar":"近战刺客","primo":"前排斗士","spike":"范围控场","tick":"地雷投手","gus":"护盾支援","mortis":"冲刺刺客","musketeer":"远程射手","musketeer_evolution":"觉醒路线","musketeer_hero":"精英路线"}.get(id,"英雄")

static func color(id: String) -> Color:
	if id in ["edgar","mortis","musketeer_evolution"]:
		return Color("b3a0ef")
	if id in ["spike","gus"]:
		return GREEN
	if id in ["primo","tick"]:
		return RED
	if id == "musketeer_hero":
		return GOLD
	return BLUE
