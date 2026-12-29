extends Node

func _ready() -> void:
	var game: Variant = preload("res://scenes/Main.tscn").instantiate()
	add_child(game)
	var failed := false
	for index: int in game.MAPS.size():
		var field: Variant
		if index==6:
			# The original standalone arena predates Region. The campaign uses Fracture.
			field = preload("res://scenes/maps/Somnium.tscn").instantiate()
			add_child(field)
		elif index==game.CAMP:
			game.enter(0)
			game.toggle_camp()
		else:
			game.enter(index)
		await get_tree().process_frame
		if index!=6:
			field = game.district
		var materials: Dictionary = field.materials
		var valid: bool = field.district==index and not materials.is_empty()
		valid = valid and game.camera.fov==22 and is_equal_approx(game.camera.rotation_degrees.x,-38)
		for mat: StandardMaterial3D in materials.values():
			valid = valid and mat.albedo_texture!=null and mat.normal_enabled and mat.normal_texture!=null
			if mat.albedo_texture.resource_path.contains("/tex_"):
				valid = valid and mat.roughness_texture!=null
		# Illustrated projects world coordinates itself. Check its actual inputs
		# instead of the unused StandardMaterial3D triplanar switches.
		var painted := 0
		for screen: ShaderMaterial in field.screens.values():
			if screen.shader != preload("res://scripts/Illustrated.gdshader"):
				continue
			painted += 1
			valid = valid and screen.get_shader_parameter("base_map") is Texture2D
			valid = valid and screen.get_shader_parameter("relief") is Texture2D
			valid = valid and screen.get_shader_parameter("frequency") > 0.0
		valid = valid and painted > 0
		if index==6:
			field.queue_free()
		if valid:
			print("PASS ",game.MAPS[index]," ",materials.size()," materials")
		else:
			failed = true
			push_error("Check materials and lens in "+game.MAPS[index])
	AudioManager.stop_all()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit(1 if failed else 0)
