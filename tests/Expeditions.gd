extends Node
var game: Variant
var failed := false

func check(ok: bool,message: String) -> void:
	if not ok:
		push_error(message)
		failed = true

func drain() -> void:
	while game.mode=="dialogue":
		game.advance()

func wait_for_navigation(phase: String) -> bool:
	var district: Node3D = game.district
	var nav_map: RID = district.get_world_3d().navigation_map
	var spawn: Vector3 = game.district.spawn()
	var regions: Array[Node] = district.find_children("*","NavigationRegion3D",false,false)
	if regions.is_empty():
		check(false,"Missing navigation region in %s on %s"%[district.name,phase])
		return false
	# The previous map can still answer queries, even at the same spawn after a reload.
	var region: NavigationRegion3D = regions[0] as NavigationRegion3D
	for frame: int in 480:
		await get_tree().physics_frame
		if NavigationServer3D.map_get_iteration_id(nav_map)==0:
			continue
		if NavigationServer3D.map_get_closest_point_owner(nav_map,spawn)!=region.get_rid():
			continue
		if NavigationServer3D.map_get_closest_point(nav_map,spawn).distance_to(spawn)<.45:
			return true
	check(false,"Navigation sync timed out in %s on %s at %s"%[district.name,phase,spawn])
	return false

func prepare_ironwall() -> void:
	# Acts --border plays both inquiries. Check the map at each handoff here.
	for id: int in [202,203]:
		check(game.inquiry.current()==id,"Expected Ironwall inquiry "+str(id))
		game.enter(7)
		check(not game.district.points.has("expedition"),"Early Ironwall gate during "+str(id))
		GameState.flags["ChoirTransit" if id==202 else "ReliefTrain"] = true
	check(game.inquiry.current()==-1,"Ironwall inquiries still pending")

func _ready() -> void:
	game = preload("res://scenes/Main.tscn").instantiate()
	add_child(game)
	SaveManager.prefix = "user://expedition_review_"
	var traversed := 0
	for i: int in game.Expeditions.MAPS:
		print("Checking ",i)
		SaveManager.progress = i
		var data: Dictionary = game.Expeditions.MAPS[i]
		for id: int in [data.boss]+data.adds+data.pool:
			check(GameState.enemies.has(id),"Missing foe "+str(id))
			for drop: Dictionary in GameState.enemies[id].drops:
				check(GameState.items.has(int(drop.item_id)),"Missing drop")
		check(GameState.items.has(data.loot),"Missing loot")
		if i==78:
			prepare_ironwall()
		game.enter(7)
		if not game.district.points.has("expedition"):
			check(false,"No world gate %d (inquiry %d)"%[i,game.inquiry.current()])
			continue
		game.target = "expedition"
		game.interact()
		if not game.district.has_method("move_lock") or game.district.scene_file_path!="res://scenes/dungeons/"+data.file+".tscn":
			check(false,"Expected dungeon "+data.file)
			continue
		game.threat = 9999
		if not await wait_for_navigation("entry"):
			continue
		var r: Variant = game.district
		check(r.points.has("entry") and r.points.has("lantern"),"Rest points")
		for point: String in r.points:
			var way := NavigationServer3D.map_get_path(game.get_world_3d().navigation_map,r.spawn(),r.points[point],true)
			check(not way.is_empty() and way[-1].distance_to(r.points[point])<.45,"Cannot reach "+point+" in "+str(i))
		for n: int in 2:
			r.interact_room(game,"note0")
			drain()
		check(GameState.flags.Evidence[r.record.title+" • 1 clue"].begins_with(data.voice),"Second hint")
		var reached_boss := false
		for n: int in 7:
			var key: String = r.guide()
			var path := NavigationServer3D.map_get_path(game.get_world_3d().navigation_map,game.team[0].position,r.points[key],true)
			check(not path.is_empty() and path[-1].distance_to(r.points[key])<.4,"Path to "+key)
			game.navigate(key)
			for frame: int in 900:
				await get_tree().physics_frame
				if game.target==key:
					break
			if game.target!=key:
				push_error("Stuck at %s %s -> %s"%[key,game.team[0].position,r.points[key]])
				failed = true
				break
			if n==0 and DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("res://.godot/"+data.file+".png")
			if n==6:
				reached_boss = true
				break
			game.interact()
			if n%2==1:
				check(game.mode=="puzzle","Interactive dial")
				var correct: int = r.Locks.DIALS[i][3][n/2]
				r.Locks.turn(r,game,n/2,(correct+1)%3)
				drain()
				check(r.step()==n,"Wrong input must leave gate closed")
				r.interact_room(game,key)
				var controls: VBoxContainer = game.modal.get_child(0).get_child(0)
				check(r.record.voice in controls.get_child(0).text,"Hint on retry")
				controls.get_child(correct+1).pressed.emit()
			drain()
			check(r.step()==n+1,"State "+key)
			if n==3:
				check(SaveManager.save_slot(1,game) and SaveManager.load_slot(1,game),"Save cycle")
				r = game.district
				game.threat = 9999
				if not await wait_for_navigation("reload"):
					break
				check(r.step()==4 and r.gates[1].collision_layer==0,"Bridge restored")
		if reached_boss and r.step()==6:
			if i==58:
				game.place(r.points.lift)
				r.interact_room(game,"lift")
				await get_tree().create_timer(1.82).timeout
				check(game.mode=="" and game.team[0].position.distance_to(r.points.lantern)<1.5,"Sanctum lift")
			for stop: String in ["entry","lantern"]:
				r.interact_room(game,stop)
				check(game.mode!="" and game.modal.get_child_count()>0,"Lantern "+stop)
				game.close()
			r.interact_room(game,"loot")
			drain()
			check(GameState.flags.has(r.flag+"_loot"),"Chest")
			traversed += 1
			print("Traversed ",data.title)
	check(traversed==game.Expeditions.MAPS.size(),"Incomplete expedition coverage: "+str(traversed))
	DirAccess.remove_absolute(SaveManager.path(1))
	AudioManager.stop_all()
	get_tree().quit(1 if failed else 0)
