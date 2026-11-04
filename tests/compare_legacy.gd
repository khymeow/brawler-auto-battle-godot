extends SceneTree
const Battle = preload("res://core/legacy_battle.gd")
func _initialize() -> void:
	var reference = JSON.parse_string(FileAccess.get_file_as_string("res://evidence/legacy-reference.json"))
	var report: Array = []
	for entry in reference:
		var b = Battle.new(42,[entry.left,entry.right])
		var differences: Array = []
		for frame in entry.snapshots:
			if frame.at > b.elapsed:
				b.update(frame.at-b.elapsed)
			for i in 2:
				var f = b.fighters[i]
				var old: Dictionary = frame.fighters[i]
				var position = f.pos.distance_to(Vector2(old.x,old.y))
				if f.health != old.hp or position > 0.1:
					differences.append({"at":frame.at,"side":i,"old_hp":old.hp,"hp":f.health,"position_error":position,"old_elapsed":frame.elapsed,"elapsed":b.elapsed})
		var old_final: Dictionary = entry.snapshots.back()
		report.append({"left":entry.left,"right":entry.right,"winner_matches":b.winner == old_final.winner,"time_error":absf(b.elapsed-old_final.elapsed),"differences":differences})
	var matches = report.filter(func(item): return item.differences.is_empty()).size()
	var outcomes = report.filter(func(item): return item.winner_matches).size()
	var file = FileAccess.open("res://evidence/comparison.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"exact_pairings":matches,"matching_winners":outcomes,"pairs":report},"\t"))
	file.close()
	print("COMPARISON pairs=49 exact=",matches," winners=",outcomes)
	for item in report:
		if not item.differences.is_empty():
			print(item.left,"/",item.right," first=",item.differences[0])
	quit()
