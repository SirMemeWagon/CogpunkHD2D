extends RefCounted

const THEMES: Dictionary = {4:"rail",5:"war",12:"port",13:"port",14:"war",15:"forest",16:"forest",17:"fox",18:"fey",19:"wild",20:"brine",21:"ash",22:"club",23:"gala",24:"deck",25:"room",26:"room",27:"ash",28:"forge",29:"room",30:"deck",31:"forest",32:"room",33:"cave",34:"fey",35:"fey",36:"war",37:"club",38:"room",40:"deck",41:"brine",42:"forest"}
const PEOPLE: Dictionary = {
	"elder":"cast9","kaede":"cast8","shrine":"cast13","wylde":"npc2","agovan":"npc3",
	"crex":"cast10","char":"cast12","varik":"extras8","heir":"extras6","helm":"alek","final":"alek",
	"brother":"extras5","host":"extras7","study":"elincia","old_friend":"npc0"
}

static func apply(region: Variant) -> void:
	var style: String = THEMES.get(region.district,"")
	match style:
		"wild":
			region.ground = Color("305065")
			region.lane = Color("63948f")
			region.accent = Color("ffcc62")
			region.water = Color("32b6c2")
		"cave":
			region.ground = Color("272434")
			region.lane = Color("44364a")
			region.accent = Color("57e2e2")
			region.water = Color("103853")
		"brine":
			region.ground = Color("136077")
			region.lane = Color("297c87")
			region.accent = Color("6af7ed")
			region.water = Color("082946")
		"forest","fox","fey":
			region.ground = Color("365743") if style=="forest" else Color("664366")
			region.lane = Color("a08059")
			region.accent = Color("93ffd1") if style=="forest" else Color("ff93c0")
			region.water = Color("1e565d")
		"port","deck","room":
			region.ground = Color("654432")
			region.lane = Color("836049")
			region.water = Color("225575")
		"war","forge","ash":
			region.ground = Color("553e42")
			region.lane = Color("765850")
			region.water = Color("541d26")
			region.accent = Color("ff6025")
		"rail","club":
			region.ground = Color("304153")
			region.lane = Color("4d6071")
			region.accent = Color("78dbff") if style!="club" else Color("eb58ff")
		"gala":
			region.ground = Color("75425c")
			region.lane = Color("b28568")
			region.accent = Color("fff5ab")

const Atlas = preload("res://scripts/StripAtlas.gd")

# Progress names the next scene, so each departure takes effect after its scene.
static func alek_in_spirehaven() -> bool:
	return SaveManager.progress <= 97 # Kingfisher commission

static func elincia_in_spirehaven() -> bool:
	return SaveManager.progress <= 150 # Cinderreach field laboratory

static func actor(region: Variant, key: String, point: Vector3, art: String) -> void:
	var npc: Sprite3D = Sprite3D.new()
	npc.name = "NPC_"+key
	var sheet: Texture2D = load("res://assets/sprites/story/"+art+".png")
	var strip := Atlas.layout(sheet)==Vector2i(3,1)
	var grid_3x4 := sheet.get_width()==864 and sheet.get_height()==1152
	if strip:
		npc.texture = Atlas.cell(sheet,0)
	elif grid_3x4:
		var cell := AtlasTexture.new()
		cell.atlas = sheet
		cell.region = Rect2(288,0,288,288)
		cell.filter_clip = true
		npc.texture = cell
	else:
		npc.texture = preload("res://scripts/Figures.gd").story_texture(sheet)
	npc.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	npc.shaded = true
	npc.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	npc.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	npc.pixel_size = 0.0085 if grid_3x4 else (0.023 if key=="elder" else 0.017)
	npc.position = point+Vector3(0,npc.pixel_size*(140 if grid_3x4 else 63),-1.6)
	if strip:
		Atlas.ground(npc,npc.texture,npc.pixel_size*126,Atlas.PAD)
		npc.position.y += point.y
	region.add_child(npc)
	preload("res://scripts/Figures.gd").npc(npc)

static func site(r: Variant,key: String,p: Vector3) -> void:
	if PEOPLE.has(key) and (key!="wylde" or SaveManager.progress<105):
		actor(r,key,p,PEOPLE[key])
	if key=="market_tree" and SaveManager.progress==105:
		actor(r,"watch",p+Vector3.RIGHT,"npc2")
	if key=="pine" and GameState.flags.get("Spire_Burning",false):
		for side: int in [-1,1]:
			blaze(r,p+Vector3(1.6*side,0.2,-2.85))
	if key in ["archers","bailey","stair"] and r.district==5:
		r.entrance(p+Vector3.FORWARD*3.4,4.65,3.28,r.STONE,true)
		for side: int in [-1,1]:
			var wall: Vector3 = p+Vector3(side*4.15,0,-3.75)
			r.block_prop(wall,Vector3(3.45,3.4,0.7))
			r.box(wall+Vector3.UP*1.7,Vector3(3.45,3.4,0.7),Color("413947"))
			r.box(wall+Vector3.UP*3.4,Vector3(3.56,0.16,0.8),r.BRASS)
			for i: int in [-1,0,1]:
				r.box(wall+Vector3(i*1.3,3.8,0),Vector3(0.78,0.78,0.69),r.INK)
			r.box(wall+Vector3(0,2.12,0.45),Vector3(1.15,2.4,0.1),Color("a12d34"))
			r.gear(wall+Vector3(0,2.3,0.55),0.44)
	if key=="clinic" and GameState.flags.get("Kaede_At_Clinic",false):
		actor(r,key,p,"cast8")
	if key in ["runes","elder","pine","market_tree","grove","shrine","lookout"]:
		var tree: Vector3 = p+Vector3(0,0,-3.25)
		r.pipe(tree+Vector3.UP*2.5,0.62,5,Color("624033"))
		for j: int in 12:
			var axis: Vector3 = Vector3.RIGHT.rotated(Vector3.UP,j*TAU/12.0)
			r.box(tree+axis*1.3+Vector3.UP*0.16,Vector3(0.55,0.27,0.58),Color("725039"))
			var tint: Color = Color("cf7897") if key=="shrine" else Color("236052")
			r.oval(tree+axis*1.75+Vector3.UP*(4.3+j%3*0.36),Vector3(3.1,2.7,3.3),tint.lightened(0.035*(j%4)),sin(j)*0.41)
			r.box(tree+axis*2.4+Vector3.UP*(2.4+j%4*0.32),Vector3(0.1,0.23,0.1),r.accent)
		for j: int in 3:
			r.pipe(tree+Vector3.UP*(0.8+j*0.73),0.665,0.06,r.BRASS)
	if key in ["gate_mist","crown","forge","ward","bench","charges","pump","suits","archers","stair","ascent","escape"]:
		for side: int in [-1,1]:
			var anchor: Vector3 = p+Vector3(side*2.7,0,-2.9)
			r.block_prop(anchor,Vector3(1.38,3.9,1.38))
			r.pipe(anchor+Vector3.UP*1.95,0.62,3.9,r.INK)
			for j: int in 5:
				r.pipe(anchor+Vector3.UP*(j*0.76+0.48),0.69,0.12,r.BRASS)
			r.gear(anchor+Vector3(0,2.4,0.67),0.85)
		if key=="crown" and r.district==28:
			r.gear(p+Vector3(0,3.25,-3.8),2.35)
			r.gear(p+Vector3(0,3.25,-3.44),1.26)
	if key in ["masque","heir","oni","skiff","wylde","kaede","char","old_friend","captain","inn"]:
		for side: int in [-1,1]:
			r.box(p+Vector3(2.75*side,2,-2.6),Vector3(0.14,4.0,0.13),r.BRASS)
			r.box(p+Vector3(2.25*side,2.92,-2.6),Vector3(0.95,1.92,0.09),Color("872b52"))
			r.box(p+Vector3(2.25*side,2.08,-2.54),Vector3(0.95,0.08,0.03),r.BRASS)
			r.gear(p+Vector3(2.25*side,3,-2.48),0.32)

static func edges(r: Variant, width: float,depth: float) -> void:
	var style: String = THEMES.get(r.district,"")
	if style in ["deck","room"]:
		for side: int in [-1,1]:
			var rail: float = side*(depth/2-0.2)
			r.box(Vector3(0,0.69,rail),Vector3(width,0.12,0.17),r.BRASS)
			for i: int in range(-int(width/2),int(width/2),2):
				r.box(Vector3(i,0.35,rail),Vector3(0.12,0.76,0.15),r.INK)
			r.box(Vector3(side*(width/2-0.3),0.4,0),Vector3(0.45,0.8,depth),r.BRASS)
		if style=="room":
			r.box(Vector3(0,2.5,-depth/2),Vector3(width,5,0.5),Color("352235"))
			for i: int in range(-int(width/2)+2,int(width/2),4):
				r.box(Vector3(i,2.45,-depth/2+0.3),Vector3(2.2,2.75,0.15),r.BRASS)
				for side: int in [-1,1]:
					r.box(Vector3(i+side*0.47,2.45,-depth/2+0.45),Vector3(0.8,2.55,0.18),r.accent)
				r.pipe(Vector3(i+1.96,2.5,-depth/2+0.35),0.23,5,r.INK)
			for i: int in range(-int(width/2)+2,int(width/2),4):
				r.box(Vector3(i,0.6,-depth/2+1.2),Vector3(3.8,1.2,1.4),Color("6f4234"))
				r.box(Vector3(i,1.28,-depth/2+1.2),Vector3(4,0.18,1.54),r.BRASS)
		else:
			for side: int in [-1,1]:
				r.pipe(Vector3(side*width*0.35,3,-depth/2),0.32,6,r.INK)
				r.box(Vector3(side*width*0.35,4.75,-depth/2),Vector3(5,2.2,0.14),Color("e0b982"))
		for i: int in range(-int(width/2)+4,int(width/2),7):
			for side: int in [-1,1]:
				var spot: Vector3 = Vector3(i,0,side*(depth/2-2.7))
				r.box(spot+Vector3.UP*0.52,Vector3(2.1,1.04,1.04),Color("7f4234"))
				r.box(spot+Vector3.UP*1.09,Vector3(2.25,0.11,1.14),r.BRASS)
				r.pipe(spot+Vector3.UP*1.34,0.12,0.42,r.accent)
	if style in ["forest","fox","fey","brine","ash","wild"]:
		var motes: GPUParticles3D = GPUParticles3D.new()
		var mat: ParticleProcessMaterial = ParticleProcessMaterial.new()
		mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		mat.emission_box_extents = Vector3(width/2,2,depth/2)
		mat.gravity = Vector3(0.17,0.1,0)
		mat.color = r.accent
		var spark: BoxMesh = BoxMesh.new()
		spark.size = Vector3(0.045,0.07,0.04)
		spark.material = r.surface(r.accent)
		motes.amount = 550
		motes.lifetime = 4
		motes.preprocess = 3
		motes.position.y = 2
		motes.process_material = mat
		motes.draw_pass_1 = spark
		motes.visibility_aabb = AABB(Vector3(-width/2,-3,-depth/2),Vector3(width,8,depth))
		r.add_child(motes)

static func blaze(r: Variant, base: Vector3) -> void:
	var light: OmniLight3D = OmniLight3D.new()
	light.light_color = Color("ffaa44")
	light.omni_range = 7
	light.position = base+Vector3.UP
	r.add_child(light)
	var pulse: Tween = light.create_tween().set_loops()
	pulse.tween_property(light,"light_energy",2.65,0.32)
	pulse.tween_property(light,"light_energy",1.15,0.26)
	var flame: GPUParticles3D = GPUParticles3D.new()
	var flow: ParticleProcessMaterial = ParticleProcessMaterial.new()
	flow.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	flow.emission_box_extents = Vector3(0.85,0.17,0.62)
	flow.gravity = Vector3(0.45,4,0)
	flow.direction = Vector3.UP
	flow.initial_velocity_min = 0.7
	flow.initial_velocity_max = 2.0
	var gradient: Gradient = Gradient.new()
	gradient.colors = PackedColorArray([Color("fff28d"),Color("ff5313"),Color("93301a"),Color("40262500")])
	var ramp: GradientTexture1D = GradientTexture1D.new()
	ramp.gradient = gradient
	flow.color_ramp = ramp
	var ember := QuadMesh.new()
	ember.size = Vector2(0.55,1.15)
	if not r.screens.has("fire"):
		var material := ShaderMaterial.new()
		material.shader = preload("res://scripts/Hearth.gdshader")
		r.screens["fire"] = material
	ember.material = r.screens["fire"]
	flame.draw_pass_1 = ember
	flame.position = base
	flame.amount = 62
	flame.preprocess = 1
	flame.process_material = flow
	flame.visibility_aabb = AABB(Vector3(-2,-1,-2),Vector3(4,7,4))
	r.add_child(flame)
