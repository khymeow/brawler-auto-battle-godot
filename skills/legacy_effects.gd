extends RefCounted

const G = preload("res://core/legacy_geometry.gd")
const Fighter = preload("res://core/legacy_fighter.gd")
var meteors: Array = []
var burns: Array = []
var fields: Array = []
var grenades: Array = []
var mines: Array = []
var tick_shields: Array = []
var ghosts: Array = []

func ability(b, f, t) -> bool:
	var c: Dictionary = f.config
	var d: float = f.pos.distance_to(t.pos)
	match f.id:
		"spike":
			if f.super_charge >= 100 and d <= c.superTriggerMaxDistance:
				f.super_charge = 0
				fields.append({"f":f,"start":f.pos,"pos":G.point(t.pos,b.arena),"remaining":c.superThrowDurationMs+c.superFieldDurationMs,"at":b.elapsed+c.superThrowDurationMs,"started":false})
				b.cue("spike_super",f)
				return true
			if f.gadget_charge >= 100 and d <= c.gadgetTriggerMaxDistance:
				f.gadget_charge = 0
				b.projectiles.fan(f,t,c.gadgetSpikeCount,c.gadgetSpreadDegrees,c.gadgetBaseDamagePerSpike,c.gadgetSpikeSpeed,c.splitSpikeRadius,c.gadgetSpikeRange,"spike_gadget",c.gadgetBaseDamagePerSpike)
				b.cue("spike_gadget",f)
				return true
		"tick":
			if f.super_charge >= c.superChargeRequired and not b.heads.any(func(head): return head.owner == f and head.alive()):
				f.super_charge = 0
				var data = {"maxHealth":c.tickHeadMaxHealth,"baseMoveSpeed":b.data.edgar.baseMoveSpeed*c.tickHeadMoveSpeedMultiplier,"collisionRadius":c.tickHeadCollisionRadius}
				b.sequence += 1
				var head = Fighter.new("tick-head",f.uid+"-head-"+str(b.sequence),data,f.pos)
				head.owner = f
				head.velocity = (t.pos-f.pos).normalized()*head.speed()
				b.heads.append(head)
				b.cue("tick_super_throw",f)
				return true
			if f.gadget_charge >= 100 and d <= c.gadgetTriggerRange and not tick_shields.any(func(item): return item.f == f):
				f.gadget_charge = 0
				f.incoming = c.gadgetShieldDamageReduction
				tick_shields.append({"f":f,"remaining":c.gadgetShieldDurationMs})
				b.cue("tick_gadget",f)
				return true
		"gus":
			if f.super_charge >= c.superChargeRequired and gus_threat(b,f):
				f.super_charge = 0
				f.shield = {"initial":c.gusShieldAmount,"current":int(c.gusShieldAmount),"start":b.elapsed,"duration":c.gusShieldDurationMs,"absorbed":0}
				for target in b.fighters:
					if target.alive() and b.enemy(f,target) and f.pos.distance_to(target.pos) <= c.gusSuperKnockbackRange:
						knock(b,f,target,c.gusSuperKnockbackDistance)
				b.cue("gus_shield",f)
				return true
			var owned = ghosts.filter(func(ghost): return ghost.f == f and not ghost.get("removing",false))
			if f.gadget_charge >= 100 and not owned.is_empty():
				var stepped = owned.any(func(ghost): return b.fighters.any(func(target): return target.alive() and b.enemy(f,target) and target.pos.distance_to(ghost.pos) <= c.gusGhostTriggerRadius+target.config.collisionRadius))
				if stepped:
					f.gadget_charge = 0
					for ghost in owned:
						ghost.removing = true
						for target in b.enemies(f):
							if not target.airborne() and target.pos.distance_to(ghost.pos) <= c.gusGhostExplosionRadius+target.config.collisionRadius:
								b.damage(f,target,c.gusGhostExplosionBaseDamage*gus_multiplier(f),"gus_ghost")
						b.area_boxes(f,ghost.pos,c.gusGhostExplosionRadius,c.gusGhostExplosionBaseDamage*gus_multiplier(f))
						b.events.append({"kind":"explosion","pos":ghost.pos,"radius":c.gusGhostExplosionRadius})
						ghosts.erase(ghost)
					b.cue("gus_hit",f)
					return true
	return false

func gus_multiplier(f) -> float:
	return f.config.gusShieldDamageMultiplier if not f.shield.is_empty() and f.shield.current > 0 else 1.0

func gus_threat(b, f) -> bool:
	for t in b.fighters:
		if t.alive() and b.enemy(f,t) and t.pos.distance_to(f.pos) <= f.config.gusEnemyThreatRange:
			return true
	for p in b.projectiles.items:
		if p.damage <= 0 or not G.inside(p.pos,b.arena) or not b.enemy(f,p.f):
			continue
		var relative: Vector2 = p.pos-f.pos
		var velocity: Vector2 = p.velocity-f.velocity
		if velocity.length_squared() <= 0.001 or relative.dot(velocity) >= 0:
			continue
		if relative.length() <= f.config.gusProjectileThreatRadius:
			return true
		var seconds = -relative.dot(velocity)/velocity.length_squared()
		if seconds >= 0 and seconds <= f.config.gusProjectilePredictionWindowMs/1000 and (relative+velocity*seconds).length() <= f.config.collisionRadius+p.radius:
			return true
	return false

func knock(b, f, target, distance: float) -> void:
	if target.unit_kind == "king_tower":
		return
	var direction: Vector2 = (target.pos-f.pos).normalized()
	if direction.is_zero_approx():
		direction = Vector2.RIGHT
	target.pos += direction*distance
	target.velocity = direction*target.speed()
	G.wall(target,b.arena)

func burn(b, f, t) -> void:
	for item in burns:
		if item.f == f and item.target == t:
			item.remaining = f.config.burnDurationMs
			item.at = b.elapsed+f.config.burnTickIntervalMs
			return
	burns.append({"f":f,"target":t,"remaining":f.config.burnDurationMs,"at":b.elapsed+f.config.burnTickIntervalMs})

func before(b, dt: float) -> void:
	for item in meteors.duplicate():
		if item.at > b.elapsed:
			continue
		item.pos = G.point(item.pos,b.arena)
		for t in b.enemies(item.f):
			if t.pos.distance_to(item.pos) <= item.f.config.meteorRadius:
				b.damage(item.f,t,item.f.config.meteorBaseDamage,"primo_meteor")
		b.area_boxes(item.f,item.pos,item.f.config.meteorRadius,item.f.config.meteorBaseDamage)
		b.events.append({"kind":"explosion","pos":item.pos,"radius":item.f.config.meteorRadius})
		b.cue("primo_meteor_explosion",item.f)
		meteors.erase(item)
	for item in burns.duplicate():
		if not item.target.alive() or item.remaining <= 0:
			burns.erase(item)
			continue
		if item.at <= b.elapsed:
			b.damage(item.f,item.target,item.f.config.burnTotalBaseDamage/6,"primo_burn")
			item.at += item.f.config.burnTickIntervalMs
		item.remaining -= dt
	for field in fields.duplicate():
		field.remaining -= dt
		if field.remaining <= 0 or not field.f.alive():
			fields.erase(field)
			continue
		if not field.started and b.elapsed >= field.at:
			field.pos = G.point(field.pos,b.arena)
			field.started = true
			b.cue("spike_explosion",field.f)
		if not field.started:
			continue
		if not G.inside(field.pos,b.arena):
			fields.erase(field)
			continue
		for target in b.enemies(field.f):
			if target.pos.distance_to(field.pos) <= field.f.config.superFieldRadius:
				b.add_slow(target,"field-"+field.f.uid+str(field.pos),field.f.config.superSlowRatio,32)
				if b.elapsed >= field.at:
					var actual = b.damage(field.f,target,field.f.config.superBaseDamagePerTick,"spike_field")
					b.heal(field.f,roundi(actual/field.f.power()*field.f.config.superHealRatio))
		if b.elapsed >= field.at:
			b.area_boxes(field.f,field.pos,field.f.config.superFieldRadius,field.f.config.superBaseDamagePerTick)
			field.at += field.f.config.superTickIntervalMs
	for grenade in grenades.duplicate():
		grenade.elapsed += dt
		var c: Dictionary = grenade.f.config
		if grenade.elapsed < c.clusterGrenadeFlightMs:
			continue
		var center = G.point(grenade.pos,b.arena,c.mineTriangleRadius+c.mineCollisionRadius)
		for degrees in [90,210,330]:
			mines.append({"f":grenade.f,"pos":G.point(center+Vector2.from_angle(deg_to_rad(degrees))*c.mineTriangleRadius,b.arena,c.mineCollisionRadius),"remaining":c.mineLifetimeMs})
		grenades.erase(grenade)
	for mine in mines.duplicate():
		if not G.inside(mine.pos,b.arena):
			mines.erase(mine)
			continue
		mine.remaining -= dt
		var c: Dictionary = mine.f.config
		var touched = b.enemies(mine.f).any(func(t): return not t.airborne() and t.pos.distance_to(mine.pos) <= t.config.collisionRadius+c.mineCollisionRadius)
		if touched or mine.remaining <= 0:
			for t in b.enemies(mine.f):
				if not t.airborne() and t.pos.distance_to(mine.pos) <= c.mineExplosionRadius+t.config.collisionRadius:
					b.damage(mine.f,t,c.mineBaseDamage,"tick_mine",c.mineBaseDamage)
			b.area_boxes(mine.f,mine.pos,c.mineExplosionRadius,c.mineBaseDamage)
			b.events.append({"kind":"explosion","pos":mine.pos,"radius":c.mineExplosionRadius})
			b.cue("tick_explosion",mine.f)
			mines.erase(mine)
	for shield in tick_shields.duplicate():
		shield.remaining -= dt
		if shield.remaining > 0 and shield.f.alive():
			continue
		var f = shield.f
		f.incoming = 1
		if f.alive():
			for t in b.enemies(f):
				if not t.airborne() and t.pos.distance_to(f.pos) <= f.config.gadgetExplosionRadius:
					b.damage(f,t,f.config.gadgetExplosionBaseDamage,"tick_gadget")
					if t.alive() and t in b.fighters:
						knock(b,f,t,f.config.gadgetKnockbackDistance)
			b.area_boxes(f,f.pos,f.config.gadgetExplosionRadius,f.config.gadgetExplosionBaseDamage)
			b.events.append({"kind":"explosion","pos":f.pos,"radius":f.config.gadgetExplosionRadius})
			b.cue("tick_explosion",f)
		tick_shields.erase(shield)
	for f in b.fighters:
		if not f.shield.is_empty():
			var s: Dictionary = f.shield
			var progress = clampf((b.elapsed-s.start)/s.duration,0,1)
			s.current = roundi(maxf(0,s.initial*(1-progress)-s.absorbed))

func update_heads(b, dt: float) -> void:
	for head in b.heads:
		if not head.alive():
			continue
		if not head.owner.alive():
			head.die()
			continue
		var t = b.nearest(head)
		if t == null:
			continue
		if head.pos.distance_to(t.pos) > 0:
			head.velocity = (t.pos-head.pos).normalized()*head.speed()
		G.move(head,dt)
		G.wall(head,b.arena)
		if not t.airborne() and t.pos.distance_to(head.pos) <= t.config.collisionRadius+head.config.collisionRadius:
			b.damage(head.owner,t,head.owner.config.tickHeadBaseDamage,"tick_head")
			b.area_boxes(head.owner,head.pos,head.owner.config.tickHeadExplosionRadius,head.owner.config.tickHeadBaseDamage)
			b.events.append({"kind":"explosion","pos":head.pos,"radius":head.owner.config.tickHeadExplosionRadius})
			b.cue("tick_explosion",head.owner)
			head.die()

func balloon_hit(b, p: Dictionary) -> void:
	var f = p.f
	b.cue("gus_hit",f)
	if f.ghost_ready:
		ghosts.append({"f":f,"pos":G.point(p.pos,b.arena),"removing":false})
		f.ghost_hits = 0
		f.ghost_ready = false
	else:
		f.ghost_hits = mini(3,f.ghost_hits+1)
		f.ghost_ready = f.ghost_hits >= 3

func ghost_pickups(b) -> void:
	for ghost in ghosts.duplicate():
		if not ghost.f.alive() or not G.inside(ghost.pos,b.arena):
			ghosts.erase(ghost)
		elif ghost.pos.distance_to(ghost.f.pos) <= ghost.f.config.collisionRadius+ghost.f.config.gusGhostTriggerRadius:
			b.heal(ghost.f,ghost.f.config.gusGhostHealAmount)
			ghosts.erase(ghost)

func clean_dead(b) -> void:
	for f in b.fighters:
		if f.id == "gus" and not f.alive():
			b.projectiles.items = b.projectiles.items.filter(func(p): return p.f != f)
			ghosts = ghosts.filter(func(ghost): return ghost.f != f)

func clear() -> void:
	meteors.clear()
	burns.clear()
	fields.clear()
	grenades.clear()
	mines.clear()
	tick_shields.clear()
	ghosts.clear()
