extends SceneTree
const Scene = preload("res://scenes/battle.tscn")
const Battle = preload("res://core/legacy_battle.gd")
var app
var failures: Array = []
var captures: Array = []
var checks = 0

func _initialize() -> void:
	call_deferred("run")

func expect(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures.append(label)
		push_error(label)

func frames() -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw

func capture(name: String) -> void:
	app.view.queue_redraw()
	await frames()
	var path = "res://evidence/musketeer-"+name+".png"
	expect(root.get_texture().get_image().save_png(path) == OK,"Save "+name)
	captures.append(path)

func choose_route(id: String) -> void:
	var choices = app.route_layer.get_children().filter(func(c): return c is Button and c.get_meta("route","") == id)
	expect(choices.size() == 1,"Modal contains exactly one requested route")
	if not choices.is_empty():
		choices[0].pressed.emit()
	await frames()

func arranged(route: String = "evolution"):
	app.session.mode = "duel_1v1"
	app.session.left = "musketeer_"+route
	app.session.right = "shelly"
	app.session.match_format = "single"
	app.start_match()
	app.battle = Battle.new(42,app.session.roster())
	for f in app.battle.fighters:
		f.velocity = Vector2.ZERO
		f.next_attack = 1e15
		f.super_charge = 0
		f.gadget_charge = 0
		if f.config.has("gadgetChargeDurationMs"):
			f.config.gadgetChargeDurationMs = 1e15
	app.battle.fighters[0].pos = Vector2(300,850)
	app.battle.fighters[1].pos = Vector2(650,850)
	app.battle.fighters[1].health = 100000
	app.battle.fighters[1].max_health = 100000
	app.battle.fighters[1].passive_used = true
	return app.battle.fighters[0]

func advance(ms: float) -> void:
	var remaining = ms
	while remaining > 0:
		var step = minf(16,remaining)
		app.battle.update(step)
		app.view.consume(app.battle.consume_events(),step/1000)
		remaining -= step

func run() -> void:
	DisplayServer.window_set_size(Vector2i(540,960))
	app = Scene.instantiate()
	root.add_child(app)
	app.set_physics_process(false)
	await frames()
	for source in JSON.parse_string(FileAccess.get_file_as_string("res://data/musketeer_sources.json")):
		expect(FileAccess.get_sha256(source.path) == source.sha256,"Asset source hash "+source.path)
	for key in ["musketeer-normal","musketeer-evolution","musketeer-hero"]:
		var pixels: Image = app.view.textures[key].get_image()
		expect(Vector2(pixels.get_size()) == app.view.textures["musketeer-normal"].get_size(),"Consistent sprite canvas "+key)
		expect(pixels.get_pixel(0,0).a == 0 and pixels.get_pixel(pixels.get_width()-1,pixels.get_height()-1).a == 0,"Transparent sprite "+key)
	expect(app.view.textures["trusty-turret"] != null,"Real official turret texture loads")
	for cue in app.victory.registry.sounds:
		expect(app.sounds.has(cue) and app.sounds[cue].stream.get_length() > 0,"Valid imported audio "+cue)
	expect(app.victory.registry.families.musketeer.forms.normal.sound == "","Unconfirmed ordinary emote sound is not forced")
	await capture("menu")
	app.choose_mode("duel_1v1")
	await frames()
	var cards = app.controls.get_children().filter(func(c): return c is Button and c.text.begins_with("火枪手"))
	expect(cards.size() == 2 and app.session.selection_ids.size() == 8,"One Musketeer root card per side")
	cards[0].pressed.emit()
	await frames()
	expect(app.route_layer != null,"Clicking ordinary Musketeer opens route picker")
	await capture("route-picker")
	await choose_route("musketeer_evolution")
	expect(app.session.left == "musketeer_evolution","Modal selects evolution route")
	cards = app.controls.get_children().filter(func(c): return c is Button and c.text.begins_with("火枪手") and c.position.x > 520)
	cards[0].pressed.emit()
	await frames()
	await choose_route("musketeer_hero")
	expect(app.session.right == "musketeer_hero","Right side independently selects Hero route")
	await capture("selection")
	app.start_match()
	expect(app.battle.fighters[0].musketeer.form == "normal" and app.battle.fighters[1].musketeer.form == "normal","Both selected routes enter with ordinary appearance")
	await capture("both-normal-start")
	var f = arranged()
	for i in 3:
		app.battle.projectiles.fire(f,0,f.config.normalAttackDamage,1000,12.5,725,"musketeer_normal")
		advance(400)
	expect(f.musketeer.form == "evolution" and f.musketeer.ammo == 3,"Real hits switch texture and HUD")
	await capture("evolution-aim")
	app.battle.fighters[1].pos.y += 140
	app.battle.musketeer.choose_line(app.battle,f,Vector2.RIGHT)
	app.battle.fighters[1].pos.y -= 280
	advance(16)
	expect(f.musketeer.ammo == 2,"Continuous crossing consumes sniper ammo")
	await capture("sniper-fired")
	f = arranged("hero")
	advance(5000)
	expect(f.musketeer.form == "hero" and app.battle.musketeer.deployments.size() == 1,"Hero unlock and real deployment preparation")
	await capture("hero-deploy")
	advance(1000)
	expect(app.battle.musketeer.turrets.size() == 1,"Turret entity spawned")
	await capture("turret-visible")
	advance(22000)
	expect(app.battle.musketeer.turrets.size() == 1,"Turret remains visible beyond old timeout")
	await capture("turret-permanent")
	app.toggle_pause()
	var clock: float = app.battle.elapsed
	app._physics_process(2)
	expect(app.battle.elapsed == clock,"Pause freezes Hero and turret clocks")
	app.toggle_pause()
	var turret = app.battle.musketeer.turrets[0]
	var turret_region = Rect2i(Vector2i(turret.pos*0.5)-Vector2i(50,50),Vector2i(100,120))
	turret.die()
	app.view.fx.consume(app.battle,[],0)
	await capture("turret-dead-clean")
	var dead_turret: Image = root.get_texture().get_image()
	app.battle.musketeer.turrets.clear()
	app.view.queue_redraw()
	await frames()
	var removed_turret: Image = root.get_texture().get_image()
	expect(dead_turret.get_region(turret_region).get_data() == removed_turret.get_region(turret_region).get_data(),"Dead turret leaves no shadow or corpse")
	expect(not app.view.fx.trails.any(func(p): return p.get("owner_uid","") == turret.uid),"Destroyed summon projectile trails are removed")
	# Compare rendered death frame against removing the unit entirely. This catches
	# both the old grey corpse and any ground-shadow residue, before core cleanup.
	app.session.left = "musketeer_hero"
	app.session.right = "tick"
	app.start_match()
	app.battle = Battle.new(42,app.session.roster())
	app.battle.fighters[0].pos = Vector2(300,850)
	app.battle.fighters[1].pos = Vector2(650,850)
	app.battle.fighters[1].super_charge = 35
	app.battle.abilities.ability(app.battle,app.battle.fighters[1],app.battle.fighters[0])
	var head = app.battle.heads[0]
	head.pos = Vector2(600,1150)
	await capture("tick-head-alive")
	head.die()
	await capture("tick-head-dead-clean")
	var dead_frame: Image = root.get_texture().get_image()
	app.battle.heads.clear()
	app.view.queue_redraw()
	await frames()
	var removed_frame: Image = root.get_texture().get_image()
	var region = Rect2i(240,520,125,125)
	expect(dead_frame.get_region(region).get_data() == removed_frame.get_region(region).get_data(),"Dead Tick head has no corpse, shadow or visual residue")
	for form in ["normal","evolution","hero"]:
		f = arranged("hero" if form == "hero" else "evolution")
		f.musketeer.form = form
		app.battle.fighters[1].die()
		app.battle.check_result()
		app._physics_process(0.24)
		expect(app.battle_done and app.victory.active.form == form,"Victory selects actual final form "+form)
		await capture("victory-"+form)
		app._physics_process(4)
		expect(app.victory.elapsed > app.victory.registry.bubbleDurationSeconds,"Emote retires without ending result UI")
		app.restart_button.pressed.emit()
		expect(app.battle.elapsed == 0 and app.battle.fighters[0].musketeer.form == "normal" and app.victory.active.is_empty(),"Restart clears form, emote and summon state")
	app.show_menu()
	app.choose_mode("solo_showdown")
	DisplayServer.window_set_size(Vector2i(1280,720))
	await frames()
	var slots = app.controls.get_children().filter(func(c): return c is OptionButton)
	expect(slots[0].item_count == 8,"Showdown also has one Musketeer entry")
	slots[0].select(7)
	slots[0].item_selected.emit(7)
	await frames()
	await capture("showdown-route-picker")
	await choose_route("musketeer_hero")
	expect(app.session.slots[0] == "musketeer_hero","Showdown modal writes the intended slot")
	app.session.slots[1] = "musketeer_evolution"
	app.start_match()
	for unit in app.battle.fighters:
		unit.health = 100000
		unit.max_health = 100000
		unit.next_attack = 1e15
	advance(8000)
	await capture("showdown")
	app.show_menu()
	app.choose_mode("duel_1v1")
	for size in [Vector2i(390,844),Vector2i(1366,768)]:
		DisplayServer.window_set_size(size)
		app.open_musketeer_routes(0)
		await capture("picker-%dx%d" % [size.x,size.y])
		app.show_select()
	app.muted = false
	for cue in ["musketeer_fire","musketeer_sniper_fire","musketeer_turret_deploy","musketeer_turret_fire","musketeer_emote_evolution","musketeer_emote_hero"]:
		app.play_cue(cue)
		expect(app.sounds[cue].playing,"Audio event starts the correct imported stream "+cue)
		app.stop_audio()
	app.muted = true
	app.play_cue("musketeer_fire")
	expect(not app.sounds.musketeer_fire.playing,"Mute suppresses new character sound playback")
	app.stop_audio()
	expect(app.sounds.values().all(func(player): return not player.playing),"Mute/cleanup stops all sound nodes")
	var report = {"status":"PASS" if failures.is_empty() else "FAIL","checks":checks,"failures":failures,"captures":captures,"emotes":"official static PNG + UI popup, not original frame animation","audio":"valid OGG playback resources; human listening remains unverified"}
	var file = FileAccess.open("res://evidence/musketeer-ui.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	app.queue_free()
	await process_frame
	await process_frame
	print("MUSKETEER_UI_RESULT checks=",checks," captures=",captures.size()," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)
