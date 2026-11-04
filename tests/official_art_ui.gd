extends SceneTree
# P6 native rendering acceptance. Uses real resource, lifecycle and result paths.
const Scene = preload("res://scenes/battle.tscn")
const Battle = preload("res://core/legacy_battle.gd")
var app
var checks = 0
var failures: Array = []
var captures: Array = []

func expect(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
		push_error(message)

func frames() -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw

func capture(name: String) -> Image:
	app.view.queue_redraw()
	await frames()
	var pixels: Image = root.get_texture().get_image()
	var path = "res://evidence/p6-"+name+".png"
	expect(pixels.save_png(path) == OK,"Native capture "+name)
	captures.append(path)
	return pixels

func snapshot(b) -> String:
	var state: Array = [b.elapsed,b.random.state,b.finished,b.winner,b.counters.duplicate(true)]
	for f in b.all_units():
		state.append([f.uid,f.health,f.max_health,f.pos,f.velocity,f.super_charge,f.gadget_charge,f.incoming,f.shield.duplicate(true),f.musketeer.duplicate(true),f.next_attack,f.cubes])
	state.append([b.projectiles.items.size(),b.pending.size(),b.resources.boxes.duplicate(true),b.resources.cubes.duplicate(true)])
	return str(state)

func run() -> void:
	DisplayServer.window_set_size(Vector2i(1440,810))
	app = Scene.instantiate()
	root.add_child(app)
	app.set_physics_process(false)
	await frames()
	for item in JSON.parse_string(FileAccess.get_file_as_string("res://data/official_art_sources.json")):
		expect(FileAccess.get_sha256(item.path) == item.sha256,"Official original hash "+item.original_name)
		expect(ResourceLoader.exists(item.path),"Official asset imported "+item.original_name)
	expect(app.view.font is FontFile and app.view.bold is FontFile,"Both official TTFs are the actual rendering fonts")
	expect(app.view.bold.get_string_size("28000",HORIZONTAL_ALIGNMENT_LEFT,-1,32).x > 40,"Official bold numbers render")
	expect(app.view.bold.get_string_size("国王塔",HORIZONTAL_ALIGNMENT_LEFT,-1,32).x > 40,"Chinese fallback renders")
	var icon: Image = app.view.textures["showdown_icon"].get_image()
	if icon.is_compressed():
		icon.decompress()
	expect(icon.get_size() == Vector2i(159,181) and icon.get_pixel(0,0).a == 0,"Mode icon retains official dimensions and alpha")
	var mode_card = app.controls.get_children().filter(func(c): return c is Button and c.text == "单人荒野决斗")[0]
	expect(mode_card.portrait == app.view.textures["showdown_icon"],"Downloaded icon used by real mode card")
	app.session.mode = "solo_showdown"
	app.session.damage_multiplier = 0
	app.start_match()
	app.battle = Battle.new(77,app.session.roster(),"solo_showdown",0)
	var b = app.battle
	var f = b.fighters[0]
	f.pos = Vector2(1800,1080)
	app.view.consume([],0)
	var before = snapshot(b)
	var zero = await capture("zero-energy")
	expect(before == snapshot(b),"Drawing labels, map and items leaves battle/RNG unchanged")
	f.cubes = 1 # Arranged visual fixture only, not a replacement pickup path.
	var one = await capture("one-energy")
	var differences = 0
	for y in range(280,395):
		for x in range(630,735):
			if zero.get_pixel(x,y) != one.get_pixel(x,y):
				differences += 1
	expect(differences > 40,"Nonzero energy adds actual visible icon/count pixels")
	f.cubes = 0
	var box: Dictionary = b.resources.boxes[0]
	expect(box.health == 3000 and b.resources.boxes.size() == 15,"Original box count and HP")
	b.resources.hit(box,700)
	app.view.consume([],0.016)
	expect(app.view.resources.flashes.has(box.uid),"Real box HP loss triggers short hit flash")
	await capture("box-hit")
	b.resources.hit(box,2300)
	b.resources.before(b)
	app.view.consume([],0.016)
	expect(b.resources.cubes.size() == 1 and app.view.resources.chips.size() == 1,"One real drop and one compact break cue")
	await capture("box-break")
	app.view.consume([],0.016)
	expect(app.view.resources.chips.size() == 1,"Box disappearance does not repeat break cue")
	f.pos = box.pos
	b.resources.pickups(b.fighters)
	app.view.consume([],0.016)
	expect(f.cubes == 1 and b.resources.cubes.is_empty(),"Original unique pickup path retained")
	expect(app.view.resources.pickups.size() == 1,"Real pickup triggers compact feedback once")
	await capture("pickup-feedback")
	for i in 40:
		app.view.consume([],0.016)
	expect(app.view.resources.chips.is_empty() and app.view.resources.flashes.is_empty() and app.view.resources.pickups.is_empty(),"Item effects expire without changing battle timers")
	before = snapshot(b)
	for i in 10:
		app.view.queue_redraw()
		await frames()
	expect(before == snapshot(b),"Repeated native drawing does not modify combat, pickups or random seed")
	app.start_match()
	expect(app.view.resources.chips.is_empty() and app.view.resources.counts.is_empty(),"Restart clears previous resource presentation")
	# Exercise the existing P1 music selection at every placement, without playback.
	for rank in range(1,11):
		app.start_match()
		b = app.battle
		b.fighters[0].placement = rank
		b.winner = b.fighters[1].uid
		b.finished = true
		app.finish_round()
		var expected = "victory-music.mp3" if rank <= 5 else "showdown-failure.wav"
		expect(app.music.stream.resource_path.ends_with(expected),"P1 rank %d keeps correct result music" % rank)
		if rank in [1,6,10]:
			await capture("rank-"+str(rank))
	app.show_menu()
	expect(app.page == "menu" and app.battle == null,"Return to mode selection clears battle")
	var report = {"status":"PASS" if failures.is_empty() else "FAIL","checks":checks,"failures":failures,"captures":captures,"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_video_adapter_name()}
	var file = FileAccess.open("res://evidence/p6-art-ui.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "))
	file.close()
	app.queue_free()
	await frames()
	print("P6_ART_UI ",report.status," checks=",checks," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)

func _initialize() -> void:
	call_deferred("run")
