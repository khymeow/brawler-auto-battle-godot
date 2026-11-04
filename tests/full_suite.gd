extends SceneTree

const Battle = preload("res://core/legacy_battle.gd")
const Session = preload("res://core/game_session.gd")
const G = preload("res://core/legacy_geometry.gd")
var failures: Array = []
var checks = 0
var cases = 0
var results: Array = []
const IDS = ["shelly","edgar","primo","spike","tick","gus","mortis"]

func expect(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
		push_error(message)

func frozen(left: String = "shelly", right: String = "edgar", distance: float = 300):
	var b = Battle.new(42,[left,right])
	b.fighters[0].pos = Vector2(300,800)
	b.fighters[1].pos = Vector2(300+distance,800)
	for f in b.fighters:
		f.velocity = Vector2.ZERO
		f.next_attack = 1e15
	return b

func _initialize() -> void:
	for test in [stats_and_mirrors,legacy_movement,damage_and_charge,shelly_kit,edgar_kit,primo_kit,spike_kit,tick_kit,gus_kit,mortis_kit,resource_rules,shrink_and_ranking,session_rules,reference_openings,complete_matches]:
		var before = failures.size()
		test.call()
		cases += 1
		results.append({"test":test.get_method(),"status":"PASS" if before == failures.size() else "FAIL"})
		print(results.back().status," ",test.get_method())
	var report = {"cases":cases,"checks":checks,"failures":failures,"results":results,"godot":Engine.get_version_info().string}
	var file = FileAccess.open("res://evidence/full-tests.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print("FULL_TEST_RESULT cases=",cases," checks=",checks," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)

func stats_and_mirrors() -> void:
	for id in IDS:
		var b = Battle.new(42,[id,id])
		expect(b.fighters[0].uid != b.fighters[1].uid,"Mirror independent UID "+id)
		expect(b.fighters[0].health == b.data[id].maxHealth,"HP config "+id)
		b.fighters[0].super_charge = 100
		expect(b.fighters[1].super_charge == 0,"Mirror isolated charge "+id)

func legacy_movement() -> void:
	for id in IDS:
		var b = frozen(id,"shelly",400)
		var f = b.fighters[0]
		f.velocity = Vector2(0,-f.speed())
		b.update(100)
		expect(absf(f.velocity.x) < 0.001 and f.velocity.y < 0,"Ordinary movement never turns toward enemy "+id)
		f.pos = Vector2(10,800)
		G.wall(f,b.arena)
		expect(f.pos.x == 157.5,"Radius-safe wall "+id)

func damage_and_charge() -> void:
	var b = frozen()
	var s = b.fighters[0]
	var e = b.fighters[1]
	expect(b.damage(s,e,600,"shelly_normal",600) == 200,"Single global scale")
	expect(s.super_charge == 6,"Base-damage super charge")
	e.health = 6000
	b.damage(e,s,1080,"edgar_normal",1080)
	expect(e.health == 6126,"35 percent actual lifesteal")
	b.damage(e,s,15000,"test")
	expect(s.passive_used and s.health == 4780,"Passive 2340 once")
	b.damage(e,s,999999,"test")
	expect(not s.alive(),"Lethal never heals")
	b = frozen()
	b.damage_multiplier = 0
	expect(b.damage(b.fighters[0],b.fighters[1],600,"shelly_normal",600) == 0,"Zero percent")
	b.damage_multiplier = 2
	expect(b.damage(b.fighters[0],b.fighters[1],600,"test") == 1200,"Two hundred percent")

func shelly_kit() -> void:
	var b = frozen()
	var f = b.fighters[0]
	b.abilities.normal(b,f,b.fighters[1])
	expect(b.projectiles.items.is_empty(),"Cooldown prevents attack")
	f.next_attack = 0
	b.abilities.normal(b,f,b.fighters[1])
	expect(b.projectiles.items.size() == 5,"Five pellets")
	expect(is_equal_approx(rad_to_deg(b.projectiles.items.back().velocity.angle()-b.projectiles.items.front().velocity.angle()),23.8),"Latest normal spread")
	expect(b.projectiles.items[0].max == 511,"Range plus current diameter")
	f.super_charge = 100
	f.gadget_charge = 100
	b.projectiles.items.clear()
	b.abilities.ability(b,f,b.fighters[1])
	expect(b.projectiles.items.size() == 9 and f.gadget_charge == 100,"Nine pellet super priority")
	b = frozen("shelly","edgar",600)
	f = b.fighters[0]
	f.gadget_charge = 100
	b.update(1)
	b.update(220)
	expect(is_equal_approx(f.pos.x,570) and f.state == "moving","270 px dash")

func edgar_kit() -> void:
	var b = frozen("edgar","shelly",145)
	var f = b.fighters[0]
	f.next_attack = 0
	b.update(640)
	expect(b.fighters[1].health == 6360,"Continuous four hits in 640ms")
	b = frozen("edgar","shelly",300)
	f = b.fighters[0]
	f.super_charge = 100
	b.update(1)
	expect(f.airborne(),"Super starts jump")
	b.projectiles.fire(b.fighters[1],PI,600,900,12.5,511,"shelly_normal",600)
	b.projectiles.items[0].pos = f.pos+Vector2(10,0)
	b.projectiles.update(b,1)
	expect(f.health == 7400 and b.projectiles.items.size() == 1,"Airborne pass-through without consumption")
	b.update(500)
	expect(not f.airborne() and not f.jump.is_empty(),"Recovery vulnerable")
	var health = f.health
	b.projectiles.fire(b.fighters[1],PI,600,900,12.5,511,"shelly_normal",600)
	b.projectiles.items.back().pos = f.pos+Vector2(10,0)
	b.projectiles.update(b,1)
	expect(f.health == health-200,"Projectile hits in recovery")
	expect(b.fighters[1].health == 6807,"Direct landing only")
	b.update(120)
	expect(f.state == "moving","Jump recovers")
	b = frozen("edgar","shelly",250)
	f = b.fighters[0]
	f.gadget_charge = 100
	b.update(1)
	expect(f.state == "tethering" and not f.airborne(),"Tether has no immunity")
	b.update(180)
	expect(f.airborne() and f.jump.duration == 380,"Gadget reuses jump")

func primo_kit() -> void:
	var b = frozen("primo","shelly",145)
	b.fighters[0].next_attack = 0
	b.update(300)
	expect(b.fighters[1].health == 6788,"Four punches at 253")
	b = frozen("primo","shelly",300)
	var f = b.fighters[0]
	f.gadget_charge = 100
	b.update(1)
	expect(b.effects.meteors.size() == 1,"Meteor warning")
	b.update(700)
	expect(b.fighters[1].health == 6787,"Meteor 1013")
	b = frozen("primo","shelly",300)
	f = b.fighters[0]
	f.super_charge = 100
	b.update(1)
	var duration = f.jump.duration
	b.update(duration+16)
	expect(b.fighters[1].health == 7160 and b.effects.burns.size() == 1,"Jump 640 and burn")
	b.update(3000)
	expect(b.fighters[1].health == 6560,"Six burn ticks")

func spike_kit() -> void:
	var b = frozen("spike","shelly",300)
	var f = b.fighters[0]
	f.next_attack = 0
	b.update(1)
	expect(b.projectiles.items.size() == 1 and b.projectiles.items[0].source == "spike_parent","Parent projectile")
	b.fighters[1].pos.y += 600
	b.update(700)
	expect(b.projectiles.items.size() == 6,"Six independent split spikes")
	b = frozen("spike","shelly",200)
	f = b.fighters[0]
	f.gadget_charge = 100
	b.abilities.ability(b,f,b.fighters[1])
	expect(b.projectiles.items.size() == 5,"Five gadget needles")
	b = frozen("spike","shelly",300)
	f = b.fighters[0]
	f.super_charge = 100
	f.health = 4000
	b.update(1)
	b.update(500)
	expect(b.effects.fields.size() == 1 and b.effects.fields[0].started,"500 ms super throw")
	expect(b.fighters[1].health == 7533 and f.health == 4200,"Field damage and 75 percent healing")
	expect(not b.fighters[1].slow.is_empty(),"Field slow status")

func tick_kit() -> void:
	var b = frozen("tick","shelly",300)
	var f = b.fighters[0]
	f.next_attack = 0
	b.update(1)
	b.fighters[1].pos.x = 900
	b.update(500)
	expect(b.effects.mines.size() == 3,"Triangle three mines")
	var center = Vector2.ZERO
	for mine in b.effects.mines:
		center += mine.pos/3
	for mine in b.effects.mines:
		expect(absf(mine.pos.distance_to(center)-90) < 0.001,"Equilateral radius 90")
	b = frozen("tick","shelly",190)
	f = b.fighters[0]
	f.gadget_charge = 100
	b.update(1)
	expect(f.incoming == 0.5,"Tick half damage shield")
	b.update(1000)
	expect(f.incoming == 1 and b.fighters[1].health == 7347,"Shield ends explosion 453")
	b = frozen("tick","shelly",300)
	f = b.fighters[0]
	f.super_charge = 35
	b.update(1)
	expect(b.heads.size() == 1 and b.heads[0].health == 2000 and b.heads[0].speed() == 285,"Head stats")
	var head = b.heads[0]
	b.damage(b.fighters[1],head,999999,"test")
	b.update(1)
	expect(b.fighters[1].health == 7800,"Killed head does not explode")

func gus_kit() -> void:
	var b = frozen("gus","shelly",300)
	var f = b.fighters[0]
	for i in 3:
		b.effects.balloon_hit(b,{"f":f,"pos":Vector2(600,800)})
	expect(f.ghost_ready and b.effects.ghosts.is_empty(),"Three charge hits, no premature ghost")
	b.effects.balloon_hit(b,{"f":f,"pos":Vector2(600,800)})
	expect(not f.ghost_ready and b.effects.ghosts.size() == 1,"Fourth hit spawns owned ghost")
	f.health = 4000
	f.pos = Vector2(600,800)
	b.effects.ghost_pickups(b)
	expect(f.health == 5000 and b.effects.ghosts.is_empty(),"Current configured 1000 ghost heal")
	b = frozen("gus","shelly",190)
	f = b.fighters[0]
	f.super_charge = 100
	b.update(1)
	expect(f.shield.current == 2000,"Latest 2000 shield")
	b.damage(b.fighters[1],f,600,"test")
	expect(f.health == 6600 and f.shield.current == 1800,"Shield absorbs before HP")
	b.update(1000)
	expect(f.shield.current == 1400,"Linear shield decay minus absorbed")
	b.effects.ghosts.append({"f":f,"pos":b.fighters[1].pos,"removing":false})
	f.gadget_charge = 100
	b.abilities.ability(b,f,b.fighters[1])
	expect(b.effects.ghosts.is_empty() and b.fighters[1].health == 6900,"Shield boosted ghost explosion")

func mortis_kit() -> void:
	var b = frozen("mortis","shelly",160)
	var f = b.fighters[0]
	f.next_attack = 0
	f.long_charge = f.config.mortisLongDashChargeDurationMs
	b.update(1)
	expect(f.state == "dashing" and f.action.distance == 500 and f.incoming == 0.65,"Charged dash distance/reduction")
	b.update(360)
	expect(b.fighters[1].health == 6800 and f.incoming == 1,"Capsule hits once and restores reduction")
	b = frozen("mortis","shelly",500)
	f = b.fighters[0]
	f.super_charge = 100
	f.health = 6000
	b.update(1)
	b.update(700)
	expect(b.fighters[1].health == 7133 and f.health == 6667,"Bats 667 actual HP lifesteal")
	b = frozen("mortis","shelly",300)
	f = b.fighters[0]
	f.gadget_charge = 100
	b.update(1)
	expect(f.gadget_until > b.elapsed,"Five second gadget")
	b.update(16)
	expect(f.velocity.x > 0,"Only active gadget permits pursuit")

func resource_rules() -> void:
	var roster: Array = []
	for i in 10:
		roster.append(IDS[i%7])
	var b = Battle.new(99,roster,"solo_showdown")
	expect(b.resources.boxes.size() == 15,"15 boxes")
	for box in b.resources.boxes:
		expect(box.health == 3000,"Box HP")
		for spawn in b.SPAWNS:
			expect(box.pos.distance_to(spawn) >= 374.99,"Box spawn clearance")
	var box = b.resources.boxes[0]
	b.resources.hit(box,3000)
	b.resources.hit(box,3000)
	expect(b.resources.cubes.size() == 1,"One cube per box")
	var f = b.fighters[0]
	f.pos = box.pos
	b.resources.pickups([f])
	expect(f.cubes == 1 and f.max_health == 8580 and f.health == 8580,"Linear cube health growth")
	expect(b.resources.cubes.is_empty(),"Cube unique pickup")
	# Close enemies only resume the previous direction; they do not steer.
	b.resources.boxes.clear()
	b.resources.cubes.clear()
	b.resources.objectives.clear()
	f.velocity = Vector2(0,-f.speed())
	b.fighters[1].pos = f.pos+Vector2(100,0)
	b.resources.before(b)
	expect(absf(f.velocity.x) < 0.001 and f.velocity.y < 0,"Resource AI does not turn toward enemy")

func shrink_and_ranking() -> void:
	var roster: Array = []
	for i in 10:
		roster.append("shelly")
	var b = Battle.new(4,roster,"solo_showdown",0)
	b.elapsed = 44984
	b.update(16)
	expect(b.arena == Rect2(1020,615,1800,930),"45 second bounds")
	b.elapsed = 89984
	b.update(16)
	expect(b.arena.size == Vector2.ZERO and b.arena.position == Vector2(1920,1080),"90 second collapse")
	expect(b.fighters[0].health == 7800,"Shrink deals no damage")
	b.damage_multiplier = 2
	for f in b.fighters.slice(1):
		b.damage(b.fighters[0],f,999999,"test")
	expect(b.finished and b.fighters[0].placement == 1,"Last survivor rank one")
	expect(b.fighters[1].placement == 10 and b.fighters[9].placement == 2,"Elimination ranking")

func session_rules() -> void:
	var s = Session.new()
	s.match_format = "best_of_three"
	expect(not s.record("left-shelly"),"First win continues")
	expect(not s.record(""),"Draw adds no wins")
	expect(s.record("left-shelly") and s.left_wins == 2,"First to two ends series")
	s.set_damage(201)
	expect(s.damage_multiplier == 2,"Slider upper clamp")
	s.set_damage(-1)
	expect(s.damage_multiplier == 0,"Slider lower clamp")
	s.reset_series()
	expect(s.left_wins == 0 and s.rounds == 0 and s.damage_multiplier == 0,"Restart preserves multiplier")

func reference_openings() -> void:
	var reference = JSON.parse_string(FileAccess.get_file_as_string("res://evidence/legacy-reference.json"))
	for entry in reference:
		var b = Battle.new(42,[entry.left,entry.right])
		for frame in entry.snapshots:
			if frame.at > 8000:
				break
			if frame.at > b.elapsed:
				b.update(frame.at-b.elapsed)
			for i in 2:
				var old = frame.fighters[i]
				var f = b.fighters[i]
				expect(f.health == old.hp,"Original HP checkpoint "+entry.left+"/"+entry.right+" at "+str(frame.at))
				expect(f.pos.distance_to(Vector2(old.x,old.y)) < 0.1,"Original motion checkpoint "+entry.left+"/"+entry.right+" at "+str(frame.at))

func complete_matches() -> void:
	var records: Array = []
	for left in IDS:
		for right in IDS:
			var b = Battle.new(77,[left,right])
			b.update(60000)
			expect(b.finished,"Full duel "+left+"/"+right)
			var before = b.elapsed
			b.update(1000)
			expect(b.elapsed == before,"Finished battle remains stopped")
			records.append({"mode":"duel","left":left,"right":right,"winner":b.winner,"elapsed":b.elapsed})
	for seed_value in range(1,11):
		var roster: Array = []
		for i in 10:
			roster.append(IDS[(i+seed_value)%7])
		var b = Battle.new(seed_value,roster,"solo_showdown")
		b.update(120000)
		expect(b.finished,"Full showdown seed "+str(seed_value))
		var places: Array = []
		for f in b.fighters:
			places.append(f.placement)
			expect(f.pos.is_finite(),"Finite positions in shrinking field")
		places.sort()
		expect(places == [1,2,3,4,5,6,7,8,9,10],"Complete stable rankings")
		records.append({"mode":"showdown","seed":seed_value,"winner":b.winner,"elapsed":b.elapsed})
	var file = FileAccess.open("res://evidence/full-battles.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(records,"\t"))
	file.close()
