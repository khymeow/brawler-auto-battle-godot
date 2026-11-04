extends RefCounted
# Exact unsigned Mulberry32 used by src/systems/SeededRandom.ts.
var state: int

func _init(seed_value: int) -> void:
	state = seed_value & 0xffffffff

func next() -> float:
	state = (state + 0x6d2b79f5) & 0xffffffff
	var value = state
	value = ((value ^ (value >> 15)) * (value | 1)) & 0xffffffff
	value ^= (value + (((value ^ (value >> 7)) * (value | 61)) & 0xffffffff)) & 0xffffffff
	return float((value ^ (value >> 14)) & 0xffffffff) / 4294967296.0

func index(limit: int) -> int:
	return int(floor(next() * limit))
