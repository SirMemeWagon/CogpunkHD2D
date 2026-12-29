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

func _ready() -> void:
	get_window().size = Vector2i(1280,720)
	SaveManager.prefix = "user://acts_qa_"
	g = preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	PartyManager.recruit("Smog-Gate Road")
	PartyManager.recruit("Spirehaven")
	PartyManager.recruit("Cinderreach")
	for id: int in PartyManager.active:
		PartyManager.heroes[id].rank = 16
	PartyManager.rest()
	var render := DisplayServer.get_name()!="headless"
	for id: int in g.inquiry.CASES:
		if "--border" in OS.get_cmdline_user_args() and id not in [202,203]:
			continue
		if render and id not in [9,14,202,203,113]:
			continue
		SaveManager.progress = {200:16,201:19,202:78,203:78,204:86,205:146}.get(id,id)
		for flag: String in ["AlekDraw","CageBill","DustSample","ChoirTransit","ReliefTrain","Evacuation"]:
			GameState.flags.erase(flag)
		if id in [16,17]:
			GameState.flags.AlekDraw = true
		if id==86:
			GameState.flags.DustSample = true
		if id==203:
			GameState.flags.ChoirTransit = true
		print("CASE ",id)
		var a: Array = g.inquiry.anchor(id)
		g.enter(a[0],a[1])
		await get_tree().create_timer(.32).timeout
		if render:
			approach(a[1])
			await get_tree().create_timer(.35).timeout
			await shot({9:"RoyalAcademy",14:"EdgeHearth",202:"ChoirGate",203:"ReliefYard",113:"GraftingHall"}[id])
			if id==9:
				g.interact()
				finish()
				await get_tree().create_timer(.18).timeout
				await shot("ElinciaChoices")
				g.inquiry.accept(id,0)
				approach("field_evidence")
				await get_tree().create_timer(.26).timeout
				await shot("KingdomArchive")
				g.interact()
				finish()
				await get_tree().create_timer(.18).timeout
				await shot("MirrorJournal")
				g.close()
			continue
		if id in [9,14,202,203]:
			await routes(a[1])
		check(g.inquiry.current()==id,"case available")
		var before: int = SaveManager.progress
		var evidence_spots: Array[Vector3] = []
		for choice: int in 2:
			GameState.flags.erase("Inquiry"+str(id))
			approach(a[1])
			g.interact()
			finish()
			check(g.mode=="camp" and SaveManager.progress==before,"choice before payoff")
			g.inquiry.accept(id,choice)
			if id==9:
				check(SaveManager.save_slot(1,g) and SaveManager.load_slot(1,g),"resume lead")
				await get_tree().create_timer(.32).timeout
			var p: Vector3 = g.district.points.field_evidence
			evidence_spots.append(p)
			var path := NavigationServer3D.map_get_path(g.get_world_3d().navigation_map,g.district.points[a[1]],p,true)
			check(not path.is_empty() and path[-1].distance_to(p)<.55 and p.distance_to(g.district.points[a[1]])>3,"evidence path "+str(id)+" "+str(choice)+" "+str(p))
			g.place(p)
			g.update_target()
			check(g.target=="field_evidence","field interaction")
			g.interact()
			finish()
			g.inquiry.infer(id,1)
			finish()
			check(g.inquiry.state(id).phase==2 and before==SaveManager.progress,"unsupported inference blocked")
			g.inquiry.infer(id,0)
			for next: int in 2:
				if g.inquiry.state(id).phase<4:
					break
				approach(g.waypoint())
				g.interact()
				finish()
			check(g.inquiry.state(id).phase==3 and before==SaveManager.progress,"return required")
		var separation := evidence_spots[0].distance_to(evidence_spots[1])
		check(separation>=g.inquiry.EVIDENCE_CLEARANCE,"evidence separation %d %.2f m" % [id,separation])
		if id in [9,14,202,203]:
			approach(a[1])
			g.interact()
			finish()
			if id==202:
				await get_tree().create_timer(2.6).timeout
				check(g.battle.running,"trial battle")
				for foe: Variant in g.pack:
					foe.atb.stats.hp = 0
				g.battle.sweep()
				await g.battle.finished
				finish()
				check(GameState.flags.has("ChoirTransit"),"border released")
			if id in [202,203]:
				check(g.stage==7,"warfront crossing")
				await get_tree().create_timer(.45).timeout
				for tick: int in 480:
					await get_tree().physics_frame
					if NavigationServer3D.map_get_closest_point(g.get_world_3d().navigation_map,g.team[0].position).distance_to(g.team[0].position)<2.:
						break
				var dest: int = 28 if id==202 else 21
				var p: Vector3 = g.district.points[g.Land.key_for(dest)]
				var path: PackedVector3Array = g.Land.Geo.route(g.get_world_3d().navigation_map,g.team[0].position,p)
				print("travel ",g.team[0].position," to ",p," end ",path[-1] if path.size() else Vector3.INF," ground ",g.district.clear_position(p)," pin ",g.Land.Geo.pixel(g.district.clear_position(p)))
				check(not path.is_empty() and path[-1].distance_to(p)<2.8,"overworld path "+str(dest)+" "+str(p))
			else:
				check(SaveManager.progress==id+1,"payoff")
	if not render and "--border" not in OS.get_cmdline_user_args():
		for stage: int in [0,2]:
			var client := "mill" if stage==0 else "porter"
			var item := "dock" if stage==0 else "chest"
			var job := "Fetch the miller's belt from Ferry Landing." if stage==0 else "Recover the porter's satchel at the abandoned cart."
			g.enter(stage)
			approach(item)
			g.interact()
			finish()
			approach(client)
			g.interact()
			finish()
			check(not GameState.flags.has(client),"early loot does not auto-complete")
			g.inquiry.take_job(job,item,1)
			finish()
			g.inquiry.identify(item,item)
			finish()
			g.interact()
			finish()
			check(GameState.flags.has(client),"parcel returned")
		# Check the foundry during the last playable visit, before the engine collapses.
		SaveManager.progress = 113
		g.enter(7,"city")
		for tick: int in 600:
			await get_tree().physics_frame
			if NavigationServer3D.map_get_closest_point(g.get_world_3d().navigation_map,g.team[0].position).distance_to(g.team[0].position)<2.:
				break
		for hub: int in [8,67,53,28]:
			var port: Vector3 = g.district.points[g.Land.key_for(hub)]
			var path: PackedVector3Array = g.Land.Geo.route(g.get_world_3d().navigation_map,g.team[0].position,port)
			check(not path.is_empty() and path[-1].distance_to(port)<2.8,"pin "+str(hub))
	AudioManager.stop_all()
	g.queue_free()
	await get_tree().process_frame
	print("Acts complete ",not failed)
	get_tree().quit(1 if failed else 0)
