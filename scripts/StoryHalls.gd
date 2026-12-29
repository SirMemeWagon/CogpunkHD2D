extends "res://scripts/Terrace.gd"

const IVORY := Color("d8ceb3")
const RED := Color("8f2441")
const JADE := Color("38ebdd")
const TIMBER := Color("805039")
const COAL := Color("403744")
var iron := false
var masonry := IVORY

func _ready() -> void:
	iron = district==28
	masonry = COAL if iron else TIMBER if district==67 else IVORY
	foundations(["..X=X..","..===..","=======","..===..","..X=X.."])
	accent = Color("ff6925") if iron else JADE
	# Terrace foundations are collision only. Match their top at y = 0.
	box(Vector3(0,-.5,0),Vector3(56,1,40),COAL if iron else Color("9c846f") if district==67 else Color("aaa2a2"))
	for side: int in [-1,1]:
		for z: int in [-16,16]:
			var p := Vector3(side*8,0,z)
			block_prop(p,Vector3(8.28,4.6,8.28))
			box(p+Vector3.UP*2.3,Vector3(7.95,4.6,7.95),masonry)
			box(p+Vector3.UP*4.64,Vector3(8.25,.26,8.25),BRASS)
		for z: int in [-9,9]:
			column(Vector3(side*10,0,z))
			column(Vector3(side*14,0,z))
		for x: int in [-22,0,22]:
			var p := Vector3(x,0,side*19.6)
			box(p+Vector3.UP*2.6,Vector3(12,5.2,.72),masonry)
			for h: float in [.36,4.95]:
				box(p+Vector3.UP*h,Vector3(12,.24,1),BRASS)
		for z: int in range(-16,19,4):
			box(Vector3(side*27.6,1,z),Vector3(.48,2,4),masonry)
			box(Vector3(side*27.6,2,z),Vector3(.75,.17,4),BRASS)
			if z%8==0:
				lamp(Vector3(side*27,0,z))
	for x: int in [-23,-17,-3,3,17,23]:
		column(Vector3(x,0,-15))
	for x: int in [-20,0,20]:
		arc(Vector3(x,2.7,-15),3.,BRASS)
		gear(Vector3(x,5.8,-15),.83)
	var save := Vector3(-5,0,8)
	mark("lantern","Aether-Lantern / Save",save)
	lamp(save+Vector3.FORWARD)
	oval(save+Vector3(0,3.1,-1),Vector3(.46,.96,.46),JADE)
	if district in [8,53]:
		mark("strongbox","Supply chest",Vector3(18,0,14))
		Sites.chest(self,"strongbox",points.strongbox)
		mark("archive","Counterweight rubbing" if district==8 else "Pilgrim inscription",Vector3(-16,0,11))
		pipe(points.archive+Vector3(0,.56,-.86),.54,1.12,BRASS)
		gear(points.archive+Vector3(0,1.44,-.66),.62)
	match district:
		8: university()
		53: fort()
		28: forge_yard()
		67: tavern()
		68: banquet_hall()
	finish_map()

func arc(p: Vector3,r: float,c: Color) -> void:
	for j: int in 40:
		var a := (j+.5)*PI/40.
		box(p+Vector3(cos(a),sin(a),0)*r,Vector3(.31,r*.082,.46),c,a)

func column(p: Vector3) -> void:
	block_prop(p,Vector3(1.51,1,1.51))
	pipe(p+Vector3.UP*2.45,.53,4.9,masonry)
	for h: float in [.16,.43,4.53,4.81]:
		box(p+Vector3.UP*h,Vector3(1.64,.25,1.64),masonry)
		pipe(p+Vector3.UP*(h+.15),.79,.09,BRASS)
	for j: int in 8:
		pipe(p+Vector3.RIGHT.rotated(Vector3.UP,j*TAU/8)*.53+Vector3.UP*2.5,.057,3.7,BRASS)

func rug(p: Vector3,length: float,c: Color) -> void:
	box(p+Vector3.UP*.005,Vector3(4,.026,length),c)
	for side: int in [-1,1]:
		for width: float in [1.72,1.92]:
			box(p+Vector3(side*width,.022,0),Vector3(.062,.014,length),BRASS)

func hall(p: Vector3,c: Color) -> void:
	for side: int in [-1,1]:
		for j: int in 4:
			var q := p+Vector3(side*4.6,0,j*3.35)
			block_prop(q,Vector3(3,1,.95))
			box(q+Vector3.UP*.495,Vector3(3,.99,.95),TIMBER)
			box(q+Vector3.UP*1.04,Vector3(3.24,.1,1.14),c)
			for offset: int in [-1,1]:
				pipe(q+Vector3(offset,1.17,0),.24,.16,BRASS)
				pipe(q+Vector3(offset,1.40,0),.07,.38,LIGHT)

func university() -> void:
	mark("return","Spirehaven Quay",Vector3(0,0,16))
	mark("study","Lady Elincia",Vector3(0,0,-9))
	mark("library","Ancient Kingdom Archives",Vector3(20,0,0))
	mark("garden","Gala catering wing",Vector3(-20,0,0))
	mark("sky","Upper wards",Vector3(24,0,13))
	preload("res://scripts/FieldLandmarks.gd").observatory(self,points.study)
	if Scenery.elincia_in_spirehaven():
		Scenery.actor(self,"study",points.study,"elincia")
	else:
		labels.study.text = "Observatory • Field note"
	disc(Vector3.UP*.012,7.4,.075,BRASS)
	disc(Vector3.UP*.056,7.12,.052,Color("38627e"))
	for i: int in 5:
		var a := TAU*i/5.
		var p := Vector3(sin(a),0,cos(a))*4.8
		beam(p*.5+Vector3.UP*.101,Vector3(.12,.029,4.8),a,BRASS)
		disc(p+Vector3.UP*.122,.96,.06,BRASS)
		disc(p+Vector3.UP*.162,.79,.036,[RED,JADE,IVORY,STONE,LIGHT][i])
	disc(Vector3.UP*.139,1.47,.08,BRASS)
	for x: int in [16,20,24]:
		for z: int in [-11,11]:
			shelf(Vector3(x,0,z))
	hall(Vector3(-20,0,-5),RED)
	rug(Vector3(-20,0,0),18,RED)
	for i: int in 4:
		Detail.crate(self,Vector3(-23,0,10+i*1.45))
	if SaveManager.progress==9:
		var spy: Variant = preload("res://scenes/characters/PartyMember3D.tscn").instantiate()
		spy.name = "UndercoverMax"
		add_child(spy)
		spy.position = Vector3(-19,0,-2)
		spy.locked = true
		preload("res://scripts/Art.gd").apply(spy,PartyManager.stats(2))

func shelf(p: Vector3) -> void:
	block_prop(p,Vector3(3.9,4,.9))
	box(p+Vector3.UP*2,Vector3(3.9,4,.68),TIMBER)
	for n: int in 5:
		box(p+Vector3.UP*(.12+n*.8),Vector3(4,.12,1.08),BRASS)
		for j: int in 13:
			var h := rng.randf_range(.4,.67)
			box(p+Vector3((j-6)*.28,.18+n*.8+h*.5,.4),Vector3(.26,h,.28),[RED,INK,STONE,TIMBER,Color("2d6763")][rng.randi_range(0,4)])

func fort() -> void:
	mark("gate_light","Border road",Vector3(-20,0,8))
	mark("knight","Choir examiner" if SaveManager.progress<151 else "Emberbrook paladin",Vector3(0,0,-5))
	mark("nave","Sanctuary doors",Vector3(20,0,-10))
	Scenery.actor(self,"knight",points.knight,"npc2" if SaveManager.progress<151 else "finale11")
	rug(Vector3.ZERO,34,Color("364789"))
	hall(Vector3(20,0,-5),IVORY)
	for side: int in [-1,1]:
		for z: int in [-10,-3,4,11]:
			column(Vector3(side*6.8,0,z))
			lamp(Vector3(side*5.7,0,z))
			box(Vector3(side*6.8,3.31,z+.71),Vector3(1.1,2.73,.08),RED)
			box(Vector3(side*6.8,3.4,z+.77),Vector3(.52,.52,.07),BRASS,PI/4)
		pipe(Vector3(side*2,1,-10),.91,2,IVORY)
		Scenery.blaze(self,Vector3(side*2,2,-10))
	for j: int in range(-8,9):
		var h := 7.-absf(j)*.43
		pipe(Vector3(j*.66,h*.5,-13),.29,h,BRASS)
		pipe(Vector3(j*.66,h,-13),.31,.12,LIGHT)
	for i: int in 6:
		Detail.crate(self,Vector3(-24+2*(i%3),0,12+2*(i/3)))
	mist(Vector3(-19,.16,-11),Vector3(8,.1,6),Color(.73,.87,1,.26),68,.72)

func forge_yard() -> void:
	mark("brother","Foundry gate",Vector3(0,0,14))
	mark("switchyard","Relief train / Switches",Vector3(0,0,3))
	if SaveManager.progress==78:
		mark("gun_relay","Red loader relay",Vector3(16,0,1))
		mark("brakes","West brake stand",Vector3(-16,0,1))
		for x: int in [-16,16]:
			var p := Vector3(x,0,-.6)
			pipe(p+Vector3.UP*.78,.34,1.56,COAL)
			gear(p+Vector3(0,1.52,.25),.69)
			oval(p+Vector3.UP*2.24,Vector3.ONE*.52,RED if x>0 else JADE)
		if GameState.flags.get("Inquiry203",{}).get("phase",0) in [3,5]:
			signal_cut()
	mark("grafts","Grafting floor",Vector3(-20,0,0))
	mark("crown","Soul engine",Vector3(0,0,-10))
	mark("escape","Forge ramp",Vector3(23,0,9))
	Scenery.actor(self,"switchyard",points.switchyard,"extras5")
	for x: int in [-20,0,20]:
		var p := Vector3(x,0,-16)
		box(p+Vector3.UP*2.2,Vector3(6,4.4,1.4),INK)
		box(p+Vector3(0,1.6,.78),Vector3(4,3.2,.16),LIGHT)
		for j: int in range(-3,4):
			pipe(p+Vector3(j*.61,1.68,1),.09,3.36,COAL)
		Scenery.blaze(self,p+Vector3.BACK*1.35)
		mist(p+Vector3.UP*3,Vector3(3,1,1),Color(.57,.28,.19,.35),48,.66)
	for side: int in [-1,1]:
		for j: int in range(-12,13):
			box(Vector3(j*2,.015,side*6),Vector3(.48,.06,2.7),TIMBER)
		for dz: int in [-1,1]:
			box(Vector3(0,.075,side*6+dz),Vector3(53,.09,.14),STONE)
	for x: int in [-23,-16,15,22]:
		var p := Vector3(x,0,-6)
		block_prop(p,Vector3(6.3,2,3))
		box(p+Vector3.UP*1.2,Vector3(6.2,.52,3),COAL)
		box(p+Vector3.UP*1.5,Vector3(6.35,.16,3.12),BRASS)
		for wheel: int in [-2,2]:
			gear(p+Vector3(wheel,.73,1.49),.76)
		for j: int in [-1,0,1]:
			Detail.crate(self,p+Vector3(j*1.67,1.57,0))
	gear(Vector3(0,3,-12.4),2.6)
	for x: int in [-3,3]:
		pipe(Vector3(x,1,1),.22,2,BRASS)
		oval(Vector3(x,2,1),Vector3.ONE*.68,RED if x<0 and not GameState.flags.has("ReliefTrain") else JADE)

func signal_cut() -> void:
	labels.gun_relay.text = "Loaders isolated"
	markers.gun_relay.hide()
	AudioManager.play("steam")

func tavern() -> void:
	mark("quay","Spirehaven Quay",Vector3(0,0,14))
	mark("edge","Hearth table",Vector3(0,0,-6))
	mark("host","Mama B / Rest",Vector3(20,0,0))
	Scenery.actor(self,"host",points.host,"npc3")
	hall(Vector3(-20,0,-6),TIMBER)
	hall(Vector3(20,0,-6),RED)
	rug(Vector3.ZERO,24,RED)
	var table := Vector3(0,0,-7.76)
	box(table+Vector3.UP*.9,Vector3(4,.17,1.4),TIMBER)
	block_prop(table,Vector3(4,1,1.4))
	for side: int in [-1,1]:
		pipe(table+Vector3(side*1.6,.43,0),.19,.86,BRASS)
		pipe(table+Vector3(side*1.25,1.16,0),.14,.35,BRASS)
		pipe(table+Vector3(side*.62,1.,.16),.32,.045,IVORY)
	box(table+Vector3.UP*1.006,Vector3(.83,.04,.68),IVORY)
	Scenery.actor(self,"witness",Vector3(2.65,0,-6),"extras6" if SaveManager.progress==87 else "npc0")
	for x: int in [-7,7]:
		for z: int in [-6,2,10]:
			Detail.barrel(self,Vector3(x,0,z))
			lamp(Vector3(x,0,z-1.2))
	for x: int in [-4,4]:
		shelf(Vector3(x,0,-11))
		lamp(Vector3(x,0,-9))
	box(Vector3(0,2.5,-12),Vector3(5,5,2),STONE)
	box(Vector3(0,1.2,-10.86),Vector3(3,2.4,.3),INK)
	Scenery.blaze(self,Vector3(0,0,-10.35))
	for x: int in [-23,-17,17,23]:
		for j: int in 4:
			Detail.barrel(self,Vector3(x,0,10+j*1.5))

func banquet_hall() -> void:
	mark("lift","Grand Arena Lift",Vector3(0,0,14))
	mark("table","Banquet table",Vector3(0,0,-5))
	if Scenery.alek_in_spirehaven():
		mark("alek","Sir Alek Alaine",Vector3(-7,0,-5))
		Scenery.actor(self,"alek",points.alek,"alek")
	if Scenery.elincia_in_spirehaven():
		mark("elincia","Lady Elincia",Vector3(7,0,-5))
		Scenery.actor(self,"elincia",points.elincia,"elincia")
	mark("musicians","Gala musicians",Vector3(-20,0,8))
	Scenery.actor(self,"musicians",points.musicians,"gala_quartet")
	rug(Vector3.ZERO,28,RED)
	hall(Vector3(-20,0,-6),RED)
	hall(Vector3(20,0,-6),IVORY)
	var feast := Vector3(0,0,-8.5)
	block_prop(feast,Vector3(10,1.1,2.2))
	box(feast+Vector3.UP*.51,Vector3(9.8,1.02,2.0),TIMBER)
	box(feast+Vector3.UP*1.08,Vector3(10.1,.12,2.25),IVORY)
	box(feast+Vector3.UP*1.15,Vector3(9.8,.04,.75),RED)
	for x: int in [-4,-2,0,2,4]:
		pipe(feast+Vector3(x,1.22,0),.32,.1,BRASS)
		oval(feast+Vector3(x,1.42,0),Vector3(.42,.36,.42),Color("f3d5a5") if x==0 else IVORY)
		pipe(feast+Vector3(x,1.32,.72),.08,.36,BRASS)
		oval(feast+Vector3(x,1.57,.72),Vector3(.18,.26,.18),LIGHT)
	for side: int in [-1,1]:
		for x: int in [-12,12]:
			lamp(Vector3(x,0,side*8))
		oval(Vector3(side*9,4.2,-21),Vector3(1.1,.55,.55),LIGHT)
	mist(Vector3(0,2.8,-22.5),Vector3(24,2.5,2.0),Color(.82,.86,1,.22),52,.85)
