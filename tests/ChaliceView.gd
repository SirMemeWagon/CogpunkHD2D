extends Node

func _ready() -> void:
	SaveManager.prefix = "user://chalice_qa_"
	await _check_route(0,"giant carving","giant","GiantCarving","WhiteoutGiant")
	await _check_route(1,"chalice relief","chalice","ChaliceRelief","WhiteoutChalice")
	get_tree().quit()

func _check_route(route: int,title: String,icon: String,prop: String,capture: String) -> void:
	var game: Variant = preload("res://scenes/Main.tscn").instantiate()
	add_child(game)
	SaveManager.progress = 120
	GameState.flags["Inquiry120"] = {"route":route,"phase":1}
	game.enter(game.inquiry.anchor(120)[0])
	var room: Variant = game.district
	var point: Vector3 = room.points.field_evidence
	var hero := point+Vector3(-1.55,0,.55)
	for step: int in 9:
		assert(room.street_open(hero.lerp(point,step/8.0)), "Blocked approach to "+title)
	for key: String in room.points:
		if key!="field_evidence":
			assert(point.distance_to(room.points[key])>=game.inquiry.EVIDENCE_CLEARANCE,key)
	for resident: Dictionary in room.locals.values():
		assert(point.distance_to(resident.point)>=game.inquiry.EVIDENCE_CLEARANCE)
	game.place(hero)
	game.camera.position = game.field_camera(hero)
	for frame: int in 12:
		await get_tree().process_frame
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
	print("PASS Whiteout Pass ",title,", marker, collection and cleanup")
	AudioManager.stop_all()
	game.queue_free()
	await get_tree().create_timer(.25).timeout
