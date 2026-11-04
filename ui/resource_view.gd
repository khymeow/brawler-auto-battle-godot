extends RefCounted
# Observe HP and disappearance to show short wood chips; never infer a new drop.
const P = preload("res://ui/arena_theme.gd")
var battle_id = 0
var previous: Dictionary = {}
var flashes: Dictionary = {}
var chips: Array = []
var pickups: Array = []
var counts: Dictionary = {}

func clear() -> void:
	battle_id = 0
	previous.clear()
	flashes.clear()
	chips.clear()
	pickups.clear()
	counts.clear()

func observe(b, dt: float) -> void:
	if b == null or b.resources == null:
		clear()
		return
	if battle_id != b.get_instance_id():
		clear()
		battle_id = b.get_instance_id()
	for id in flashes.keys():
		flashes[id] -= dt
		if flashes[id] <= 0:
			flashes.erase(id)
	for chip in chips:
		chip.life += dt
	for pickup in pickups:
		pickup.life += dt
	chips = chips.filter(func(item): return item.life < 0.25)
	pickups = pickups.filter(func(item): return item.life < 0.4)
	var current: Dictionary = {}
	for box in b.resources.boxes:
		current[box.uid] = {"health":box.health,"pos":box.pos}
		if previous.has(box.uid) and previous[box.uid].health > box.health:
			flashes[box.uid] = 0.09
	for id in previous:
		if previous[id].health > 0 and (not current.has(id) or current[id].health <= 0):
			# Shrink removal has no cube and must not appear to be a box kill.
			if b.resources.cubes.any(func(c): return c.pos.distance_to(previous[id].pos) < 1):
				chips.append({"pos":previous[id].pos,"life":0.0})
	previous = current
	for f in b.fighters:
		if f.cubes > counts.get(f.uid,f.cubes):
			pickups.append({"pos":f.pos,"life":0.0})
		counts[f.uid] = f.cubes
	chips = chips.slice(maxi(0,chips.size()-15))
	pickups = pickups.slice(maxi(0,pickups.size()-10))

func draw(v, b) -> void:
	for box in b.resources.boxes:
		if box.health <= 0:
			continue
		v.image("power-box",box.pos,Vector2.ONE*b.resources.config.powerBoxDisplaySize,0,Color(1.6,1.6,1.6) if flashes.has(box.uid) else Color.WHITE)
		if box.health < box.max_health:
			v.bar(Rect2(box.pos+Vector2(-75,-99),Vector2(150,17)),float(box.health)/box.max_health,P.RED)
			v.shell.title(v,str(box.health),box.pos+Vector2(0,-110),25,P.PAPER)
	for cube in b.resources.cubes:
		v.image("energy-cube",cube.pos,Vector2.ONE*b.resources.config.energyCubeDisplaySize)
	for chip in chips:
		for i in 5:
			var at: Vector2 = chip.pos+Vector2.from_angle(i*TAU/5)*(16+chip.life*145)
			v.draw_rect(Rect2(at,Vector2(12,6)),Color(0.59,0.36,0.17,1-chip.life/0.25))
	for pickup in pickups:
		v.shell.title(v,"+1",pickup.pos+Vector2(0,-115-pickup.life*55),29,P.GREEN)
