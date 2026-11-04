extends Node2D

const Session = preload("res://core/game_session.gd")
const Battle = preload("res://core/legacy_battle.gd")
const View = preload("res://ui/legacy_view.gd")
const Victory = preload("res://ui/victory_presentation.gd")
const Palette = preload("res://ui/arena_theme.gd")
const HeroCard = preload("res://ui/hero_card.gd")
const ModeCard = preload("res://ui/mode_card.gd")
var session = Session.new()
var battle = null
var view
var controls: Control
var page = "menu"
var battle_done = false
var result_handled = false
var next_round = -1.0
var victory_time = 0.0
var paused = false
var muted = false
var sounds: Dictionary = {}
var music: AudioStreamPlayer
var restart_button: Button
var pause_button: Button
var slider: HSlider
var victory = Victory.new()
var route_layer: Control
var audio_button: Button

func _ready() -> void:
	get_window().title = "荒野小球对战"
	muted = DisplayServer.get_name() == "headless" or "--mute" in OS.get_cmdline_user_args()
	get_tree().auto_accept_quit = false
	view = View.new()
	view.app = self
	add_child(view)
	controls = Control.new()
	add_child(controls)
	music = AudioStreamPlayer.new()
	add_child(music)
	load_sounds()
	show_menu()
	if "--smoke-duel" in OS.get_cmdline_user_args():
		choose_mode("duel_1v1")
		start_match()
	elif "--smoke-showdown" in OS.get_cmdline_user_args():
		choose_mode("solo_showdown")
		start_match()
	elif "--smoke-musketeer" in OS.get_cmdline_user_args():
		choose_mode("duel_1v1")
		session.left = "musketeer_hero"
		session.right = "musketeer_evolution"
		session.damage_multiplier = 0
		start_match()
		battle.update(9000)
		view.consume(battle.consume_events(),0)
		if battle.fighters[0].musketeer.form != "hero" or battle.musketeer.turrets.size() != 1:
			push_error("Pack Musketeer smoke: Hero/turret did not initialize")
		print("MUSKETEER_PACK_SMOKE form=",battle.fighters[0].musketeer.form," turrets=",battle.musketeer.turrets.size())
	elif "--smoke-training" in OS.get_cmdline_user_args():
		choose_mode("training")
		session.training_roster = ["shelly","musketeer_evolution","musketeer_hero"]
		session.damage_multiplier = 0
		start_match()
		battle.update(9000)
		view.consume(battle.consume_events(),0)
		if battle.training.tower.health != 28000 or battle.musketeer.turrets.size() != 1:
			push_error("Pack training smoke: Tower or turret failed")
		print("TRAINING_PACK_SMOKE tower=",battle.training.tower.health," players=",battle.fighters.size()-1," turrets=",battle.musketeer.turrets.size())

func wide() -> bool:
	return page != "menu" and session.mode in ["solo_showdown","training"]

func layout() -> void:
	var target = Vector2i(3840,2160) if wide() else Vector2i(1080,1920)
	get_window().content_scale_size = target
	for control in controls.get_children():
		control.queue_free()
	route_layer = null
	view.queue_redraw()

func button(title: String, rect: Rect2, callback: Callable, selected: bool = false, font_size: int = 30) -> Button:
	var control = Button.new()
	control.text = title
	control.position = rect.position
	control.size = rect.size
	Palette.button(control,view.bold,font_size,selected)
	control.pressed.connect(callback)
	controls.add_child(control)
	return control

func hero_card(id: String, chosen: bool, rect: Rect2, callback: Callable, subtitle: String = "") -> Button:
	var card = HeroCard.new()
	card.hero_id = id
	card.hero_name = "火枪手" if id == "musketeer" else session.data[id].displayName
	card.text = card.hero_name+(" ✓" if chosen else "")
	card.subtitle = subtitle
	card.chosen = chosen
	card.accent = Palette.color(id)
	card.portrait = view.textures[view.musketeer.portrait(id,session.data)]
	card.face = view.font
	card.bold = view.bold
	card.position = rect.position
	card.size = rect.size
	Palette.button(card,view.bold,30)
	card.pressed.connect(callback)
	controls.add_child(card)
	return card

func mode_card(title: String, y: float, mode: String, description: String, icon: String, accent: Color, number: String) -> void:
	var card = ModeCard.new()
	card.text = title
	card.description = description
	card.portrait = view.textures[icon]
	card.accent = accent
	card.number = number
	card.face = view.font
	card.bold = view.bold
	card.position = Vector2(74,y)
	card.size = Vector2(932,160)
	Palette.button(card,view.bold,42)
	card.pressed.connect(func(): choose_mode(mode))
	controls.add_child(card)

func show_menu() -> void:
	stop_audio()
	victory.clear()
	view.resources.clear()
	battle = null
	page = "menu"
	layout()
	mode_card("1v1 对战",925,"duel_1v1","双雄交锋 · 支持三局两胜","shelly-ball-transparent",Palette.GOLD,"01")
	mode_card("单人荒野决斗",1110,"solo_showdown","十位英雄 · 生存到最后","showdown_icon",Palette.GREEN,"02")
	mode_card("训练模式",1295,"training","同队演示 · 挑战中央国王塔","training-crown",Palette.GREEN,"03")
	slider = HSlider.new()
	slider.position = Vector2(115,1599)
	slider.size = Vector2(850,50)
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	slider.add_theme_stylebox_override("slider",Palette.box(Palette.INK,Palette.LINE,1,6,false))
	slider.add_theme_stylebox_override("grabber_area",Palette.box(Palette.GOLD,Palette.GOLD,0,6,false))
	slider.add_theme_stylebox_override("grabber_area_highlight",Palette.box(Palette.GOLD.lightened(0.15),Palette.GOLD,0,6,false))
	slider.add_theme_icon_override("grabber",preload("res://assets/ui/slider-knob.svg"))
	slider.add_theme_icon_override("grabber_highlight",preload("res://assets/ui/slider-knob.svg"))
	slider.add_theme_icon_override("grabber_disabled",preload("res://assets/ui/slider-knob.svg"))
	slider.min_value = 0
	slider.max_value = 200
	slider.step = 1
	slider.value = roundi(session.damage_multiplier*100)
	slider.value_changed.connect(func(value): session.set_damage(value); view.queue_redraw())
	controls.add_child(slider)

func choose_mode(value: String) -> void:
	session.mode = value
	session.reset_series()
	show_select()

func select_hero(side: int, hero: String) -> void:
	if side == 0:
		session.left = hero
	else:
		session.right = hero
	show_select()

func set_format(value: String) -> void:
	session.match_format = value
	session.reset_series()
	show_select()

func show_select() -> void:
	stop_audio()
	victory.clear()
	page = "select"
	battle = null
	layout()
	if session.mode == "training":
		for i in session.selection_ids.size():
			var id: String = session.selection_ids[i]
			var chosen: bool = session.training_roster.has(id) if id != "musketeer" else session.training_roster.any(func(h): return h.begins_with("musketeer_"))
			var detail = "点击选择成长路线" if id == "musketeer" else "点击加入 / 移出队伍"
			if id == "musketeer" and chosen:
				detail = "已选 %d 条路线 · 点击调整" % session.training_roster.filter(func(h): return h.begins_with("musketeer_")).size()
			var card = hero_card(id,chosen,Rect2(190+(i%3)*690,340+(i/3)*400,630,325),func(): open_musketeer_routes(0) if id == "musketeer" else toggle_training(id),detail)
			card.set_meta("hero",id)
		var start = button("开始训练",Rect2(1330,1940,1180,130),start_match,true,50)
		start.disabled = session.training_roster.is_empty()
		button("返回模式",Rect2(50,1950,500,110),show_menu,false,40)
	elif wide():
		for i in 10:
			var select = OptionButton.new()
			select.position = Vector2(200+(i%5)*740,855+(i/5)*710)
			select.size = Vector2(570,70)
			Palette.button(select,view.bold,31)
			select.get_popup().add_theme_font_override("font",view.font)
			select.get_popup().add_theme_font_size_override("font_size",32)
			select.get_popup().add_theme_stylebox_override("panel",Palette.box(Palette.PANEL))
			for id in session.selection_ids:
				select.add_item("火枪手" if id == "musketeer" else session.data[id].displayName)
			select.select(7 if session.slots[i].begins_with("musketeer_") else session.selection_ids.find(session.slots[i]))
			select.item_selected.connect(func(index):
				if session.selection_ids[index] == "musketeer":
					open_musketeer_routes(0,i)
				else:
					session.slots[i] = session.selection_ids[index]
					view.queue_redraw())
			controls.add_child(select)
		button("开始十人对战",Rect2(1330,1840,1180,130),start_match,true,50)
		button("返回模式",Rect2(50,1950,500,110),show_menu,false,40)
	else:
		for side in 2:
			for i in session.selection_ids.size():
				var id: String = session.selection_ids[i]
				var chosen = session.left if side == 0 else session.right
				var root_musketeer = id == "musketeer"
				var selected: bool = chosen == id or (root_musketeer and chosen.begins_with("musketeer_"))
				var detail: String = (session.data[chosen].displayName if selected else "选择成长路线") if root_musketeer else ""
				var control = hero_card(id,selected,Rect2(60+side*520+(i%2)*228,270+(i/2)*255,212,235),func(): open_musketeer_routes(side) if root_musketeer else select_hero(side,id),detail)
				control.tooltip_text = "选择火枪手的觉醒或精英路线" if root_musketeer else ""
		button("一局决胜",Rect2(70,1500,440,75),func(): set_format("single"),session.match_format == "single")
		button("三局两胜",Rect2(570,1500,440,75),func(): set_format("best_of_three"),session.match_format == "best_of_three")
		button("开始对战",Rect2(70,1642,940,116),start_match,true,42)
		button("返回模式",Rect2(300,1795,480,75),show_menu)

func choose_musketeer_route(side: int, slot: int, id: String) -> void:
	if session.mode == "training":
		toggle_training(id)
		return
	elif slot >= 0:
		session.slots[slot] = id
	elif side == 0:
		session.left = id
	else:
		session.right = id
	show_select()

func toggle_training(id: String) -> void:
	if session.training_roster.has(id):
		session.training_roster.erase(id)
	else:
		session.training_roster.append(id)
	show_select()

func open_musketeer_routes(side: int, slot: int = -1) -> void:
	if route_layer != null:
		return
	var factor = 1.6 if wide() else 1.0
	var canvas = Vector2(3840,2160) if wide() else Vector2(1080,1920)
	var origin = (canvas-Vector2(940,710)*factor)/2
	route_layer = Control.new()
	route_layer.size = canvas
	controls.add_child(route_layer)
	var shade = ColorRect.new()
	shade.size = canvas
	shade.color = Color(0.015,0.025,0.05,0.88)
	route_layer.add_child(shade)
	var panel = Panel.new()
	panel.position = origin
	panel.size = Vector2(940,710)*factor
	panel.add_theme_stylebox_override("panel",Palette.box(Palette.PANEL,Palette.GOLD,3,24))
	route_layer.add_child(panel)
	var heading = Label.new()
	heading.text = "火枪手 · 选择成长路线"
	heading.position = origin+Vector2(40,40)*factor
	heading.size = Vector2(860,70)*factor
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_override("font",view.bold)
	heading.add_theme_font_size_override("font_size",roundi(40*factor))
	route_layer.add_child(heading)
	var hint = Label.new()
	hint.text = "两条路线均以普通形态入场"+(" · 点击加入或移出队伍" if session.mode == "training" else "")
	hint.position = origin+Vector2(40,108)*factor
	hint.size = Vector2(860,40)*factor
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_override("font",view.font)
	hint.add_theme_font_size_override("font_size",roundi(22*factor))
	hint.add_theme_color_override("font_color",Palette.MUTED)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	route_layer.add_child(hint)
	for i in 2:
		var id: String = "musketeer_evolution" if i == 0 else "musketeer_hero"
		var choice = button("",Rect2(origin+Vector2(50+i*480,150)*factor,Vector2(360,350)*factor),func(): choose_musketeer_route(side,slot,id),session.mode == "training" and session.training_roster.has(id))
		choice.set_meta("route",id)
		var route_color = Palette.color(id)
		choice.add_theme_stylebox_override("normal",Palette.box(Palette.RAISED,route_color,3,18))
		choice.add_theme_stylebox_override("hover",Palette.box(Palette.RAISED.lightened(0.08),route_color.lightened(0.2),4,18))
		choice.reparent(route_layer)
		choice.tooltip_text = session.data[id].description
		if session.mode == "training" and session.training_roster.has(id):
			var joined = Label.new()
			joined.text = "已加入 ✓"
			joined.position = Vector2(223,12)*factor
			joined.size = Vector2(126,36)*factor
			joined.add_theme_font_override("font",view.bold)
			joined.add_theme_font_size_override("font_size",roundi(20*factor))
			joined.add_theme_color_override("font_color",Palette.GOLD)
			joined.mouse_filter = Control.MOUSE_FILTER_IGNORE
			choice.add_child(joined)
		var portrait = TextureRect.new()
		portrait.texture = view.textures[session.data[id].portrait]
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.position = Vector2(100,10)*factor
		portrait.size = Vector2(160,160)*factor
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		choice.add_child(portrait)
		for entry in [[session.data[id].displayName,183,32],[session.data[id].description,242,23]]:
			var label = Label.new()
			label.text = entry[0]
			label.position = Vector2(20,entry[1])*factor
			label.size = Vector2(320,100)*factor
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.add_theme_font_override("font",view.bold if entry[1] == 183 else view.font)
			label.add_theme_color_override("font_color",Palette.PAPER if entry[1] == 183 else Palette.MUTED)
			label.add_theme_font_size_override("font_size",roundi(entry[2]*factor))
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			choice.add_child(label)
	var cancel = button("返回选角",Rect2(origin+Vector2(290,590)*factor,Vector2(360,70)*factor),show_select,false,roundi(28*factor))
	cancel.reparent(route_layer)

func start_match() -> void:
	if session.mode == "training" and session.training_roster.is_empty():
		return
	session.reset_series()
	start_round()

func start_round() -> void:
	stop_audio()
	victory.clear()
	page = "battle"
	battle_done = false
	result_handled = false
	next_round = -1
	victory_time = 0
	paused = false
	battle = Battle.new(session.next_seed(),session.roster(),session.mode,session.damage_multiplier)
	view.floats.clear()
	view.fx.clear()
	view.resources.clear()
	layout()
	if wide():
		var action_y = 1990 if session.mode == "training" else 2034
		restart_button = button("再来一局",Rect2(1120,action_y,500,100),start_match,true,38)
		button("重新选角",Rect2(1670,action_y,500,100),show_select,false,38)
		button("返回模式",Rect2(2220,action_y,500,100),show_menu,false,38)
		pause_button = button("暂停",Rect2(3270,30,220,85),toggle_pause,false,32)
		audio_button = button("声音 关" if muted else "声音 开",Rect2(3530,30,220,85),toggle_audio,false,32)
	else:
		restart_button = button("再来一场",Rect2(65,1720,290,90),start_match,true)
		button("重新选角",Rect2(395,1720,290,90),show_select)
		button("返回模式",Rect2(725,1720,290,90),show_menu)
		pause_button = button("暂停",Rect2(200,1840,300,65),toggle_pause,false,25)
		audio_button = button("声音 关" if muted else "声音 开",Rect2(580,1840,300,65),toggle_audio,false,25)
	var stream: AudioStreamMP3 = load("res://assets/battle-music.mp3").duplicate()
	stream.loop = true
	music.stream = stream
	music.volume_db = linear_to_db(0.3 if wide() else 0.35)
	if not muted:
		music.play()
	print("ROUND_START ",session.mode," seed=",battle.seed_value," roster=",session.roster())

func toggle_pause() -> void:
	if battle == null or battle.finished:
		return
	paused = not paused
	pause_button.text = "继续" if paused else "暂停"
	music.stream_paused = paused
	for player in sounds.values():
		player.stream_paused = paused
	view.queue_redraw()

func toggle_audio() -> void:
	muted = not muted
	if is_instance_valid(audio_button):
		audio_button.text = "声音 关" if muted else "声音 开"
	if muted:
		stop_audio()
	elif battle != null and not battle.finished:
		music.play()

func stop_audio() -> void:
	if music != null:
		music.stop()
		music.stream_paused = false
	for player in sounds.values():
		player.stop()
		player.stream_paused = false

func load_sounds() -> void:
	var files = {
		"shelly_normal":"shelly/shelly-normal.ogg","shelly_super":"shelly/shelly-super.ogg","shelly_lead":"shelly/shelly-lead.ogg",
		"edgar_punch_01":"edgar/edgar-punch-01.ogg","edgar_punch_02":"edgar/edgar-punch-02.ogg","edgar_super":"edgar/edgar-super.ogg","edgar_lead":"edgar/edgar-lead.ogg",
		"primo_punch":"primo/primo-punch.ogg","primo_super":"primo/primo-super.ogg","primo_super_hit":"primo/primo-super-hit.ogg","primo_lead":"primo/primo-lead.ogg","primo_meteor_explosion":"primo/primo-meteor-explosion.mp3",
		"spike_normal":"spike/spike-atk-01.ogg","spike_explosion":"spike/spike-ulti-explo-01.ogg",
		"tick_normal":"tick/tick-atk-01.ogg","tick_explosion":"tick/tick-atk-split-02.ogg","tick_super_throw":"tick/tick-ulti-01.ogg","tick_lead":"tick/tick-lead.ogg",
		"gus_attack":"gus/gus-attack-01.ogg","gus_hit":"gus/gus-attack-hit-01.ogg","gus_shield":"gus/gus-shield-01.ogg","gus_lead":"gus/gus-lead-vo-03.ogg",
		"mortis_attack":"mortis/mortis-atk.ogg","mortis_super":"mortis/mortis-ulti.ogg","mortis_lead":"mortis/mortis-lead.ogg"}
	for cue in files:
		var player = AudioStreamPlayer.new()
		player.stream = load("res://assets/"+files[cue])
		add_child(player)
		sounds[cue] = player
	for cue in victory.registry.sounds:
		var player = AudioStreamPlayer.new()
		player.stream = load("res://assets/musketeer/audio/"+victory.registry.sounds[cue])
		add_child(player)
		sounds[cue] = player

func play_cue(cue: String) -> void:
	if muted or not sounds.has(cue):
		return
	var volume = 0.9 if cue.begins_with("edgar_punch") or cue == "primo_punch" else 0.65
	if cue.ends_with("_lead"):
		volume = 0.8
	if cue == "primo_meteor_explosion":
		volume = 1.0
	if wide():
		volume = (0.8 if cue == "primo_meteor_explosion" or cue.ends_with("_lead") else 0.55)*0.5
	sounds[cue].volume_db = linear_to_db(volume)
	sounds[cue].play()

func finish_round() -> void:
	result_handled = true
	if session.mode == "training":
		battle_done = true
		music.stop()
		return
	if not wide() and not session.record(battle.winner):
		next_round = 1.2
		return
	battle_done = true
	music.stop()
	var p1_victory = not wide() or battle.fighters[0].placement <= 5
	music.stream = load("res://assets/victory-music.mp3" if p1_victory else "res://assets/showdown-failure.wav")
	music.volume_db = linear_to_db(0.45 if p1_victory else 0.7)
	if not muted:
		music.play()
	var winning = battle.fighters.filter(func(f): return f.uid == battle.winner)
	var custom = false
	if not winning.is_empty():
		var performance = victory.start(winning[0])
		custom = performance.kind == "emote"
		if custom:
			play_cue(performance.get("sound",""))
	if wide():
		var p1 = battle.fighters[0]
		if p1.placement == 1 and p1.id in ["gus","mortis"]:
			play_cue(p1.id+"_lead")
	elif not custom:
		for f in battle.fighters:
			if f.uid == battle.winner:
				play_cue(f.id+"_lead")
	print("ROUND_END winner=",battle.winner," ms=",battle.elapsed," score=",session.left_wins,":",session.right_wins)

func _physics_process(dt: float) -> void:
	if battle == null or page != "battle" or paused:
		return
	if next_round >= 0:
		next_round -= dt
		if next_round <= 0:
			start_round()
		return
	battle.update(minf(dt*1000,50))
	var events = battle.consume_events()
	view.consume(events,dt)
	for event in events:
		if event.kind == "cue":
			play_cue(event.name)
	if battle.finished and not result_handled:
		finish_round()
	if battle_done:
		victory_time += dt
		victory.update(dt)
		if victory_time >= 6:
			music.stop()

func _exit_tree() -> void:
	stop_audio()
	if music != null:
		music.stream = null
	for player in sounds.values():
		player.stream = null
	sounds.clear()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		set_physics_process(false)
		_exit_tree()
		await get_tree().process_frame
		await get_tree().process_frame
		get_tree().quit()
