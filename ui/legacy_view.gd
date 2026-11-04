extends Node2D

const Palette = preload("res://ui/arena_theme.gd")
const Shell = preload("res://ui/arena_shell.gd")
const BLUE = Palette.BLUE
const RED = Palette.RED
const GOLD = Palette.GOLD
const Effects = preload("res://ui/battle_vfx.gd")
const MusketeerView = preload("res://ui/musketeer_view.gd")
const TrainingView = preload("res://ui/training_view.gd")
var training = TrainingView.new()
var app
var font = SystemFont.new()
var bold = SystemFont.new()
var shell = Shell.new()
var ui_clock = 0.0
var textures: Dictionary = {}
var gadget_icons: Dictionary = {}
var floats: Array = []
var fx = Effects.new()
var musketeer = MusketeerView.new()

func _ready() -> void:
	font.font_names = PackedStringArray(["Microsoft YaHei","sans-serif"])
	bold.font_names = font.font_names
	bold.font_weight = 700
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	# Exported PCK directory entries contain remaps, not raw source filenames.
	# Resolve original paths through Godot's importer using a saved manifest.
	var manifest = JSON.parse_string(FileAccess.get_file_as_string("res://data/asset_manifest.json"))
	for path in manifest:
		textures[path.get_file().get_basename()] = load(path)
	var official = JSON.parse_string(FileAccess.get_file_as_string("res://data/fankit_manifest.json"))
	for item in official:
		textures[item.name] = load(item.path)
		if item.hero != "shared":
			gadget_icons[item.hero] = item.name
	for key in musketeer.config.images:
		textures[key] = load(musketeer.config.images[key])
	for key in ["king","arena","crown"]:
		textures["training-"+key] = load("res://assets/training/"+key+".png")
	for key in ["lobby-v2"]:
		textures[key] = load("res://assets/ui/"+key+".png")

func _process(dt: float) -> void:
	ui_clock += minf(dt,0.05)
	if app != null and app.page == "menu":
		queue_redraw()

func style(color: Color) -> StyleBoxFlat:
	return Palette.box(color)

func text(value: String, p: Vector2, size: int = 30, color: Color = Color.WHITE, centered: bool = false) -> void:
	if centered:
		p.x -= font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2
	draw_string(font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func bar(rect: Rect2, fraction: float, color: Color) -> void:
	draw_style_box(Palette.box(Color("10232c"),Color("24414b"),1,4,false),rect)
	if fraction > 0:
		var filled = Rect2(rect.position+Vector2.ONE,Vector2(maxf(1,(rect.size.x-2)*clampf(fraction,0,1)),maxf(1,rect.size.y-2)))
		draw_style_box(Palette.box(color,color,0,3,false),filled)
		if rect.size.y >= 10:
			draw_line(filled.position+Vector2(2,2),Vector2(filled.end.x-2,filled.position.y+2),color.lightened(0.3),1,true)

func image(key: String, p: Vector2, size: Vector2, angle: float = 0, tint: Color = Color.WHITE) -> void:
	if not textures.has(key):
		return
	draw_set_transform(p,angle)
	draw_texture_rect(textures[key],Rect2(-size/2,size),false,tint)
	draw_set_transform(Vector2.ZERO)

func icon(key: String, p: Vector2, extent: float, tint: Color = Color.WHITE) -> void:
	if textures.has(key):
		var source_size: Vector2 = textures[key].get_size()
		image(key,p,source_size*extent/maxf(source_size.x,source_size.y),0,tint)

func ability_hud(f, x: float, y: float, scale_factor: float = 1) -> void:
	var origin = Vector2(x,y)
	if not f.musketeer.is_empty():
		musketeer.hud(self,f,origin,scale_factor)
		return
	var color = Color("69ef85")
	icon("button_super",origin+Vector2(20,0)*scale_factor,42*scale_factor)
	icon(gadget_icons.get(f.id,""),origin+Vector2(20,49)*scale_factor,44*scale_factor)
	text("超级技能 %d%%" % f.super_charge,origin+Vector2(52,9)*scale_factor,roundi(23*scale_factor),GOLD)
	text("妙具 %d%%" % f.gadget_charge,origin+Vector2(52,58)*scale_factor,roundi(23*scale_factor),color)
	bar(Rect2(origin+Vector2(220,-8)*scale_factor,Vector2(170,14)*scale_factor),f.super_charge/100,GOLD)
	bar(Rect2(origin+Vector2(220,41)*scale_factor,Vector2(170,14)*scale_factor),f.gadget_charge/100,color)
	if f.super_charge >= 100:
		draw_arc(origin+Vector2(20,0)*scale_factor,25*scale_factor,0,TAU,32,GOLD,2*scale_factor,true)
	if f.gadget_charge >= 100:
		draw_arc(origin+Vector2(20,49)*scale_factor,27*scale_factor,0,TAU,32,color,2*scale_factor,true)

func consume(events: Array, dt: float) -> void:
	fx.consume(app.battle if app != null else null,events,dt)
	# Merge same-frame floats by runtime identity and type, as the original does.
	var merged: Dictionary = {}
	for event in events:
		if event.kind in ["damage","heal"]:
			var key: String = event.uid+event.kind
			if merged.has(key):
				merged[key].amount += event.amount
			else:
				merged[key] = event.duplicate()
	for event in merged.values():
		for previous in floats:
			if previous.uid == event.uid and previous.life < 0.3:
				previous.pos.y -= 25
		event.pos.x += -18 if event.kind == "damage" else 18
		event.life = 0.0
		floats.append(event)
	for effect in floats:
		effect.life += dt
	floats = floats.filter(func(f): return f.life < 0.65)
	queue_redraw()

func _draw() -> void:
	if app == null:
		return
	var wide: bool = app.wide()
	var size = Vector2(3840,2160) if wide else Vector2(1080,1920)
	shell.backdrop(self,size)
	if app.page == "menu":
		shell.menu(self)
		return
	if app.page == "select":
		if app.session.mode == "training":
			training.selection(self)
		else:
			shell.selection(self,wide)
		return
	if app.battle != null:
		draw_battle(app.battle,wide)

func draw_battle(b, wide: bool) -> void:
	var full = b.arena if b.training != null else (b.SHOWDOWN_ARENA if wide else b.DUEL_ARENA)
	shell.frame(self,b,full)
	if wide:
		for rect in [Rect2(full.position,Vector2(full.size.x,b.arena.position.y-full.position.y)),Rect2(Vector2(full.position.x,b.arena.end.y),Vector2(full.size.x,full.end.y-b.arena.end.y)),Rect2(Vector2(full.position.x,b.arena.position.y),Vector2(b.arena.position.x-full.position.x,b.arena.size.y)),Rect2(Vector2(b.arena.end.x,b.arena.position.y),Vector2(full.end.x-b.arena.end.x,b.arena.size.y))]:
			draw_rect(rect,Color(0.05,0.03,0.14,0.8))
	draw_rect(b.arena,Color("d6c79a"),false,3)
	fx.under(self,b)
	musketeer.ground(self,b)
	for field in b.effects.fields:
		if field.started:
			image("spike-super-field-low-white",field.pos,Vector2.ONE*field.f.config.superFieldRadius*2)
		else:
			var progress = 1.0-(field.at-b.elapsed)/field.f.config.superThrowDurationMs
			image("spike-normal-parent-cropped",field.start.lerp(field.pos,progress),Vector2(48,48))
	for meteor in b.effects.meteors:
		fx.meteor(self,meteor,b.elapsed)
	if b.resources != null:
		for box in b.resources.boxes:
			image("power-box",box.pos,Vector2.ONE*b.resources.config.powerBoxDisplaySize)
			if box.health < box.max_health:
				bar(Rect2(box.pos+Vector2(-75,87),Vector2(150,14)),float(box.health)/box.max_health,GOLD)
		for cube in b.resources.cubes:
			image("energy-cube",cube.pos,Vector2.ONE*b.resources.config.energyCubeDisplaySize)
	for ghost in b.effects.ghosts:
		image("gus-ghost",ghost.pos,Vector2(85,115))
	for grenade in b.effects.grenades:
		var p = minf(1,grenade.elapsed/grenade.f.config.clusterGrenadeFlightMs)
		image("tick-mine-transparent",grenade.start.lerp(grenade.pos,p)+Vector2(0,-140*4*p*(1-p)),Vector2(70,70))
	for mine in b.effects.mines:
		image("tick-mine-transparent",mine.pos,Vector2(70,70))
	fx.draw_melee(self)
	if b.training != null:
		training.tower(self,b)
	for f in b.fighters+b.heads:
		if f.unit_kind == "king_tower":
			continue
		if b.training != null and not f.alive():
			continue
		if f.owner != null and not f.alive():
			continue
		if not f.tether.is_empty():
			var a: Dictionary = f.tether
			var length = a.length*(1-a.elapsed/f.config.tetherRetractDurationMs) if a.retracting else a.length
			image("edgar-scarf",f.pos+a.direction*length/2,Vector2(length,34),a.direction.angle())
		var p: Vector2 = f.pos+Vector2(0,b.abilities.visual_height(f))
		var key: String = f.id+"-ball-transparent"
		if f.id == "tick-head":
			key = "tick-head-transparent"
		elif f.id == "tick" and b.heads.any(func(head): return head.owner == f and head.alive()):
			key = "tick-headless-transparent"
		if not f.musketeer.is_empty():
			musketeer.body(self,f,p,Color(1.7,1.7,1.7,1) if fx.flashes.has(f.uid) else (Color.WHITE if f.alive() else Color(0.6,0.6,0.6,0.45)))
		elif textures.has(key):
			# Original texture-only body. No colored circle or opaque backing.
			var tint = Color(1.7,1.7,1.7,1) if fx.flashes.has(f.uid) else Color.WHITE
			image(key,p,textures[key].get_size()*0.12,0,tint if f.alive() else Color(0.6,0.6,0.6,0.45))
		if f.alive():
			if (not f.shield.is_empty() and f.shield.current > 0) or f.incoming < 1:
				draw_arc(p,f.config.collisionRadius+13,0,TAU,48,GOLD if f.id == "mortis" else BLUE,8,true)
			var y = minf(f.pos.y+f.config.collisionRadius+26,full.end.y+25)
			bar(Rect2(f.pos.x-78,y,156,16),float(f.health)/f.max_health,BLUE if b.training != null or f.slot == 0 else RED)
			shell.title(self,str(f.health),Vector2(f.pos.x,y+39),23,Palette.PAPER)
			if not f.shield.is_empty() and f.shield.current > 0:
				text("("+str(f.shield.current)+")",Vector2(f.pos.x+90,y+18),25,BLUE)
			if f.id == "gus":
				for i in 3:
					var cell = Rect2(f.pos.x-63+i*44,y-22,38,12)
					draw_rect(cell,Color("f03d51") if f.ghost_ready else (GOLD if i < f.ghost_hits else Color(0,0,0,0)),true)
					draw_rect(cell,Color("43506b"),false,2)
			if f.id == "mortis":
				bar(Rect2(f.pos.x-78,y-20,156,9),f.long_charge/f.config.mortisLongDashChargeDurationMs,GOLD)
			if b.training != null and f in b.fighters:
				shell.title(self,"P%d" % [f.slot+1],f.pos+Vector2(0,-f.config.collisionRadius-18),23,BLUE)
			elif wide and f in b.fighters:
				image("energy-cube",f.pos+Vector2(-44,-f.config.collisionRadius-66),Vector2(72,72))
				text(str(f.cubes),f.pos+Vector2(2,-f.config.collisionRadius-54),40,Color.BLACK)
	musketeer.summons(self,b)
	for p in b.projectiles.items:
		if p.source.begins_with("musketeer_"):
			musketeer.projectile(self,p)
			continue
		match p.source:
			"spike_parent":
				image("spike-normal-parent-cropped",p.pos,Vector2.ONE*p.radius*2)
			"spike_split","spike_gadget":
				image("spike-split-needle-single" if p.source == "spike_split" else "spike-gadget-needle-single",p.pos,Vector2(52,26),p.velocity.angle())
			"gus_normal","gus_charged":
				image("gus-projectile-charged" if p.source == "gus_charged" else "gus-projectile",p.pos,Vector2(48,84)*p.radius/17.5,p.velocity.angle()+PI/2)
			_:
				fx.projectile(self,p)
	for swarm in b.mortis.swarms:
		image("mortis-super-bats",swarm.pos,Vector2(swarm.f.config.mortisSuperLength,swarm.f.config.mortisSuperWidth),swarm.direction.angle())
	fx.over(self,b)
	for effect in floats:
		var content = ("−" if effect.kind == "damage" else "+")+str(effect.amount)
		var at: Vector2 = effect.pos+Vector2(0,-110-effect.life*60)
		var aligned = at-Vector2(font.get_string_size(content,HORIZONTAL_ALIGNMENT_LEFT,-1,32).x/2,0)
		draw_string_outline(font,aligned,content,HORIZONTAL_ALIGNMENT_LEFT,-1,32,3,Color(0.02,0.05,0.06,0.9))
		text(content,at,32,Color("ff394e") if effect.kind == "damage" else Color("138340"),true)
	if b.training != null:
		training.hud(self,b)
		if app.paused:
			shell.pause(self)
		return
	shell.hud(self,b,wide)
	if app.battle_done:
		result(b,wide)
	elif b.finished:
		shell.title(self,"本局结束 · 准备下一局",Vector2(540,850),45,GOLD)
	if app.paused:
		shell.pause(self)

func result(b, wide: bool) -> void:
	shell.result(self,b,wide)
