extends SceneTree
const Battle = preload("res://core/legacy_battle.gd")
const S = preload("res://core/sniper_geometry.gd")
const Victory = preload("res://ui/victory_presentation.gd")
const Catalog = preload("res://core/character_catalog.gd")
var failures: Array = []
var checks = 0
var records: Array = []
var sniper_reliability: Dictionary = {}

func expect(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures.append(label)
		push_error(label)

func frozen(route: String = "evolution", opponent: String = "shelly"):
	var b = Battle.new(42,["musketeer_"+route,opponent],"duel_1v1",1)
	for f in b.fighters:
		f.velocity = Vector2.ZERO
		f.next_attack = 1e15
		f.super_charge = -1e9
		f.gadget_charge = -1e9
	b.fighters[0].pos = Vector2(300,800)
	b.fighters[1].pos = Vector2(600,800)
	b.fighters[1].health = 100000
	b.fighters[1].max_health = 100000
	b.fighters[1].passive_used = true
	return b

func shot(b, source: String = "musketeer_normal") -> Dictionary:
	var f = b.fighters[0]
	return b.projectiles.fire(f,0,f.config.normalAttackDamage,1000,12.5,725,source)

func awaken(b) -> void:
	for i in 3:
		shot(b)
		b.update(260)

func line(b, relative: Vector2) -> void:
	var f = b.fighters[0]
	f.musketeer.form = "evolution"
	f.musketeer.ammo = 3
	b.fighters[1].pos = f.pos+relative
	b.musketeer.choose_line(b,f,Vector2.RIGHT)

func _initialize() -> void:
	for test in [catalog_and_hits,ordinary_prediction,ray_geometry,line_entry,sniper_interval,projectile_rules,fast_sniper_reliability,hero_and_turret,turret_enemy_interactions,summons_never_charge,victory_rules,complete_matches]:
		var before = failures.size()
		test.call()
		print("PASS " if failures.size() == before else "FAIL ",test.get_method())
	var config = Catalog.load_data().musketeer_evolution
	var report = {"status":"PASS" if failures.is_empty() else "FAIL","checks":checks,"failures":failures,"battles":records,"sniper_speed":18000,"sniper_reliability":sniper_reliability,"turret_time_expiry":false,"base_normal_damage":config.normalAttackDamage,"sniper_interval_ms":config.sniperReselectDelayMs}
	var file = FileAccess.open("res://evidence/musketeer-tests.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print("MUSKETEER_TEST_RESULT checks=",checks," failures=",failures.size()," matches=",records.size())
	quit(0 if failures.is_empty() else 1)

func catalog_and_hits() -> void:
	var data = Catalog.load_data()
	expect(data.musketeer_evolution.maxHealth == data.musketeer_hero.maxHealth,"Both routes share base health")
	expect(data.musketeer_evolution.normalAttackDamage == data.musketeer_hero.normalAttackDamage,"Both routes share configured base damage in all forms")
	var b = frozen()
	var f = b.fighters[0]
	expect(f.musketeer.form == "normal","Evolution starts as ordinary Musketeer")
	var hp = b.fighters[1].health
	var p = shot(b)
	expect(f.musketeer.hits == 0,"Firing does not count")
	b.update(260)
	expect(f.musketeer.hits == 1 and b.fighters[1].health == hp-roundi(f.config.normalAttackDamage),"Actual projectile collision counts one normal hit with configured damage")
	b.musketeer.normal_hit(b,p,b.fighters[1])
	expect(f.musketeer.hits == 1,"Same projectile cannot count twice")
	shot(b)
	b.update(260)
	shot(b)
	b.update(260)
	expect(f.musketeer.form == "evolution" and f.musketeer.ammo == 3 and f.musketeer.hits == 0,"Third normal hit activates three rounds")
	shot(b)
	b.update(260)
	expect(f.musketeer.hits == 0,"Normal hits during evolution do not charge another cycle")
	shot(b,"musketeer_sniper")
	b.update(260)
	expect(f.musketeer.hits == 0,"Sniper hits do not count as normal")
	b = frozen()
	shot(b).velocity = Vector2.UP*1000
	b.update(1000)
	expect(b.fighters[0].musketeer.hits == 0,"Miss never counts")
	b = frozen("hero")
	awaken(b)
	expect(b.fighters[0].musketeer.form == "normal" and b.fighters[0].musketeer.ammo == 0,"Hero route cannot acquire evolution")
	b = frozen()
	b.update(5100)
	expect(b.fighters[0].musketeer.form == "normal" and b.musketeer.turrets.is_empty(),"Evolution route cannot unlock Hero")

func ordinary_prediction() -> void:
	var b = frozen()
	var f = b.fighters[0]
	var t = b.fighters[1]
	t.velocity = Vector2(0,345)
	var vectors: Array = []
	for i in 16:
		f.next_attack = 0
		b.abilities.normal(b,f,t)
		vectors.append(b.projectiles.items.back().velocity)
		b.projectiles.items.clear()
	for velocity in vectors:
		expect(velocity.y > 0 and absf(velocity.angle()) < deg_to_rad(10),"Normal aim uses modest motion compensation")
	expect(vectors[0] != vectors[1],"Normal compensation has small seeded variation")
	var repeat = frozen()
	repeat.fighters[1].velocity = t.velocity
	repeat.fighters[0].next_attack = 0
	repeat.abilities.normal(repeat,repeat.fighters[0],repeat.fighters[1])
	expect(vectors[0] == repeat.projectiles.items[0].velocity,"Prediction randomness is reproducible")

func ray_geometry() -> void:
	expect(is_finite(S.sweep_entry(Vector2(300,200),Vector2(300,-200),Vector2.RIGHT,600,75)),"High speed crossing hits finite capsule")
	expect(not is_finite(S.sweep_entry(Vector2(900,200),Vector2(900,-200),Vector2.RIGHT,600,75)),"Beyond finite range does not enter")
	expect(not is_finite(S.sweep_entry(Vector2(-200,200),Vector2(-200,-200),Vector2.RIGHT,600,75)),"Behind ray does not enter")
	expect(is_equal_approx(S.beam_length(Vector2(300,800),Vector2.RIGHT,2200,Rect2(90,250,900,1350),[Rect2(450,700,20,200)]),150),"Obstacle clips aim ray")

func line_entry() -> void:
	var b = frozen()
	var f = b.fighters[0]
	line(b,Vector2(300,0))
	b.elapsed += 16
	b.musketeer.update_line(b,f)
	expect(f.musketeer.ammo == 3 and b.projectiles.items.is_empty(),"Initial target inside line cannot instantly fire")
	b.fighters[1].pos.y += 200
	b.elapsed += 16
	b.musketeer.update_line(b,f)
	expect(f.musketeer.ammo == 3,"Leaving alone does not fire")
	b.fighters[1].pos.y -= 200
	b.elapsed += 16
	b.musketeer.update_line(b,f)
	expect(f.musketeer.ammo == 2 and b.projectiles.items.size() == 1,"Re-entry fires once")
	b.musketeer.update_line(b,f)
	expect(f.musketeer.ammo == 2,"No repeated same-frame line trigger")
	b = frozen()
	f = b.fighters[0]
	line(b,Vector2(300,200))
	b.fighters[1].pos.y -= 400
	b.elapsed += 16
	b.musketeer.update_line(b,f)
	expect(f.musketeer.ammo == 2,"Crossing between two outside samples cannot be missed")
	expect(b.projectiles.items[0].velocity.length() == 18000,"Sniper is extremely fast physical projectile")
	var hp = b.fighters[1].health
	b.projectiles.update(b,16)
	expect(b.fighters[1].health == hp,"A target that has already dodged the ray receives no guaranteed damage")
	b = frozen()
	f = b.fighters[0]
	line(b,Vector2(300,200))
	f.pos.y += 400
	b.elapsed += 16
	b.musketeer.update_line(b,f)
	expect(f.musketeer.ammo == 2,"Caster translation across stationary target also triggers")
	b = frozen()
	f = b.fighters[0]
	line(b,Vector2(300,200))
	f.next_attack = 0
	b.abilities.normal(b,f,b.fighters[1])
	expect(f.musketeer.line.direction == Vector2.RIGHT,"Normal gun rotation cannot rotate locked aim ray")
	f.velocity = Vector2(0,100)
	b.update(16)
	expect(f.musketeer.line.origin == f.pos and f.pos.y > 800,"Ray origin translates without movement lock")
	b = frozen()
	f = b.fighters[0]
	b.obstacles = [Rect2(450,650,20,500)]
	line(b,Vector2(400,200))
	b.fighters[1].pos.y -= 400
	b.elapsed += 16
	b.musketeer.update_line(b,f)
	expect(f.musketeer.ammo == 3,"A wall prevents behind-wall trigger")
	b = frozen()
	f = b.fighters[0]
	for i in 3:
		line(b,Vector2(300,200))
		f.musketeer.ammo = 3-i
		b.fighters[1].pos.y -= 400
		b.elapsed += 16
		b.musketeer.update_line(b,f)
	expect(f.musketeer.form == "normal" and f.musketeer.ammo == 0,"Third fired round restores ordinary form")
	b.projectiles.items.clear()
	b.fighters[1].pos = f.pos+Vector2(300,0)
	awaken(b)
	expect(f.musketeer.form == "evolution","Another three ordinary hits can reactivate evolution")
	b = frozen()
	f = b.fighters[0]
	line(b,Vector2(300,200))
	b.fighters[1].velocity = Vector2(0,-25000)
	b.fighters[1].config.baseMoveSpeed = 25000.0/1.5
	f.next_attack = 0
	b.update(16)
	expect(b.counters.get("musketeer_fire",0) == 1 and b.counters.get("musketeer_sniper_fire",0) == 1,"Normal and sniper can fire in one physics step")

func sniper_interval() -> void:
	var b = frozen()
	var f = b.fighters[0]
	var target = b.fighters[1]
	var times: Array = []
	line(b,Vector2(300,200))
	expect(f.config.sniperReselectDelayMs == 300,"Short sniper interval defaults to 300ms")
	for i in 3:
		if i > 0:
			var deadline: float = f.musketeer.next_line
			b.musketeer.update_line(b,f)
			expect(f.musketeer.line.is_empty() and f.musketeer.sniper_shots == i,"Cannot immediately re-aim or fire next sniper")
			f.next_attack = 0
			b.abilities.normal(b,f,target)
			expect(b.projectiles.items.back().source == "musketeer_normal","Normal attacks remain available between snipers")
			b.elapsed = deadline-1
			b.musketeer.update_line(b,f)
			expect(f.musketeer.line.is_empty() and f.musketeer.ammo == 3-i,"No next aim one millisecond before deadline")
			b.elapsed = deadline
			b.musketeer.update_line(b,f)
			expect(not f.musketeer.line.is_empty() and f.musketeer.sniper_shots == i,"At deadline re-aim without firing an initial inside target")
			# Arrange a fresh crossing on the now-eligible ray.
			target.pos = f.pos+Vector2(300,200)
			b.musketeer.choose_line(b,f,Vector2.RIGHT)
		target.pos.y -= 400
		b.elapsed += 16
		b.musketeer.update_line(b,f)
		times.append(b.elapsed)
		expect(f.musketeer.sniper_shots == i+1,"Eligible crossing fires exactly one round")
		if i > 0:
			expect(times[i]-times[i-1] >= f.config.sniperReselectDelayMs,"Successive physical shots respect configured interval")
	expect(f.musketeer.ammo == 0 and f.musketeer.form == "normal","Three spaced rounds still finish evolution")

func projectile_rules() -> void:
	var b = frozen()
	var hp = b.fighters[1].health
	b.projectiles.fire(b.fighters[0],0,2880,18000,12.5,2200,"musketeer_sniper")
	b.update(16)
	expect(b.fighters[1].health == hp-2880,"Swept fast bullet hits without tunnelling")
	b.update(32)
	expect(b.fighters[1].health == hp-2880,"Fast bullet cannot damage same target twice")
	b = frozen()
	b.obstacles = [Rect2(450,650,20,500)]
	hp = b.fighters[1].health
	b.projectiles.fire(b.fighters[0],0,2880,18000,12.5,2200,"musketeer_sniper")
	b.update(16)
	expect(b.fighters[1].health == hp and b.projectiles.items.is_empty(),"Fast physical bullet cannot pass a wall")
	b = frozen()
	b.damage_multiplier = 1.0/3.0
	shot(b)
	b.update(260)
	expect(b.fighters[1].health == 100000-roundi(b.fighters[0].config.normalAttackDamage/3.0),"New projectile respects global damage exactly once")

func deployed():
	var b = frozen("hero")
	b.update(5000)
	expect(b.musketeer.deployments.size() == 1,"AI reserves one legal front deployment")
	if b.musketeer.deployments.is_empty():
		return b
	var spot: Vector2 = b.musketeer.deployments[0].pos
	b.fighters[1].pos = spot+Vector2(130,0)
	b.update(1000)
	return b

func fast_sniper_reliability() -> void:
	var fired = 0
	var landed = 0
	for speed in [230,330,345,427.5]:
		for distance in [200,350,500]:
			var b = frozen()
			var f = b.fighters[0]
			var target = b.fighters[1]
			line(b,Vector2(distance,150))
			target.velocity = Vector2(0,-speed)
			target.config.baseMoveSpeed = speed/1.5
			b.update(900)
			fired += b.counters.get("musketeer_sniper_fire",0)
			landed += b.counters.get("musketeer_sniper_hit",0)
			expect(f.musketeer.sniper_shots > 0,"Ordinary moving enemy crosses and triggers sniper")
	expect(fired > 0 and float(landed)/fired >= 0.9,"Extremely fast physical sniper normally lands after legitimate entry")
	sniper_reliability = {"fixtures":12,"shots":fired,"hits":landed,"ratio":float(landed)/maxi(1,fired)}

func turret_enemy_interactions() -> void:
	var b = deployed()
	if b.musketeer.turrets.is_empty():
		return
	var turret = b.musketeer.turrets[0]
	var enemy = b.fighters[1]
	enemy.pos = turret.pos+Vector2(200,0)
	var before = turret.health
	b.projectiles.fire(enemy,PI,600,1000,12.5,700,"shelly_normal",600)
	b.update(160)
	expect(turret.health == before-600,"Legacy ranged projectile can damage real turret")
	var melee = Battle.new(42,["musketeer_hero","edgar"],"duel_1v1",1)
	for f in melee.fighters:
		f.next_attack = 1e15
		f.velocity = Vector2.ZERO
	melee.fighters[0].pos = Vector2(300,800)
	melee.fighters[1].pos = Vector2(700,800)
	melee.elapsed = 5000
	melee.musketeer.after_movement(melee)
	melee.elapsed = 6000
	melee.musketeer.before(melee)
	expect(melee.musketeer.turrets.size() == 1,"Melee interaction fixture deploys real turret")
	if melee.musketeer.turrets.is_empty():
		return
	turret = melee.musketeer.turrets[0]
	enemy = melee.fighters[1]
	enemy.pos = turret.pos+Vector2(140,0)
	before = turret.health
	melee.abilities.melee(melee,enemy,turret,0,false)
	expect(turret.health == before-1080,"Legacy melee can damage real turret")
	expect(not melee.finished and melee.alive_count() == 2,"Summon HP does not replace main fighter victory rules")

func hero_and_turret() -> void:
	var b = frozen("hero")
	var f = b.fighters[0]
	f.health = 4100
	b.update(4999)
	expect(f.musketeer.form == "normal","No unlock before 5000 ms")
	var original: Vector2 = f.pos
	b.update(1)
	expect(f.musketeer.form == "hero" and f.health == 4100 and f.pos == original,"Unlock preserves HP and position")
	expect(b.musketeer.deployments.size() == 1 and b.musketeer.turrets.is_empty(),"Deployment has real 1000ms preparation")
	b = deployed()
	f = b.fighters[0]
	expect(b.musketeer.turrets.size() == 1,"Deployment creates independent unit")
	if b.musketeer.turrets.is_empty():
		return
	var turret = b.musketeer.turrets[0]
	expect(turret.health == 4200 and turret in b.all_units(),"Turret has own HP and is a combat target")
	expect(b.fighters[1].health == 99100,"Deployment area applies 900 once")
	b.update(250)
	expect(b.fighters[1].health <= 98450,"Turret independently fires and deals projectile damage")
	expect(f.damage_total >= 1550,"Turret damage is credited to owner")
	expect(b.priority(b.fighters[1],f) == turret,"Enemy prioritizes attackable turret in normal range")
	b.update(22000)
	expect(b.musketeer.turrets.size() == 1 and turret.alive(),"Turret does not disappear after any timer")
	expect(f.musketeer.form == "hero" and f.musketeer.turrets_deployed == 1,"No second turret and Hero appearance persists")
	b.damage(b.fighters[1],turret,50000,"test")
	b.musketeer.clean(b)
	expect(b.musketeer.turrets.is_empty() and not b.finished,"Destroying turret does not decide victory")
	expect(f.musketeer.form == "hero","Destroying turret does not revert Hero")
	b = deployed()
	f = b.fighters[0]
	f.die()
	b.musketeer.clean(b)
	expect(b.musketeer.turrets.is_empty() and not b.projectiles.items.any(func(p): return p.f.unit_kind == "turret"),"Owner death cleans turret and projectile references")
	b = frozen("hero")
	b.fighters[0].die()
	b.update(6000)
	expect(b.fighters[0].musketeer.form == "normal" and b.musketeer.turrets.is_empty(),"Early death cannot unlock Hero")
	b = deployed()
	b.clear_transient()
	expect(b.musketeer.turrets.is_empty() and b.musketeer.deployments.is_empty(),"Battle cleanup clears summons and deployments")

func victory_rules() -> void:
	var b = frozen()
	var f = b.fighters[0]
	var presentation = Victory.new()
	expect(presentation.resolve(f).form == "normal","Selected evolution route can win in ordinary form")
	f.musketeer.form = "evolution"
	expect(presentation.resolve(f).texture == "musketeer-evolution-emote","Active evolution wins with evolution emote")
	f.musketeer.form = "normal"
	expect(presentation.resolve(f).texture == "musketeer-normal-emote","After ammo exhaustion winner uses ordinary emote")
	b = frozen("hero")
	f = b.fighters[0]
	f.musketeer.form = "hero"
	expect(presentation.resolve(f).texture == "musketeer-hero-emote","Hero winner uses Hero emote")
	expect(presentation.resolve(b.fighters[1]).sound == "shelly_lead","Legacy winner voice registry remains compatible")

func summons_never_charge() -> void:
	var b = Battle.new(42,["gus","tick"])
	var attacker = b.fighters[0]
	var owner = b.fighters[1]
	attacker.pos = Vector2(300,800)
	owner.pos = Vector2(700,800)
	owner.super_charge = 35
	b.abilities.ability(b,owner,attacker)
	var head = b.heads[0]
	head.pos = Vector2(550,800)
	head.velocity = Vector2.ZERO
	attacker.super_charge = 0
	b.projectiles.fire(attacker,0,2160,820,35,900,"gus_normal",2160)
	b.projectiles.update(b,240)
	expect(head.health < 2000 and attacker.super_charge == 0,"Damaging Tick head grants no attack Super charge")
	expect(attacker.ghost_hits == 0 and not attacker.ghost_ready,"Tick head does not charge Gus ghost meter")
	attacker.ghost_hits = 3
	attacker.ghost_ready = true
	b.projectiles.fire(attacker,0,2160,820,35,900,"gus_charged",2160)
	b.projectiles.update(b,240)
	expect(attacker.ghost_ready and b.effects.ghosts.is_empty(),"Charged Gus hit on summon neither spends nor spawns ghost")
	head.health = 1000000
	for source in ["shelly_normal","edgar_normal","primo_normal","spike_split","tick_mine","gus_normal","mortis_normal"]:
		var hero: String = source.get_slice("_",0)
		var probe = Battle.Fighter.new(hero,"probe-"+hero,b.data[hero],Vector2(300,800))
		b.damage(probe,head,100,source,100)
		expect(probe.super_charge == 0,"No source can charge from Tick head: "+source)
	b.damage(attacker,owner,300,"shelly_normal",300)
	expect(attacker.super_charge == 3,"Main fighter hits still grant configured Super charge")
	b = deployed()
	if not b.musketeer.turrets.is_empty():
		var turret = b.musketeer.turrets[0]
		attacker = b.fighters[1]
		for source in ["shelly_normal","edgar_normal","primo_normal","spike_split","tick_mine","gus_normal","mortis_normal"]:
			var hero: String = source.get_slice("_",0)
			var probe = Battle.Fighter.new(hero,"probe-"+hero,b.data[hero],Vector2(300,800))
			b.damage(probe,turret,100,source,100)
			expect(probe.super_charge == 0,"No source can charge from Hero turret: "+source)
	b = Battle.new(42,["musketeer_evolution","tick"])
	attacker = b.fighters[0]
	owner = b.fighters[1]
	owner.super_charge = 35
	b.abilities.ability(b,owner,attacker)
	for i in 3:
		b.musketeer.normal_hit(b,{"f":attacker,"source":"musketeer_normal"},b.heads[0])
	expect(attacker.musketeer.hits == 0 and attacker.musketeer.form == "normal","Summon hits do not charge Musketeer evolution")
	for i in 3:
		b.musketeer.normal_hit(b,{"f":attacker,"source":"musketeer_normal"},owner)
	expect(attacker.musketeer.form == "evolution","Main fighter hits still charge Musketeer evolution")

func complete_matches() -> void:
	for route in ["evolution","hero"]:
		for opponent in ["shelly","edgar","primo","spike","tick","gus","mortis"]:
			var wins = 0
			var duration = 0.0
			var evolutions = 0
			var shots = 0
			var deployed_count = 0
			for seed_number in [42,71,123]:
				var b = Battle.new(seed_number,["musketeer_"+route,opponent])
				b.update(61000)
				expect(b.finished,"Full duel ends: "+route+"/"+opponent)
				for unit in b.fighters:
					expect(is_finite(unit.pos.x) and is_finite(unit.pos.y) and unit.health >= 0,"Finite battle state")
				wins += int(b.winner == b.fighters[0].uid)
				duration += b.elapsed
				var m: Dictionary = b.fighters[0].musketeer
				evolutions += m.evolutions
				shots += m.sniper_shots
				deployed_count += m.turrets_deployed
				expect(b.musketeer.turrets.is_empty() and b.projectiles.items.is_empty(),"Full match cleans transient resources")
			records.append({"route":route,"opponent":opponent,"matches":3,"wins":wins,"average_ms":duration/3,"evolutions":evolutions,"sniper_shots":shots,"turrets_deployed":deployed_count})
	var roster = Catalog.ids()+["musketeer_hero"]
	var showdown = Battle.new(42,roster,"solo_showdown")
	showdown.update(180000)
	expect(showdown.finished and showdown.alive_count() <= 1,"Ten-player mode supports duplicate Musketeer routes")
