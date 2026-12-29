extends RefCounted
const Cast = preload("res://scripts/FrontierScenery.gd")
const PEOPLE: Dictionary = {"sister":9,"clara":12,"chief_deep":13,"knight":11,"father":8,"roots":4,"crystal":15}
static func apply(r: Variant) -> void:
	if r.district<43:
		return
	var colors: Array = ["92b8cf","7493a9","856b5c","654451","564636","963a5e","712046","305149","46464d","804446","9a7757","736186","51433f","4c5266","3e394e","683e48","4e203f","372446","252145","5284a0"]
	var c: Color = Color(colors[r.district-43])
	r.ground = c.darkened(0.22)
	r.lane = c.lightened(0.12)
	r.water = c.darkened(0.64)
	r.accent = Color("ffe094")
	match r.district:
		43:
			r.ground = Color("5f768d")
			r.lane = Color("b7cadb")
			r.water = Color("2b4358")
			r.accent = Color("7afffc")
		44,45,62: r.accent = Color("7afffc")
		46,59,60: r.accent = Color("ff4167")
		50,51: r.accent = Color("8affa4")
		56,57,61: r.accent = Color("c487ff")

# One surface per stone tint for the whole region. Keep the near rim low
# so it frames the party even when the camera follows the southern trail.
var cliffs: Dictionary = {}

func finish_cliffs(r: Variant) -> void:
	if cliffs.is_empty():
		return
	var ridge := MeshInstance3D.new()
	ridge.name = "Cliffs"
	var mesh := ArrayMesh.new()
	for tint: Color in cliffs:
		var layer: SurfaceTool = cliffs[tint]
		layer.set_material(r.scenery(tint))
		layer.commit(mesh)
	ridge.mesh = mesh
	r.add_child(ridge)
	cliffs.clear()

func facet(tint: Color,a: Vector3,b: Vector3,c: Vector3) -> void:
	if not cliffs.has(tint):
		var layer := SurfaceTool.new()
		layer.begin(Mesh.PRIMITIVE_TRIANGLES)
		cliffs[tint] = layer
	var normal := (c-a).cross(b-a).normalized()
	preload("res://scripts/Masonry.gd").face(cliffs[tint],[a,b,c],normal,false)

func crag(r: Variant,base: Vector3,size: Vector3,phase: float,tint: Color) -> void:
	var mesa: bool = r.district in [46,47]
	var crest := .68 if mesa else (.12 if r.district in [61,62] else .36)
	var crown: Color = Color("dceaf2") if r.district==43 else tint.lightened(.13)
	var lower: Array[Vector3] = []
	# Broken talus, shoulder and a leaning crest. Mesa walls widen at the lip.
	for profile: Vector2 in [Vector2(1,-.06),Vector2(.78,.42),Vector2(crest+.14,.81),Vector2(crest,.95)]:
		var ring: Array[Vector3] = []
		for i: int in 8:
			var angle := phase+TAU*i/8.0
			var radius := profile.x*(1.0+.09*sin(3*angle+phase))
			var y := profile.y*(1.0+.09*cos(angle+phase))
			var v := Vector3(cos(angle)*radius+.16*y,y,sin(angle)*radius)
			ring.append(base+v*size)
		if not lower.is_empty():
			for i: int in 8:
				var j := (i+1)%8
				var color := tint if profile.y<.9 else tint.lerp(crown,.49)
				facet(color,lower[i],lower[j],ring[i])
				facet(color,lower[j],ring[j],ring[i])
		lower = ring
	var peak := base+Vector3(.16,1.04,0)*size
	for i: int in 8:
		facet(crown,lower[i],lower[(i+1)%8],peak)

func obstacle(r: Variant,p: Vector3) -> void:
	if r.district in [43,45,46,47,50,61,62]:
		var phase: float = p.x*.37+p.z*.53+r.district
		var rise := (5.6+1.6*sin(phase)) if p.z<0 else (1.35+.4*cos(phase))
		if r.district in [45,61]:
			rise *= .63
		var stone: Color = r.ground.darkened(.19)
		crag(r,p,Vector3(4.2,rise,4.1),phase,stone)
		for side: int in [-1,1]:
			var foot := p+Vector3(side*2.3,0,1.3+sin(phase*side))
			var span := Vector3(1.85,rise*(.55+.24*sin(phase*side)),1.95)
			crag(r,foot,span,phase+side,stone.lightened(.08))
		if r.district==50:
			r.tree(p+Vector3(.64,rise*.96,0),3.8,Color("366c59"))
		return
	var h: float = r.rng.randf_range(3.2,7.0) if p.z<0 else 1.25
	var dark: Color = r.ground.darkened(0.36)
	r.box(p+Vector3.UP*0.38,Vector3(7.92,0.8,7.92),dark)
	match r.district:
		48,49:
			for j: int in 12:
				r.box(p+Vector3(j*0.66-3.65,h/2,0),Vector3(0.67,h,5),Color("ede2ac") if j%2 else Color("922746"))
				r.box(p+Vector3(j*0.66-3.65,h,2.6),Vector3.ONE*0.26,r.accent)
		_:
			r.box(p+Vector3.UP*h*0.45,Vector3(7.9,h*0.88,6),dark)
			for j: int in [-3,0,3]:
				var base: Vector3 = p+Vector3(j,0,3)
				r.box(base+Vector3.UP*h*0.5,Vector3(1.2,h,1.2),r.lane)
				r.box(base+Vector3.UP*h,Vector3(1.45,0.22,1.45),r.BRASS)
				r.box(base+Vector3(0,h*0.58,0.62),Vector3(0.22,h*0.57,0.1),r.accent)

static func whiteout_site(r: Variant,key: String,p: Vector3) -> void:
	const SLATE := Color("40546b")
	const CUT := Color("7892a6")
	const SNOW := Color("deedf6")
	if key=="shelter":
		# Broken courses frame the safe arrival from the collapsing vault.
		for side: int in [-1,1]:
			var foot := p+Vector3(side*2.25,0,-2.8)
			var courses := 5 if side<0 else 3
			for row: int in courses:
				var bed := foot+Vector3(.13*side*(row%2),row*.61,0)
				r.box(bed+Vector3.UP*.3,Vector3(2.1,.6,1.55),SLATE)
				if row==courses-1:
					r.oval(bed+Vector3.UP*.6,Vector3(2.36,.32,1.83),SNOW)
			r.box(foot+Vector3(side*.58,.9,.8),Vector3(.56,1.8,.43),CUT)
			r.oval(foot+Vector3(side*.65,.08,.9),Vector3(1.7,.75,1.1),SNOW)
			r.block_prop(foot,Vector3(2.3,2,1.6))
		return
	if key not in ["pass","lintel"]:
		return
	# Keep the east-west trail clear in front of the human-height risers.
	var gate := key=="lintel"
	var count := 1 if gate else 4
	for i: int in count:
		var h := 1.55 if gate else (i+1)*1.06
		var tread := p+Vector3(0,h,-2.05-i*1.18)
		r.box(tread-Vector3.UP*h*.5,Vector3(7.6,h,1.2),SLATE)
		r.box(tread,Vector3(7.8,.18,1.26),CUT)
		for side: int in [-1,1]:
			r.oval(tread+Vector3(side*2.84,.07,0),Vector3(2.1+.52*sin(i+side),.32,1.33),SNOW)
			r.box(tread+Vector3(side*2.35,-.54,.61),Vector3(.39,.39,.06),CUT,PI/4)
	r.block_prop(p+Vector3.FORWARD*2.8,Vector3(7.8,2,2.8))
	if not gate:
		return
	var sill := p+Vector3(0,1.55,-3.3)
	for side: int in [-1,1]:
		r.box(sill+Vector3(side*1.27,2.65,0),Vector3(2.49,5.3,1.4),SLATE)
		r.box(sill+Vector3(side*1.27,2.65,.72),Vector3(2.14,4.92,.08),CUT)
		r.box(sill+Vector3(side*3.17,1.9,0),Vector3(1.26,7.0,1.75),SLATE)
		r.box(sill+Vector3(side*3.17,2.7,.89),Vector3(.16,5,.06),r.accent)
		for j: int in 6:
			var ice := .6+.38*sin(j*2.4+side)+j*.16
			r.box(sill+Vector3(side*(.2+j*.39),ice*.42,.88),Vector3(.38,ice,.32),Color("91cce5"),side*.23)
		r.box(sill+Vector3(side*.56,2.1,.8),Vector3(.17,2.05,.06),Color("182535"),-.46)
	r.box(sill+Vector3.UP*5.64,Vector3(8.25,.78,1.98),SLATE)
	r.oval(sill+Vector3.UP*6,Vector3(8.5,.62,2.1),SNOW)

static func site(r: Variant,key: String,p: Vector3) -> void:
	if r.district==4 and key=="willow" and SaveManager.progress==118:
		Cast.actor(r,"farron",p+Vector3.RIGHT,"finale14")
	if r.district<43:
		return
	if r.district==43:
		whiteout_site(r,key,p)
		return
	if key=="sovereign":
		dreamscape(r)
	if key=="ravens":
		var group: Node3D = Node3D.new()
		group.name = "Simulacra"
		r.add_child(group)
		for j: int in range(-2,3):
			if j!=0 and SaveManager.progress>169:
				continue
			var witch: Sprite3D = Sprite3D.new()
			witch.name = "Belladonna" if j==0 else "Double"+str(j)
			witch.texture = preload("res://assets/sprites/enemies/12_sheet.png")
			witch.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
			witch.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			witch.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			witch.pixel_size = 0.00232
			witch.position = p+Vector3(j*2.42,1.16,-1.6+abs(j)*0.7)
			group.add_child(witch)
			preload("res://scripts/Figures.gd").npc(witch)
	if PEOPLE.has(key):
		Cast.actor(r,key,p,"finale"+str(PEOPLE[key]))
	var a: Vector3 = p+Vector3.FORWARD*3
	match key:
		"gate_light":
			r.entrance(a,4.5,4.3,r.STONE,true)
			for side: int in [-1,1]:
				r.pipe(a+Vector3(side*2.75,2.4,0),0.32,4.8,r.BRASS)
		"blood_west","blood_east","blood_north","chalice","altar","register","grave","stone":
			r.pipe(a+Vector3.UP*0.6,0.78,1.2,r.INK)
			r.pipe(a+Vector3.UP*1.21,0.93,0.14,r.BRASS)
			r.box(a+Vector3.UP*1.68,Vector3.ONE*0.59,Color("72ff97") if key=="altar" else r.accent,0.7)
		"ravens":
			for j: int in range(-2,3):
				var foot: Vector3 = a+Vector3(j*2.4,0,abs(j)*0.6)
				r.pipe(foot+Vector3.UP*0.75,0.58,1.5,r.INK)
				r.contact(foot,Vector2.ONE*1.52)
				for row: Vector3 in [Vector3(.12,.82,.22),Vector3(.32,.7,.17),Vector3(1.38,.68,.19),Vector3(1.54,.73,.14),Vector3(2.96,.69,.16)]:
					r.pipe(foot+Vector3.UP*row.x,row.y,row.z,r.BRASS if row.y<.72 else r.INK)
				for side: int in [-1,1]:
					r.box(foot+Vector3(side*.39,2.24,.435),Vector3(.09,1.29,.11),r.BRASS)
				r.box(foot+Vector3(0,2.24,.46),Vector3(.55,1.14,.09),r.INK)
				r.oval(foot+Vector3(0,2.24,.52),Vector3(.21,.74,.11),Color("ae6fcb"))
				r.box(foot+Vector3.UP*2.2,Vector3(0.86,1.45,0.85),r.lane)
				r.box(foot+Vector3.UP*3.25,Vector3.ONE*0.68,r.BRASS,0.6)
				r.box(foot+Vector3(0,3.3,0.44),Vector3(0.47,0.08,0.06),r.accent)
		"yew","roots","arch":
			for j: int in range(-3,4):
				r.box(a+Vector3(j,3-abs(j)*0.6,0),Vector3(1.2,6-abs(j),1.7),Color("4e3037"))
				r.box(a+Vector3(j*1.5,6-abs(j)*0.55,0),Vector3(3,2,3),r.lane,0.7)
		"supply_post":
			# Position north of the marker so the south-facing camera sees the rack clearly.
			var rack: Vector3 = p+Vector3(0.55,0,-2.3)
			for side: int in [-1,1]:
				r.pipe(rack+Vector3(side*1.45,1.25,0),0.14,2.5,Color("5c3d2d"))
				r.pipe(rack+Vector3(side*1.45,2.45,0),0.19,0.16,r.BRASS)
				r.oval(rack+Vector3(side*1.45,2.15,0.28),Vector3(0.28,0.44,0.28),r.accent)
			r.box(rack+Vector3(0,2.52,0),Vector3(3.5,0.16,1.35),Color("355c47"))
			r.box(rack+Vector3(0,2.62,0),Vector3(3.62,0.06,1.45),r.BRASS)
			r.box(rack+Vector3(0,0.88,0),Vector3(2.9,0.14,0.95),Color("6f4b36"))
			for side: int in [-1,1]:
				r.box(rack+Vector3(side*1.45,0.44,0),Vector3(0.2,0.88,0.82),Color("4e3037"))
			r.Detail.crate(r,rack+Vector3(-2.35,0,0.1))
			r.Detail.barrel(r,rack+Vector3(2.3,0,0.1))
			var satchel: Node3D = Node3D.new()
			satchel.name = "DeliveredSatchel"
			satchel.position = rack+Vector3(0,0.95,0)
			r.add_child(satchel)
			var bag := MeshInstance3D.new()
			var bag_mesh := BoxMesh.new()
			bag_mesh.size = Vector3(0.82,0.52,0.48)
			bag.mesh = bag_mesh
			bag.material_override = r.scenery(Color("9a6234"))
			bag.position = Vector3(-0.38,0.26,0)
			satchel.add_child(bag)
			var strap := MeshInstance3D.new()
			var strap_mesh := BoxMesh.new()
			strap_mesh.size = Vector3(0.88,0.09,0.52)
			strap.mesh = strap_mesh
			strap.material_override = r.scenery(r.BRASS)
			strap.position = Vector3(-0.38,0.4,0)
			satchel.add_child(strap)
			for i: int in 2:
				var flask := MeshInstance3D.new()
				var cyl := CylinderMesh.new()
				cyl.top_radius = 0.09
				cyl.bottom_radius = 0.14
				cyl.height = 0.4
				flask.mesh = cyl
				flask.material_override = r.scenery(r.accent)
				flask.position = Vector3(0.36+i*0.36,0.2,0.04)
				satchel.add_child(flask)
			satchel.visible = GameState.flags.get("Druid_Supplies_Delivered",false)
		"echo","nave","choir","lanterns","false_king","crystal":
			for j: int in range(-6,7):
				var height: float = 5.8-abs(j)*0.55
				var post: Vector3 = a+Vector3(j*0.7,height/2,-1)
				r.pipe(post,0.28,height,r.BRASS)
				r.pipe(post+Vector3.UP*height/2,0.29,0.18,r.accent)
		"table","hearth","mallet","knives":
			r.box(a+Vector3.UP*0.55,Vector3(4,1.1,1.6),r.BRASS)
			r.box(a+Vector3.UP*1.13,Vector3(3,0.06,1.3),r.accent)
		"sovereign","challenge":
			var orbit: Node3D = Node3D.new()
			orbit.name = "DreamRing"
			orbit.hide()
			r.add_child(orbit)
			orbit.position = p
			var mesh: BoxMesh = BoxMesh.new()
			mesh.size = Vector3(0.32,0.48,0.32)
			mesh.material = r.surface(r.accent)
			for j: int in 46:
				var shard: MeshInstance3D = MeshInstance3D.new()
				shard.mesh = mesh
				orbit.add_child(shard)
				shard.position = Vector3.RIGHT.rotated(Vector3.UP,j*TAU/46)*6.8+Vector3.UP*(0.42+sin(j*0.68)*0.28)
				shard.rotation.z = j*0.33
			orbit.create_tween().set_loops().tween_property(orbit,"rotation:y",TAU,21.0).as_relative()

static func dreamscape(r: Variant) -> void:
	var space: MeshInstance3D = MeshInstance3D.new()
	space.name = "Somnium"
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(190,150)
	var sky: ShaderMaterial = ShaderMaterial.new()
	sky.shader = preload("res://scripts/Somnium.gdshader")
	plane.material = sky
	space.mesh = plane
	space.position.y = -0.01
	r.add_child(space)
	for i: int in 5:
		var orb: MeshInstance3D = MeshInstance3D.new()
		var globe: SphereMesh = SphereMesh.new()
		globe.radial_segments = 36
		globe.rings = 6
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.texture_repeat = false
		material.albedo_texture = load("res://assets/sprites/story/event%d.png"%[0,1,4,6,8][i])
		material.emission_enabled = true
		material.emission = Color("552775")
		material.rim_enabled = true
		material.rim = 1.0
		globe.material = material
		orb.mesh = globe
		orb.scale = Vector3.ONE*2.1
		orb.position = Vector3(-30+i*10,1.75,-11.5)
		r.add_child(orb)
		var drift: Tween = orb.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		drift.tween_property(orb,"position:y",2.45,1.6+i*0.3)
		drift.tween_property(orb,"position:y",1.75,1.6+i*0.3)
