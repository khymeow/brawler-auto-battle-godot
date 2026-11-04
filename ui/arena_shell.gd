extends RefCounted
const P = preload("res://ui/arena_theme.gd")

func panel(v, rect: Rect2, accent: Color = P.LINE, fill: Color = P.PANEL) -> void:
	v.draw_style_box(P.box(fill,accent,2,20),rect)

func title(v, value: String, pos: Vector2, size: int, color: Color = P.PAPER, centered: bool = true) -> void:
	var p = pos
	if centered:
		p.x -= v.bold.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2
	v.draw_string_outline(v.bold,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,6,P.INK)
	v.draw_string(v.bold,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func badge(v, value: String, rect: Rect2, color: Color = P.BLUE, font_size: int = 24) -> void:
	v.draw_style_box(P.box(color.darkened(0.83),color.darkened(0.5),1,10,false),rect)
	v.text(value,rect.get_center()+Vector2(0,font_size*0.35),font_size,color,true)

func backdrop(v, size: Vector2) -> void:
	v.draw_rect(Rect2(Vector2.ZERO,size),P.INK)
	# Static original decoration: never uses the simulation RNG.
	for i in range(0,9):
		var x: float = size.x*i/8
		v.draw_line(Vector2(x,0),Vector2(x-size.y*0.35,size.y),Color(0.31,0.51,0.58,0.045),2)
	v.draw_line(Vector2(50,size.y-35),Vector2(size.x-50,size.y-35),P.LINE,1)

func menu(v) -> void:
	v.draw_texture_rect(v.textures["lobby-v2"],Rect2(0,0,1080,1920),false)
	# A shallow top scrim lets the painted environment retain its warm daylight.
	v.draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(1080,0),Vector2(1080,340),Vector2(0,340)]),PackedColorArray([Color(0.02,0.07,0.1,0.74),Color(0.02,0.07,0.1,0.74),Color(0.02,0.07,0.1,0),Color(0.02,0.07,0.1,0)]))
	badge(v,"全自动英雄竞技场",Rect2(335,55,410,52),P.GOLD,24)
	title(v,"荒野小球对战",Vector2(540,216),78,P.PAPER)
	title(v,"自由搭配英雄，见证每一次交锋",Vector2(540,277),29,P.PAPER)
	var lift = sin(v.ui_clock*1.5)*4
	for item in [["primo",Vector2(220,657),165],["spike",Vector2(880,665),148],["edgar",Vector2(691,614),241],["shelly",Vector2(426,613),275]]:
		v.icon(v.musketeer.portrait(item[0],v.app.session.data),item[1]+Vector2(0,lift),item[2])
	badge(v,"英雄已就绪",Rect2(405,756,270,49),P.GREEN,23)
	badge(v,"选择你的竞技场",Rect2(74,842,335,60),P.PAPER,27)
	badge(v,"3 种模式",Rect2(832,842,174,60),P.MUTED,24)
	panel(v,Rect2(74,1495,932,239))
	v.text("伤害倍率",Vector2(110,1556),30,P.PAPER)
	badge(v,"%d%%" % roundi(v.app.session.damage_multiplier*100),Rect2(785,1520,175,53),P.GOLD,27)
	v.text("0%",Vector2(112,1687),22,P.MUTED)
	v.text("200%",Vector2(887,1687),22,P.MUTED)
	v.text("0% 可演示技能，100% 为基础伤害",Vector2(540,1720),22,P.MUTED,true)
	v.text("选好英雄 · 自动开战 · 随时再来一局",Vector2(540,1823),25,P.MUTED,true)

func selection(v, wide: bool) -> void:
	var s = v.app.session
	var canvas = Vector2(3840,2160) if wide else Vector2(1080,1920)
	backdrop(v,canvas)
	if wide:
		title(v,"单人荒野决斗",Vector2(1920,133),66)
		v.text("十位英雄，各自为战",Vector2(1920,206),36,P.MUTED,true)
		badge(v,"P1 为观战主视角",Rect2(145,80,470,70),P.GOLD,30)
		for i in 10:
			var o = Vector2(160+(i%5)*740,315+(i/5)*710)
			var id: String = s.slots[i]
			panel(v,Rect2(o,Vector2(650,630)),P.GOLD if i == 0 else P.LINE)
			badge(v,"P"+str(i+1)+( " · 主视角" if i == 0 else ""),Rect2(o+Vector2(30,27),Vector2(235,60)),P.GOLD if i == 0 else P.BLUE,30)
			v.icon(v.musketeer.portrait(id,s.data),o+Vector2(325,265),280)
			title(v,s.data[id].displayName,o+Vector2(325,443),43)
			v.text(P.role(id),o+Vector2(325,492),30,P.MUTED,true)
		v.text("每个位置均可选择英雄，包括同一英雄的镜像阵容",Vector2(1920,1810),32,P.MUTED,true)
	else:
		title(v,"选择对战英雄",Vector2(540,98),54)
		v.text("挑选两位英雄，准备开战",Vector2(540,151),25,P.MUTED,true)
		badge(v,"蓝方",Rect2(60,188,440,50),P.BLUE,26)
		badge(v,"红方",Rect2(580,188,440,50),P.RED,26)
		for side in 2:
			var id: String = s.left if side == 0 else s.right
			var x = 61+side*520
			panel(v,Rect2(x,1330,438,102),P.BLUE if side == 0 else P.RED)
			v.text(s.data[id].displayName,Vector2(x+20,1370),27,P.PAPER)
			v.text("生命 %d  ·  射程 %d" % [s.data[id].maxHealth,s.data[id].normalAttackRange],Vector2(x+20,1405),21,P.MUTED)
		v.text("选择赛制",Vector2(540,1474),26,P.MUTED,true)
		v.text("火枪手可在角色卡中选择觉醒 / 精英路线",Vector2(540,1598),22,P.MUTED,true)

func frame(v, b, full: Rect2) -> void:
	var stone = full.grow(18)
	v.draw_style_box(P.box(Color("394f4b"),Color("75857a"),4,4),stone)
	# Keep the user's original brightness and embedded center logo in every mode.
	v.draw_texture_rect(v.textures["arena-light-green" if b.mode == "duel_1v1" else "arena-showdown-wide"],full,false)
	v.draw_rect(full,Color(0.13,0.29,0.22,0.12),false,12)
	for x in [full.position.x,full.end.x]:
		for y in [full.position.y,full.end.y]:
			v.draw_style_box(P.box(Color("b8b18a"),Color("d6c79a"),2,4),Rect2(Vector2(x-13,y-13),Vector2(26,26)))
	if b.mode == "training":
		v.draw_arc(b.training.tower.pos,187,0,TAU,80,Color(0.23,0.42,0.25,0.32),3,true)
		for angle in [0,PI/2,PI,PI*1.5]:
			var p: Vector2 = b.training.tower.pos+Vector2.from_angle(angle)*210
			v.draw_line(p-Vector2.from_angle(angle)*12,p+Vector2.from_angle(angle)*12,Color(0.23,0.42,0.25,0.4),4)

func fighter_hud(v, f, rect: Rect2, accent: Color) -> void:
	panel(v,rect,accent.darkened(0.5))
	v.icon(v.musketeer.portrait(f.id,v.app.session.data),rect.position+Vector2(60,63),90)
	var x = rect.position.x+118
	title(v,f.config.displayName,Vector2(x,rect.position.y+43),30,P.PAPER,false)
	v.text("%d / %d" % [f.health,f.max_health],Vector2(x,rect.position.y+75),22,P.MUTED)
	v.bar(Rect2(x,rect.position.y+88,rect.size.x-145,12),float(f.health)/f.max_health,accent)
	v.ability_hud(f,rect.position.x+24,rect.position.y+132,0.91)

func hud(v, b, wide: bool) -> void:
	var timer = "%02d:%02d" % [floori(b.elapsed/60000),floori(b.elapsed/1000)%60]
	if wide:
		var f = b.fighters[0]
		panel(v,Rect2(120,20,1100,115))
		v.icon(v.musketeer.portrait(f.id,v.app.session.data),Vector2(188,79),100)
		v.text("P1 "+f.config.displayName,Vector2(262,65),34,P.PAPER)
		v.text("生命 %d/%d  ·  能量 %d" % [f.health,f.max_health,f.cubes] if f.alive() else "第%d名 · 继续观战" % f.placement,Vector2(262,109),28,P.MUTED)
		badge(v,"存活 %02d / 10" % b.alive_count(),Rect2(1510,29,640,95),P.GOLD,43)
		v.text(timer,Vector2(2450,67),31,P.PAPER)
		v.text("缩圈 %d%%" % minf(100,b.elapsed/900),Vector2(2450,111),26,P.MUTED)
		# Full playable field remains unobstructed by bottom controls.
		panel(v,Rect2(125,2030,800,96))
		v.ability_hud(f,160,2051,1.1)
		v.text("荒野竞技场",Vector2(3240,2095),28,P.MUTED,true)
	else:
		fighter_hud(v,b.fighters[0],Rect2(63,20,438,208),P.BLUE)
		fighter_hud(v,b.fighters[1],Rect2(579,20,438,208),P.RED)
		title(v,"VS",Vector2(540,107),30,P.GOLD)
		if v.app.session.match_format == "best_of_three":
			v.text("%d : %d" % [v.app.session.left_wins,v.app.session.right_wins],Vector2(540,166),25,P.PAPER,true)
		badge(v,timer,Rect2(373,1626,334,63),P.GOLD,28)
		v.text("伤害 %d%%" % roundi(b.damage_multiplier*100),Vector2(100,1667),23,P.MUTED)
		v.text("一局决胜" if v.app.session.match_format == "single" else "三局两胜",Vector2(874,1667),23,P.MUTED,true)

func result(v, b, wide: bool) -> void:
	var size = Vector2(3840,2160) if wide else Vector2(1080,1920)
	v.draw_rect(Rect2(Vector2.ZERO,size),Color(0.02,0.05,0.075,0.78))
	var winners = b.fighters.filter(func(f): return f.uid == b.winner)
	var winning = winners[0] if not winners.is_empty() else null
	var heading: String = winning.config.displayName+" 获胜" if winning != null else "势均力敌 · 平局"
	if wide:
		panel(v,Rect2(820,220,2200,1670),P.GOLD)
		title(v,"战斗结算",Vector2(1920,340),66,P.GOLD)
		v.text("P1 第%d名   ·   %s" % [b.fighters[0].placement,heading],Vector2(1920,415),42,P.PAPER,true)
		v.text("伤害排行",Vector2(1000,510),34,P.MUTED)
		var rows = b.fighters.duplicate()
		rows.sort_custom(func(a,t): return a.damage_total > t.damage_total or (a.damage_total == t.damage_total and a.slot < t.slot))
		var maximum = maxf(1,rows[0].damage_total)
		for i in rows.size():
			var y = 555+i*118
			var f = rows[i]
			var accent = P.GOLD if i == 0 else (P.BLUE if f.slot == 0 else P.MUTED)
			v.draw_style_box(P.box(P.RAISED if f.slot == 0 else P.PANEL,P.LINE,1,12,false),Rect2(950,y,1940,102))
			v.text("%02d" % [i+1],Vector2(990,y+63),32,accent)
			v.icon(v.musketeer.portrait(f.id,v.app.session.data),Vector2(1118,y+51),78)
			v.text(f.label,Vector2(1190,y+63),31,P.PAPER)
			v.bar(Rect2(1595,y+38,910,24),float(f.damage_total)/maximum,accent)
			v.text(str(f.damage_total),Vector2(2620,y+63),33,accent)
	else:
		panel(v,Rect2(110,690,860,585),P.GOLD)
		badge(v,"对战结束",Rect2(380,734,320,55),P.GOLD,26)
		if winning != null:
			var portrait: String = "musketeer-"+winning.musketeer.form if not winning.musketeer.is_empty() else v.musketeer.portrait(winning.id,v.app.session.data)
			v.icon(portrait,Vector2(540,922),200)
		title(v,heading,Vector2(540,1085),54,P.GOLD)
		v.text("最终比分 %d : %d" % [v.app.session.left_wins,v.app.session.right_wins] if v.app.session.match_format == "best_of_three" else "本局用时 %.1f 秒" % (b.elapsed/1000),Vector2(540,1160),31,P.PAPER,true)
		v.text("调整阵容，迎接下一场交锋",Vector2(540,1225),25,P.MUTED,true)
	v.app.victory.draw(v,wide)

func pause(v) -> void:
	var size = Vector2(3840,2160) if v.app.wide() else Vector2(1080,1920)
	v.draw_rect(Rect2(Vector2.ZERO,size),Color(0.02,0.05,0.075,0.65))
	var rect = Rect2(size/2-Vector2(350,115),Vector2(700,230))
	panel(v,rect,P.GOLD)
	title(v,"战斗已暂停",rect.get_center()+Vector2(0,-5),45,P.GOLD)
	v.text("点击“继续”返回竞技场",rect.get_center()+Vector2(0,65),28,P.MUTED,true)
