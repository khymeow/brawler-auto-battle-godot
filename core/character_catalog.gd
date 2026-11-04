extends RefCounted

static func load_data() -> Dictionary:
	var result: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))
	var musketeer: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/musketeer.json"))
	for id in musketeer.routes:
		var data: Dictionary = musketeer.base.duplicate(true)
		data.merge(musketeer.routes[id],true)
		result[id] = data
	return result

static func ids() -> Array:
	return ["shelly","edgar","primo","spike","tick","gus","mortis","musketeer_evolution","musketeer_hero"]
