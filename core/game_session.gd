extends RefCounted

const Catalog = preload("res://core/character_catalog.gd")
var data: Dictionary = Catalog.load_data()
var hero_ids: Array = Catalog.ids()
var selection_ids: Array = ["shelly","edgar","primo","spike","tick","gus","mortis","musketeer"]
var mode = "duel_1v1"
var left = "shelly"
var right = "edgar"
var slots: Array = []
var match_format = "single"
var left_wins = 0
var right_wins = 0
var rounds = 0
var damage_multiplier = 1.0/3.0
var sequence = 0
var training_roster: Array = ["shelly"]

func _init() -> void:
	for i in 10:
		slots.append(hero_ids[i%7])

func reset_series() -> void:
	left_wins = 0
	right_wins = 0
	rounds = 0

func record(winner: String) -> bool:
	if complete():
		return true
	if winner.begins_with("left-"):
		left_wins += 1
	elif winner.begins_with("right-"):
		right_wins += 1
	rounds += 1
	return complete()

func complete() -> bool:
	return rounds > 0 and (match_format == "single" or left_wins >= 2 or right_wins >= 2)

func set_damage(percent: float) -> void:
	damage_multiplier = clampf(roundf(percent),0,200)/100.0

func roster() -> Array:
	if mode == "training":
		return training_roster.duplicate()
	return [left,right] if mode == "duel_1v1" else slots.duplicate()

func next_seed() -> int:
	sequence += 1
	return (int(Time.get_unix_time_from_system()*1000)+sequence)&0xffffffff
