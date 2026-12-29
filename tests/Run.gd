extends Node

var game: Variant
var failed: bool = false
func check(condition: bool, label: String) -> void:
	if not condition:
		failed = true
		push_error(label)
	else:
		print("PASS ",label)

func shot(label: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://.godot/"+label+".png")

func _ready() -> void:
	game = preload("res://scenes/Main.tscn").instantiate()
	add_child(game)
	await get_tree().create_timer(0.8).timeout
	await shot("town")
	check(PartyManager.active == [5,3,1,6],"initial party")
	for actor: Dictionary in PartyManager.actors.values():
		var data_ok: bool = ResourceLoader.exists(actor.sprites.sheet_path) and ResourceLoader.exists(actor.sprites.portrait_path)
		for key: Variant in actor.starting_equips.values():
			if key != null:
				data_ok = data_ok and GameState.items.has(int(key))
		for lesson: Dictionary in PartyManager.classes[int(actor.class_id)].learnings:
			data_ok = data_ok and GameState.skills.has(int(lesson.skill_id))
		check(data_ok,actor.name+" references")
	for sound: String in ["town","battle","steam","hit","combo"]:
		var sample: AudioStreamWAV = load("res://assets/audio/"+sound+".wav")
		check(sample.get_length()>0.4,sound+" audio")
	check(not PartyManager.recruit("Cinderreach"),"early Willow blocked")
	var hero: Variant = game.team[0]
	var start: Vector3 = game.team[1].position
	var touch: InputEventScreenTouch = InputEventScreenTouch.new()
	touch.position = game.camera.unproject_position(Vector3(0,0,-1))
	touch.pressed = true
	get_viewport().push_input(touch,true)
	await get_tree().create_timer(1.35).timeout
	check(hero.position.distance_to(Vector3(0,0,-1))<0.35,"tap destination")
	check(start.distance_to(game.team[1].position)>1.5,"breadcrumb movement")
	check(game.team[1].position.distance_to(game.team[2].position)>1.0,"follower spacing")
	game.trail.set_formation_mode("grid")
	await get_tree().create_timer(0.65).timeout
	check(game.team[1].position.distance_to(hero.position+Vector3.RIGHT*1.3)<0.25,"grid")
	game.interact()
	game.advance()
	check(game.stage==1 and not PartyManager.bench.has(7),"tavern NPC")
	await get_tree().create_timer(0.3).timeout
	await shot("tavern")
	game.interact()
	game.advance()
	var view: Transform3D = game.camera.transform
	var map: Node3D = game.district
	hero.destination = Vector3(5,0,0)
	await get_tree().create_timer(2.65).timeout
	var b: Variant = game.battle
	var ui: Variant = game.hud
	check(b.running and game.district == map and game.camera.transform != view,"patrol and camera")
	if not b.running:
		get_tree().quit(1)
		return
	if b.tutorial:
		b.tutorial.resume(b,true)
	ui.show_options()
	ui.confirm_quit()
	await get_tree().process_frame
	check(ui.state=="quit" and GameState.choosing and ui.menu.get_child_count()==4,"battle quit confirmation without save option")
	ui.close_menu()
	check(b.running and not GameState.choosing,"cancel battle quit")
	for member: Variant in game.team:
		member.atb.gauge = 0
	game.team[1].atb.gauge = 100
	await get_tree().create_timer(0.35).timeout
	check(ui.state=="actions" and ui.selected==3 and not GameState.choosing,"automatic action panel")
	check(ui.menu.get_global_rect().end.x<500 and ui.buttons[0].global_position.x>900 and ui.buttons[0].size.y<=68,"compact opposite corners")
	await shot("actions")
	ui.list_skills("solo")
	game.team[0].atb.gauge = 100
	await get_tree().process_frame
	await get_tree().process_frame
	check(ui.selected==3 and ui.state=="solo","ready ally leaves choice intact")
	var press := InputEventMouseButton.new()
	press.position = ui.buttons[0].get_global_rect().get_center()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	get_viewport().push_input(press,true)
	var release: InputEventMouseButton = press.duplicate()
	release.pressed = false
	get_viewport().push_input(release,true)
	await get_tree().process_frame
	check(ui.selected==5 and ui.state=="actions" and not GameState.choosing,"switch by ready portrait")
	ui.back()
	await get_tree().process_frame
	await get_tree().process_frame
	check(ui.selected==3 and game.team[0].atb.gauge==100,"cancel preserves ready gauge")
	for unit: Variant in game.team:
		unit.atb.gauge = 100
	ui.choose(0)
	# The HUD toggle saves combat.cfg. Exercise both modes in the same open
	# menu without depending on or overwriting the player's preference.
	var saved_wait: bool = GameState.wait_mode
	GameState.wait_mode = true
	ui.list_skills("combo")
	var enemy_meter: Variant = game.enemy.atb
	enemy_meter.gauge = 25.0
	var before: float = enemy_meter.gauge
	await get_tree().create_timer(0.24).timeout
	check(ui.state=="combo" and GameState.choosing and not b.busy,"Wait combo menu open during combat")
	check(enemy_meter.gauge == before,"Wait freezes enemy")
	GameState.wait_mode = false
	before = enemy_meter.gauge
	await get_tree().create_timer(0.24).timeout
	check(ui.state=="combo" and GameState.choosing and not b.busy,"Active combo menu open during combat")
	check(enemy_meter.gauge > before,"Active continues")
	GameState.wait_mode = saved_wait
	ui.target(GameState.skills[102])
	await shot("battle")
	for size: Vector2i in [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2400,1080),Vector2i(1280,960)]:
		get_window().size = size
		await get_tree().process_frame
		await get_tree().process_frame
		var safe: Rect2 = get_viewport().get_visible_rect()
		var valid: bool = safe.size.x >= 1279 and safe.size.y >= 719
		for btn: Node in ui.find_children("*","Button",true,false):
			if btn.is_visible_in_tree():
				valid = valid and btn.size.x>=48 and btn.size.y>=48 and safe.grow(1).encloses(btn.get_global_rect())
		check(valid,"touch bounds "+str(size)+" logical "+str(safe.size))
	get_window().size = Vector2i(1280,720)
	var skill: Dictionary = GameState.skills[102]
	var mp: int = hero.atb.stats.mp
	var costly: Dictionary = skill.duplicate(true)
	costly.tp_cost = 1
	check(not b.resolver.commit(costly,b.roster),"atomic TP rejection")
	game.team[3].atb.restricted = true
	check(not b.resolver.commit(skill,b.roster),"restricted participant")
	game.team[3].atb.restricted = false
	game.team[3].atb.gauge = 99
	check(not b.resolver.commit(skill,b.roster) and hero.atb.stats.mp == mp,"atomic ATB rejection")
	game.team[3].atb.gauge = 100
	game.team[3].atb.stats.mp = 0
	check(not b.resolver.commit(skill,b.roster) and hero.atb.stats.mp == mp,"atomic MP rejection")
	game.team[3].atb.stats.mp = 55
	b.execute(skill)
	check(hero.atb.gauge == 0 and hero.atb.stats.mp == mp-15 and game.team[3].atb.gauge == 0,"dual commit")
	await get_tree().create_timer(2.35).timeout
	if b.running and not b.busy:
		ui.choose(1)
		ui.menu.get_child(1).pressed.emit()
		ui.menu.get_child(1).pressed.emit()
		await get_tree().create_timer(2.35).timeout
	check(not b.running and game.mode == "dialogue","win and return")
	# The scripted reader skips Willow's entire speech in a single tick.
	# Wait for a connected route on the replacement taproom mesh first.
	var rescue_map: RID = hero.get_world_3d().navigation_map
	for frame: int in 60:
		await get_tree().physics_frame
		if NavigationServer3D.map_get_iteration_id(rescue_map) > 0:
			var route := NavigationServer3D.map_get_path(rescue_map,hero.position,game.district.points.cook,true)
			if not route.is_empty() and route[-1].distance_to(game.district.points.cook) < 1.5:
				break
	while game.mode == "dialogue":
		game.advance()
	check(game.stage==1 and game.district.cleared and game.district.count()==0,"taproom cleared, rescues pending")
	game.threat = 1000
	for key: String in ["cook","porter_trapped","fiddler","front"]:
		game.navigate(key)
		for tick: int in 1050:
			await get_tree().physics_frame
			if game.target==key:
				break
		check(game.target==key,"walk to "+key)
		if game.target!=key:
			print(hero.position," ",hero.path," mode ",game.mode," target ",game.target," dest ",hero.destination," locked ",hero.locked," HP ",hero.atb.stats.hp," battle ",game.battle.running)
			get_tree().quit(1)
			return
		game.interact()
		while game.mode=="dialogue":
			game.advance()
	check(GameState.flags.get("Lark_Evacuated",false),"all rescued")
	check(game.stage == 0 and SaveManager.progress==2,"town reopened")
	game.enter(2)
	game.enemy = game.Rig.instantiate()
	game.district.add_child(game.enemy)
	game.enemy.atb.stats = GameState.enemies[2].duplicate(true)
	combos()
	AudioManager.stop_all()
	await get_tree().create_timer(0.25).timeout
	game.queue_free()
	await get_tree().process_frame
	get_tree().quit(1 if failed else 0)

func combos() -> void:
	PartyManager.rest()
	PartyManager.level = 10
	for id: int in range(101,118):
		var skill: Dictionary = GameState.skills[id]
		var roster: Dictionary = {}
		PartyManager.active.assign(skill.actor_ids)
		for spare: int in range(1,8):
			if not PartyManager.active.has(spare) and PartyManager.active.size()<4:
				PartyManager.active.append(spare)
		for i: int in 4:
			var actor: int = PartyManager.active[i]
			var unit: Variant = game.team[i]
			unit.atb.stats = PartyManager.stats(actor)
			unit.atb.gauge = 100
			roster[actor] = unit
		var resolver: Variant = game.battle.resolver
		var success: bool = resolver.commit(skill,roster)
		for actor: int in skill.actor_ids:
			var meter: Variant = roster[actor].atb
			success = success and meter.gauge == 0 and meter.stats.mp == meter.stats.max_mp - skill.mp_cost
		var value: int = resolver.resolve(skill,roster,game.enemy)
		check(success and value>0,skill.name)
