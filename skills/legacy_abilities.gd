extends RefCounted

const G = preload("res://core/legacy_geometry.gd")

func ability(b, f, t) -> bool:
	if not f.musketeer.is_empty():
		return false
	if not f.alive() or not t.alive() or f.state != "moving":
		return false
	var c: Dictionary = f.config
	var d: float = b.attack_distance(f,t)
	match f.id:
		"shelly":
			if f.super_charge >= 100 and d <= c.superAttackRange:
				b.projectiles.fan(f,t,c.superPelletCount,c.superSpreadDegrees,c.superDamagePerPellet,c.superProjectileSpeed,c.projectileRadius,c.superAttackRange+c.projectileRadius*2,"shelly_super")
				f.super_charge = 0
				f.next_attack = b.elapsed+c.normalAttackCooldownMs
				b.cue("shelly_super",f)
				return true
			if f.gadget_charge >= 100 and d >= c.gadgetTriggerMinDistance and d <= c.gadgetTriggerMaxDistance:
				f.gadget_charge = 0
				f.state = "dashing"
				f.action = {"start":f.pos,"direction":(t.pos-f.pos).normalized(),"elapsed":0.0,"duration":c.dashDurationMs,"distance":c.dashDistance}
				b.cue("shelly_dash",f)
				return true
		"edgar":
			if f.super_charge >= c.superChargeRequired and d >= c.superTriggerMinDistance and d <= c.superMaxRange and start_jump(b,f,t.pos,c.jumpDurationMs,c.landingRecoveryMs,c.jumpVisualHeight):
				f.super_charge = 0
				b.pending = b.pending.filter(func(hit): return hit.f.id != "edgar")
				b.cue("edgar_super",f)
				return true
			if f.gadget_charge >= 100 and d >= c.gadgetTriggerMinDistance and d <= c.gadgetMaxRange:
				f.gadget_charge = 0
				f.state = "tethering"
				f.tether = {"direction":(t.pos-f.pos).normalized(),"elapsed":0.0,"length":0.0,"retracting":false}
				b.pending = b.pending.filter(func(hit): return hit.f.id != "edgar")
				b.cue("edgar_tether",f)
				return true
		"primo":
			if f.super_charge >= 100 and d >= c.superTriggerMinDistance and d <= c.superMaxRange:
				var ratio = minf(1,d/c.superMaxRange)
				var duration = lerpf(c.superMinDurationMs,c.superMaxDurationMs,ratio)
				if start_jump(b,f,t.pos,duration,c.landingRecoveryMs,lerpf(c.superVisualHeightMin,c.superVisualHeightMax,ratio)):
					f.super_charge = 0
					b.cue("primo_super",f)
					return true
			if f.gadget_charge >= 100 and d <= c.meteorTriggerMaxDistance:
				f.gadget_charge = 0
				b.effects.meteors.append({"f":f,"pos":t.pos,"at":b.elapsed+c.meteorWarningDurationMs})
				b.cue("primo_meteor",f)
				return true
		"mortis":
			return b.mortis.ability(b,f,t)
		_:
			return b.effects.ability(b,f,t)
	return false

func normal(b, f, t, neutral: bool = false) -> void:
	if not f.musketeer.is_empty():
		b.musketeer.normal(b,f,t,neutral)
		return
	if f.state != "moving" or not f.alive() or b.finished or b.elapsed < f.next_attack or (f.pos.distance_to(t.pos) if neutral else b.attack_distance(f,t)) > f.config.normalAttackRange:
		return
	if neutral and t.health <= 0:
		return
	if not neutral and not t.alive():
		return
	var c: Dictionary = f.config
	if f.id == "mortis":
		if not neutral and b.resources != null:
			var objective = b.resources.objective_for(f)
			if objective.get("kind", "") == "cube":
				var cube = b.resources.find(objective.uid,"cube")
				if cube != null and absf((t.pos-f.pos).angle_to(cube.pos-f.pos)) > deg_to_rad(c.mortisPowerCubeAttackAngleDegrees):
					return
		b.mortis.start_dash(b,f,t.pos)
		return
	f.next_attack = b.elapsed+c.normalAttackCooldownMs
	match f.id:
		"shelly":
			b.projectiles.fan(f,t,c.pelletCount,c.pelletSpreadDegrees,c.pelletDamage,c.projectileSpeed,c.projectileRadius,c.normalAttackRange+c.projectileRadius*2,"shelly_normal",c.pelletDamage)
			b.cue("shelly_normal",f)
		"edgar", "primo":
			melee(b,f,t,0,neutral)
			for i in range(1,int(c.normalAttackHits)):
				b.pending.append({"f":f,"target":t,"at":b.elapsed+c.normalAttackHitIntervalMs*i,"index":i,"neutral":neutral})
		"spike":
			b.projectiles.fire(f,(t.pos-f.pos).angle(),0,c.parentProjectileSpeed,c.parentProjectileRadius,c.parentProjectileMaxDistance,"spike_parent")
			b.cue("spike_normal",f)
		"tick":
			var lead: Vector2 = t.velocity*c.clusterGrenadeFlightMs/1000*c.clusterGrenadeLeadRatio
			b.effects.grenades.append({"f":f,"start":f.pos,"pos":G.point(t.pos+lead,b.arena,c.mineTriangleRadius+c.mineCollisionRadius),"elapsed":0.0})
			b.cue("tick_normal",f)
		"gus":
			var flight = f.pos.distance_to(t.pos)/c.projectileSpeed
			var predicted = G.point(t.pos+t.velocity*flight*b.random.next()*c.gusPredictionFactorMax,b.arena,c.projectileRadius)
			b.projectiles.fire(f,(predicted-f.pos).angle(),c.gusProjectileBaseDamage,c.projectileSpeed,c.projectileRadius,c.gusProjectileMaxDistance,"gus_charged" if f.ghost_ready else "gus_normal",c.gusProjectileBaseDamage)
			b.cue("gus_attack",f)

func melee(b, f, t, index: int, neutral: bool) -> void:
	if b.finished or not f.alive() or (t.health <= 0 if neutral else not t.alive()) or (f.pos.distance_to(t.pos) if neutral else b.attack_distance(f,t)) > f.config.normalAttackRange:
		return
	if not neutral and t.airborne():
		return
	b.events.append({"kind":"melee","uid":f.uid,"id":f.id,"pos":f.pos,"target":t.pos,"index":index})
	b.cue("edgar_punch_01" if index == 0 else "edgar_punch_02",f) if f.id == "edgar" else b.cue("primo_punch",f)
	if neutral:
		b.damage_box(f,t,f.config.normalAttackDamagePerHit)
	else:
		b.damage(f,t,f.config.normalAttackDamagePerHit,f.id+"_normal",f.config.normalAttackDamagePerHit)

func start_jump(b, f, destination: Vector2, duration: float, recovery: float, height: float) -> bool:
	if f.state != "moving" or not f.alive():
		return false
	var offset = destination-f.pos
	if offset.length() < 0.001 or offset.length() > f.config.superMaxRange:
		return false
	f.state = "jumping"
	f.jump = {"start":f.pos,"landing":G.point(destination,b.arena,f.config.collisionRadius),"direction":offset.normalized(),"elapsed":0.0,"duration":duration,"recovery":recovery,"height":height,"landed":false}
	return true

func update_jumps(b, dt: float) -> void:
	for f in b.fighters:
		if f.jump.is_empty() or not f.alive():
			continue
		var a: Dictionary = f.jump
		var t = b.nearest(f)
		if not a.landed:
			if f.id == "edgar" and t != null:
				var direction: Vector2 = -t.velocity.normalized() if t.velocity.length() >= 0.001 else (f.pos-t.pos).normalized()
				if direction.is_zero_approx():
					direction = -a.direction
				a.landing = t.pos+direction*f.config.landingAttackGap
			a.landing = G.point(a.landing,b.arena,f.config.collisionRadius)
			if b.training != null:
				a.landing = b.training.safe_point(b,f,a.landing)
		a.elapsed += dt
		if not a.landed:
			var progress = minf(1,a.elapsed/a.duration)
			f.pos = a.start.lerp(a.landing,progress)
			if progress < 1:
				continue
			a.landed = true
			a.elapsed = 0.0
			if f.id == "edgar" and t != null and t.velocity.length() >= 0.001:
				a.direction = t.velocity.normalized()
				f.velocity = a.direction*f.speed()
			for target in b.enemies(f):
				if b.finished:
					break
				var d: float = b.attack_distance(f,target)
				if f.id == "edgar":
					if d <= f.config.directHitRadius:
						b.damage(f,target,f.config.directHitDamage,"edgar_landing")
					elif d <= f.config.areaDamageRadius:
						b.damage(f,target,f.config.areaDamage,"edgar_landing")
				elif d <= f.config.landingDamageRadius:
					if b.damage(f,target,f.config.landingBaseDamage,"primo_landing") > 0:
						b.effects.burn(b,f,target)
			if f.id == "edgar" and b.resources != null:
				for box in b.resources.boxes:
					var d: float = f.pos.distance_to(box.pos)
					if d <= f.config.directHitRadius+box.radius:
						b.damage_box(f,box,f.config.directHitDamage)
					elif d <= f.config.areaDamageRadius+box.radius:
						b.damage_box(f,box,f.config.areaDamage)
			elif f.id == "primo":
				b.area_boxes(f,f.pos,f.config.landingDamageRadius,f.config.landingBaseDamage)
				b.cue("primo_super_hit",f)
			b.events.append({"kind":"landing","pos":f.pos,"radius":180.0})
		elif a.elapsed >= a.recovery:
			f.velocity = a.direction*f.speed()
			f.jump = {}
			f.state = "moving"

func update_tethers(b, dt: float) -> void:
	for f in b.fighters:
		if f.state != "tethering" or f.tether.is_empty():
			continue
		var t = b.nearest(f)
		if t == null:
			continue
		var a: Dictionary = f.tether
		var c: Dictionary = f.config
		a.elapsed += dt
		if a.retracting:
			if a.elapsed >= c.tetherRetractDurationMs:
				f.state = "moving"
				f.tether = {}
			continue
		var previous: float = a.length
		a.length = minf(c.gadgetMaxRange,c.gadgetMaxRange*a.elapsed/c.tetherExtensionDurationMs)
		var hit = G.capsule(t.pos,t.config.collisionRadius,f.pos+a.direction*previous,f.pos+a.direction*a.length,c.tetherWidth/2)
		var wall = INF
		for axis in 2:
			if a.direction[axis] > 0:
				wall = minf(wall,(b.arena.end[axis]-f.pos[axis])/a.direction[axis])
			elif a.direction[axis] < 0:
				wall = minf(wall,(b.arena.position[axis]-f.pos[axis])/a.direction[axis])
		if hit or wall <= a.length:
			var destination = t.pos+a.direction*(t.config.collisionRadius+c.collisionRadius+c.behindTargetGap) if hit else f.pos+a.direction*(wall-c.collisionRadius-c.wallLandingGap)
			f.tether = {}
			f.state = "moving"
			start_jump(b,f,destination,c.tetherJumpDurationMs,c.tetherLandingRecoveryMs,c.tetherJumpVisualHeight)
			b.cue("edgar_tether_jump",f)
		elif a.length >= c.gadgetMaxRange:
			a.retracting = true
			a.elapsed = 0.0

func update_dash(b, f, dt: float) -> void:
	if f.id == "mortis":
		b.mortis.update_dash(b,f,dt)
		return
	var a: Dictionary = f.action
	a.elapsed = minf(a.duration,a.elapsed+dt)
	var progress = minf(1,a.elapsed/a.duration)
	var intended: Vector2 = a.start+a.direction*a.distance*progress
	f.pos = G.point(intended,b.arena,f.config.collisionRadius)
	if f.pos != intended or progress >= 1:
		f.velocity = a.direction*f.speed()
		f.state = "moving"
		f.action = {}

func visual_height(f) -> float:
	if not f.airborne():
		return 0
	var progress = minf(1,f.jump.elapsed/f.jump.duration)
	return -4*f.jump.height*progress*(1-progress)
