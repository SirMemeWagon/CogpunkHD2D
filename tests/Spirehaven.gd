extends Node
var g: Variant
var failed := false

func check(ok: bool,msg: String) -> void:
	if not ok:
		failed = true
		push_error(msg)
	else:
		print("PASS ",msg)

func shot(file: String) -> void:
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		check(img.get_size()==Vector2i(1280,720),"capture "+file)
		img.save_png("res://.godot/"+file+".png")

func approach(key: String) -> void:
	var p: Vector3 = g.district.points[key]
	g.place(p+Vector3.BACK*1.2)
	g.camera.position = g.field_camera(g.team[0].position)
	g.update_target()
	check(g.target==key,"approach "+key)

func finish() -> void:
	for j: int in 36:
		if g.mode!="dialogue":
			break
		g.advance()

func routes(start: String) -> void:
	await get_tree().create_timer(.48).timeout
	var map: RID = g.get_world_3d().navigation_map
	for key: String in g.district.points:
		var path := NavigationServer3D.map_get_path(map,g.district.points[start],g.district.points[key],true)
		check(path.size()>0 and path[-1].distance_to(g.district.points[key])<.25,"path "+key)

func investigate(key: String) -> void:
	var id: int = g.inquiry.current()
	if id<0 or g.mode!="camp":
		return
	# Occupy the park grid slot that can steal the default approach.
	if id==22:
		g.district.locals["ParkProbe"] = {"point":Vector3(24.9,0,-2.35),"caption":"Citizen"}
	g.inquiry.accept(id,0)
	approach("field_evidence")
	if id==22:
		var evidence: Vector3 = g.district.points.field_evidence
		for resident: Dictionary in g.district.locals.values():
			check(evidence.distance_to(resident.point)>=3.6,"park evidence clears resident")
		g.district.locals.erase("ParkProbe")
	g.interact()
	finish()
	g.inquiry.infer(id,0)
	approach(key)
	g.interact()
	if key in ["alek","overlook"]:
		var art := g.modal.get_child(0) as TextureRect
		check(art!=null and art.texture.resource_path.ends_with("event2.png"),"Alek illustration at "+key)
	finish()

func follow(keys: Array) -> void:
	for key: String in keys:
		check(g.waypoint()==key,"guide "+key+" got "+g.waypoint())
		approach(key)
		g.interact()
		finish()
		investigate(key)
		await get_tree().create_timer(.25).timeout

func _ready() -> void:
	get_window().size = Vector2i(1280,720)
	SaveManager.prefix = "user://crucible_qa_"
	g = preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	PartyManager.recruit("Smog-Gate Road")
	GameState.chapter = 2
	PartyManager.recruit("Spirehaven")
	for id: int in PartyManager.active:
		PartyManager.heroes[id].rank = 7
	PartyManager.rest()
	SaveManager.progress = 15
	g.enter(10,"hall")
	approach("hall")
	g.interact()
	finish()
	investigate("hall")
	check(g.stage==11 and SaveManager.progress==16,"registration")
	await routes("foyer")
	approach("alek")
	await shot("Competitors")
	g.interact()
	finish()
	investigate("alek")
	check(GameState.flags.has("AlekDraw"),"Alek introduction")
	await follow(["foyer","study_gate","library","sky","view","ribbon","park_exit","hall"])
	check(g.stage==11 and SaveManager.progress==18,"hunt completed")
	await routes("foyer")
	approach("final")
	g.camera.position = g.district.PIT+g.camera.basis.z*86.
	g.Optics.focus(g.camera,g.district.PIT)
	g.camera.attributes.dof_blur_amount = .012
	await shot("GrandPit")
	for j: int in 3:
		approach("final")
		g.interact()
		finish()
		await get_tree().create_timer(2.75).timeout
		check(g.battle.running and not g.battle.busy,"live round "+str(j+1))
		check(g.pack.map(func(u: Variant) -> int: return u.atb.stats.id)==g.district.ROUNDS[j],"full roster")
		await shot("Crucible"+str(j+1))
		if DisplayServer.get_name()=="headless":
			while g.battle.running:
				await get_tree().physics_frame
				if not g.battle.running or g.battle.busy:
					continue
				var used := false
				for tech: int in [105,102,101,20,35,30,10]:
					var skill: Dictionary = GameState.skills[tech]
					if g.battle.resolver.eligible(skill,g.battle.roster):
						g.battle.execute(skill,g.battle.foes.back())
						used = true
						break
				if not used:
					for k: int in 4:
						var meter: Variant = g.team[k].atb
						if meter.stats.hp>0 and meter.gauge>=100 and not meter.restricted:
							g.hud.choose(k)
							g.hud.menu.get_child(1).pressed.emit()
							g.hud.menu.get_child(1).pressed.emit()
							break
		else:
			for foe: Variant in g.pack:
				foe.atb.stats.hp = 0
			g.battle.sweep()
			await g.battle.finished
		finish()
		check(GameState.flags.get("PitWins",0)==j+1,"round cleared")
		if j<2:
			approach("medic")
			g.interact()
			finish()
			check(not g.district.points.has("banquet"),"no premature banquet")
			check(SaveManager.save_slot(1,g) and SaveManager.load_slot(1,g),"save between rounds")
			await get_tree().create_timer(.55).timeout
	check(g.waypoint()=="foyer","private invitation precedes supper")
	approach("banquet")
	g.interact()
	finish()
	check(SaveManager.progress==19 and GameState.inventory.get(512,0)==1 and GameState.inventory.has(13),"team prizes")
	await follow(["foyer","view"])
	await routes("park_exit")
	approach("note_west")
	g.interact()
	finish()
	approach("park_chest")
	g.interact()
	finish()
	var qty: int = GameState.inventory.get(41,0)
	g.interact()
	finish()
	check(qty>0 and qty==GameState.inventory.get(41,0),"one-time cache")
	check(SaveManager.save_slot(1,g) and SaveManager.load_slot(1,g),"park save")
	check(g.Story.ALL_TITLES[SaveManager.read_slot(1).stage]=="Skysedge Park","title menu recognizes park")
	await get_tree().create_timer(.5).timeout
	g.place(Vector3(0,0,6))
	g.update_target()
	g.camera.position = g.camera.basis.z*68.
	g.Optics.focus(g.camera,Vector3.ZERO)
	g.camera.attributes.dof_blur_amount = .02
	await shot("SkyGarden")
	approach("overlook")
	await get_tree().create_timer(.35).timeout
	await shot("SkyOverlook")
	g.interact()
	await shot("AlekMeeting")
	finish()
	investigate("overlook")
	check(GameState.flags.has("CageBill"),"rendezvous")
	await follow(["park_exit","hall","banquet","table","edge","edge","quay","academy","study","sky","view","gardeners","park_exit","rail"])
	check(SaveManager.progress==24 and GameState.inventory.has(54),"banquet and rail")
	SaveManager.progress = 85
	g.enter(5,"lookout")
	approach("lookout")
	g.interact()
	finish()
	investigate("lookout")
	check(g.stage==66 and SaveManager.progress==86 and g.waypoint()=="gardeners","later lookout return")
	AudioManager.stop_all()
	g.queue_free()
	await get_tree().process_frame
	print("Spirehaven complete ",not failed)
	get_tree().quit(1 if failed else 0)
