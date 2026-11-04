extends RefCounted

static func point(point_value: Vector2, arena: Rect2, margin: float = 0) -> Vector2:
	var lo = arena.position + Vector2.ONE * margin
	var hi = arena.end - Vector2.ONE * margin
	return Vector2(arena.get_center().x if lo.x > hi.x else clampf(point_value.x, lo.x, hi.x), arena.get_center().y if lo.y > hi.y else clampf(point_value.y, lo.y, hi.y))

static func inside(p: Vector2, arena: Rect2) -> bool:
	return p.x >= arena.position.x and p.x <= arena.end.x and p.y >= arena.position.y and p.y <= arena.end.y

static func wall(f, arena: Rect2) -> void:
	if not f.alive():
		return
	var target = point(f.pos, arena, f.config.collisionRadius)
	if arena.size.x < f.config.collisionRadius*2:
		f.velocity.x = absf(f.velocity.x) if f.pos.x <= arena.get_center().x else -absf(f.velocity.x)
	if arena.size.y < f.config.collisionRadius*2:
		f.velocity.y = absf(f.velocity.y) if f.pos.y <= arena.get_center().y else -absf(f.velocity.y)
	if target.x > f.pos.x:
		f.velocity.x = absf(f.velocity.x)
	elif target.x < f.pos.x:
		f.velocity.x = -absf(f.velocity.x)
	if target.y > f.pos.y:
		f.velocity.y = absf(f.velocity.y)
	elif target.y < f.pos.y:
		f.velocity.y = -absf(f.velocity.y)
	f.pos = target

static func move(f, dt: float) -> void:
	if not f.alive():
		return
	if f.velocity.length() > 0:
		f.velocity = f.velocity.normalized() * f.speed()
	f.pos += f.velocity * dt / 1000.0

static func collide(a, b) -> bool:
	if not a.alive() or not b.alive():
		return false
	var offset: Vector2 = b.pos - a.pos
	var minimum: float = a.config.collisionRadius + b.config.collisionRadius
	if offset.length_squared() >= minimum * minimum:
		return false
	var direction = Vector2.RIGHT if offset.length() == 0 else offset.normalized()
	var overlap = minimum - offset.length()
	a.pos -= direction * overlap / 2
	b.pos += direction * overlap / 2
	var impulse: float = b.velocity.dot(direction) - a.velocity.dot(direction)
	a.velocity += direction * impulse
	b.velocity -= direction * impulse
	for f in [a, b]:
		f.velocity = (Vector2.RIGHT if f.velocity.length() == 0 else f.velocity.normalized()) * f.speed()
	return true

static func capsule(center: Vector2, radius: float, start: Vector2, end: Vector2, width: float) -> bool:
	return Geometry2D.get_closest_point_to_segment(center, start, end).distance_to(center) <= radius + width

static func rectangle(center: Vector2, radius: float, pos: Vector2, direction: Vector2, length: float, width: float) -> bool:
	var offset = center - pos
	var local = Vector2(offset.dot(direction), offset.dot(Vector2(-direction.y, direction.x)))
	return local.distance_to(local.clamp(Vector2(-length, -width) / 2, Vector2(length, width) / 2)) <= radius

static func impact(start: Vector2, end: Vector2, center: Vector2, radius: float) -> Vector2:
	var delta = end - start
	var offset = start - center
	var a = delta.length_squared()
	var b = 2 * offset.dot(delta)
	var c = offset.length_squared() - radius * radius
	var discriminant = b * b - 4 * a * c
	var t = clampf((-b - sqrt(discriminant)) / (2 * a), 0, 1) if discriminant >= 0 and a > 0 else 0.0
	return start + delta * t
