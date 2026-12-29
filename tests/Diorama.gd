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
	# Illustrated projects world-space UVs using the registered shader inputs.
	var painted: int = 0
	for screen: ShaderMaterial in r.screens.values():
		if screen.shader != preload("res://scripts/Illustrated.gdshader"):
			continue
		painted += 1
		var frequency: Variant = screen.get_shader_parameter("frequency")
		check(screen.get_shader_parameter("base_map") is Texture2D
			and screen.get_shader_parameter("relief") is Texture2D
			and frequency is float and frequency > 0.0,"Illustrated inputs "+str(painted))
	check(painted > 0,"registered Illustrated materials")
	# Sample scenery after checking the scene, since scenery() can populate screens.
	for c: Color in [r.lane,r.Paint.OAK,r.Paint.TILE,r.BRASS]:
		var kind: String = r.Paint.kind(r,c)
		var maps: Array = r.Paint.MAPS[kind]
		var mat := r.scenery(c) as ShaderMaterial
		if not mat or mat.shader != preload("res://scripts/Illustrated.gdshader"):
			check(false,"Illustrated shader for "+kind)
			continue
		check(mat.get_shader_parameter("base_map") == maps[0],"base_map for "+kind)
		check(mat.get_shader_parameter("relief") == maps[1],"relief for "+kind)
		var scale: Variant = mat.get_shader_parameter("frequency")
		check(scale is float and scale > 0.0 and is_equal_approx(scale,maps[2]),"frequency for "+kind)
		if maps.size() > 3:
			check(mat.get_shader_parameter("mapped") == true
				and mat.get_shader_parameter("rough_map") == maps[3],"rough_map for "+kind)
	await shot("lark")
	await shot("manor")
	AudioManager.stop_all()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit(1 if failed else 0)
