extends "res://scripts/Terrace.gd"

const MEETING := [
	"Alek  /  Keep looking at the towers. The two men who followed you stopped at the fountain. They can't hear us over the water.",
	"Max  /  Three knots for three spouts. You used to pass me lunch money in that ribbon.",
	"Alek  /  This time it's the cage bill. Read the weights for the wyvern's return trip.",
	"Recon  /  An empty cage weighs six hundred pounds more than it did with the beast inside?",
	"Alek  /  I saw the handler bolt a second floor under it. The Iron Syndicate packed Aether-Core Crystals between the boards. Then they changed the draw to get us all out of the yard.",
	"Iziz  /  His key fits the freight lock. With the Royal Writ we can ask for the northbound register without getting arrested.",
	"Alek  /  Give this copy to Lady Elincia. The university keeps the original weights. If the rail clerk changes his numbers, she'll know.",
	"Max  /  Come on, Sir Alaine. You owe me a rematch. I'll settle for your share of the pudding."
]
const GREEN := Color("368361")
const HONEY := Color("e79a38")
const WOOD := Color("814731")
const MARBLE := Color("b69e86")

func _ready() -> void:
	foundations(["...=...","..===..",".==.==.","..===..","...=..."])
	lane = MARBLE
	box(Vector3(0,-.56,0),Vector3(56,1.,40),GREEN)
	for i: int in 80:
		var a := TAU*i/80.
		var pos := Vector3(8*sin(a),-.065,7*cos(a))
		beam(pos,Vector3(1.05,.09,3.55),a,MARBLE)
		for side: int in [-1,1]:
			beam(pos+Vector3(sin(a),.025,cos(a))*side*1.78,Vector3(.86,.08,.19),a,STONE)
	for side: int in [-1,1]:
		for i: int in 31:
			var x := (7.+i*.63)*side
			var z := sin(i*.22)*3.5
			beam(Vector3(x,-.078,z),Vector3(1.74,.097,3.35),-atan(cos(i*.22)*1.22*side),MARBLE)
		box(Vector3(0,-.072,side*13.6),Vector3(4,.1,13.3),MARBLE)
		for j: int in 3:
			var pos := Vector3(side*(12.+j*5),0,-11.-j)
			if j==0:
				willow(pos,6.5)
			else:
				tree(pos,6.8,HONEY)
			block_prop(pos,Vector3(1.,2.,1.))
			var other := Vector3(side*(10.+j*6),0,11.+j)
			tree(other,5.4+j*.45,GREEN if j%2 else HONEY)
			block_prop(other,Vector3(1.,2.,1.))
		for k: int in [-1,1]:
			lamp(Vector3(side*4,0,k*8))
			lamp(Vector3(side*14,0,k*4))
		lamp(Vector3(side*5,0,-18))
		for j: int in 56:
			var base := Vector3(side*rng.randf_range(6,25),0,rng.randf_range(6,18)*(-1 if j%2 else 1))
			for petal: int in 3:
				oval(base+Vector3(petal*.12,.13,.12*sin(j)),Vector3(.17,.21,.17),[HONEY,Color("e48183"),Color("fff1cc")][j%3])
	for i: int in range(-28,29):
		var p := Vector3(i,0,-19.8)
		pipe(p+Vector3.UP*.58,.054,1.16,INK,false,false)
		oval(p+Vector3.UP*1.29,Vector3(.16,.32,.16),BRASS)
		for side: int in [-1,1]:
			box(p+Vector3(.5,.58,0),Vector3(.062,1.36,.063),INK,.78*side)
		if i%4==0:
			box(p+Vector3.UP*.63,Vector3(.43,1.27,.43),MARBLE)
			box(p+Vector3.UP*1.28,Vector3(.56,.12,.56),BRASS)
	box(Vector3(0,1.08,-19.8),Vector3(56,.12,.15),BRASS)
	box(Vector3(0,.1,-19.8),Vector3(56,.21,.4),MARBLE)
	for side: int in [-1,1]:
		box(Vector3(side*27.9,.47,0),Vector3(.28,.95,40),INK)
		box(Vector3(side*27.9,1.,0),Vector3(.36,.13,40),BRASS)
	skyline()
	fountain()
	mark("park_exit","Upper wards",Vector3(0,0,17))
	mark("ribbon","Highest bench",Vector3(-7,0,-16))
	bench(points.ribbon)
	mark("gardeners","Druids' pavilion",Vector3(15,0,6))
	Scenery.actor(self,"gardeners",points.gardeners,"extras6")
	for x: int in [-2,2]:
		pipe(points.gardeners+Vector3(x,1.8,-2),.19,3.6,MARBLE)
	box(points.gardeners+Vector3(0,3.65,-2),Vector3(5,.19,2.1),GREEN)
	for side: int in [-1,1]:
		var key := "note_west" if side<0 else "note_east"
		mark(key,"Folded bench note",Vector3(side*23,0,3))
		bench(points[key])
	mark("lantern","Aether-Lantern / Save",Vector3(-6,0,12))
	lamp(points.lantern+Vector3.FORWARD)
	oval(points.lantern+Vector3(0,3.1,-1),Vector3(.46,.96,.46),Color("38ebdd"))
	mark("park_chest","Gardener's cache",Vector3(-22,0,9))
	Sites.chest(self,"park_chest",points.park_chest)
	if meeting_pending():
		mark("overlook","Alek • Willow overlook",Vector3(0,0,-16))
		Scenery.actor(self,"overlook",points.overlook,"alek")
	finish_map()
	preload("res://scripts/Residents.gd").populate(self)

func skyline() -> void:
	box(Vector3(0,-14,-48),Vector3(150,1,66),Color("798fb4"))
	mist(Vector3(0,-6,-37),Vector3(46,1.5,11),Color(.76,.84,.98,.29),128,4.3)
	for j: int in 25:
		var p := Vector3((j-12)*3.9,rng.randf_range(-4.,2.8),-25.-j%3*5)
		var r := rng.randf_range(.99,2.2)
		pipe(p-Vector3.UP*8,r,16,STONE,false,false)
		for tier: int in 4:
			pipe(p-Vector3.UP*tier*2.,r+.14,.21,BRASS,false,false)
			for w: int in [-1,0,1]:
				box(p+Vector3(w*r*.44,-1.-tier*2.,r),Vector3(.22,.85,.15),LIGHT)
		for k: int in 10:
			pipe(p+Vector3.UP*(.26+k*.37),r*(1.-k*.097),.42,Color("255166"),false,false)
		pipe(p+Vector3.UP*4.,.073,1.5,BRASS,false,false)
		if j%3==0:
			gear(p+Vector3(0,-1.2,r+.16),1.11)

func willow(p: Vector3,h: float) -> void:
	tree(p,h,GREEN)
	for j: int in 26:
		var a := TAU*j/26.
		var q := p+Vector3(2.19*sin(a),h*.46,2.16*cos(a))
		oval(q,Vector3(.42,2.5+sin(j)*1.2,.48),GREEN.lightened(.04*(j%5)),sin(a)*.18)

func fountain() -> void:
	block_prop(Vector3.ZERO,Vector3(5.9,1.4,5.9))
	disc(Vector3.UP*.23,3.15,.46,MARBLE)
	disc(Vector3.UP*.49,3,.12,BRASS)
	disc(Vector3.UP*.58,2.88,.09,Color("41bfc8"))
	pipe(Vector3.UP*1.43,.53,2.6,MARBLE)
	disc(Vector3.UP*2.35,1.26,.27,BRASS)
	gear(Vector3(0,3.14,0),.86)
	for i: int in 3:
		var flow := GPUParticles3D.new()
		var mat := ParticleProcessMaterial.new()
		mat.direction = Vector3.BACK.rotated(Vector3.UP,i*TAU/3.)
		mat.spread = 3.
		mat.initial_velocity_min = 2.3
		mat.initial_velocity_max = 2.6
		mat.gravity = Vector3.DOWN*8.
		mat.particle_flag_align_y = true
		flow.process_material = mat
		flow.position = Vector3.UP*2.53+mat.direction*.57
		var drop := SphereMesh.new()
		drop.radius = .064
		drop.height = .32
		drop.material = surface(Color("85f6ff"))
		flow.draw_pass_1 = drop
		flow.amount = 55
		flow.lifetime = .69
		flow.preprocess = 1.
		add_child(flow)

func bench(p: Vector3) -> void:
	p.z -= 1.41
	block_prop(p,Vector3(3,.92,.83))
	for side: int in [-1,1]:
		box(p+Vector3(side*1.28,.59,0),Vector3(.16,1.18,.71),INK)
	for j: int in 3:
		box(p+Vector3(0,.74+j*.22,-.38),Vector3(3,.19,.14),WOOD)
		box(p+Vector3(0,.51,j*.26-.26),Vector3(3,.12,.24),WOOD)
	box(p+Vector3(.54,.58,.19),Vector3(.4,.035,.25),Color("fff2bc"))

static func meeting_pending() -> bool:
	return SaveManager.progress==19 and not GameState.flags.has("CageBill")

func handle(g: Variant,key: String) -> bool:
	match key:
		"overlook":
			if meeting_pending():
				g.say(MEETING,record_bill.bind(g),2)
				g.camera.position = points.overlook+Vector3(0,1.2,-1.5)+g.camera.basis.z*39.
				g.Optics.focus(g.camera,points.overlook)
				g.camera.attributes.dof_blur_amount = .024
			else:
				g.say(["Alek  /  I'll see you at supper."],g.close,2)
		"note_west","note_east":
			var line := "Before the lifts, gardeners carried a sack of earth up the tower for each day of their apprenticeship." if key=="note_west" else "The fountain once fed three wards. When the pumps fell silent the gardeners shared their cistern with the quay."
			g.Journal.collect("The old lifts" if key=="note_west" else "Three spouts",line)
			g.say([line],g.close)
		"lantern":
			g.camp.slots()
		"park_chest":
			if GameState.flags.has(key):
				g.say(["The cache is empty."],g.close)
			else:
				GameState.flags[key] = true
				g.say([g.Loot.chest(41)],g.close)
		_: return false
	return true

func record_bill(g: Variant) -> void:
	GameState.flags.CageBill = true
	g.Journal.collect("False cage floor","Alek saw the Syndicate hide crystals under the cage. Compare his copy with the university weights. Meet the others for supper at the arena lift.")
	g.close()
	g.update_target()

