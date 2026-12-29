extends Node
var game: Variant
func frame(title: String) -> void:
	await get_tree().process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://.godot/"+title+".png")

func _ready() -> void:
	game = preload("res://scenes/Main.tscn").instantiate()
	add_child(game)
	game.set_physics_process(false)
	game.trail.set_physics_process(false)
	SaveManager.progress = 7
	game.enter(7)
	var center := Vector3(38,0.02,-16)
	game.place(center)
	for i: int in 41:
		game.camera.position = game.camera_offset()+center+Vector3((i-20)*0.32,0,(i-20)*0.13)
		if i%20==0:
			await frame("Cutwater"+str(i))
		await get_tree().process_frame
	game.camp.open()
	await get_tree().process_frame
	await frame("Resume")
	game.close()
	SaveManager.progress = 9
	game.enter(3)
	var p: Vector3 = game.district.points.edge+Vector3.BACK*1.6
	game.place(p+Vector3.FORWARD*1.55)
	game.camera.position = game.camera_offset()*1.20+p+Vector3.FORWARD*9.3
	await get_tree().create_timer(0.22).timeout
	await frame("Edge")
	var district: Variant = game.district
	var map: RID = game.get_world_3d().navigation_map
	for x: float in [3.12,4.24]:
		var prop: Vector3 = district.points.edge+Vector3(x,0,-2.64)
		var snap := NavigationServer3D.map_get_closest_point(map,prop)
		if district.street_open(prop) or prop.distance_to(snap)<0.77:
			push_error("No obstacle at "+str(prop))
			get_tree().quit(1)
			return
		game.place(prop+Vector3(1.9,0,1.55))
		if game.team[1].position.distance_to(prop)<0.77:
			push_error("Follower inside prop")
			get_tree().quit(1)
			return
	print("PASS barrel and crate clearance")
	SaveManager.progress = 144
	game.enter(51)
	game.place(game.district.points.stairs)
	for i: int in 6:
		await get_tree().physics_frame
	game.navigate("stone")
	for i: int in 920:
		await get_tree().physics_frame
		if game.team[0].position.distance_to(game.district.points.stone)<1.0:
			break
	if game.team[0].position.distance_to(game.district.points.stone)>1.0:
		push_error(str(game.team[0].position)+str(game.team[0].path))
		get_tree().quit(1)
		return
	var count := 0
	var failures := 0
	for id: int in game.district.STOPS:
		SaveManager.progress = 96 if id==23 else 144
		var previous := NavigationServer3D.map_get_iteration_id(map)
		game.enter(id)
		# The continental mesh can take longer than six physics ticks to sync.
		for tick: int in 600:
			await get_tree().physics_frame
			var spawn: Vector3 = game.team[0].position
			if NavigationServer3D.map_get_iteration_id(map)!=previous and NavigationServer3D.map_get_closest_point(map,spawn).distance_to(spawn)<2.0:
				break
		var r: Variant = game.district
		for key: String in r.points:
			if not preload("res://scripts/Architecture.gd").linked(r,key):
				continue
			var goal: Vector3 = r.points[key]
			var path := NavigationServer3D.map_get_path(map,game.team[0].position,goal,true)
			if path.is_empty() or path[-1].distance_to(goal)>0.25:
				push_error("Unreachable entrance %d %s %s %s from %s" % [id,key,goal,path[-1] if not path.is_empty() else Vector3.INF,game.team[0].position])
				failures += 1
			count += 1
	if failures>0:
		get_tree().quit(1)
		return
	print("PASS ",count," entrance routes")
	AudioManager.stop_all()
	await get_tree().create_timer(0.3).timeout
	print("PASS map review")
	get_tree().quit()
