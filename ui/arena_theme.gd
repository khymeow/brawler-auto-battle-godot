extends RefCounted
# Presentation constants only. No combat or session state lives here.
const INK = Color("09142c")
const PANEL = Color("17458a")
const RAISED = Color("235aab")
const LINE = Color("0b2245")
const PAPER = Color("fff9ec")
const MUTED = Color("c1d4ef")
const BLUE = Color("64c9fc")
const RED = Color("ff696c")
const GOLD = Color("ffce32")
const GREEN = Color("88df41")

static func box(fill: Color, border: Color = INK, width: int = 3, radius: int = 8, shadow: bool = true) -> StyleBoxFlat:
	var result = StyleBoxFlat.new()
	result.bg_color = fill
	result.border_color = border
	result.set_border_width_all(width)
	result.set_corner_radius_all(mini(radius,10))
	result.set_content_margin_all(16)
	if shadow:
		result.shadow_color = Color(0.015,0.025,0.06,0.6)
		result.shadow_size = 2
		result.shadow_offset = Vector2(0,7)
	return result

static func button(control: Button, font: Font, size: int, primary: bool = false) -> void:
	control.add_theme_font_override("font",font)
	control.add_theme_font_size_override("font_size",size)
	control.add_theme_color_override("font_outline_color",INK)
	control.add_theme_constant_override("outline_size",0 if primary else 5)
	control.add_theme_color_override("font_color",INK if primary else PAPER)
	control.add_theme_color_override("font_hover_color",INK if primary else PAPER)
	control.add_theme_color_override("font_pressed_color",INK)
	control.add_theme_color_override("font_disabled_color",MUTED.darkened(0.35))
	control.add_theme_stylebox_override("normal",box(GOLD if primary else PANEL,INK,4,8))
	control.add_theme_stylebox_override("hover",box(GOLD.lightened(0.12) if primary else RAISED,PAPER if primary else BLUE,4,8))
	control.add_theme_stylebox_override("pressed",box(GOLD.darkened(0.12) if primary else BLUE,INK,4,8,false))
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
