extends RefCounted

const G = preload("res://core/legacy_geometry.gd")
const S = preload("res://core/sniper_geometry.gd")
var items: Array = []

func fire(f, angle: float, damage: float, speed: float, radius: float, distance: float, source: String, charge: float = -1):
	var item = {"f":f,"pos":f.pos,"velocity":Vector2.from_angle(angle)*speed,"damage":damage,"radius":radius,"max":distance,"travel":0.0,"source":source,"charge":charge}
	items.append(item)
	return item

func fan(f, t, count: int, spread: float, damage: float, speed: float, radius: float, distance: float, source: String, charge: float = -1) -> void:
	var aim: float = (t.pos-f.pos).angle()
	for i in count:
		fire(f,aim+(0.0 if count == 1 else deg_to_rad(spread)*(float(i)/(count-1)-0.5)),damage,speed,radius,distance,source,charge)

func update(b, dt: float) -> void:
	var retained: Array = []
	var splits: Array = []
	for p in items:
		if b.finished:
			break
		if p.source.begins_with("musketeer_"):
			if update_musketeer(b,p,dt):
				retained.append(p)
			continue
		var previous: Vector2 = p.pos
		var delta: Vector2 = p.velocity*dt/1000
		p.pos += delta
		p.travel += delta.length()
		var target = null
		for unit in b.all_units():
			if unit.alive() and not unit.airborne() and b.enemy(p.f,unit) and unit.pos.distance_to(p.pos) <= unit.config.collisionRadius+p.radius:
				target = unit
				break
		var box = null
		if target == null and b.resources != null:
			for item in b.resources.boxes:
				if item.health > 0 and item.pos.distance_to(p.pos) <= item.radius+p.radius:
					box = item
					break
		var expired = p.travel >= p.max or not G.inside(p.pos,b.arena)
		if p.source == "spike_parent":
			if target != null or box != null or expired:
				var contact: Vector2 = p.pos
				if target != null:
					contact = G.impact(previous,p.pos,target.pos,target.config.collisionRadius+p.radius)
				elif box != null:
					contact = G.impact(previous,p.pos,box.pos,box.radius+p.radius)
				else:
					contact = G.point(contact,b.arena)
				splits.append({"p":p,"pos":contact})
			else:
				retained.append(p)
			continue
		if expired:
			continue
		var multiplier = b.effects.gus_multiplier(p.f) if p.f.id == "gus" else 1.0
		if target != null:
			p.pos = G.impact(previous,p.pos,target.pos,target.config.collisionRadius+p.radius)
			b.damage(p.f,target,p.damage*multiplier,p.source,p.charge)
			if p.f.id == "gus" and p.f.alive() and roundi(p.damage*multiplier*p.f.power()*b.damage_multiplier*target.incoming) > 0:
				if b.can_charge_from(target):
					b.effects.balloon_hit(b,p)
				else:
					b.cue("gus_hit",p.f)
		elif box != null:
			b.damage_box(p.f,box,p.damage*multiplier)
		else:
			retained.append(p)
	items = retained
	for split in splits:
		var p: Dictionary = split.p
		if not p.f.alive() or b.finished:
			continue
		var c: Dictionary = p.f.config
		for i in int(c.splitSpikeCount):
			var child = fire(p.f,p.velocity.angle()+i*TAU/c.splitSpikeCount,c.splitSpikeBaseDamage,c.splitSpikeSpeed,c.splitSpikeRadius,c.splitSpikeMaxDistance,"spike_split",c.splitSpikeBaseDamage)
			child.pos = split.pos+p.velocity.normalized()*maxf(0,p.radius-c.splitSpikeRadius)
		b.cue("spike_explosion",p.f)

func update_musketeer(b, p: Dictionary, dt: float) -> bool:
	if p.f.unit_kind == "turret" and (not p.f.alive() or not p.f.owner.alive()):
		return false
	var start: Vector2 = p.pos
	var delta: Vector2 = p.velocity*dt/1000
	var distance = delta.length()
	if distance <= 0:
		return false
	var expanded: Array = []
	for obstacle in b.obstacles:
		expanded.append(obstacle.grow(p.radius))
	var limit = minf(distance,maxf(0,p.max-p.travel))
	limit = minf(limit,S.beam_length(start,p.velocity.normalized(),limit,b.arena,expanded))
	var fraction = limit/distance
	var target = null
	var contact = INF
	for unit in b.all_units():
		if not unit.alive() or unit.airborne() or not b.enemy(p.f,unit):
			continue
		var old: Vector2 = unit.pos if p.get("fresh",true) else b.previous_positions.get(unit.uid,unit.pos)
		var entry = S.circle_entry(start-old,delta-(unit.pos-old),Vector2.ZERO,unit.config.collisionRadius+p.radius)
		if entry <= fraction and entry < contact:
			contact = entry
			target = unit
	var box = null
	if b.resources != null:
		for item in b.resources.boxes:
			if item.health > 0:
				var entry = S.circle_entry(start,delta,item.pos,item.radius+p.radius)
				if entry <= fraction and entry < contact:
					contact = entry
					box = item
					target = null
	if is_finite(contact):
		p.pos = start+delta*contact
		if target != null:
			b.musketeer.normal_hit(b,p,target)
			b.damage(p.f,target,p.damage,p.source)
		else:
			b.damage_box(p.f,box,p.damage)
		var owner = p.f.owner if p.f.unit_kind == "turret" else p.f
		if p.source != "musketeer_turret":
			b.cue("musketeer_sniper_hit" if p.source == "musketeer_sniper" else "musketeer_hit",owner)
		return false
	p.pos = start+delta*fraction
	p.travel += limit
	p.fresh = false
	return fraction >= 1 and p.travel < p.max and G.inside(p.pos,b.arena)
