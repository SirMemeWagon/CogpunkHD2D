extends Node

func _ready() -> void:
	SaveManager.prefix = "user://chalice_qa_"
	await _check_route(0,"giant carving","giant","GiantCarving","WhiteoutGiant")
	await _check_route(1,"chalice relief","chalice","ChaliceRelief","WhiteoutChalice")
	get_tree().quit()

func _visit(game: Variant,arrival: String) -> void:
	var map: RID = game.get_world_3d().navigation_map
	var previous := NavigationServer3D.map_get_iteration_id(map)
	game.enter(43,arrival)
	for frame: int in 30:
		await get_tree().physics_frame
		if NavigationServer3D.map_get_iteration_id(map)!=previous and NavigationServer3D.map_get_closest_point(map,game.team[0].position).distance_to(game.team[0].position)<.3:
			break
	assert(NavigationServer3D.map_get_iteration_id(map)!=previous)
	var room: Variant = game.district
	assert(room.floor_art==room.Paint.zone("glacier_ice"))
	assert(room.Paint.kind(room,room.lane)=="wash")
	assert(room.screens["terrain_"+str(room.ground)].get_shader_parameter("snow"))
	for key: String in ["pass","lintel","shelter","field_evidence"]:
		if key=="field_evidence" and not room.points.has(key):
			continue
		var goal: Vector3 = room.points[key]
		var path := NavigationServer3D.map_get_path(map,game.team[0].position,goal,true)
		assert(not path.is_empty() and path[-1].distance_to(goal)<.25,arrival+" to "+key)
		if key in ["pass","lintel"]:
			assert(not room.street_open(goal+Vector3.FORWARD*2))

func _field_view(game: Variant,hero: Vector3,capture: String) -> void:
	game.place(hero)
	game.camera.position = game.field_camera(hero)
	game.Optics.focus(game.camera,hero)
	for frame: int in 12:
		await get_tree().process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var shot := get_viewport().get_texture().get_image()
		assert(shot.get_size()==Vector2i(1280,720))
		assert(shot.save_png("res://.godot/"+capture+".png")==OK)

func _check_route(route: int,title: String,icon: String,prop: String,capture: String) -> void:
	var game: Variant = preload("res://scenes/Main.tscn").instantiate()
	add_child(game)
	if route==0:
		SaveManager.progress = 119
		await _visit(game,"drift")
		await _field_view(game,game.district.points.pass+Vector3.BACK*1.2,"WhiteoutSteps")
	SaveManager.progress = 120
	GameState.flags["Inquiry120"] = {"route":route,"phase":1}
	assert(game.inquiry.anchor(120)[0]==43)
	await _visit(game,"drift")
	var original: Vector3 = game.district.points.field_evidence
	if route==0:
		await _field_view(game,game.district.points.lintel+Vector3.BACK*1.2,"WhiteoutGate")
	game.enter(44,"vestibule")
	await get_tree().physics_frame
	await _visit(game,"pass")
	var room: Variant = game.district
	var point: Vector3 = room.points.field_evidence
	assert(point.is_equal_approx(original))
	var hero := point+Vector3(-1.55,0,.55)
	for step: int in 9:
		assert(room.street_open(hero.lerp(point,step/8.0)), "Blocked approach to "+title)
	for key: String in room.points:
		if key!="field_evidence":
			assert(point.distance_to(room.points[key])>=game.inquiry.EVIDENCE_CLEARANCE,key)
	for resident: Dictionary in room.locals.values():
		assert(point.distance_to(resident.point)>=game.inquiry.EVIDENCE_CLEARANCE)
	await _field_view(game,hero,capture+"Field")
	assert(room.labels.field_evidence.text=="Inspect / "+title)
	var marker: Sprite3D = room.markers.field_evidence
	room.Marker.refresh(marker,game.stage,"field_evidence")
	assert(marker.name==icon and marker.texture==room.Marker.icons[icon])
	assert(room.has_node(prop))
	var ridge: Node3D = room.get_node(prop+"/Outcropping")
	assert(ridge.get_child_count()>=3)
	var slab: MeshInstance3D = room.get_node(prop+"/CarvedFace").get_child(0)
	var embedded := false
	var reaches_cliff := false
	for crag: MeshInstance3D in ridge.get_children():
		var bounds := crag.global_transform*crag.get_aabb()
		# Sample the slab's backing at mid-height, away from the snow banks.
		if bounds.has_point(slab.to_global(Vector3.ZERO)):
			embedded = true
		var back := bounds.get_center()
		back.z = bounds.position.z
		if room.tile(roundi(back.x/room.CELL),roundi(back.z/room.CELL))=="^":
			reaches_cliff = true
		assert(not bounds.grow(.2).has_point(point+Vector3.UP*.65))
	assert(reaches_cliff,"Detached outcrop at "+title)
	assert(embedded,"Freestanding carving at "+title)
	if DisplayServer.get_name()!="headless":
		var lens: Camera3D = game.camera
		var center := point+Vector3(0,1,-.4)
		lens.position = center+lens.basis.z*16
		lens.near = 13
		game.Optics.focus(lens,center)
		await RenderingServer.frame_post_draw
		var shot := get_viewport().get_texture().get_image()
		assert(shot.get_size()==Vector2i(1280,720))
		assert(shot.save_png("res://.godot/"+capture+".png")==OK)
		await get_tree().process_frame
	assert(game.inquiry.handle("field_evidence"))
	await get_tree().process_frame
	await get_tree().process_frame
	assert(game.inquiry.state(120).phase==2 and not room.has_node(prop))
	assert(not room.points.has("field_evidence") and not is_instance_valid(marker))
	assert(not is_instance_valid(ridge))
	game.enter(44,"breach")
	await get_tree().physics_frame
	await _visit(game,"shelter")
	assert(not game.district.points.has("field_evidence") and not game.district.has_node(prop))
	if route==1:
		SaveManager.progress = 124
		assert(preload("res://scripts/Campaign.gd").STEPS[124][1]=="shelter")
		await _visit(game,"shelter")
		await _field_view(game,game.team[0].position,"WhiteoutShelter")
	print("PASS Whiteout Pass ",title,", marker, collection and cleanup")
	AudioManager.stop_all()
	game.queue_free()
	await get_tree().create_timer(.25).timeout
