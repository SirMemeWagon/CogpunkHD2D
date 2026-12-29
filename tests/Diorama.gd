extends Node
var game: Variant
var failed := false

func check(valid: bool,what: String) -> void:
	if valid:
		print("PASS ",what)
	else:
		failed = true
		push_error(what)

func shot(key: String) -> void:
	var p: Vector3 = game.district.points[key]+Vector3.BACK*2.18
	game.place(p)
	game.camera.position = game.field_camera(p)
	for i: int in 24:
		await get_tree().physics_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://.godot/diorama_"+key+".png")

func _ready() -> void:
	game = preload("res://scenes/Main.tscn").instantiate()
	add_child(game)
	await shot("smith")
	var r: Variant = game.district
	check(r.has_node("Foundry") and game.target=="smith","forge entrance")
	check(game.camera.fov>=25.0 and game.camera.fov<=30.0 and is_equal_approx(game.camera.rotation_degrees.x,-38),"lens")
	for c: Color in [r.lane,r.Paint.OAK,r.Paint.TILE,r.BRASS]:
		var m: StandardMaterial3D = r.surface(c)
		check(m.normal_enabled and m.uv1_world_triplanar and m.normal_texture and m.roughness_texture and m.albedo_texture,"material "+r.Paint.kind(r,c))
	await shot("lark")
	await shot("manor")
	AudioManager.stop_all()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit(1 if failed else 0)
