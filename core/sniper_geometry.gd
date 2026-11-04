extends RefCounted
# Relative-motion segment versus finite capsule; returns first contact fraction.
static func circle_entry(a: Vector2, delta: Vector2, center: Vector2, radius: float) -> float:
	var offset = a-center
	var aa = delta.length_squared()
	if offset.length_squared() <= radius*radius:
		return 0
	if aa < 0.0000001:
		return INF
	var bb = 2*offset.dot(delta)
	var cc = offset.length_squared()-radius*radius
	var disc = bb*bb-4*aa*cc
	if disc < 0:
		return INF
	var t = (-bb-sqrt(maxf(0,disc)))/(2*aa)
	return t if t >= 0 and t <= 1 else INF

static func ray_rect(origin: Vector2, direction: Vector2, rect: Rect2) -> float:
	var enter = 0.0
	var leave = INF
	for axis in 2:
		if absf(direction[axis]) < 0.0000001:
			if origin[axis] < rect.position[axis] or origin[axis] > rect.end[axis]:
				return INF
		else:
			var a = (rect.position[axis]-origin[axis])/direction[axis]
			var z = (rect.end[axis]-origin[axis])/direction[axis]
			enter = maxf(enter,minf(a,z))
			leave = minf(leave,maxf(a,z))
	if leave < enter or leave < 0:
		return INF
	return enter

static func beam_length(origin: Vector2, direction: Vector2, maximum: float, arena: Rect2, obstacles: Array) -> float:
	if not arena.has_point(origin):
		return 0
	var length = maximum
	for axis in 2:
		if direction[axis] > 0.0000001:
			length = minf(length,(arena.end[axis]-origin[axis])/direction[axis])
		elif direction[axis] < -0.0000001:
			length = minf(length,(arena.position[axis]-origin[axis])/direction[axis])
	for rect in obstacles:
		length = minf(length,ray_rect(origin,direction,rect))
	return maxf(0,length)

static func contains(relative: Vector2, direction: Vector2, length: float, radius: float) -> bool:
	return relative.distance_to(Geometry2D.get_closest_point_to_segment(relative,Vector2.ZERO,direction*length)) <= radius

static func sweep_entry(a: Vector2, z: Vector2, direction: Vector2, length: float, radius: float) -> float:
	var side = Vector2(-direction.y,direction.x)
	var local_a = Vector2(a.dot(direction),a.dot(side))
	var local_delta = Vector2((z-a).dot(direction),(z-a).dot(side))
	var result = minf(circle_entry(local_a,local_delta,Vector2.ZERO,radius),circle_entry(local_a,local_delta,Vector2(length,0),radius))
	var middle = ray_rect(local_a,local_delta,Rect2(0,-radius,length,radius*2))
	if middle <= 1:
		result = minf(result,middle)
	return result
