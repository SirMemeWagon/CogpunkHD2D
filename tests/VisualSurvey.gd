extends Node

func check_terrain(terrain: MeshInstance3D, screens: Array) -> bool:
	if not terrain or not terrain.mesh or terrain.mesh.get_surface_count()==0:
		return false
	for i: int in terrain.mesh.get_surface_count():
		var mat := terrain.get_active_material(i) as ShaderMaterial
		if not mat or mat.shader != preload("res://scripts/Illustrated.gdshader"):
			return false
		if not screens.has(mat) or mat.get_shader_parameter("terrain") != true:
			return false
	return true

func _ready() -> void:
	var game: Variant = preload("res://scenes/Main.tscn").instantiate()
	add_child(game)
	var failed := false
	var terrain_maps := 0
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
		valid = valid and game.camera.fov>=25.0 and game.camera.fov<=30.0 and is_equal_approx(game.camera.rotation_degrees.x,-38)
		for mat: StandardMaterial3D in materials.values():
			valid = valid and mat.albedo_texture!=null and mat.normal_enabled and mat.normal_texture!=null
			if mat.albedo_texture and mat.albedo_texture.resource_path.contains("/tex_"):
				valid = valid and mat.roughness_texture!=null
		# Illustrated projects world coordinates itself. Check its actual inputs
		# instead of the unused StandardMaterial3D triplanar switches.
		var painted := 0
		var screens: Array = field.screens.values()
		# Custom interiors may replace Region's terrain with their own floors.
		var terrain := field.get_node_or_null("WeldedTerrain") as MeshInstance3D
		if terrain or field.get_script()==preload("res://scripts/Region.gd"):
			if check_terrain(terrain,screens):
				terrain_maps += 1
			else:
				push_error("Missing or unregistered WeldedTerrain material in "+game.MAPS[index])
				valid = false
		for screen: ShaderMaterial in screens:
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
	print("Verified WeldedTerrain on ",terrain_maps," maps")
	AudioManager.stop_all()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit(1 if failed or terrain_maps==0 else 0)
