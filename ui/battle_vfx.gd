extends RefCounted
# Original procedural presentation. Never reads or advances simulation RNG.
const INK = Color("10213b")
const CYAN = Color("70eaff")
const GOLD = Color("ffdc76")
const VIOLET = Color("bba5ff")
const CORAL = Color("ff936f")
const MAX_PARTICLES = 420
const MAX_TRAILS = 240
const SUPER_CUES = ["shelly_super","edgar_super","primo_super","spike_super","tick_super_throw","gus_shield","mortis_super"]
const GADGET_CUES = ["shelly_dash","edgar_tether","primo_meteor","spike_gadget","tick_gadget","mortis_gadget"]
var clock = 0.0
var emission = 0.0
var particles: Array = []
var bursts: Array = []
var trails: Array = []
var flashes: Dictionary = {}
var badges: Array = []
var previous_gadget: Dictionary = {}
var random = RandomNumberGenerator.new()

func _init() -> void:
	random.seed = 731592

func clear() -> void:
	clock = 0
	emission = 0
	random.seed = 731592
	particles.clear()
	bursts.clear()
	trails.clear()
	flashes.clear()
	badges.clear()
	previous_gadget.clear()

func alpha(color: Color, value: float) -> Color:
	return Color(color.r,color.g,color.b,clampf(value,0,1))

func color_for(id: String) -> Color:
	return {"shelly":CYAN,"edgar":VIOLET,"primo":CYAN,"spike":Color("b6ef73"),"tick":CORAL,"gus":CYAN,"mortis":VIOLET}.get(id,GOLD)

func find_fighter(b, uid: String):
	if b == null:
		return null
	for f in b.all_units():
		if f.uid == uid:
			return f
	return null

func sparks(p: Vector2, count: int, color: Color, direction: Vector2 = Vector2.ZERO, strength: float = 1) -> void:
	for i in mini(count,MAX_PARTICLES-particles.size()):
		var angle = random.randf()*TAU if direction.is_zero_approx() else direction.angle()+random.randf_range(-0.9,0.9)
		particles.append({"pos":p,"velocity":Vector2.from_angle(angle)*random.randf_range(90,260)*strength,"life":0.0,"duration":random.randf_range(0.18,0.42),"size":random.randf_range(2.5,6),"color":color})

func consume(b, events: Array, dt: float) -> void:
	clock += dt
	for p in particles:
		p.life += dt
		p.pos += p.velocity*dt
		p.velocity *= exp(-5*dt)
	for item in bursts+trails:
		item.life += dt
	for badge in badges:
		badge.life += dt
	badges = badges.filter(func(p): return p.life < 0.55)
	particles = particles.filter(func(p): return p.life < p.duration)
	bursts = bursts.filter(func(p): return p.life < p.duration)
	trails = trails.filter(func(p): return p.life < 0.16)
	if b != null:
		var living_summons: Dictionary = {}
		for unit in b.all_units():
			if unit.owner != null and unit.alive():
				living_summons[unit.uid] = true
		trails = trails.filter(func(p): return not p.get("summon",false) or living_summons.has(p.get("owner_uid","")))
	for uid in flashes.keys():
		flashes[uid] -= dt
		if flashes[uid] <= 0:
			flashes.erase(uid)
	for event in events:
		if event.kind == "training_life_removed":
			trails = trails.filter(func(p): return p.get("owner_uid","") != event.uid)
			flashes.erase(event.uid)
			previous_gadget.erase(event.uid)
		elif event.kind == "training_fire":
			var direction: Vector2 = (event.target-event.pos).normalized()
			bursts.append({"kind":"muzzle","pos":event.pos+direction*120,"direction":direction,"life":0.0,"duration":0.14,"radius":40.0,"color":GOLD})
			sparks(event.pos+direction*120,10,GOLD,direction)
		elif event.kind == "damage":
			flashes[event.uid] = 0.09
			sparks(event.pos,3,GOLD)
		elif event.kind == "heal":
			sparks(event.pos+Vector2(0,-35),5,Color("96ffc4"),Vector2.UP,0.45)
		elif event.kind in ["landing","explosion"]:
			var radius = event.get("radius",180.0)
			bursts.append({"kind":"blast","pos":event.pos,"life":0.0,"duration":0.46,"radius":radius,"color":CORAL if event.kind == "explosion" else VIOLET})
			sparks(event.pos,18,GOLD,Vector2.ZERO,1.6)
		elif event.kind == "melee":
			var direction: Vector2 = (event.target-event.pos).normalized()
			bursts.append({"kind":"slash","pos":event.pos,"target":event.target,"direction":direction,"id":event.id,"index":event.index,"life":0.0,"duration":0.19,"color":color_for(event.id)})
			sparks(event.pos+direction*110,5,color_for(event.id),direction,0.6)
		elif event.kind == "cue":
			var f = find_fighter(b,event.uid)
			if f == null:
				continue
			if event.name in SUPER_CUES:
				badges.append({"uid":f.uid,"hero":f.id,"super":true,"life":0.0})
			elif event.name in GADGET_CUES:
				badges.append({"uid":f.uid,"hero":f.id,"super":false,"life":0.0})
			var t = b.nearest(f)
			var direction: Vector2 = (t.pos-f.pos).normalized() if t != null else Vector2.RIGHT
			if event.name in ["shelly_normal","shelly_super","spike_normal","gus_attack","musketeer_fire","musketeer_sniper_fire","musketeer_turret_fire"]:
				bursts.append({"kind":"muzzle","pos":event.pos+direction*55,"direction":direction,"life":0.0,"duration":0.14,"radius":47.0 if event.name == "shelly_super" else 26.0,"color":GOLD if event.name == "shelly_super" else color_for(f.id)})
			elif event.name in ["edgar_super","edgar_tether_jump","primo_super"]:
				sparks(event.pos,10,color_for(f.id),Vector2.DOWN,0.8)
			elif event.name in ["gus_shield","tick_gadget","mortis_gadget","musketeer_evolution","musketeer_hero"]:
				bursts.append({"kind":"cast","pos":event.pos,"life":0.0,"duration":0.42,"radius":100.0,"color":color_for(f.id)})
	if bursts.size() > 96:
		bursts = bursts.slice(bursts.size()-96)
	if b != null:
		for f in b.fighters:
			# Gus shares hit audio between normal/ghost hits; observe charge consumption
			# rather than treating every gus_hit as a Gadget activation.
			if f.id == "gus" and previous_gadget.get(f.uid,0) >= 99 and f.gadget_charge < 10:
				badges.append({"uid":f.uid,"hero":f.id,"super":false,"life":0.0})
			previous_gadget[f.uid] = f.gadget_charge
	if badges.size() > 20:
		badges = badges.slice(badges.size()-20)
	# Lightweight residual trail sampling, isolated from combat timing.
	emission += dt
	if b != null and (emission >= 0.024 or dt == 0):
		emission = 0
		for p in b.projectiles.items.slice(0,90):
			if p.f.owner != null and (not p.f.alive() or not p.f.owner.alive()):
				continue
			if p.source == "spike_parent":
				continue
			var color = GOLD if p.source == "shelly_super" else color_for(p.f.id)
			trails.append({"pos":p.pos,"velocity":p.velocity,"radius":p.radius,"life":0.0,"color":color,"summon":p.f.owner != null,"owner_uid":p.f.uid})
		if trails.size() > MAX_TRAILS:
			trails = trails.slice(trails.size()-MAX_TRAILS)
		for f in b.fighters:
			if f.state == "dashing" and f.alive():
				sparks(f.pos-f.action.direction*40,2,GOLD if f.action.get("charged",false) else color_for(f.id),-f.action.direction,0.4)

func glow(v, pos: Vector2, radius: float, color: Color, opacity: float = 0.15) -> void:
	for i in range(3,0,-1):
		v.draw_circle(pos,radius*(1+float(i)*0.17),alpha(color,opacity/float(i+1)))

func star(v, pos: Vector2, radius: float, color: Color, angle: float = 0, points: int = 4) -> void:
	var polygon = PackedVector2Array()
	for i in points*2:
		polygon.append(pos+Vector2.from_angle(angle+i*PI/points)*radius*(1 if i%2 == 0 else 0.26))
	v.draw_colored_polygon(polygon,color)

func under(v, b) -> void:
	# Low black ground shadows, never an opaque body disc.
	for f in b.fighters+b.heads:
		if not f.alive():
			continue
		v.draw_set_transform(f.pos+Vector2(0,f.config.collisionRadius*0.5),0,Vector2(1,0.27))
		v.draw_circle(Vector2.ZERO,f.config.collisionRadius*0.8,Color(0.04,0.1,0.13,0.20))
		v.draw_set_transform(Vector2.ZERO)
		if f.airborne():
			var landing: Vector2 = f.jump.landing
			var pulse = 0.65+sin(clock*12)*0.12
			v.draw_arc(landing,72,0,TAU,48,alpha(color_for(f.id),pulse),4,true)
			for i in 4:
				var direction = Vector2.from_angle(i*PI/2)
				v.draw_line(landing+direction*79,landing+direction*97,alpha(color_for(f.id),0.55),4,true)
	for field in b.effects.fields:
		if field.started:
			var radius: float = field.f.config.superFieldRadius
			v.draw_arc(field.pos,radius*(0.96+sin(clock*5)*0.02),0,TAU,64,Color(0.7,0.9,0.5,0.40),3,true)
	for item in b.effects.meteors:
		var duration: float = item.f.config.meteorWarningDurationMs
		var progress = clampf(1-(item.at-b.elapsed)/duration,0,1)
		var radius: float = item.f.config.meteorRadius
		v.draw_circle(item.pos,radius,Color(1,0.26,0.1,0.05+progress*0.06))
		v.draw_arc(item.pos,radius,-PI/2,-PI/2+TAU*progress,64,alpha(CORAL,0.8),6,true)
		v.draw_line(item.pos+Vector2(-20,0),item.pos+Vector2(20,0),alpha(CORAL,0.6),3,true)
		v.draw_line(item.pos+Vector2(0,-20),item.pos+Vector2(0,20),alpha(CORAL,0.6),3,true)
	for mine in b.effects.mines:
		if mine.remaining < 650:
			glow(v,mine.pos,24,CORAL,0.08+0.12*(sin(clock*25)*0.5+0.5))
	for ghost in b.effects.ghosts:
		glow(v,ghost.pos,32,CYAN,0.08)
		var p: Vector2 = ghost.pos+Vector2(34,-14+sin(clock*3)*9)
		star(v,p,8,alpha(CYAN,0.65),clock*0.5)

func projectile(v, p: Dictionary) -> void:
	var direction: Vector2 = p.velocity.normalized()
	var super_shot: bool = p.source == "shelly_super"
	var color = GOLD if super_shot else (CYAN if p.f.slot == 0 else Color("ff929b"))
	var radius: float = p.radius
	var length = 35.0 if super_shot else 26.0
	# Ink-edged hot core and translucent taper make each real pellet readable.
	var side = Vector2(-direction.y,direction.x)
	v.draw_colored_polygon(PackedVector2Array([p.pos-direction*length*1.6,p.pos+side*radius,p.pos-side*radius]),alpha(color,0.24))
	var tail = p.pos-direction*length*0.35
	v.draw_line(tail,p.pos,INK,radius*1.8,true)
	v.draw_circle(tail,radius*0.9,INK)
	v.draw_circle(p.pos,radius*0.9,INK)
	v.draw_line(tail,p.pos,color,radius*1.3,true)
	v.draw_circle(tail,radius*0.65,color)
	v.draw_circle(p.pos,radius*0.74,color)
	v.draw_circle(p.pos-direction*radius*0.18+Vector2(0,-radius*0.2),radius*0.31,Color.WHITE)

func meteor(v, item, elapsed: float) -> void:
	var progress = clampf(1-(item.at-elapsed)/item.f.config.meteorWarningDurationMs,0,1)
	var p: Vector2 = item.pos+Vector2(150,-550)*(1-progress)
	var angle = Vector2(-150,550).angle()
	var direction = Vector2.from_angle(angle)
	for i in range(5,0,-1):
		v.draw_circle(p-direction*i*18,27-i*3,alpha(CORAL,0.10+progress*0.10))
	glow(v,p,29,CORAL,0.16)
	v.draw_circle(p,25,INK)
	v.draw_circle(p,21,CORAL)
	v.draw_circle(p+Vector2(-5,-4),11,GOLD)
	star(v,p+Vector2(-6,-7),9,Color.WHITE,angle)

func melee(v, effect: Dictionary) -> void:
	var progress = clampf(effect.life/effect.duration,0,1)
	var direction: Vector2 = effect.direction
	var color: Color = effect.color
	var radius = 108.0 if effect.id == "edgar" else 122.0
	var side = -1 if effect.index%2 == 0 else 1
	var base = direction.angle()
	var start = base-0.8+progress*0.6*side
	var opacity = sin(progress*PI)*0.8
	for i in 3:
		v.draw_arc(effect.pos,radius+i*9,start,start+0.85,22,alpha(color,opacity/(i+1)),7-i*2,true)
	var key = ("edgar-scarf-attack-left" if effect.index == 0 else "edgar-scarf-attack-right") if effect.id == "edgar" else "primo-punch-wind-v5"
	var extension = sin(minf(1,progress/0.7)*PI/2)
	v.image(key,effect.pos+direction*(54+extension*47),Vector2(190*extension,118),base,alpha(Color.WHITE,1-progress*progress))

func over(v, b) -> void:
	for trail in trails:
		var opacity = (1-trail.life/0.16)*0.22
		var direction: Vector2 = trail.velocity.normalized()
		v.draw_line(trail.pos-direction*18,trail.pos,alpha(trail.color,opacity),maxf(2,trail.radius*0.65),true)
	for f in b.fighters:
		if not f.alive():
			continue
		var p: Vector2 = f.pos+Vector2(0,b.abilities.visual_height(f))
		if f.state == "dashing":
			var direction: Vector2 = f.action.direction
			var color = GOLD if f.action.get("charged",false) else color_for(f.id)
			for i in 3:
				var offset = Vector2(-direction.y,direction.x)*(i-1)*23
				v.draw_line(p-direction*112+offset,p-direction*35+offset,alpha(color,0.4-float(i)*0.08),5-i,true)
		if not f.shield.is_empty() and f.shield.current > 0:
			var radius: float = f.config.collisionRadius+15
			v.draw_arc(p,radius,-PI+clock*0.7,-PI/3+clock*0.7,32,alpha(CYAN,0.7),4,true)
			v.draw_arc(p,radius,clock*0.7,2*PI/3+clock*0.7,32,alpha(CYAN,0.7),4,true)
			star(v,p+Vector2.from_angle(clock*0.7)*radius,7,Color.WHITE,clock)
	for p in particles:
		var opacity = 1-p.life/p.duration
		var direction: Vector2 = p.velocity.normalized()
		v.draw_line(p.pos-direction*p.size*2,p.pos,alpha(p.color,opacity),p.size*0.7,true)
	for burst in bursts:
		var progress = burst.life/burst.duration
		var opacity = pow(1-progress,2)
		match burst.kind:
			"slash":
				pass # drawn behind fighter bodies by draw_melee()
			"muzzle":
				star(v,burst.pos,burst.radius*(1+progress*0.6),alpha(burst.color,opacity),burst.direction.angle(),5)
				star(v,burst.pos,burst.radius*0.45,alpha(Color.WHITE,opacity),burst.direction.angle(),4)
			"cast":
				v.draw_arc(burst.pos,burst.radius*(0.4+progress*0.7),0,TAU,48,alpha(burst.color,opacity*0.55),5,true)
			"blast":
				var radius: float = burst.radius
				if progress < 0.17:
					star(v,burst.pos,radius*(0.15+progress*1.1),alpha(GOLD,opacity),0,7)
				v.draw_arc(burst.pos,radius*(0.25+progress*0.8),0,TAU,64,alpha(burst.color,opacity*0.65),maxf(2,8*(1-progress)),true)
				for i in 9:
					var angle = i*TAU/9
					var center: Vector2 = burst.pos+Vector2.from_angle(angle)*radius*(0.12+progress*0.7)
					v.draw_circle(center,8+progress*11,Color(0.85,0.79,0.57,opacity*0.32))
	# Official UI artwork labels real casts; it is not a combat sprite sequence.
	for badge in badges:
		var f = find_fighter(b,badge.uid)
		if f == null or not f.alive():
			continue
		var fade = minf(1,(0.55-badge.life)/0.17)
		var extent = 50*(0.8+0.2*sin(minf(1,badge.life/0.14)*PI/2))
		# Keep transient cast icons beside the body, away from the overhead HP,
		# shield amount and energy stack.
		var p: Vector2 = f.pos+Vector2(f.config.collisionRadius+35,25+badge.life*10)
		var key = "button_super" if badge.super else v.gadget_icons.get(badge.hero,"")
		v.icon(key,p,extent,alpha(Color.WHITE,fade))

func draw_melee(v) -> void:
	for burst in bursts:
		if burst.kind == "slash":
			melee(v,burst)
