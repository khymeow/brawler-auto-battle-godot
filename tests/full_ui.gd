extends SceneTree
const Scene = preload("res://scenes/battle.tscn")
const Battle = preload("res://core/legacy_battle.gd")
var app
var errors: Array = []
var captures: Array = []

func _initialize() -> void:
	call_deferred("run")

func expect(condition: bool, message: String) -> void:
	if not condition:
		errors.append(message)
		push_error(message)

func frames() -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw

func capture(name: String) -> void:
	app.view.queue_redraw()
	await frames()
	var file = "res://evidence/full-"+name+".png"
	expect(root.get_texture().get_image().save_png(file) == OK,"Save "+name)
	captures.append(file)

func run() -> void:
	DisplayServer.window_set_size(Vector2i(540,960))
	app = Scene.instantiate()
	root.add_child(app)
	app.set_physics_process(false)
	await frames()
	expect(app.page == "menu","Mode picker starts first")
	app.slider.value = 200
	expect(app.session.damage_multiplier == 2,"Actual slider 200 percent")
	await capture("menu")
	app.choose_mode("duel_1v1")
	await frames()
	expect(app.controls.get_child_count() == app.session.selection_ids.size()*2+4,"All root hero cards plus format/start/back")
	await capture("duel-selection")
	app.set_format("best_of_three")
	app.select_hero(0,"mortis")
	app.select_hero(1,"mortis")
	app.start_match()
	expect(app.battle.fighters[0].uid != app.battle.fighters[1].uid,"Mirror match launches")
	app.battle.fighters[1].die()
	app.battle.check_result()
	app._physics_process(0)
	expect(not app.battle_done and app.next_round > 0 and app.session.left_wins == 1,"Intermediate round has no final result")
	app._physics_process(1.3)
	expect(not app.battle.finished and app.session.left_wins == 1,"Series continues automatically")
	app.battle.fighters[1].die()
	app.battle.check_result()
	app._physics_process(0)
	expect(app.battle_done and app.session.left_wins == 2,"Two wins final result")
	await capture("series-result")
	app.start_match()
	expect(app.session.left_wins == 0 and app.session.damage_multiplier == 2,"Restart resets score and preserves setting")
	app.session.damage_multiplier = 1.0/3.0
	app.session.match_format = "single"
	for id in app.session.hero_ids:
		app.session.left = id
		app.session.right = "shelly"
		app.start_match()
		app.battle = Battle.new(42,[id,"shelly"])
		var f = app.battle.fighters[0]
		var t = app.battle.fighters[1]
		f.pos = Vector2(320,900)
		t.pos = Vector2(650,900)
		f.velocity = Vector2.ZERO
		t.velocity = Vector2.ZERO
		f.super_charge = 100
		f.gadget_charge = 100
		t.next_attack = 1e12
		app.battle.update(1)
		app.battle.update(240)
		app.view.consume(app.battle.consume_events(),0)
		await capture("hero-"+id)
	app.toggle_pause()
	var time = app.battle.elapsed
	app._physics_process(1)
	expect(app.battle.elapsed == time,"Pause freezes real scene")
	app.show_menu()
	app.choose_mode("solo_showdown")
	DisplayServer.window_set_size(Vector2i(1280,720))
	await frames()
	var selectors = app.controls.get_children().filter(func(control): return control is OptionButton)
	expect(selectors.size() == 10 and selectors[0].item_count == app.session.selection_ids.size(),"Ten slots and one Musketeer root choice")
	selectors[0].select(5)
	selectors[0].item_selected.emit(5)
	expect(app.session.slots[0] == "gus","Actual slot selection callback")
	await capture("showdown-selection")
	app.start_match()
	app.battle.update(2500)
	app.view.consume(app.battle.consume_events(),0)
	await capture("showdown-battle")
	expect(root.content_scale_size == Vector2i(3840,2160),"Landscape mode resolution")
	app.battle.update(120000)
	app._physics_process(0)
	expect(app.battle_done and app.battle.fighters[0].placement > 0,"Showdown final rank and damage chart")
	await capture("showdown-result")
	for i in 3:
		app.start_match()
		expect(app.battle.fighters.size() == 10 and app.battle.elapsed == 0,"Repeated showdown restart")
	app.show_menu()
	app.choose_mode("duel_1v1")
	app.start_match()
	expect(root.content_scale_size == Vector2i(1080,1920) and app.battle.fighters.size() == 2,"Mode return cleans state and restores portrait")
	for size in [Vector2i(390,844),Vector2i(1366,768)]:
		DisplayServer.window_set_size(size)
		await capture("window-%dx%d" % [size.x,size.y])
	var report = {"status":"PASS" if errors.is_empty() else "FAIL","failures":errors,"captures":captures,"audio":"muted"}
	var file = FileAccess.open("res://evidence/full-ui.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	app.queue_free()
	await process_frame
	await process_frame
	print("FULL_UI_RESULT ",report.status," captures=",captures.size()," failures=",errors.size())
	quit(0 if errors.is_empty() else 1)
