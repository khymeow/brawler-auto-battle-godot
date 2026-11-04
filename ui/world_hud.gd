extends RefCounted
# Read-only world labels. No unit state, cooldown or targeting is changed here.
const P = preload("res://ui/arena_theme.gd")

func draw(v, b, f, p: Vector2, full: Rect2, wide: bool) -> void:
	var color = P.GREEN if f.slot == 0 or b.training != null else P.RED
	var has_energy: bool = wide and b.training == null and f in b.fighters and f.cubes > 0
	var y: float = p.y-f.config.collisionRadius-39
	# Keep the complete stack inside the arena at its upper edge.
	if p.y-f.config.collisionRadius < full.position.y+35 or (has_energy and y-110 < full.position.y):
		y = p.y+f.config.collisionRadius+(135 if has_energy else 88)
	else:
		y = maxf(y,full.position.y+58)
	var x = clampf(p.x,full.position.x+88,full.end.x-88)
	var label: String = f.label
	if f.owner != null:
		label = "迪克头部"
	elif b.training != null:
		label = "P%d %s" % [f.slot+1,f.config.displayName]
	elif wide and f.slot == 0:
		label = "P1 "+label
	v.shell.title(v,label,Vector2(x,y-43),24,color)
	v.shell.title(v,str(f.health),Vector2(x,y-16),28,P.PAPER)
	v.bar(Rect2(x-78,y-8,156,19),float(f.health)/f.max_health,color)
	if not f.shield.is_empty() and f.shield.current > 0:
		v.bar(Rect2(x-78,y+33,156,9),float(f.shield.current)/maxf(1,f.shield.initial),P.BLUE)
		var shield_text = "护盾 %d" % f.shield.current
		var label_width = v.bold.get_string_size(shield_text,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
		var shield_x = x+87 if x+87+label_width < full.end.x-6 else x-87-label_width
		v.shell.title(v,shield_text,Vector2(shield_x,y+7),20,P.BLUE,false)
	elif f.id == "mortis" and f.incoming < 1:
		v.shell.title(v,"减伤 %d%%" % roundi((1-f.incoming)*100),Vector2(x,y+40),20,P.GOLD)
	if f.id == "gus":
		for i in 3:
			var cell = Rect2(x-63+i*44,y+17,38,9)
			v.draw_rect(cell,P.RED if f.ghost_ready else (P.GOLD if i < f.ghost_hits else P.INK))
			v.draw_rect(cell,P.INK,false,2)
	elif f.id == "mortis":
		v.bar(Rect2(x-78,y+17,156,8),f.long_charge/f.config.mortisLongDashChargeDurationMs,P.GOLD)
	if has_energy:
		v.image("energy-cube",Vector2(x-19,y-85),Vector2(43,43))
		v.shell.title(v,str(f.cubes),Vector2(x+21,y-73),30,P.GREEN)
