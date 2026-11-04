extends SceneTree
const Scene = preload("res://scenes/battle.tscn")
const Battle = preload("res://core/legacy_battle.gd")
var app
var checks = 0
var failures: Array = []
var captures: Array = []

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)

func frames() -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw

func capture(label: String) -> void:
	app.view.queue_redraw()
	await frames()
	var path = "res://evidence/training-"+label+".png"
	expect(root.get_texture().get_image().save_png(path) == OK,"Saved GPU capture "+label)
	captures.append(path)

func advance(ms: float) -> void:
	for i in ceili(ms/16):
		var step = minf(16,ms-i*16)
		app.battle.update(step)
		app.view.consume(app.battle.consume_events(),step/1000)

func run() -> void:
	DisplayServer.window_set_size(Vector2i(1440,810))
	app = Scene.instantiate()
	root.add_child(app)
	app.set_physics_process(false)
	await frames()
	for item in JSON.parse_string(FileAccess.get_file_as_string("res://data/training_sources.json")):
		expect(FileAccess.get_sha256(item.path) == item.sha256,"Official asset SHA256 "+item.name)
	for key in ["king","arena","crown"]:
		var pixels: Image = app.view.textures["training-"+key].get_image()
		print("TRAINING_IMAGE ",key," size=",pixels.get_size()," corner=",pixels.get_pixel(0,0))
		expect(pixels.get_width() > 0,"Imported real texture "+key)
	await capture("menu")
	var menu = app.controls.get_children().filter(func(c): return c is Button and c.text == "训练模式")
	expect(menu.size() == 1,"Exactly one training menu entry")
	menu[0].pressed.emit()
	await frames()
	expect(app.session.mode == "training" and app.page == "select","Menu button enters training selection")
	await capture("single-selection")
	app.toggle_training("shelly")
	await frames()
	var start = app.controls.get_children().filter(func(c): return c is Button and c.text == "开始训练")[0]
	expect(start.disabled,"Cannot start empty training roster")
	for id in ["shelly","edgar","primo","spike","tick","gus","mortis"]:
		app.toggle_training(id)
		await frames()
	var root_card = app.controls.get_children().filter(func(c): return c is Button and c.get_meta("hero","") == "musketeer")
	expect(root_card.size() == 1,"One ordinary Musketeer root card")
	root_card[0].pressed.emit()
	await frames()
	await capture("route-picker")
	var choice = app.route_layer.get_children().filter(func(c): return c is Button and c.get_meta("route","") == "musketeer_evolution")[0]
	choice.pressed.emit()
	await frames()
	app.open_musketeer_routes(0)
	await frames()
	choice = app.route_layer.get_children().filter(func(c): return c is Button and c.get_meta("route","") == "musketeer_hero")[0]
	choice.pressed.emit()
	await frames()
	expect(app.session.training_roster.size() == 9,"All seven heroes and two Musketeer routes selected")
	await capture("multi-selection")
	app.session.damage_multiplier = 0
	app.start_match()
	expect(app.battle.fighters.size() == 10 and app.battle.training.tower.health == 28000,"Multi-character round initializes exact roster and Tower")
	await capture("multi-start")
	advance(7600)
	expect(app.battle.musketeer.turrets.size() == 1,"Hero turret actually visible in live multi-character training")
	await capture("turret-and-hud")
	for i in 3:
		app.battle.fighters[i].die()
	advance(40)
	await capture("respawn-wait")
	advance(1520)
	expect(app.battle.fighters.slice(0,3).all(func(f): return f.alive()),"Three independent characters respawn in native scene")
	await capture("respawned")
	app.session.training_roster = ["musketeer_evolution"]
	app.session.damage_multiplier = 1.0/3
	app.start_match()
	advance(6000)
	expect(app.battle.fighters[0].musketeer.evolutions > 0,"Real automatic hits awaken Musketeer")
	await capture("evolution")
	advance(14000)
	expect(app.battle.fighters[0].musketeer.sniper_shots > 0,"Stationary Tower triggers sniper in real scene")
	await capture("sniper")
	app.toggle_pause()
	expect(app.paused,"Training pause control")
	app.toggle_pause()
	var t = app.battle.training.tower
	t.health = 1
	app.battle.damage(app.battle.fighters[0],t,100,"test")
	app.battle.clear_transient()
	app.view.consume(app.battle.consume_events(),0)
	app.finish_round()
	expect(app.battle_done and app.battle.finished,"Training completion state in native scene")
	await capture("complete")
	app.restart_button.pressed.emit()
	expect(app.battle.training.tower.health == 28000 and app.battle.elapsed == 0 and app.battle.musketeer.turrets.is_empty(),"Real restart button clears previous round")
	await capture("restart")
	DisplayServer.window_set_size(Vector2i(960,540))
	await capture("small-window")
	app.show_menu()
	app.choose_mode("duel_1v1")
	app.start_match()
	advance(1500)
	expect(app.battle.training == null and app.battle.fighters.size() == 2,"Normal duel remains independently configured")
	await capture("normal-duel")
	app.show_menu()
	app.choose_mode("solo_showdown")
	app.start_match()
	advance(1500)
	expect(app.battle.training == null and app.battle.resources != null and app.battle.fighters.size() == 10,"Normal showdown retains resources and enemies")
	await capture("normal-showdown")
	app.show_menu()
	app.queue_free()
	await frames()
	print("TRAINING_UI checks=",checks," captures=",captures.size()," failures=",failures.size())
	var report = FileAccess.open("res://evidence/training-ui.json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"renderer":RenderingServer.get_video_adapter_name()},"  "))
	report.close()
	quit(0 if failures.is_empty() else 1)

func _initialize() -> void:
	call_deferred("run")
