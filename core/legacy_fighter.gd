extends RefCounted

var id: String
var uid: String
var config: Dictionary
var pos: Vector2
var velocity = Vector2.ZERO
var health: int
var max_health: int
var base_health: int
var super_charge = 0.0
var gadget_charge = 0.0
var next_attack = 0.0
var passive_used = false
var state = "moving"
var action: Dictionary = {}
var jump: Dictionary = {}
var tether: Dictionary = {}
var slow: Dictionary = {}
var incoming = 1.0
var cubes = 0
var shield: Dictionary = {}
var ghost_hits = 0
var ghost_ready = false
var long_charge = 0.0
var gadget_until = 0.0
var reposition_until = 0.0
var owner = null
var damage_total = 0
var placement = 0
var label = ""
var slot = 0
var musketeer: Dictionary = {}
var unit_kind = "fighter"
var team = ""
var spawned_at = 0.0

func _init(character: String, runtime_id: String, data: Dictionary, spawn: Vector2) -> void:
	id = character
	uid = runtime_id
	config = data.duplicate(true)
	pos = spawn
	base_health = roundi(data.maxHealth)
	max_health = base_health
	health = max_health

func alive() -> bool:
	return health > 0

func airborne() -> bool:
	return not jump.is_empty() and not jump.landed

func speed() -> float:
	var factor = 1.0
	for effect in slow.values():
		factor = minf(factor, effect.factor)
	return float(config.baseMoveSpeed) * 1.5 * factor

func power() -> float:
	return 1.0 + cubes * 0.1

func heal(amount: float) -> int:
	if not alive():
		return 0
	var before = health
	health = mini(max_health, health + maxi(0, roundi(amount)))
	return health - before

func add_cube() -> void:
	cubes += 1
	max_health = roundi(base_health * power())
	health = mini(max_health, health + roundi(base_health * 0.1))

func die() -> void:
	health = 0
	velocity = Vector2.ZERO
	state = "dead"
	action.clear()
	jump.clear()
	tether.clear()
	slow.clear()
	shield.clear()
	incoming = 1.0
	ghost_hits = 0
	ghost_ready = false
	long_charge = 0.0
	gadget_until = 0.0
