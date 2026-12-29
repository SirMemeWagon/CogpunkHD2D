extends RefCounted

static func install(game: Variant) -> void:
	var air: Environment = game.get_node("World").environment
	air.tonemap_mode = Environment.TONE_MAPPER_ACES
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("7284ac")
	air.ambient_light_energy = 0.25
	air.glow_enabled = true
	air.glow_intensity = 0.72
	air.glow_bloom = 0.12
	air.glow_hdr_threshold = 1.15
	air.adjustment_enabled = true
	air.adjustment_contrast = 1.065
	air.adjustment_saturation = 1.06
	var sun: DirectionalLight3D = game.get_node("Moon")
	sun.rotation_degrees = Vector3(-31,-42,0)
	sun.light_color = Color("ffdbab")
	sun.light_energy = 2.35
	sun.shadow_enabled = true
	sun.shadow_blur = 1.8
	sun.directional_shadow_max_distance = 83.0
	game.get_node("Rim").light_energy = 0.67
	game.camera.fov = 25.0
	game.camera.rotation_degrees = Vector3(-38,0,0)
	var mask := ColorRect.new()
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.name = "LensFalloff"
	mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fx := ShaderMaterial.new()
	fx.shader = preload("res://scripts/Vignette.gdshader")
	mask.material = fx
	var ui: CanvasLayer = game.get_node("UI")
	ui.add_child(mask)
	ui.move_child(mask,0)
	for layer: int in 2:
		var mist := GPUParticles3D.new()
		mist.name = "GroundMist"+str(layer)
		mist.amount = 17
		mist.lifetime = 13
		mist.preprocess = 8.0
		mist.visibility_aabb = AABB(Vector3(-30,-2,-25),Vector3(60,6,50))
		var flow := ParticleProcessMaterial.new()
		flow.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		flow.emission_box_extents = Vector3(17,0.14,12)
		flow.gravity = Vector3.ZERO
		flow.direction = Vector3.RIGHT if layer==0 else Vector3.LEFT
		flow.spread = 7
		flow.initial_velocity_min = 0.2
		flow.initial_velocity_max = 0.55
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0,0.29,0.72,1])
		ramp.colors = PackedColorArray([Color.TRANSPARENT,Color.WHITE,Color.WHITE,Color.TRANSPARENT])
		flow.color_ramp = GradientTexture1D.new()
		flow.color_ramp.gradient = ramp
		mist.process_material = flow
		var quad := QuadMesh.new()
		quad.size = Vector2(10+layer*4,1.25+layer*0.68)
		var material := ShaderMaterial.new()
		material.shader = preload("res://scripts/Mist.gdshader")
		material.set_shader_parameter("haze",preload("res://assets/pbr/gouache.png"))
		quad.material = material
		mist.draw_pass_1 = quad
		mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		game.team[0].add_child(mist)
		mist.position.y = 0.29+layer*0.49

static func focus(camera: Camera3D,hero: Vector3) -> void:
	var plane: float = (camera.global_position-hero-Vector3.UP*0.75).dot(camera.global_basis.z)
	var lens: CameraAttributesPractical = camera.attributes
	lens.dof_blur_near_enabled = true
	lens.dof_blur_far_enabled = true
	lens.dof_blur_near_distance = maxf(0.1,plane-2.75)
	lens.dof_blur_far_distance = plane+3.35
	lens.dof_blur_near_transition = 5.2
	lens.dof_blur_far_transition = 6.4
	lens.dof_blur_amount = 0.145
