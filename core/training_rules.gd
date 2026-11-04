extends RefCounted

const Fighter = preload("res://core/legacy_fighter.gd")
const G = preload("res://core/legacy_geometry.gd")
var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/training.json"))
var tower
var respawns: Dictionary = {}
var lives: Dictionary = {}

func arena() -> Rect2:
	var a: Array = config.arena
	return Rect2(a[0],a[1],a[2],a[3])

func spawn_point(b, slot: int, count: int, radius: float) -> Vector2:
	# Ring slots plus deterministic free-space search also handles live allies.
	for step in 120:
		var angle = -PI/2+TAU*slot/maxi(1,count)+step*TAU/120
		var ring: float = config.spawnRadius+floori(step/40.0)*150
		var p = G.point(b.arena.get_center()+Vector2.from_angle(angle)*ring,b.arena,radius)
		if not b.all_units().any(func(u): return u.alive() and u.pos.distance_to(p) < u.config.collisionRadius+radius+12):
			return p
	return G.point(b.arena.position+Vector2(radius+20,radius+20),b.arena,radius)

func initialize(b, roster: Array) -> void:
	b.arena = arena()
	for i in roster.size():
		var f = make_player(b,roster[i],i,roster.size())
		b.fighters.append(f)
	tower = Fighter.new("king_tower","king_tower",config.tower,b.arena.get_center())
	tower.unit_kind = "king_tower"
	tower.team = "tower"
	tower.slot = -1
	tower.label = "国王塔"
	b.fighters.append(tower)

func make_player(b, id: String, slot: int, count: int):
	lives[slot] = lives.get(slot,0)+1
	var f = Fighter.new(id,"training-p%d-life%d" % [slot+1,lives[slot]],b.data[id],spawn_point(b,slot,count,b.data[id].collisionRadius))
	f.team = "player"
	f.slot = slot
	f.spawned_at = b.elapsed
	f.label = "P%d %s" % [slot+1,f.config.displayName]
	if b.Musketeer.accepts(f):
		b.musketeer.initialize(f)
	return f

func release_life(b, f) -> void:
	# Remove every old-life reference before replacing the runtime identity.
	var owned = [f]+b.heads.filter(func(h): return h.owner == f)+b.musketeer.turrets.filter(func(t): return t.owner == f)
	b.projectiles.items = b.projectiles.items.filter(func(p): return p.f not in owned)
	b.pending = b.pending.filter(func(p): return p.f not in owned and p.target not in owned)
	for key in ["meteors","burns","fields","grenades","mines","tick_shields","ghosts"]:
		b.effects.set(key,b.effects.get(key).filter(func(e): return e.f != f and e.get("target") != f))
	b.mortis.swarms = b.mortis.swarms.filter(func(s): return s.f != f)
	b.heads = b.heads.filter(func(h): return h.owner != f)
	b.musketeer.deployments = b.musketeer.deployments.filter(func(d): return d.f != f)
	b.musketeer.turrets = b.musketeer.turrets.filter(func(t): return t.owner != f)
	f.musketeer.clear()
	b.events.append({"kind":"training_life_removed","uid":f.uid,"pos":f.pos})

func before(b) -> void:
	for i in b.fighters.size()-1:
		var f = b.fighters[i]
		if f.alive():
			continue
		if not respawns.has(i):
			release_life(b,f)
			respawns[i] = b.elapsed+config.respawnDelayMs
		elif b.elapsed >= respawns[i]:
			b.fighters[i] = make_player(b,f.id,i,b.fighters.size()-1)
			respawns.erase(i)
			b.counters.training_respawns = b.counters.get("training_respawns",0)+1
			b.events.append({"kind":"landing","pos":b.fighters[i].pos,"radius":80.0})

func steer(b) -> void:
	for f in b.fighters:
		if f == tower or not f.alive() or f.state != "moving":
			continue
		var radial: Vector2 = (f.pos-tower.pos).normalized()
		var minimum: float = tower.config.collisionRadius+f.config.collisionRadius+10
		var desired = maxf(minimum,minf(f.config.normalAttackRange*0.68,580))
		var error: float = f.pos.distance_to(tower.pos)-desired
		var direction = radial.orthogonal()*config.orbitRatio-radial*clampf(error/90,-1,1)
		f.velocity = direction.normalized()*f.speed()

func safe_point(b, f, p: Vector2) -> Vector2:
	var offset = p-tower.pos
	var minimum: float = tower.config.collisionRadius+f.config.collisionRadius+1
	if offset.length() < minimum:
		var direction = offset.normalized() if offset.length() > 0.001 else (f.pos-tower.pos).normalized()
		if direction.is_zero_approx():
			direction = Vector2.RIGHT
		p = tower.pos+direction*minimum
	return G.point(p,b.arena,f.config.collisionRadius)

func constrain(b) -> void:
	tower.pos = b.arena.get_center()
	tower.velocity = Vector2.ZERO
	for f in b.fighters:
		if f != tower and f.alive() and not f.airborne():
			f.pos = safe_point(b,f,f.pos)

func attack(b) -> void:
	if not tower.alive() or b.finished or b.elapsed < tower.next_attack:
		return
	var target = b.nearest(tower)
	if target == null or tower.pos.distance_to(target.pos) > config.tower.normalAttackRange:
		return
	tower.next_attack = b.elapsed+config.tower.normalAttackCooldownMs
	b.projectiles.fire(tower,(target.pos-tower.pos).angle(),config.tower.normalAttackDamage,config.tower.projectileSpeed,config.tower.projectileRadius,config.tower.normalAttackRange,"training_king")
	b.events.append({"kind":"training_fire","uid":tower.uid,"pos":tower.pos,"target":target.pos})
	b.counters.training_tower_shots = b.counters.get("training_tower_shots",0)+1

func check_result(b) -> void:
	if not tower.alive():
		b.events.append({"kind":"explosion","pos":tower.pos,"radius":210.0})
		b.finished = true
		b.winner = "training_complete"
		respawns.clear()
