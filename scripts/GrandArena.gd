extends "res://scripts/Terrace.gd"

const PIT := Vector3(0,0,-8)
const ROUNDS := [[140,140,141],[142,143,143],[144,145]]
const DRAW := [
	"I   /   Two Cinder-Fanged Dire Hounds and an Aether-Spitter Basilisk. Stop its blinding spit first.",
	"II   /   Armored Steam-Juggernaut and two Spark-Gremlins. Break its windup with Water or Lightning before the gremlins hasten it.",
	"III   /   Crimson-Crested Wyvern and its Iron Syndicate handler. Take out the handler to strip its cover."
]
const INTRO := [
	"Alek  /  Max! Still walking into a punch to get inside the guard? Alek Alaine, Cobalt Cloud. We've shared a few bruises.",
	"Max  /  Three years running. This year I'll take the singles title off you.",
	"Alek  /  Saw your lot carry a man out of the Underforge with half a street after you. I could use that nerve.",
	"Alek  /  See the old tack holes? Our brackets moved twice. Every team that asked about the freight lift now fights while the carts go through.",
	"Recon  /  The Iron Syndicate sets the draw?",
	"Alek  /  Quiet. The bookie by the gate reads lips. I'll get the original cage bill while you're down there. Watch for a blue ribbon."
]
var bars := Node3D.new()
var fans: Array[Sprite3D] = []
var released := false
var earnings := ""
var crowd := AudioStreamPlayer.new()

# A short swell of overlapping crowd vowels and applause on a local voice.
func cheer() -> void:
	if DisplayServer.get_name()=="headless" or AudioManager.levels.ambient==0:
		return
	if crowd.stream==null:
		var clip := AudioStreamWAV.new()
		clip.mix_rate = 16000
		clip.format = AudioStreamWAV.FORMAT_16_BITS
		var bytes := PackedByteArray()
		bytes.resize(64000)
		var noise := RandomNumberGenerator.new()
		noise.seed = 846
		var low := 0.
		var body := 0.
		for i: int in 32000:
			var t := i/16000.
			var hiss := noise.randf_range(-1.,1.)
			low = lerpf(low,hiss,.12)
			body = lerpf(body,low,.27)
			var sound := (low-body)*2.4+body
			for j: int in 6:
				var pitch := 240.+j*41.+25.*sin(t*6.+j*4.)
				sound += .042*sin(TAU*t*pitch+j)*sin(3.*t+j)
			var envelope := smoothstep(0.,.18,t)*(1.-smoothstep(.7,2.,t))
			bytes.encode_s16(i*2,clampi(roundi(sound*envelope*23000),-32767,32767))
		clip.data = bytes
		crowd.stream = clip
	crowd.volume_db = -13.+linear_to_db(AudioManager.levels.ambient*.01)
	crowd.play()


func _ready() -> void:
	add_child(crowd)
	foundations(["X...X","X.=.X","X...X","XX=XX","X...X","X.=.X","XXXXX"])
	box(Vector3(0,-.32,0),Vector3(42,.54,58),STONE)
	disc(PIT-Vector3.UP*.22,15,.37,INK)
	disc(PIT-Vector3.UP*.15,12.35,.26,BRASS)
	disc(PIT-Vector3.UP*.08,11.82,.14,Color("d2a366"))
	# Block the curved banks with stepped colliders shared by the navigation mesh.
	for side: int in [-1,1]:
		for j: int in range(1,6):
			var x := j*2.+1.
			var edge := sqrt(144.-x*x)
			for bank: int in [-1,1]:
				if bank==1 and j==1:
					continue
				block_prop(PIT+Vector3(side*x,0,bank*(edge+12.)*.5),Vector3(2.,3.,12.-edge))
	for j: int in 64:
		var a := TAU*j/64.
		var ray := Vector3.BACK.rotated(Vector3.UP,a)
		beam(PIT+ray*10.3,Vector3(1.,.014,.28),a,BRASS)
		if absf(ray.x)<.25 or ray.z>.72:
			continue
		for tier: int in 3:
			var pos := PIT+ray*(13.+tier*1.65)
			var h := 1.55+tier*1.48
			beam(pos+Vector3.UP*h*.5,Vector3(1.76,h,1.78),a,STONE)
			beam(pos+Vector3.UP*h,Vector3(1.76,.16,1.85),a,BRASS)
			var fan := Sprite3D.new()
			var cell := AtlasTexture.new()
			cell.atlas = preload("res://assets/sprites/story/citizens.png")
			var slot := rng.randi_range(0,11)
			cell.filter_clip = true
			cell.region = Rect2(slot%4*384,floori(slot/4.)*341,384,341)
			fan.texture = cell
			fan.pixel_size = .0056
			fan.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
			fan.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
			fan.shaded = true
			fan.position = pos+Vector3.UP*(h+1.)
			add_child(fan)
			fans.append(fan)
		if j%5==0:
			var post := PIT+ray*11.8
			pipe(post+Vector3.UP*2.,.42,4.,STONE)
			pipe(post+Vector3.UP*4.1,.68,.39,BRASS)
			oval(post+Vector3.UP*4.56,Vector3(.82,1.2,.82),LIGHT)
			mist(post+Vector3.UP*4.75,Vector3.ONE*.18,Color(.95,.76,.56,.3),14,.4)
	for side: int in [-1,1]:
		for z: int in [-19,4]:
			pipe(Vector3(3.75*side,2.85,z),.62,5.7,STONE)
			pipe(Vector3(3.75*side,5.82,z),.83,.42,BRASS)
		var spot := SpotLight3D.new()
		spot.position = PIT+Vector3(5*side,10,-5)
		spot.light_color = Color("ffc27a") if side==1 else Color("a7dbff")
		spot.spot_range = 22
		spot.spot_angle = 29
		spot.light_energy = 5.
		add_child(spot)
		spot.look_at(PIT)
		for j: int in 6:
			box(Vector3(side*(4.6+j*1.25),1.6,5),Vector3(1.25,3.2,.83),STONE)
			box(Vector3(side*(4.6+j*1.25),3.3,5),Vector3(1.27,.22,1),BRASS)
		lamp(Vector3(side*3.6,0,9))
	add_child(bars)
	bars.name = "BeastGate"
	bars.position = PIT+Vector3(0,0,-11)
	box(bars.position+Vector3(0,3,-.72),Vector3(7,6,.45),INK)
	box(bars.position+Vector3.UP*5.55,Vector3(7.6,.72,.9),BRASS)
	gear(bars.position+Vector3(0,5.72,.54),.98)
	for i: int in range(-7,8):
		bar(Vector3(i*.44,2.55,0),Vector3(.15,5.1,.22))
	for j: int in 3:
		bar(Vector3(0,.52+2.*j,.12),Vector3(6.8,.24,.17))
	foyer()
	mark("final","Grand Pit",PIT)
	if GameState.flags.get("Crownspire_Closed",false):
		open_banquet()
	finish_map()

func bar(p: Vector3,size: Vector3) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = p
	part.material_override = surface(BRASS)
	bars.add_child(part)

func foyer() -> void:
	box(Vector3(0,-.11,16),Vector3(24,.2,24),Color("82634e"))
	box(Vector3(0,-.015,12),Vector3(4,.026,16),Color("99334c"))
	for side: int in [-1,1]:
		var x := side*11.
		box(Vector3(x,2.4,16),Vector3(.86,4.8,16),STONE)
		for z: int in [10,16,21]:
			pipe(Vector3(x,2.7,z),.65,5.4,STONE)
			lamp(Vector3(x-side,0,z))
		for j: int in 5:
			box(Vector3(side*(5+j*.7),1.3,6.72),Vector3(.13,2.6,.14),BRASS,.14)
			box(Vector3(side*(5+j*.7),1.8,6.78),Vector3(.58,.13,.18),LIGHT)
		box(Vector3(side*6.5,.92,6.68),Vector3(4,.22,.42),INK)
	mark("foyer","Upper wards",Vector3(0,0,18))
	mark("board","Tournament draw",Vector3(-6,0,13))
	box(Vector3(-6,1.42,11.48),Vector3(4.3,2.84,.41),BRASS)
	box(Vector3(-6,1.42,11.73),Vector3(3.94,2.52,.15),INK)
	for j: int in 3:
		box(Vector3(-7.2+j*1.2,1.55,11.84),Vector3(.9,1.58,.05),Color("ebcb94"),.08*j)
	block_prop(Vector3(-6,0,11.48),Vector3(4.4,3,.66))
	if Scenery.alek_in_spirehaven():
		mark("alek","Alek Alaine",Vector3(0,0,12))
		Scenery.actor(self,"alek",points.alek,"alek")
	mark("supplies","Pit outfitter",Vector3(6,0,13))
	Scenery.actor(self,"supplies",points.supplies,"cast8")
	box(Vector3(6,.47,12),Vector3(3.5,.94,.84),Color("743b30"))
	block_prop(Vector3(6,0,12),Vector3(3.5,.94,.84))
	mark("medic","Arena infirmary",Vector3(-7,0,18))
	Scenery.actor(self,"medic",points.medic,"cast10")
	mark("lantern","Aether-Lantern • Save",Vector3(7,0,18))
	lamp(Vector3(7,0,16.6))
	gear(Vector3(7,1.35,16.9),.72)

func open_banquet() -> void:
	if not points.has("banquet"):
		mark("banquet","Cloudwalk banquet lift",Vector3(0,0,6))

func _process(delta: float) -> void:
	super(delta)
	for j: int in fans.size():
		fans[j].offset.y = (50. if fighting or released else 11.)*absf(sin(marker_time*5.+j*2.7))

func handle(g: Variant,key: String) -> bool:
	match key:
		"board": g.say(DRAW,g.close)
		"medic":
			PartyManager.rest()
			g.sync()
			g.say(["Medic  /  Everyone's patched up. You're clear to fight."],g.close)
		"supplies": g.camp.shop(false)
		"lantern": g.camp.slots()
		"alek":
			if SaveManager.progress in [16,17,18] and not GameState.flags.has("AlekDraw"):
				GameState.flags.AlekDraw = true
				g.inquiry.refresh()
				g.Journal.collect("Changed brackets","Alek will copy the cage bill while we fight. Watch for blue silk.")
				g.say(INTRO,g.close,2)
			else:
				g.say(["Alek  /  A fighter watches the other man's feet. A good second watches the gate."],g.close,2)
		"final":
			if SaveManager.progress!=18:
				g.say(["Marshal  /  The team draw "+("is over." if SaveManager.progress>18 else "opens after the scavenger hunt.")],g.close)
			elif not GameState.flags.has("AlekDraw"):
				g.say(["Marshal  /  Alek needs a word in the foyer first."],g.close)
			else:
				var n: int = GameState.flags.get("PitWins",0)
				g.say(["Marshal  /  "+DRAW[n]],release.bind(g,n))
		"foyer":
			if SaveManager.progress==16 and not GameState.flags.has("AlekDraw"):
				g.say(["Max  /  That's Alek by the board. Let's see why he's waving us over."],g.close)
			else:
				return false
		_: return false
	return true

func release(g: Variant,n: int) -> void:
	released = true
	cheer()
	g.panel("gate")
	g.camera.attributes.dof_blur_amount = .022
	g.place(PIT+Vector3(-2,0,1))
	g.camera.position = g.field_camera(PIT)
	AudioManager.play("steam")
	var lift := create_tween().set_parallel()
	lift.tween_property(bars,"position:y",4.9,.54)
	lift.tween_property(g.camera,"position",g.field_camera(PIT+Vector3.FORWARD*5),.54)
	await lift.finished
	g.start_fight(ROUNDS[n][0],"arena")

func march(g: Variant) -> void:
	var walk := create_tween().set_parallel()
	for i: int in g.pack.size():
		var foe: Variant = g.pack[i]
		if foe.atb.stats.id==144 and not ResourceLoader.exists(foe.atb.stats.sheet_path):
			var ink: ShaderMaterial = foe.sprite.material_override.duplicate()
			ink.set_shader_parameter("crimson",true)
			foe.sprite.material_override = ink
		foe.position = PIT+Vector3(i-1,0,-10)
		foe.animate("walk")
		walk.tween_property(foe,"position",PIT+Vector3(2.5+absf(i-1),0,(i-1)*2.),.82)
	walk.tween_property(bars,"position:y",0.,.42).set_delay(.42)
	walk.tween_property(g.camera,"position",g.field_camera(PIT),.82)
	await walk.finished
	released = false
	g.close()
	g.engage()

func won_round(g: Variant) -> void:
	cheer()
	var n: int = GameState.flags.get("PitWins",0)+1
	GameState.flags.PitWins = n
	g.Journal.collect("Grand Pit • "+str(n),DRAW[n-1])
	if n<3:
		g.say([earnings+"   /   Round won. The gate stays shut until you return to the pit mark. The infirmary and outfitter are in the foyer.",DRAW[n]],g.close)
	else:
		PartyManager.gold += 1200
		g.Loot.add(512,1)
		g.Loot.add(13,1)
		GameState.flags.RoyalWrit = true
		g.say([earnings,"Team champions   /   1,200 G • Spirehaven Champion's Crest • Hydraulic Piston-Knuckles"],g.begin_event)
