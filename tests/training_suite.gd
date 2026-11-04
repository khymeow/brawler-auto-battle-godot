extends SceneTree
const Battle = preload("res://core/legacy_battle.gd")
const Catalog = preload("res://core/character_catalog.gd")
var checks = 0
var failures: Array = []

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)

func advance(b, ms: float) -> void:
	for i in ceili(ms/16):
		b.update(minf(16,ms-i*16))
		b.consume_events()

func run() -> void:
	var ids = Catalog.ids()
	var b = Battle.new(42,ids,"training",1)
	var t = b.training.tower
	expect(b.resources == null and b.fighters.size() == ids.size()+1,"No extra enemy or resource units")
	expect(t.id == "king_tower" and t.health == 28000 and t.config.normalAttackDamage == 220,"Specified Tower stats")
	expect(t.pos == b.arena.get_center() and t.speed() == 0,"Centered immobile Tower")
	expect(not ids.has("king_tower"),"Tower is not selectable catalog hero")
	for f in b.fighters.slice(0,-1):
		expect(b.nearest(f) == t,"Every hero targets Tower: "+f.id)
		for ally in b.fighters.slice(0,-1):
			expect(not b.enemy(f,ally) and b.damage(f,ally,10000,"test") == 0,"Friendly damage blocked "+f.id+ally.id)
		for other in b.fighters:
			if f != other:
				expect(f.pos.distance_to(other.pos) > f.config.collisionRadius+other.config.collisionRadius,"Nonoverlapping spawn")
	var f = b.fighters[0]
	var hp: int = f.health
	expect(b.damage(t,f,220,"training_king") == 220 and f.health == hp-220,"Tower deals 220 through unified damage")
	b.effects.knock(b,f,t,700)
	expect(t.pos == b.arena.get_center(),"Tower ignores knockback")
	advance(b,7000)
	expect(t.pos == b.arena.get_center() and t.velocity == Vector2.ZERO,"Tower stays centered during all skills and collisions")
	expect(t.health < 28000 and b.counters.get("training_tower_shots",0) > 0,"Real heroes and Tower exchange attacks")
	# Natural one-hero runs exercise every original attack/skill path.
	for id in ids:
		var single = Battle.new(81,[id],"training",1)
		advance(single,40000)
		expect(single.training.tower.health < 28000,"Actual attacks damage Tower "+id)
		print("TRAINING_HERO ",id," hp=",single.training.tower.health," finished=",single.finished," cues=",single.counters)
	# Rebirth must be independent and reset a full life, not resurrect old refs.
	b = Battle.new(44,["musketeer_hero","gus","tick"],"training",0)
	t = b.training.tower
	advance(b,7100)
	var old = b.fighters[0]
	var old_uid: String = old.uid
	expect(old.musketeer.form == "hero" and b.musketeer.turrets.size() == 1,"5-second Hero and legal turret deployment")
	for turret in b.musketeer.turrets:
		expect(b.nearest(turret) == t and turret.pos.distance_to(t.pos) >= turret.config.collisionRadius+t.config.collisionRadius,"Turret targets Tower from free space")
	old.die()
	b.fighters[1].die()
	advance(b,32)
	expect(not b.finished and b.training.respawns.size() == 2,"Two deaths independently queued, training continues")
	expect(b.musketeer.turrets.is_empty() and not b.projectiles.items.any(func(p): return p.f == old),"Old owner summons/projectiles removed")
	advance(b,1520)
	var fresh = b.fighters[0]
	expect(fresh != old and fresh.uid != old_uid and fresh.alive() and fresh.health == fresh.max_health,"Fresh life identity and full HP")
	expect(fresh.state == "moving" and fresh.shield.is_empty() and fresh.slow.is_empty() and fresh.super_charge == 0 and fresh.musketeer.form == "normal" and fresh.musketeer.uses == 1,"No stale states, starts ordinary with fresh skill")
	expect(b.fighters.size() == 4 and b.training.respawns.is_empty(),"No duplicated actors or pending respawns")
	advance(b,4800)
	expect(fresh.musketeer.form == "normal","Hero waits 5 seconds of NEW life")
	advance(b,250)
	expect(fresh.musketeer.form == "hero","Hero transforms 5 seconds after respawn")
	# Summon charging remains excluded while Tower can trigger evolution.
	b = Battle.new(90,["musketeer_evolution"],"training",0)
	f = b.fighters[0]
	t = b.training.tower
	for i in 3:
		b.musketeer.normal_hit(b,{"f":f,"source":"musketeer_normal"},t)
	expect(f.musketeer.form == "evolution" and f.musketeer.ammo == 3,"Tower is valid three-hit evolution target")
	f.pos = t.pos+Vector2(-450,0)
	b.musketeer.choose_line(b,f,Vector2.RIGHT)
	b.elapsed += 16
	b.musketeer.update_line(b,f)
	expect(f.musketeer.sniper_shots == 0,"Initial Tower already in ray does not fire")
	f.pos.y += 220
	b.musketeer.update_line(b,f)
	f.pos.y -= 220
	b.elapsed += 16
	b.musketeer.update_line(b,f)
	expect(f.musketeer.sniper_shots == 1,"Stationary Tower enters moving fixed-direction ray once")
	b.musketeer.update_line(b,f)
	expect(f.musketeer.sniper_shots == 1,"No repeat trigger on same crossing")
	# Natural orbital motion must also cross the fixed ray, without rotating it.
	b = Battle.new(1,["musketeer_evolution"],"training",1)
	advance(b,16000)
	expect(b.fighters[0].musketeer.sniper_shots > 0,"Natural training motion fires awakened snipers")
	b = Battle.new(70,["edgar"],"training",0)
	t = b.training.tower
	f = b.fighters[0]
	f.die()
	advance(b,1800)
	expect(not b.finished and b.fighters[0].alive(),"Training doesn't end with all players dead")
	t.health = 1
	b.damage_multiplier = 1
	b.damage(b.fighters[0],t,2,"test")
	b.clear_transient()
	expect(b.finished and b.winner == "training_complete" and b.training.respawns.is_empty(),"Only Tower death completes training")
	expect(b.projectiles.items.is_empty() and b.pending.is_empty() and b.heads.is_empty() and b.musketeer.turrets.is_empty(),"Completion clears transient combat")
	var reset = Battle.new(70,["edgar"],"training",0)
	expect(reset.elapsed == 0 and reset.training.tower.health == 28000 and reset.training.tower.next_attack == 0 and reset.fighters[0].health == reset.fighters[0].max_health,"Restart fresh complete state")
	# Physical Tower projectile, independent of the player damage slider.
	b = Battle.new(73,["shelly"],"training",0)
	f = b.fighters[0]
	t = b.training.tower
	f.pos = t.pos+Vector2(300,0)
	f.velocity = Vector2.ZERO
	hp = f.health
	b.training.attack(b)
	b.projectiles.update(b,250)
	expect(f.health == hp-220,"Physical Tower projectile deals exactly 220 at player multiplier zero")
	# Long-running independent rebirth does not accumulate object references.
	b = Battle.new(74,ids,"training",0)
	for cycle in 12:
		for player in b.fighters.slice(0,-1):
			player.die()
		advance(b,1560)
		expect(b.fighters.size() == 10 and b.fighters.slice(0,-1).all(func(p): return p.alive()),"Repeated simultaneous respawn cycle "+str(cycle))
		expect(b.training.respawns.is_empty() and b.musketeer.turrets.is_empty() and b.heads.is_empty(),"No residual lifecycle objects "+str(cycle))
	# Exercise charged skills that a 28k target may die before naturally showing.
	for id in ["edgar","primo","spike","tick","gus","mortis"]:
		b = Battle.new(75,[id],"training",0)
		f = b.fighters[0]
		t = b.training.tower
		f.super_charge = 100
		f.gadget_charge = 100
		f.pos = t.pos+Vector2(-500,0)
		advance(b,5000)
		expect(t.pos == b.arena.get_center(),"Charged skills cannot move Tower "+id)
		expect(f.pos.distance_to(t.pos) >= f.config.collisionRadius+t.config.collisionRadius or f.airborne(),"Charged skill legal floor placement "+id)
		print("TRAINING_CHARGED ",id," cues=",b.counters)
	expect(Battle.new(42,["shelly","edgar"]).training == null,"Normal duel has no training rules")
	print("TRAINING_SUITE checks=",checks," failures=",failures.size())
	var report = FileAccess.open("res://evidence/training-tests.json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"checks":checks,"failures":failures,"heroes":ids,"simultaneous_respawn_cycles":12},"  "))
	report.close()
	quit(0 if failures.is_empty() else 1)

func _initialize() -> void:
	call_deferred("run")
