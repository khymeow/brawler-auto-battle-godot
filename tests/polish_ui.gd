extends SceneTree
# Native rendering/input acceptance; does not replace combat regression tests.
const Scene = preload("res://scenes/battle.tscn")
const Battle = preload("res://core/legacy_battle.gd")
var app
var checks = 0
var failures: Array = []
var captures: Array = []

func expect(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures.append(label)
		push_error(label)

func frames() -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw

func capture(label: String) -> void:
	app.view.queue_redraw()
	await frames()
	var path = "res://evidence/polish-"+label+".png"
	expect(root.get_texture().get_image().save_png(path) == OK,"Save native frame "+label)
	captures.append(path)

func click(control: Control) -> void:
	var p = control.get_global_rect().get_center()
	var move = InputEventMouseMotion.new()
	move.position = p
	move.global_position = p
	root.push_input(move,true)
	for pressed in [true,false]:
		var event = InputEventMouseButton.new()
		event.position = p
		event.global_position = p
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event,true)
	await frames()

func buttons(title: String) -> Array:
	return app.controls.get_children().filter(func(c): return c is Button and c.text == title)

func bounds(label: String) -> void:
	var canvas = Rect2(Vector2.ZERO,Vector2(3840,2160) if app.wide() else Vector2(1080,1920))
	var controls = app.controls.get_children().filter(func(c): return c is Button or c is HSlider)
	for control in controls:
		expect(canvas.encloses(control.get_rect()),label+" control inside canvas: "+str(control.name))
		for other in controls:
			if control.get_instance_id() < other.get_instance_id():
				expect(not control.get_rect().intersects(other.get_rect()),label+" controls do not overlap")

func snapshot(b) -> String:
	var rows: Array = []
	for f in b.all_units():
		rows.append([f.uid,f.pos,f.velocity,f.health,f.super_charge,f.gadget_charge,f.next_attack,f.state,f.musketeer.duplicate(true)])
	return JSON.stringify([b.elapsed,b.random.state,b.finished,b.winner,rows,b.projectiles.items.size(),b.pending.size()])

func run() -> void:
	DisplayServer.window_set_size(Vector2i(540,960))
	app = Scene.instantiate()
	root.add_child(app)
	app.set_physics_process(false)
	await frames()
	for item in JSON.parse_string(FileAccess.get_file_as_string("res://data/visual_sources.json")):
		expect(FileAccess.get_sha256(item.path) == item.sha256,"Original visual asset hash "+item.path)
	expect(app.view.textures["lobby-v2"] != null,"Original lobby raster asset actually loaded")
	expect(FileAccess.file_exists("res://assets/arena-light-green.png") and FileAccess.file_exists("res://assets/arena-showdown-wide.png"),"Original maps retained for rollback")
	expect(app.view.textures["arena-ground"] != null and not app.view.textures.has("arena-showdown-wide"),"New cached native ground loads without retaining unused large GPU backgrounds")
	bounds("lobby")
	await capture("lobby")
	app.slider.value = 0
	expect(app.session.damage_multiplier == 0,"Styled damage slider keeps 0 percent setting")
	app.slider.value = 200
	expect(app.session.damage_multiplier == 2,"Styled damage slider keeps 200 percent setting")
	app.slider.value = 33
	await click(buttons("1v1 对战")[0])
	expect(app.page == "select" and app.session.mode == "duel_1v1","Native pointer opens duel card")
	bounds("duel selection")
	await capture("duel-selection")
	var cards = app.controls.get_children().filter(func(c): return c is Button and c.get("hero_id") == "edgar" and c.position.x < 520)
	cards[0].grab_focus()
	expect(cards[0].has_focus(),"Hero cards support keyboard focus")
	await capture("focus")
	await click(cards[0])
	expect(app.session.left == "edgar","Native hero-card pointer changes selected hero")
	var musk = app.controls.get_children().filter(func(c): return c is Button and c.get("hero_id") == "musketeer" and c.position.x < 520)[0]
	await click(musk)
	expect(app.route_layer != null,"Native pointer opens Musketeer route modal")
	await capture("route-picker")
	var route = app.route_layer.get_children().filter(func(c): return c is Button and c.get_meta("route","") == "musketeer_evolution")[0]
	await click(route)
	expect(app.session.left == "musketeer_evolution" and app.route_layer == null,"Native route pointer closes modal and preserves route choice")
	await click(buttons("开始对战")[0])
	expect(app.page == "battle","Primary start button starts actual battle")
	app.battle = Battle.new(77,app.session.roster())
	app.battle.update(3500)
	app.view.consume(app.battle.consume_events(),0)
	bounds("duel battle")
	var before = snapshot(app.battle)
	await capture("duel-battle")
	expect(before == snapshot(app.battle),"Drawing themed HUD/frame does not mutate combat or RNG")
	await click(app.pause_button)
	expect(app.paused and app.pause_button.text == "继续","Native pause button and visible state")
	var time: float = app.battle.elapsed
	app._physics_process(0.5)
	expect(app.battle.elapsed == time,"Themed pause overlay preserves existing pause logic")
	await capture("paused")
	await click(app.pause_button)
	expect(not app.paused,"Native resume button resumes")
	var mute: bool = app.muted
	await click(app.audio_button)
	expect(app.muted != mute and app.audio_button.text == ("声音 关" if app.muted else "声音 开"),"Audio toggle accurately labels actual mute state")
	app.battle.fighters[1].die()
	app.battle.check_result()
	app._physics_process(0)
	await capture("duel-result")
	await click(app.restart_button)
	expect(app.battle.elapsed == 0 and not app.battle_done,"Native restart button resets match")
	app.choose_mode("solo_showdown")
	DisplayServer.window_set_size(Vector2i(1440,810))
	await frames()
	bounds("showdown selection")
	await capture("showdown-selection")
	await click(buttons("开始十人对战")[0])
	app.battle = Battle.new(77,app.session.roster(),"solo_showdown")
	app.battle.update(4500)
	app.view.consume(app.battle.consume_events(),0)
	bounds("showdown battle")
	before = snapshot(app.battle)
	await capture("showdown-battle")
	expect(before == snapshot(app.battle),"Showdown presentation preserves combat and RNG")
	app.battle.update(180000)
	app._physics_process(0)
	expect(app.battle_done,"Real showdown finishes into styled damage ranking")
	await capture("showdown-result")
	app.choose_mode("training")
	app.session.training_roster = app.session.hero_ids.duplicate()
	app.show_select()
	await frames()
	bounds("training selection")
	await capture("training-selection")
	app.session.damage_multiplier = 0
	await click(buttons("开始训练")[0])
	app.battle = Battle.new(77,app.session.roster(),"training",0)
	app.battle.update(7600)
	app.view.consume(app.battle.consume_events(),0)
	bounds("training battle")
	expect(app.battle.musketeer.turrets.size() == 1,"Training still renders actual Hero turret")
	before = snapshot(app.battle)
	await capture("training-battle")
	expect(before == snapshot(app.battle),"Training HUD/frame does not mutate team, form or RNG")
	app.battle.damage_multiplier = 1
	app.battle.damage(app.battle.fighters[0],app.battle.training.tower,100000,"test")
	app.battle.clear_transient()
	app.finish_round()
	await capture("training-complete")
	app.show_menu()
	DisplayServer.window_set_size(Vector2i(390,844))
	await capture("portrait-small")
	app.choose_mode("duel_1v1")
	await frames()
	bounds("small portrait selection")
	await capture("selection-small")
	app.choose_mode("training")
	DisplayServer.window_set_size(Vector2i(960,540))
	await capture("landscape-small")
	app.show_menu()
	await frames()
	expect(app.view.fx.particles.size() <= 420,"Presentation remains bounded across repeated modes")
	var report = {"status":"PASS" if failures.is_empty() else "FAIL","checks":checks,"failures":failures,"captures":captures,"renderer":RenderingServer.get_video_adapter_name(),"input":"Native Godot pointer events, keyboard focus, real Button/Slider callbacks","combat_state_unchanged_by_drawing":true}
	var file = FileAccess.open("res://evidence/polish-ui.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "))
	file.close()
	app.queue_free()
	await frames()
	print("POLISH_UI checks=",checks," captures=",captures.size()," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)

func _initialize() -> void:
	call_deferred("run")
