extends RefCounted

const G = preload("res://core/legacy_geometry.gd")
var config: Dictionary
var boxes: Array = []
var cubes: Array = []
var objectives: Dictionary = {}
var directions: Dictionary = {}
var sequence = 0

func _init(random, arena: Rect2, spawns: Array, attempts: int = -1) -> void:
	config = JSON.parse_string(FileAccess.get_file_as_string("res://data/showdown_power.json"))
	if attempts < 0:
		attempts = config.randomAttemptsPerBox
	var margin: float = config.powerBoxCollisionRadius + config.powerBoxBoundarySafetyMargin
	for i in int(config.powerBoxCount):
		for trial in attempts:
			var p = arena.position + Vector2.ONE * margin + Vector2(random.next() * (arena.size.x - margin * 2), random.next() * (arena.size.y - margin * 2))
			if can_place(p, arena, spawns, margin):
				add_box(p)
				break
	var y = arena.position.y + margin
	while y <= arena.end.y - margin and boxes.size() < config.powerBoxCount:
		var x = arena.position.x + margin
		while x <= arena.end.x - margin and boxes.size() < config.powerBoxCount:
			if can_place(Vector2(x, y), arena, spawns, margin):
				add_box(Vector2(x, y))
			x += config.powerBoxMinCenterDistance
		y += config.powerBoxMinCenterDistance
	assert(boxes.size() == 15, "Cannot place all 15 boxes")

func can_place(p: Vector2, arena: Rect2, spawns: Array, margin: float) -> bool:
	if p != G.point(p, arena, margin):
		return false
	for spawn in spawns:
		if p.distance_to(spawn) < config.powerBoxSpawnMinDistance:
			return false
	for box in boxes:
		if p.distance_to(box.pos) < config.powerBoxMinCenterDistance:
			return false
	return true

func add_box(p: Vector2) -> void:
	boxes.append({"uid": "power-box-" + str(boxes.size() + 1), "pos": p, "velocity": Vector2.ZERO, "health": int(config.powerBoxMaxHealth), "max_health": int(config.powerBoxMaxHealth), "radius": config.powerBoxCollisionRadius})

func spawn_cube(p: Vector2) -> void:
	sequence += 1
	cubes.append({"uid": "energy-cube-" + str(sequence), "pos": p, "radius": config.energyCubePickupRadius})

func invalidate(uid: String) -> void:
	for objective in objectives.values():
		if objective.get("uid", "") == uid:
			var last_scan = objective.get("scan",-INF)
			objective.clear()
			objective.scan = last_scan

func hit(box: Dictionary, amount: int) -> int:
	if box.health <= 0:
		return 0
	var actual = mini(box.health, amount)
	box.health -= actual
	if box.health == 0:
		spawn_cube(box.pos)
		invalidate(box.uid)
	return actual

func nearest(f, items: Array, radius: float):
	var result = null
	var distance = INF
	for item in items:
		var d = f.pos.distance_to(item.pos)
		if d <= radius and (d < distance or (d == distance and item.uid < result.uid)):
			result = item
			distance = d
	return result

func find(uid: String, kind: String):
	for item in cubes if kind == "cube" else boxes:
		if item.uid == uid and (kind == "cube" or item.health > 0):
			return item
	return null

func objective_for(f) -> Dictionary:
	return objectives.get(f.uid, {})

func box_for(f):
	var objective = objective_for(f)
	return find(objective.uid, "box") if objective.get("kind", "") == "box" else null

func before(b) -> void:
	boxes = boxes.filter(func(box): return box.health > 0 and G.inside(box.pos, b.arena))
	cubes = cubes.filter(func(cube): return G.inside(cube.pos, b.arena))
	for f in b.fighters:
		if not f.alive():
			objectives.erase(f.uid)
			directions.erase(f.uid)
			continue
		var objective: Dictionary = objectives.get(f.uid, {})
		var target = find(objective.get("uid", ""), objective.get("kind", ""))
		var radius: float = config.energyCubeDetectionRadius if objective.get("kind", "") == "cube" else config.powerBoxDetectionRadius
		var valid = target != null and f.pos.distance_to(target.pos) <= radius * config.objectiveReleaseMultiplier
		if b.elapsed - objective.get("scan", -INF) >= config.objectiveScanIntervalMs or (not objective.is_empty() and not valid):
			if not (valid and objective.get("kind", "") == "cube"):
				var cube = nearest(f, cubes, config.energyCubeDetectionRadius)
				if cube != null:
					objective = {"kind": "cube", "uid": cube.uid}
				else:
					var box = target if valid and objective.get("kind", "") == "box" else nearest(f, boxes, config.powerBoxDetectionRadius)
					objective = {"kind": "box", "uid": box.uid} if box != null else {}
			objective.scan = b.elapsed
		objectives[f.uid] = objective
		if f.state != "moving" or not f.jump.is_empty():
			continue
		if f.velocity.length() > 0.001:
			directions[f.uid] = f.velocity.normalized()
		if f.id == "mortis" and objective.get("kind", "") == "box" and f.reposition_until > b.elapsed and f.gadget_until <= b.elapsed:
			continue
		var near_enemy = b.fighters.any(func(enemy): return enemy != f and enemy.alive() and f.pos.distance_to(enemy.pos) <= f.config.normalAttackRange)
		var resource_priority = f.id == "mortis" and objective.has("uid")
		if (near_enemy and not resource_priority) or not objective.has("uid"):
			resume(f, b.random)
			continue
		target = find(objective.uid, objective.kind)
		if target == null or f.pos.distance_to(target.pos) <= 0.001:
			resume(f, b.random)
			continue
		if objective.kind == "box" and f.pos.distance_to(target.pos) <= maxf(f.config.normalAttackRange * 0.75, f.config.collisionRadius + target.radius):
			f.velocity = Vector2.ZERO
		else:
			f.velocity = (target.pos - f.pos).normalized() * f.speed()

func resume(f, random) -> void:
	if f.velocity.length() <= 0.001:
		if not directions.has(f.uid):
			directions[f.uid] = Vector2.from_angle(random.next() * TAU)
		f.velocity = directions[f.uid] * f.speed()

func pickups(fighters: Array) -> void:
	var stable = fighters.filter(func(f): return f.alive())
	stable.sort_custom(func(a, b): return a.uid < b.uid)
	cubes.sort_custom(func(a, b): return a.uid < b.uid)
	for cube in cubes.duplicate():
		for f in stable:
			if f.pos.distance_to(cube.pos) <= f.config.collisionRadius + cube.radius:
				f.add_cube()
				cubes.erase(cube)
				invalidate(cube.uid)
				break
