extends RefCounted

const Fighter = preload("res://core/legacy_fighter.gd")
const RNG = preload("res://core/legacy_random.gd")
const G = preload("res://core/legacy_geometry.gd")
const Resources = preload("res://core/legacy_resources.gd")
const Projectiles = preload("res://core/legacy_projectiles.gd")
const Abilities = preload("res://skills/legacy_abilities.gd")
const Effects = preload("res://skills/legacy_effects.gd")
const Mortis = preload("res://skills/legacy_mortis.gd")
const Catalog = preload("res://core/character_catalog.gd")
const Musketeer = preload("res://skills/musketeer_system.gd")
const Training = preload("res://core/training_rules.gd")
const DUEL_ARENA = Rect2(90, 250, 900, 1350)
const SHOWDOWN_ARENA = Rect2(120, 150, 3600, 1860)
const SPAWNS = [Vector2(480,390),Vector2(1200,330),Vector2(1920,330),Vector2(2640,330),Vector2(3360,390),Vector2(480,1770),Vector2(1200,1830),Vector2(1920,1830),Vector2(2640,1830),Vector2(3360,1770)]
var data: Dictionary
var fighters: Array = []
var heads: Array = []
var events: Array = []
var pending: Array = []
var elapsed = 0.0
var seed_value: int
var random
var mode: String
var arena: Rect2
var damage_multiplier: float
var resources = null
var projectiles = Projectiles.new()
var abilities = Abilities.new()
var effects = Effects.new()
var mortis = Mortis.new()
var musketeer = Musketeer.new()
var obstacles: Array = [] # existing arenas have no internal walls; Rect2s supported
var previous_positions: Dictionary = {}
var finished = false
var winner = ""
var counters: Dictionary = {}
var death_drops: Dictionary = {}
var sequence = 0
var max_duration = 60000.0
var training = null

func _init(seed_number: int = 42, roster: Array = ["shelly", "edgar"], battle_mode: String = "duel_1v1", multiplier: float = 1.0/3.0) -> void:
	data = Catalog.load_data()
	seed_value = seed_number
	random = RNG.new(seed_number)
	mode = battle_mode
	damage_multiplier = clampf(multiplier, 0, 2)
	if mode == "training":
		training = Training.new()
		training.initialize(self,roster)
		return
	arena = DUEL_ARENA if mode == "duel_1v1" else SHOWDOWN_ARENA
	var spawns = [Vector2(315,925),Vector2(765,925)] if mode == "duel_1v1" else SPAWNS.duplicate()
	if mode != "duel_1v1":
		assert(roster.size() == 10)
		for i in range(9, 0, -1):
			var j = random.index(i+1)
			var swap = spawns[i]
			spawns[i] = spawns[j]
			spawns[j] = swap
	for i in roster.size():
		var uid = ("left-" if i == 0 else "right-") + roster[i] if mode == "duel_1v1" else "showdown-p" + str(i+1)
		var f = Fighter.new(roster[i], uid, data[roster[i]], spawns[i])
		f.slot = i
		if Musketeer.accepts(f):
			musketeer.initialize(f)
		var angle = random.next() * TAU
		if absf(cos(angle)) < 0.25 or absf(sin(angle)) < 0.25:
			angle += PI / 8
		f.velocity = Vector2.from_angle(angle) * f.speed()
		fighters.append(f)
	for f in fighters:
		var same = fighters.filter(func(other): return other.id == f.id)
		f.label = f.config.displayName + (str(same.find(f)+1) if same.size() > 1 else "")
		if not f.musketeer.is_empty():
			cue("musketeer_deploy",f)
	if mode != "duel_1v1":
		resources = Resources.new(random, arena, SPAWNS)

func all_units() -> Array:
	return fighters + heads + musketeer.turrets

func enemies(f) -> Array:
	return all_units().filter(func(t): return t.alive() and enemy(f,t))

func enemy(f, t) -> bool:
	if training != null:
		return (f.owner if f.owner != null else f).team != (t.owner if t.owner != null else t).team
	return (f.owner if f.owner != null else f) != (t.owner if t.owner != null else t)

func attack_distance(f, t) -> float:
	var extra = maxf(0,t.config.collisionRadius-f.config.collisionRadius) if training != null and t.unit_kind == "king_tower" else 0.0
	return maxf(0,f.pos.distance_to(t.pos)-extra)

func nearest(f):
	var result = null
	var distance = INF
	for t in fighters:
		if not t.alive() or not enemy(f,t):
			continue
		var d = f.pos.distance_to(t.pos)
		if d < distance or (d == distance and t.uid < result.uid):
			result = t
			distance = d
	return result

func priority(f, fallback):
	var result = fallback
	var distance = INF
	for head in heads + musketeer.turrets:
		var d = f.pos.distance_to(head.pos)
		if head.alive() and enemy(f,head) and d <= f.config.normalAttackRange and d < distance:
			result = head
			distance = d
	return result

func cue(name: String, f) -> void:
	counters[name] = counters.get(name,0) + 1
	events.append({"kind":"cue","name":name,"uid":f.uid,"id":f.id,"pos":f.pos})

func can_charge_from(target) -> bool:
	# Summons are legitimate damage targets but never charge on-hit resources.
	return target in fighters and target.owner == null

func heal(f, amount: float) -> int:
	var actual = f.heal(amount)
	if actual > 0:
		events.append({"kind":"heal","uid":f.uid,"pos":f.pos,"amount":actual})
	return actual

func damage(f, target, base: float, source: String, charge_base: float = -1) -> int:
	if finished or not target.alive() or (training != null and not enemy(f,target)):
		return 0
	var scale = 1.0 if training != null and f.unit_kind == "king_tower" else damage_multiplier
	var requested = maxi(0, roundi(base * f.power() * scale * target.incoming))
	if requested == 0:
		return 0
	var shield_damage = 0
	if not target.shield.is_empty() and target.shield.current > 0:
		shield_damage = mini(requested, target.shield.current)
		target.shield.current -= shield_damage
		target.shield.absorbed += shield_damage
	var actual = mini(target.health, requested-shield_damage)
	target.health -= actual
	if actual + shield_damage > 0:
		events.append({"kind":"damage","uid":target.uid,"pos":target.pos,"amount":actual+shield_damage})
		if f.unit_kind == "turret":
			f.owner.damage_total += actual+shield_damage
		else:
			f.damage_total += actual + shield_damage
	if target.health == 0:
		target.die()
		if target in fighters and mode == "solo_showdown":
			target.placement = alive_count()+1
	elif target.id == "shelly" and not target.passive_used and target.health <= target.max_health * target.config.passiveHealThreshold:
		target.passive_used = true
		heal(target,target.config.passiveHealAmount)
	if can_charge_from(target) and source in ["shelly_normal","edgar_normal","primo_normal","spike_split","tick_mine","gus_normal","gus_charged","mortis_normal"]:
		var contribution = charge_base if charge_base >= 0 else actual
		if source == "primo_normal":
			contribution *= float(actual) / roundi(charge_base/3)
		f.super_charge = minf(100,f.super_charge + contribution/100)
	if target.id == "primo":
		target.super_charge = minf(100,target.super_charge + actual/200.0)
	if source == "edgar_normal" and actual > 0:
		heal(f,actual / f.power() * f.config.normalAttackLifeStealRatio)
	if mode != "duel_1v1":
		check_result()
	return actual

func damage_box(f, box: Dictionary, base: float) -> int:
	if resources == null or finished:
		return 0
	return resources.hit(box,maxi(0,roundi(base * f.power() * damage_multiplier)))

func area_boxes(f, p: Vector2, radius: float, base: float) -> void:
	if resources == null:
		return
	for box in resources.boxes:
		if box.pos.distance_to(p) <= radius+box.radius:
			damage_box(f,box,base)

func add_slow(f, source: String, ratio: float, duration: float) -> void:
	f.slow[source] = {"factor":1-ratio,"remaining":duration}

func update(dt: float) -> void:
	if not is_finite(dt) or dt <= 0:
		return
	# Match BattleManager.update exactly: 16 ms plus final remainder.
	var remaining = dt
	while remaining > 0 and not finished:
		step(minf(16,remaining))
		remaining -= 16

func step(dt: float) -> void:
	previous_positions.clear()
	for unit in all_units():
		previous_positions[unit.uid] = unit.pos
	elapsed += dt
	if mode == "solo_showdown":
		var progress = clampf(elapsed/90000,0,1)
		arena = Rect2(SHOWDOWN_ARENA.position.lerp(Vector2(1920,1080),progress),SHOWDOWN_ARENA.size*(1-progress))
	if training != null:
		training.before(self)
	mortis.before(self,dt)
	for f in fighters:
		if f.alive() and f.unit_kind != "king_tower" and not Musketeer.accepts(f):
			f.super_charge = minf(100,f.super_charge + dt/1000*2.5)
			f.gadget_charge = minf(100,f.gadget_charge+dt/f.config.gadgetChargeDurationMs*100)
	for f in all_units():
		for key in f.slow.keys():
			f.slow[key].remaining -= dt
			if f.slow[key].remaining <= 0:
				f.slow.erase(key)
	effects.before(self,dt)
	musketeer.before(self)
	if resources != null:
		resources.before(self)
	mortis.steer(self)
	if training != null:
		training.steer(self)
	abilities.update_jumps(self,dt)
	abilities.update_tethers(self,dt)
	for f in fighters:
		if f.unit_kind == "king_tower":
			continue
		if not f.jump.is_empty():
			continue
		if f.state == "dashing":
			abilities.update_dash(self,f,dt)
		else:
			G.move(f,dt)
			G.wall(f,arena)
	effects.update_heads(self,dt)
	var diameter = 0.0
	for f in fighters:
		if f.alive():
			diameter = maxf(diameter, f.config.collisionRadius*2)
	if arena.size.x >= diameter and arena.size.y >= diameter:
		for i in fighters.size():
			var a = fighters[i]
			if a.unit_kind == "king_tower" or not a.alive() or a.state == "dashing" or not a.jump.is_empty():
				continue
			for j in range(i+1,fighters.size()):
				var t = fighters[j]
				if t.unit_kind == "king_tower" or not t.alive() or t.state == "dashing" or not t.jump.is_empty():
					continue
				if G.collide(a,t) and mode != "duel_1v1":
					G.wall(a,arena)
					G.wall(t,arena)
	if training != null:
		training.constrain(self)
		training.attack(self)
	if resources != null:
		resources.pickups(fighters)
	effects.ghost_pickups(self)
	effects.clean_dead(self)
	musketeer.after_movement(self)
	# Preserve the original separate reverse-order melee queues. This matters
	# when two mirrored melee fighters deliver lethal second beats together.
	for group in ["edgar","primo","neutral"]:
		var queue = pending.duplicate()
		queue.reverse()
		for hit in queue:
			var category: String = "neutral" if hit.neutral else hit.f.id
			if category == group and hit.at <= elapsed:
				pending.erase(hit)
				abilities.melee(self,hit.f,hit.target,hit.index,hit.neutral)
	for f in fighters:
		if finished or f.unit_kind == "king_tower" or not f.alive() or f.state != "moving":
			continue
		var fallback = nearest(f)
		if fallback == null:
			continue
		var target = priority(f,fallback)
		var box = resources.box_for(f) if resources != null else null
		if f.id == "mortis" and abilities.ability(self,f,fallback):
			continue
		if box != null and f.pos.distance_to(target.pos) > f.config.normalAttackRange:
			abilities.normal(self,f,box,true)
		elif f.id == "mortis" or not abilities.ability(self,f,target):
			abilities.normal(self,f,target,false)
	projectiles.update(self,dt)
	effects.clean_dead(self)
	musketeer.clean(self)
	if resources != null:
		for f in fighters:
			if not f.alive() and not death_drops.has(f.uid):
				death_drops[f.uid] = true
				resources.spawn_cube(G.point(f.pos,arena))
	check_result()
	if finished:
		clear_transient()

func alive_count() -> int:
	return fighters.filter(func(f): return f.alive()).size()

func check_result() -> void:
	if finished:
		return
	if training != null:
		training.check_result(self)
		return
	var living = fighters.filter(func(f): return f.alive())
	if living.size() <= 1:
		winner = living[0].uid if living.size() == 1 else ""
		if living.size() == 1:
			living[0].placement = 1
	elif mode == "duel_1v1" and elapsed >= max_duration:
		winner = "" if fighters[0].health == fighters[1].health else (fighters[0].uid if fighters[0].health > fighters[1].health else fighters[1].uid)
	else:
		return
	finished = true

func clear_transient() -> void:
	if training != null:
		training.respawns.clear()
	projectiles.items.clear()
	pending.clear()
	effects.clear()
	mortis.swarms.clear()
	heads.clear()
	musketeer.clear()
	previous_positions.clear()
	for f in fighters:
		if not f.musketeer.is_empty():
			f.musketeer.line = {}
		f.velocity = Vector2.ZERO
		f.action.clear()
		f.jump.clear()
		f.tether.clear()
		f.shield.clear()
		f.ghost_hits = 0
		f.ghost_ready = false
		f.long_charge = 0
		f.incoming = 1
		f.gadget_until = 0
		f.state = "finished" if f.alive() else "dead"
	if resources != null:
		resources.boxes.clear()
		resources.cubes.clear()

func consume_events() -> Array:
	var result = events
	events = []
	return result
