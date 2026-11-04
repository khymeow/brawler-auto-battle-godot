extends RefCounted
var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/musketeer_presentation.json"))

func portrait(id: String, data: Dictionary) -> String:
	if id == "musketeer":
		return "musketeer-normal"
	return data[id].get("portrait",id+"-ball-transparent")

func body(v, f, p: Vector2, tint: Color) -> void:
	var key = "musketeer-"+f.musketeer.form
	var size = Vector2.ONE*config.bodySize
	var flip = -1 if f.musketeer.aim.x < 0 else 1
	v.draw_set_transform(p,0,Vector2(flip,1))
	v.draw_texture_rect(v.textures[key],Rect2(-size/2,size),false,tint)
	v.draw_set_transform(Vector2.ZERO)

func ground(v, b) -> void:
	for f in b.fighters:
		if not f.alive() or f.musketeer.is_empty() or f.musketeer.line.is_empty():
			continue
		var line: Dictionary = f.musketeer.line
		var origin: Vector2 = f.pos
		var end: Vector2 = origin+line.direction*line.length
		v.draw_line(origin,end,Color(0.63,0.31,1,0.10),18,true)
		v.draw_dashed_line(origin,end,Color(0.9,0.65,1,0.80),3,22,true,true)
		v.draw_circle(origin+line.direction*70,5,Color("f3dbff"))
	for item in b.musketeer.deployments:
		var c: Dictionary = item.f.config
		var progress = 1-(item.at-b.elapsed)/c.turretDeployTimeMs
		v.draw_arc(item.pos,c.turretCollisionRadius+15,-PI/2,-PI/2+TAU*progress,40,Color("ffd36a"),5,true)
		v.icon("trusty-turret",item.pos+Vector2(0,-140*(1-progress)),config.turretSize,Color(1,1,1,0.5))

func summons(v, b) -> void:
	for turret in b.musketeer.turrets:
		if not turret.alive():
			continue
		var source_size: Vector2 = v.textures["trusty-turret"].get_size()
		var size = source_size*config.turretSize/maxf(source_size.x,source_size.y)
		v.draw_set_transform(turret.pos,0,Vector2(-1 if turret.action.direction.x < 0 else 1,1))
		v.draw_texture_rect(v.textures["trusty-turret"],Rect2(-size/2,size),false,Color(1.7,1.7,1.7,1) if v.fx.flashes.has(turret.uid) else Color.WHITE)
		v.draw_set_transform(Vector2.ZERO)
		var y: float = turret.pos.y-turret.config.collisionRadius-24
		v.bar(Rect2(turret.pos.x-62,y,124,11),float(turret.health)/turret.max_health,Color("ffd36a"))
		v.shell.title(v,str(turret.health),Vector2(turret.pos.x,y-10),23,Color.WHITE)

func hud(v, f, origin: Vector2, scale_factor: float) -> void:
	var m: Dictionary = f.musketeer
	var top = ""
	var bottom = ""
	var fraction = 0.0
	var color = Color("c391ff")
	if m.route == "evolution":
		top = "觉醒命中 %d/%d" % [m.hits,f.config.evolutionRequiredNormalHits] if m.form == "normal" else "狙击弹药 %d/%d" % [m.ammo,f.config.sniperAmmo]
		bottom = "普通火枪 · 命中累计" if m.form == "normal" else "固定预瞄 · 碰线射击"
		fraction = float(m.hits)/f.config.evolutionRequiredNormalHits if m.form == "normal" else float(m.ammo)/f.config.sniperAmmo
	else:
		color = Color("ffd36a")
		var elapsed: float = v.app.battle.elapsed-f.spawned_at if v.app.battle != null else 0
		var remaining = maxf(0,f.config.heroUnlockDelayMs-elapsed)/1000
		top = "精英解锁 %.1f秒" % remaining if m.form == "normal" else "精英形态 · 已解锁"
		bottom = "可靠炮台 · 待解锁" if m.form == "normal" else ("可靠炮台 · 部署中" if m.deploying else ("可靠炮台 · 可用" if m.uses > 0 else "可靠炮台 · 已使用"))
		fraction = clampf(elapsed/f.config.heroUnlockDelayMs,0,1)
	v.text(top,origin+Vector2(0,8)*scale_factor,roundi(25*scale_factor),color)
	v.bar(Rect2(origin+Vector2(245,-8)*scale_factor,Vector2(135,14)*scale_factor),fraction,color)
	v.text(bottom,origin+Vector2(0,57)*scale_factor,roundi(22*scale_factor),Color("b6c9e3"))

func projectile(v, p: Dictionary) -> void:
	var direction: Vector2 = p.velocity.normalized()
	var sniper = p.source == "musketeer_sniper"
	var color = Color("d6a0ff") if sniper else Color("ffdc86")
	var length = 76 if sniper else 26
	v.draw_line(p.pos-direction*length,p.pos,Color(color.r,color.g,color.b,0.22),p.radius*1.8,true)
	v.draw_line(p.pos-direction*length*0.5,p.pos,Color("142034"),p.radius*1.3,true)
	v.draw_circle(p.pos,p.radius*0.65,color)
	v.draw_circle(p.pos,p.radius*0.26,Color.WHITE)
