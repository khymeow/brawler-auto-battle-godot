extends SceneTree
# Arranged scenes use actual battle modules; only fixture placement/charge is set.
const Scene = preload("res://scenes/battle.tscn")
const Battle = preload("res://core/legacy_battle.gd")
var app
var failures: Array = []
var captures: Array = []

func _initialize() -> void:
	call_deferred("run")

func expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)

func arranged(hero: String, distance: float = 420):
	app.session.mode = "duel_1v1"
	app.session.left = hero
	app.session.right = "shelly"
	app.session.match_format = "single"
	app.start_match()
	app.battle = Battle.new(42,[hero,"shelly"])
	var f = app.battle.fighters[0]
	var target = app.battle.fighters[1]
	f.pos = Vector2(310,900)
	target.pos = Vector2(310+distance,900)
	for fighter in app.battle.fighters:
		fighter.velocity = Vector2.ZERO
		fighter.next_attack = 1e12
	return f

func advance(milliseconds: float) -> void:
	var remaining = milliseconds
	while remaining > 0:
		var step = minf(16,remaining)
		app.battle.update(step)
		app.view.consume(app.battle.consume_events(),step/1000)
		remaining -= step

func capture(name: String) -> void:
	app.view.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var path = "res://evidence/vfx-"+name+".png"
	expect(root.get_texture().get_image().save_png(path) == OK,"Save "+name)
	captures.append(path)

func snapshot(b) -> String:
	var state: Array = [b.elapsed,b.random.state,b.counters.duplicate(true)]
	for f in b.fighters:
		state.append([f.uid,f.health,f.pos,f.velocity,f.super_charge,f.gadget_charge,f.state])
	return str(state)

func run() -> void:
	DisplayServer.window_set_size(Vector2i(540,960))
	app = Scene.instantiate()
	root.add_child(app)
	app.set_physics_process(false)
	await process_frame
	var official = JSON.parse_string(FileAccess.get_file_as_string("res://data/fankit_manifest.json"))
	expect(official.size() == 8 and app.view.gadget_icons.size() == 7,"Eight official icons cover seven hero HUDs")
	for item in official:
		expect(FileAccess.get_sha256(item.path) == item.sha256,"Official source hash: "+item.name)
		expect(app.view.textures.has(item.name),"Official icon is loaded: "+item.name)
		var pixels: Image = app.view.textures[item.name].get_image()
		if pixels.is_compressed():
			pixels.decompress()
		expect(pixels.get_pixel(0,0).a == 0 and pixels.get_pixel(pixels.get_width()-1,pixels.get_height()-1).a == 0,"Official icon corners remain transparent: "+item.name)
	# Real Gadget releases exercise every icon rather than only rendering fixtures.
	for hero in app.view.gadget_icons.keys():
		var caster = arranged(hero,160 if hero in ["spike","tick"] else 300)
		caster.gadget_charge = 100
		app.view.consume([],0) # observe charge before Gus consumes it
		if hero == "gus":
			app.battle.effects.ghosts.append({"f":caster,"pos":app.battle.fighters[1].pos,"removing":false})
		advance(100)
		expect(app.view.fx.badges.any(func(item): return item.hero == hero and not item.super),"Real Gadget activation badge: "+hero)
		await capture("official-gadget-"+hero)
	var gus = arranged("gus")
	app.view.fx.consume(app.battle,[{"kind":"cue","name":"gus_hit","uid":gus.uid,"id":"gus","pos":gus.pos}],0)
	expect(app.view.fx.badges.is_empty(),"Ordinary Gus hit must not impersonate a Gadget activation")
	var casts: Array = []
	for i in 80:
		casts.append({"kind":"cue","name":"gus_shield","uid":gus.uid,"id":"gus","pos":gus.pos})
	var unchanged = snapshot(app.battle)
	app.view.fx.consume(app.battle,casts,0)
	expect(app.view.fx.badges.size() == 20,"Dense casting is bounded to twenty markers")
	expect(unchanged == snapshot(app.battle),"Official casting markers cannot change combat or RNG")
	var f = arranged("shelly")
	f.next_attack = 0
	advance(200)
	await capture("shelly-normal")
	f = arranged("shelly")
	f.super_charge = 100
	advance(160)
	await capture("shelly-super")
	f = arranged("edgar",145)
	f.next_attack = 0
	f.health = 6000
	advance(145)
	await capture("edgar-melee")
	f = arranged("edgar")
	f.super_charge = 100
	advance(260)
	await capture("edgar-jump")
	f = arranged("primo")
	f.gadget_charge = 100
	advance(490)
	await capture("primo-meteor")
	advance(300)
	await capture("primo-impact")
	f = arranged("spike",310)
	f.super_charge = 100
	advance(720)
	await capture("spike-field")
	f = arranged("tick",310)
	f.next_attack = 0
	advance(1)
	app.battle.fighters[1].pos.x = 870
	advance(700)
	await capture("tick-mines")
	f = arranged("gus",190)
	f.super_charge = 100
	advance(240)
	await capture("gus-shield")
	f = arranged("mortis",325)
	f.long_charge = 3000
	f.next_attack = 0
	advance(140)
	await capture("mortis-dash")
	f = arranged("mortis")
	f.super_charge = 100
	f.health = 6000
	advance(180)
	await capture("mortis-bats")
	var before = snapshot(app.battle)
	for i in 120:
		app.view.fx.consume(app.battle,[],1.0/60)
	expect(before == snapshot(app.battle),"Presentation must not mutate combat state or RNG")
	var stress: Array = []
	for i in 150:
		stress.append({"kind":"explosion","pos":Vector2(500,900),"radius":100})
	app.view.fx.consume(app.battle,stress,0)
	expect(app.view.fx.particles.size() == 420 and app.view.fx.bursts.size() == 96,"Burst stress saturates without exceeding presentation caps")
	expect(app.view.fx.trails.size() <= 240,"Projectile trails remain bounded")
	app.view.fx.consume(null,[],1)
	expect(app.view.fx.particles.is_empty() and app.view.fx.bursts.is_empty() and app.view.fx.trails.is_empty() and app.view.fx.badges.is_empty(),"Expired presentation objects are reclaimed")
	app.view.fx.sparks(Vector2.ZERO,10,Color.WHITE)
	expect(not app.view.fx.particles.is_empty(),"Restart fixture contains active particles")
	app.view.fx.clear()
	expect(app.view.fx.particles.is_empty() and app.view.fx.trails.is_empty() and app.view.fx.bursts.is_empty() and app.view.fx.badges.is_empty() and app.view.fx.previous_gadget.is_empty(),"Restart clears all VFX")
	app.choose_mode("solo_showdown")
	app.start_match()
	DisplayServer.window_set_size(Vector2i(1280,720))
	advance(4500)
	await capture("showdown")
	var report = {"status":"PASS" if failures.is_empty() else "FAIL","failures":failures,"captures":captures,"presentation_only":true,"official_assets_added":official.size(),"official_asset_type":"UI icons; not combat sprite sequences"}
	var file = FileAccess.open("res://evidence/vfx-gallery.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	app.queue_free()
	await process_frame
	await process_frame
	print("VFX_GALLERY ",report.status," captures=",captures.size()," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)
