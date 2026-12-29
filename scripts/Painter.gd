extends RefCounted

const BRUSH := preload("res://assets/pbr/gouache.png")
const STONE := Color("84716a")
const BRICK := Color("784339")
const TILE := Color("425276")
const OAK := Color("915f43")
const GOLD := Color("c88a46")
const IRON := Color("232438")
const LIT := Color("ffaa44")
const PLASTER := Color("d7ae85")
const MAPS := {
	"stone":[preload("res://assets/pbr/tex_cobblestone.png"),preload("res://assets/pbr/tex_cobblestone_normal.png"),0.196,preload("res://assets/pbr/tex_cobblestone_roughness.png")],
	"tile":[preload("res://assets/pbr/tex_roof_shingles.png"),preload("res://assets/pbr/tex_roof_shingles_normal.png"),0.226,preload("res://assets/pbr/tex_roof_shingles_roughness.png")],
	"metal":[preload("res://assets/pbr/tex_riveted_brass.png"),preload("res://assets/pbr/tex_riveted_brass_normal.png"),0.42,preload("res://assets/pbr/tex_riveted_brass_roughness.png")],
	"oak":[preload("res://assets/pbr/tex_wood_planks.png"),preload("res://assets/pbr/tex_wood_planks_normal.png"),0.32,preload("res://assets/pbr/tex_wood_planks_roughness.png")],
	"brick":[preload("res://assets/pbr/brick_albedo.png"),preload("res://assets/pbr/brick_normal.png"),0.26,preload("res://assets/pbr/brick_rough.png")],
	"wash":[BRUSH,preload("res://assets/pbr/slate_normal.png"),0.17,preload("res://assets/pbr/slate_rough.png")]
}

static func zone(tile: String) -> Texture2D:
	var base := "res://assets/pbr/tex_"+tile
	return load(base+".png" if ResourceLoader.exists(base+".png") else base+".jpg")

static func kind(r: Variant,c: Color) -> String:
	if r.floor_art and (c==r.get("lane") or c==r.get("ground")):
		return "wash"
	if c==r.accent or c==r.LIGHT or c==LIT:
		return "light"
	if c in [GOLD,IRON,r.INK]:
		return "metal"
	if c in [TILE,Color("294457"),Color("963540")]:
		return "tile"
	if c in [OAK,Color("875232"),Color("713b2c"),Color("714439"),Color("664138"),Color("624033"),Color("693429")]:
		return "oak"
	if c==r.get("lane") or c==STONE or c==r.STONE or (c==r.get("ground") and r.district in [0,3,4,5,8,9,10,11,12,13,26,32,53,54,62]):
		return "stone"
	if c in [BRICK,Color("723e39"),Color("354255"),Color("315056"),Color("775661")]:
		return "brick"
	return "wash"

static func surface(r: Variant,c: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	var type := kind(r,c)
	var data: Array = MAPS.get(type,MAPS.wash)
	var metal: bool = type=="metal"
	mat.texture_repeat = true
	mat.albedo_texture = data[0]
	mat.albedo_color = c
	mat.roughness = 0.35 if metal else 0.85
	mat.metallic = 0.8 if metal else 0.1
	if data.size()>3:
		mat.roughness_texture = data[3]
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	mat.normal_enabled = true
	mat.normal_texture = data[1]
	mat.normal_scale = 1.3
	mat.heightmap_enabled = true
	mat.heightmap_texture = data[0]
	mat.heightmap_scale = .025
	# Native parallax requires UVs. Illustrated projects its own world-space UVs.
	mat.uv1_scale = Vector3.ONE*float(data[2])
	if type=="light":
		mat.emission_enabled = true
		mat.emission = c
		mat.emission_texture = BRUSH
		mat.emission_energy_multiplier = 2.2
	return mat

static func finish(r: Variant,c: Color,base: StandardMaterial3D) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://scripts/Illustrated.gdshader")
	var type := kind(r,c)
	var ink := c
	var gain: float = 1.25
	match type:
		"stone":
			gain = 1.45
			ink = c.lerp(Color.WHITE,0.49 if c==r.get("lane") else 0.26)
		"tile":
			gain = 2.22
			ink = c.lerp(Color.WHITE,0.39)
		"oak":
			gain = 1.33
			ink = c.lerp(Color.WHITE,0.51)
		"metal":
			gain = 1.65
			ink = Color("ffedbf") if c==GOLD else Color("547299")
		"brick":
			ink = c.lightened(0.17)
		"light":
			gain = 1.0
	mat.set_shader_parameter("aperture_scale",1.96 if r.district==8 else 1.0)
	mat.set_shader_parameter("tint",ink)
	mat.set_shader_parameter("base_map",base.albedo_texture)
	mat.set_shader_parameter("relief",base.normal_texture)
	mat.set_shader_parameter("brush",BRUSH)
	mat.set_shader_parameter("frequency",base.uv1_scale.x)
	mat.set_shader_parameter("gain",gain)
	mat.set_shader_parameter("strength",base.normal_scale)
	mat.set_shader_parameter("shine",base.metallic)
	mat.set_shader_parameter("rough",base.roughness)
	if base.roughness_texture:
		mat.set_shader_parameter("rough_map",base.roughness_texture)
		mat.set_shader_parameter("mapped",true)
	mat.set_shader_parameter("lit",2.2 if base.emission_enabled else 0.0)
	mat.set_shader_parameter("roof",type=="tile")

	return mat
