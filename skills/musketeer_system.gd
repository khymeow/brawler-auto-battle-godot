extends RefCounted

const Fighter = preload("res://core/legacy_fighter.gd")
const G = preload("res://core/legacy_geometry.gd")
const S = preload("res://core/sniper_geometry.gd")
var turrets: Array = []
var deployments: Array = []

static func accepts(f) -> bool:
	return f.config.get("family","") == "musketeer"

func initialize(f) -> void:
	f.musketeer = {"route":f.config.route,"form":"normal","hits":0,"ammo":0,"line":{},"next_line":0.0,"uses":int(f.config.heroAbilityMaxUses),"deploying":false,"evolutions":0,"sniper_shots":0,"normal_hits":0,"turrets_deployed":0,"aim":Vector2.RIGHT}

func normal(b, f, target, neutral: bool) -> void:
	if not f.alive() or b.finished or f.state != "moving" or b.elapsed < f.next_attack or (f.pos.distance_to(target.pos) if neutral else b.attack_distance(f,target)) > f.config.normalAttackRange:
		return
	if (target.health <= 0 if neutral else not target.alive()):
		return
	f.next_attack = b.elapsed+f.config.normalAttackCooldownMs
	var flight: float = f.pos.distance_to(target.pos)/f.config.projectileSpeed
	var ratio: float = lerpf(f.config.normalPredictionMin,f.config.normalPredictionMax,b.random.next())
	var lead: Vector2 = (target.velocity*flight*ratio).limit_length(f.config.normalPredictionMaxLead)
	var angle: float = (target.pos+lead-f.pos).angle()+deg_to_rad((b.random.next()*2-1)*f.config.normalAimJitterDegrees)
	f.musketeer.aim = Vector2.from_angle(angle)
	b.projectiles.fire(f,f.musketeer.aim.angle(),f.config.normalAttackDamage,f.config.projectileSpeed,f.config.projectileRadius,f.config.normalAttackRange+f.config.projectileRadius*2,"musketeer_normal")
	b.cue("musketeer_fire",f)

func normal_hit(b, projectile: Dictionary, target) -> void:
	var f = projectile.f
	if projectile.source != "musketeer_normal" or projectile.get("counted",false) or not accepts(f) or not f.alive() or not b.enemy(f,target):
		return
	projectile.counted = true
	f.musketeer.normal_hits += 1
	if not b.can_charge_from(target):
		return
	if f.musketeer.route != "evolution" or f.musketeer.form != "normal":
		return
	f.musketeer.hits += 1
	if f.musketeer.hits >= f.config.evolutionRequiredNormalHits:
		f.musketeer.hits = 0
		f.musketeer.ammo = int(f.config.sniperAmmo)
		f.musketeer.form = "evolution"
		f.musketeer.evolutions += 1
		choose_line(b,f)
		b.cue("musketeer_evolution",f)

func choose_line(b, f, direction_override: Vector2 = Vector2.ZERO) -> void:
	var target = b.nearest(f)
	if target == null:
		return
	var offset: Vector2 = target.pos-f.pos
	var base = offset.angle()
	var direction: Vector2 = direction_override.normalized()
	if direction.is_zero_approx():
		var seconds = minf(f.config.sniperPredictionMaxMs/1000,offset.length()/f.config.sniperProjectileSpeed)
		var predicted: Vector2 = offset+(target.velocity-f.velocity)*seconds
		var limit = deg_to_rad(f.config.sniperAimAngleLimitDegrees)
		var angle = base+clampf(wrapf(predicted.angle()-base,-PI,PI),-limit,limit)
		direction = Vector2.from_angle(angle)
		var radius: float = target.config.collisionRadius+f.config.sniperCollisionTolerance
		if S.contains(offset,direction,f.config.sniperMaxRange,radius):
			var sign_value = 1 if (target.velocity-f.velocity).cross(offset) <= 0 else -1
			var separation = maxf(deg_to_rad(f.config.sniperInitialOffsetDegrees),asin(clampf((radius+f.config.sniperCollisionTolerance)/maxf(1,offset.length()),0,1))*1.15)
			direction = Vector2.from_angle(base+clampf(sign_value*separation,-limit,limit))
	var length = S.beam_length(f.pos,direction,f.config.sniperMaxRange,b.arena,b.obstacles)
	var line = {"direction":direction,"origin":f.pos,"previous_origin":f.pos,"length":length,"created":b.elapsed,"targets":{}}
	for unit in b.enemies(f):
		var relative: Vector2 = unit.pos-f.pos
		line.targets[unit.uid] = {"relative":relative,"armed":not S.contains(relative,direction,length,unit.config.collisionRadius+f.config.sniperCollisionTolerance)}
	f.musketeer.line = line

func update_line(b, f) -> void:
	var m: Dictionary = f.musketeer
	if m.form != "evolution" or m.ammo <= 0:
		return
	if m.line.is_empty():
		if b.elapsed >= m.next_line:
			choose_line(b,f)
		return
	var line: Dictionary = m.line
	line.origin = f.pos
	line.length = S.beam_length(f.pos,line.direction,f.config.sniperMaxRange,b.arena,b.obstacles)
	var crossing = INF
	for target in b.enemies(f):
		if target.airborne():
			line.targets.erase(target.uid)
			continue
		var relative: Vector2 = target.pos-f.pos
		var radius: float = target.config.collisionRadius+f.config.sniperCollisionTolerance
		if not line.targets.has(target.uid):
			line.targets[target.uid] = {"relative":relative,"armed":not S.contains(relative,line.direction,line.length,radius)}
			continue
		var tracker: Dictionary = line.targets[target.uid]
		if tracker.armed and not S.contains(tracker.relative,line.direction,line.length,radius):
			var entry = S.sweep_entry(tracker.relative,relative,line.direction,line.length,radius)
			if is_finite(entry):
				# The ray can translate beside an obstacle. Verify visibility at
				# contact using the interpolated relative/world positions, too.
				var relative_at: Vector2 = tracker.relative.lerp(relative,entry)
				var origin_at: Vector2 = line.get("previous_origin",f.pos).lerp(f.pos,entry)
				var visible = S.beam_length(origin_at,line.direction,f.config.sniperMaxRange,b.arena,b.obstacles)
				if S.contains(relative_at,line.direction,visible,radius):
					crossing = minf(crossing,entry)
		if not S.contains(relative,line.direction,line.length,radius):
			tracker.armed = true
		tracker.relative = relative
	line.previous_origin = f.pos
	if is_finite(crossing) and b.elapsed > line.created:
		b.projectiles.fire(f,line.direction.angle(),f.config.sniperDamage,f.config.sniperProjectileSpeed,f.config.projectileRadius,f.config.sniperMaxRange,"musketeer_sniper")
		m.sniper_shots += 1
		m.ammo -= 1
		m.line = {}
		m.next_line = b.elapsed+f.config.sniperReselectDelayMs
		b.cue("musketeer_sniper_fire",f)
		if m.ammo == 0:
			m.form = "normal"
			m.hits = 0

func placement(b, f, target) -> Dictionary:
	var c: Dictionary = f.config
	var radius: float = c.turretCollisionRadius
	if b.arena.size.x < radius*2 or b.arena.size.y < radius*2:
		return {}
	var direction: Vector2 = (target.pos-f.pos).normalized()
	var fallback: Dictionary = {}
	for degrees in c.turretDeployAnglesDegrees:
		var candidate: Vector2 = G.point(f.pos+direction.rotated(deg_to_rad(degrees))*c.turretDeployDistance,b.arena,radius)
		if (candidate-f.pos).dot(direction) < 0:
			continue
		var blocked = false
		for rect in b.obstacles:
			if rect.grow(radius+c.turretSpaceMargin).has_point(candidate):
				blocked = true
		for unit in b.all_units():
			if unit.alive() and unit.pos.distance_to(candidate) < unit.config.collisionRadius+radius+c.turretSpaceMargin:
				blocked = true
		if b.resources != null:
			for box in b.resources.boxes:
				if box.health > 0 and box.pos.distance_to(candidate) < box.radius+radius+c.turretSpaceMargin:
					blocked = true
		if blocked:
			continue
		if fallback.is_empty():
			fallback = {"pos":candidate}
		if candidate.distance_to(target.pos) <= c.turretRange+target.config.collisionRadius:
			return {"pos":candidate}
	return fallback if b.elapsed-f.spawned_at >= c.heroUnlockDelayMs+c.turretDeployFallbackDelayMs else {}

func deploy(b, f) -> void:
	if f.musketeer.uses <= 0 or f.musketeer.deploying:
		return
	var target = b.nearest(f)
	if target == null:
		return
	var spot = placement(b,f,target)
	if spot.is_empty():
		return
	f.musketeer.uses -= 1
	f.musketeer.deploying = true
	deployments.append({"f":f,"pos":spot.pos,"at":b.elapsed+f.config.turretDeployTimeMs})
	b.cue("musketeer_turret_deploy",f)

func spawn(b, item: Dictionary) -> void:
	var f = item.f
	if not f.alive() or b.finished:
		return
	var c: Dictionary = f.config
	var pos = G.point(item.pos,b.arena,c.turretCollisionRadius)
	for rect in b.obstacles:
		if rect.grow(c.turretCollisionRadius).has_point(pos):
			f.musketeer.deploying = false
			f.musketeer.uses += 1 # reservation cancelled before an entity was placed
			return
	if b.training != null and b.all_units().any(func(u): return u.alive() and u.pos.distance_to(pos) < u.config.collisionRadius+c.turretCollisionRadius+c.turretSpaceMargin):
		f.musketeer.deploying = false
		f.musketeer.uses += 1
		return
	b.sequence += 1
	var config = {"maxHealth":c.turretMaxHealth,"baseMoveSpeed":0,"collisionRadius":c.turretCollisionRadius,"normalAttackRange":c.turretRange}
	var turret = Fighter.new("trusty_turret",f.uid+"-turret-"+str(b.sequence),config,pos)
	turret.owner = f
	turret.unit_kind = "turret"
	turret.action = {"expires":INF if c.turretLifetimeMs <= 0 else b.elapsed+c.turretLifetimeMs,"direction":Vector2.RIGHT}
	turret.slot = f.slot
	f.musketeer.deploying = false
	f.musketeer.turrets_deployed += 1
	turrets.append(turret)
	b.counters.musketeer_turret_spawned = b.counters.get("musketeer_turret_spawned",0)+1
	for target in b.enemies(f):
		if not target.airborne() and target.pos.distance_to(pos) <= c.turretSpawnDamageRadius+target.config.collisionRadius:
			b.damage(f,target,c.turretSpawnDamage,"musketeer_turret_spawn")
	b.area_boxes(f,pos,c.turretSpawnDamageRadius,c.turretSpawnDamage)
	b.events.append({"kind":"landing","pos":pos,"radius":c.turretSpawnDamageRadius})

func clean(b) -> void:
	for item in deployments.duplicate():
		if not item.f.alive():
			item.f.musketeer.deploying = false
			deployments.erase(item)
	for turret in turrets.duplicate():
		if not turret.alive() or not turret.owner.alive() or b.elapsed >= turret.action.expires:
			var pos: Vector2 = turret.pos
			var destroyed = not turret.alive()
			turret.die()
			turrets.erase(turret)
			b.projectiles.items = b.projectiles.items.filter(func(p): return p.f != turret)
			b.pending = b.pending.filter(func(hit): return hit.target != turret and hit.f != turret)
			if destroyed:
				b.events.append({"kind":"explosion","pos":pos,"radius":turret.config.collisionRadius})
				b.cue("musketeer_turret_destroy",turret.owner)
	for f in b.fighters:
		if accepts(f) and not f.alive():
			f.musketeer.line = {}

func before(b) -> void:
	clean(b)
	for item in deployments.duplicate():
		if b.elapsed >= item.at:
			deployments.erase(item)
			spawn(b,item)

func after_movement(b) -> void:
	for f in b.fighters:
		if b.finished or not f.alive() or not accepts(f):
			continue
		if f.musketeer.route == "hero" and f.musketeer.form == "normal" and b.elapsed-f.spawned_at >= f.config.heroUnlockDelayMs:
			f.musketeer.form = "hero"
			b.cue("musketeer_hero",f)
		if f.musketeer.route == "hero" and f.musketeer.form == "hero":
			deploy(b,f)
		elif f.musketeer.route == "evolution":
			update_line(b,f)
	for turret in turrets:
		if b.finished or not turret.alive() or not turret.owner.alive():
			continue
		var c: Dictionary = turret.owner.config
		var nearest = null
		var distance = float(c.turretRange)
		for target in b.enemies(turret):
			var d = b.attack_distance(turret,target)
			if not target.airborne() and d <= distance:
				nearest = target
				distance = d
		if nearest != null and b.elapsed >= turret.next_attack:
			var direction: Vector2 = (nearest.pos-turret.pos).normalized()
			if S.beam_length(turret.pos,direction,distance,b.arena,b.obstacles)+nearest.config.collisionRadius < distance:
				continue
			turret.action.direction = direction
			turret.next_attack = b.elapsed+c.turretAttackCooldownMs
			turret.cubes = turret.owner.cubes
			b.projectiles.fire(turret,direction.angle(),c.turretAttackDamage,c.turretProjectileSpeed,c.turretProjectileRadius,c.turretRange+c.turretProjectileRadius*2,"musketeer_turret")
			b.cue("musketeer_turret_fire",turret)

func clear() -> void:
	for turret in turrets:
		turret.die()
	turrets.clear()
	deployments.clear()
