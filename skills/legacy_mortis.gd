extends RefCounted

const G = preload("res://core/legacy_geometry.gd")
var swarms: Array = []

func ability(b, f, t) -> bool:
	var c: Dictionary = f.config
	var distance: float = f.pos.distance_to(t.pos)
	if f.super_charge >= c.superChargeRequired and distance <= c.mortisSuperMaxDistance:
		var direction: Vector2 = (t.pos-f.pos).normalized()
		swarms.append({"f":f,"pos":f.pos+direction*c.mortisSuperLength/2,"direction":direction,"travel":c.mortisSuperLength,"hits":{},"boxes":{}})
		f.super_charge = 0
		b.cue("mortis_super",f)
		return true
	if f.gadget_charge < 100 or distance > c.mortisGadgetChaseRange:
		return false
	if b.resources != null and b.resources.objective_for(f).has("uid"):
		return false
	var nearby = b.fighters.filter(func(tgt): return tgt.alive() and b.enemy(f,tgt) and f.pos.distance_to(tgt.pos) <= c.mortisGadgetChaseRange).size()
	if distance <= c.mortisGadgetEngageRange or (float(f.health)/f.max_health >= c.mortisGadgetHealthyRatio and nearby <= c.mortisGadgetMaxNearbyEnemies) or float(t.health)/t.max_health <= c.mortisGadgetLowTargetRatio:
		f.gadget_charge = 0
		f.gadget_until = b.elapsed+c.mortisGadgetDurationMs
		f.reposition_until = b.elapsed
		b.cue("mortis_gadget",f)
		return true
	return false

func start_dash(b, f, destination: Vector2) -> void:
	var c: Dictionary = f.config
	var direction = (destination-f.pos).normalized()
	if direction.is_zero_approx():
		direction = f.velocity.normalized() if f.velocity.length() > 0.001 else Vector2.RIGHT
	var charged = f.long_charge >= c.mortisLongDashChargeDurationMs
	var multiplier = c.mortisChargedDashDistanceMultiplier if charged else 1
	f.long_charge = 0
	f.state = "dashing"
	f.action = {"start":f.pos,"direction":direction,"elapsed":0.0,"duration":c.mortisDashDurationMs*multiplier,"distance":c.mortisDashDistance*multiplier,"charged":charged,"hits":{},"boxes":{}}
	if charged:
		f.incoming = c.mortisChargedDashDamageMultiplier
	f.next_attack = b.elapsed+c.normalAttackCooldownMs*(c.mortisGadgetCooldownMultiplier if f.gadget_until > b.elapsed else 1)
	b.cue("mortis_attack",f)

func update_dash(b, f, dt: float) -> void:
	var a: Dictionary = f.action
	var before: Vector2 = f.pos
	a.elapsed = minf(a.duration,a.elapsed+dt)
	var progress = minf(1,a.elapsed/a.duration)
	var intended: Vector2 = a.start+a.direction*a.distance*progress
	f.pos = G.point(intended,b.arena,f.config.collisionRadius)
	if intended != f.pos or progress >= 1:
		f.velocity = a.direction*f.speed()
		f.incoming = 1
		f.reposition_until = b.elapsed+(0 if f.gadget_until > b.elapsed else f.config.mortisRepositionDurationMs)
		f.action = {}
		f.state = "moving"
	for target in b.enemies(f):
		if target.airborne() or a.hits.has(target.uid):
			continue
		if G.capsule(target.pos,target.config.collisionRadius,before,f.pos,f.config.collisionRadius):
			a.hits[target.uid] = true
			b.damage(f,target,f.config.mortisNormalBaseDamage,"mortis_normal",f.config.mortisNormalBaseDamage)
	if b.resources != null:
		for box in b.resources.boxes:
			if box.health > 0 and not a.boxes.has(box.uid) and G.capsule(box.pos,box.radius,before,f.pos,f.config.collisionRadius):
				a.boxes[box.uid] = true
				b.damage_box(f,box,f.config.mortisNormalBaseDamage)

func steer(b) -> void:
	for f in b.fighters:
		if f.id != "mortis" or not f.alive() or f.state != "moving" or f.gadget_until <= b.elapsed:
			continue
		if b.resources != null and b.resources.objective_for(f).has("uid"):
			continue
		var t = b.nearest(f)
		if t != null and t.pos.distance_to(f.pos) > 0.001:
			f.velocity = (t.pos-f.pos).normalized()*f.speed()

func before(b, dt: float) -> void:
	for f in b.fighters:
		if f.id == "mortis" and f.alive():
			f.long_charge = minf(f.config.mortisLongDashChargeDurationMs,f.long_charge+dt)
	for swarm in swarms.duplicate():
		var f = swarm.f
		if not f.alive():
			swarms.erase(swarm)
			continue
		var c: Dictionary = f.config
		var movement = minf(c.mortisSuperSpeed*dt/1000,c.mortisSuperMaxDistance-swarm.travel)
		swarm.pos += swarm.direction*movement
		swarm.travel += movement
		for target in b.enemies(f):
			if not target.airborne() and not swarm.hits.has(target.uid) and G.rectangle(target.pos,target.config.collisionRadius,swarm.pos,swarm.direction,c.mortisSuperLength,c.mortisSuperWidth):
				swarm.hits[target.uid] = true
				var actual = b.damage(f,target,c.mortisSuperDamage,"mortis_bats")
				if target in b.fighters and actual > 0:
					b.heal(f,actual)
		if b.resources != null:
			for box in b.resources.boxes:
				if box.health > 0 and not swarm.boxes.has(box.uid) and G.rectangle(box.pos,box.radius,swarm.pos,swarm.direction,c.mortisSuperLength,c.mortisSuperWidth):
					swarm.boxes[box.uid] = true
					b.damage_box(f,box,c.mortisSuperDamage)
		var front: Vector2 = swarm.pos+swarm.direction*c.mortisSuperLength/2
		if swarm.travel >= c.mortisSuperMaxDistance or not G.inside(front,b.arena):
			swarms.erase(swarm)
