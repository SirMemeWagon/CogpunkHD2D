extends Node

func _ready() -> void:
	var game: Variant = preload("res://scenes/Main.tscn").instantiate()
	add_child(game)
	for key: int in [121,168]:
		SaveManager.progress = key
		GameState.flags["Expedition_"+str(key)] = 6 if key==168 else 2
		game.enter(game.WING)
		var room: Variant = game.district
		var hero: Vector3 = room.at(48,0) if key==168 else room.at(-17,-2)
		game.place(hero)
		game.camera.position = game.field_camera(hero)
		for frame: int in 12:
			await get_tree().process_frame
		var lens: Camera3D = game.camera
		lens.position = game.field_camera(hero)+Vector3(1,1,-2.9)
		lens.fov = 27
		game.Optics.focus(lens,hero+Vector3.FORWARD*3)
		await RenderingServer.frame_post_draw
		var shot := get_viewport().get_texture().get_image()
		assert(shot.get_size()==Vector2i(1280,720))
		assert(shot.save_png("res://.godot/Architecture_"+room.record.file+".png")==OK)
		print("PASS ",room.record.file," ",shot.get_size())
		lens.fov = 25.0
	# Leave the draw callback and drain audio playback and queued frees before exit.
	AudioManager.stop_all()
	game.queue_free()
	await get_tree().create_timer(0.25, true, false, true).timeout
	await get_tree().process_frame
	get_tree().quit()
