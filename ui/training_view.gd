extends RefCounted
const P = preload("res://ui/arena_theme.gd")

func selection(v) -> void:
	v.shell.title(v,"训练营 · 组建你的队伍",Vector2(1920,120),66)
	v.text("同队协作  /  自动复活  /  自由演示技能",Vector2(1920,205),36,P.MUTED,true)
	v.shell.panel(v,Rect2(2440,340,1190,1240))
	v.shell.badge(v,"挑战目标 · 国王塔",Rect2(2630,385,800,77),P.GOLD,37)
	v.icon("training-arena",Vector2(3020,960),1050)
	v.text("28,000 生命  ·  220 基础伤害",Vector2(3020,1515),32,P.MUTED,true)
	var names: Array = []
	for id in v.app.session.training_roster:
		names.append(v.app.session.data[id].displayName)
	v.shell.panel(v,Rect2(190,1630,3440,205))
	v.shell.badge(v,"队伍 %d / 9" % names.size(),Rect2(230,1662,340,70),P.GREEN,32)
	v.text(" / ".join(names) if not names.is_empty() else "点击上方角色卡片组建队伍",Vector2(625,1710),31,P.PAPER)
	v.text("火枪手均以普通形态入场，满足条件后觉醒或成为精英。",Vector2(235,1790),30,P.MUTED)

func tower(v, b) -> void:
	var t = b.training.tower
	var c: Dictionary = t.config
	var tint = Color(1.7,1.7,1.7) if v.fx.flashes.has(t.uid) else Color.WHITE
	if t.alive():
		# Art is taller than its floor footprint; base centered at collision anchor.
		v.image("training-king",t.pos+Vector2(0,-50),Vector2(c.displayWidth,c.displayHeight),0,tint)
		v.bar(Rect2(t.pos+Vector2(-155,145),Vector2(310,20)),float(t.health)/t.max_health,v.RED)
		v.shell.title(v,"国王塔  %d" % t.health,t.pos+Vector2(0,205),30,Color.WHITE)
	else:
		# Original procedural rubble, not an official destruction animation.
		for i in 9:
			var p: Vector2 = t.pos+Vector2.from_angle(i*2.4)*(35+i*8)
			v.draw_rect(Rect2(p,Vector2(27+i%3*8,18)),Color("785e50"))

func hud(v, b) -> void:
	var t = b.training.tower
	v.shell.panel(v,Rect2(650,25,2510,200))
	v.icon("training-crown",Vector2(760,116),130)
	v.shell.title(v,"国王塔",Vector2(870,90),42,P.GOLD,false)
	v.bar(Rect2(870,125,1550,35),float(t.health)/t.max_health,v.RED)
	v.text("%d / %d" % [t.health,t.max_health],Vector2(2480,156),35,Color.WHITE)
	v.shell.badge(v,"训练营",Rect2(180,45,330,74),P.GREEN,34)
	v.text("%.1f 秒 · 同队作战" % (b.elapsed/1000),Vector2(180,182),27,P.MUTED)
	var count: int = b.fighters.size()-1
	var width = minf(685,3420.0/mini(5,count))
	for i in count:
		var f = b.fighters[i]
		var origin = Vector2(180+(i%5)*width,1660+(i/5)*145)
		v.draw_style_box(P.box(P.PANEL,P.LINE,1,16),Rect2(origin,Vector2(width-18,135)))
		v.icon(v.musketeer.portrait(f.id,b.data),origin+Vector2(60,61),90)
		var form = "普通"
		if not f.musketeer.is_empty():
			form = {"normal":"普通","evolution":"觉醒","hero":"精英"}[f.musketeer.form]
		v.shell.title(v,"%s · %s" % [f.label,form],origin+Vector2(115,35),26,P.BLUE,false)
		v.bar(Rect2(origin+Vector2(115,52),Vector2(width-155,12)),float(f.health)/f.max_health,v.BLUE)
		var status = "HP %d/%d" % [f.health,f.max_health]
		if not f.alive():
			status = "复活倒计时 %.1f秒" % (maxf(0,b.training.respawns.get(i,b.elapsed+b.training.config.respawnDelayMs)-b.elapsed)/1000)
		elif not f.musketeer.is_empty():
			status += " · "+("命中%d/3 · 狙击%d" % [f.musketeer.hits,f.musketeer.ammo] if f.config.route == "evolution" else ("存活%.1f/5秒" % minf(5,(b.elapsed-f.spawned_at)/1000) if form == "普通" else "炮台%d/1" % f.musketeer.turrets_deployed))
		else:
			status += " · 大招%d%%" % f.super_charge
		v.text(status,origin+Vector2(115,102),25,Color.WHITE)
	if b.finished:
		v.draw_rect(Rect2(0,0,3840,1950),Color(0.02,0.05,0.075,0.72))
		v.shell.panel(v,Rect2(1180,610,1480,500),P.GOLD)
		v.icon("training-crown",Vector2(1920,740),170)
		v.shell.title(v,"训练完成",Vector2(1920,900),60,P.GOLD)
		v.text("国王塔已摧毁，准备下一场技能演示",Vector2(1920,1000),34,P.PAPER,true)
