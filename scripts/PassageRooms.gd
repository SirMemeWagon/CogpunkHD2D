extends "res://scripts/Region.gd"

# Title, mechanism, first control, second control, chamber, loot, encounter pool, field note
const WINGS := {
	13:["Underforge • Valve Works","steam","Vent the west boiler","Lower the chain bridge","Syndicate Vault",19,[3,4],"The pressure gauge stops at the red mark. The second winch is across the cooling channel."],
	45:["Whisperwood • Fox Paths","fox","Light the root shrine","Follow the fox to the bough shrine","Riders’ Hollow",11,[5,6],"Sylvaris carved a fox here. Its nose points to the next lantern."],
	63:["Kokoro no Jundi • Inari Shrine","fox","Wake the stone fox","Kindle the spirit lantern","Statue of Inari",41,[5,6],"Lady Momose left two offerings. One for the fox that guards the village, one for the fox that guides the lost."],
	79:["Ironwall • The Breach","siege","Release the gate chains","Clear the breach","Inner Rampart",17,[105,7],"The invaders have chained the portcullis from within. The guard left a lever on the far parapet."],
	91:["Crystal Smuggling Vault","steam","Seal the leaking powder chute","Disconnect the detonator","Powder Magazine",21,[3,114],"These crates bear the same cuts as the Aether-Core charges. Close the chute before touching the fuse."],
	100:["Cinderreach • Lost Platforms","rail","Light the platform lamp","Route the relief carriage","Willow’s Platform",23,[6,9],"A familiar melody answers the whistle. A bard is guiding the stranded passengers."],
	105:["Cinderreach • Signal Tower","rail","Unlock the points","Reverse the ghost train","Haunted Turntable",41,[9,6],"The signal shows two trains on one track. Throw the far switch to draw the dead onto the turntable."],
	114:["Mountain Forge • Mechan Core","siege","Stop the stamping press","Release the furnace lock","Sovereign’s Engine",33,[8,9],"The casting plates carry the names of Mechan soldiers. A red lever controls the final press."],

	172:["Nightmare Sanctum • Last Ascent","dream","Anchor the waking world","Unwind the dream bridge","Throne of Noctharos",42,[9,8],"Seven voices return from the dark. Follow the ones that remember your name."]
}
const FILES := {
	13:"Underforge_ValveWorks",
	45:"Whisperwood_FoxPaths",
	63:"Kokoro_InariShrine",
	79:"Ironwall_Breach",
	91:"Syndicate_PowderVault",
	100:"Cinderreach_LostPlatforms",
	105:"Cinderreach_SignalTower",
	114:"MountainForge_MechanCore",
	172:"NightmareSanctum_LastAscent"
}
@export var wing_key: int = -1
var plan: Array
var flag: String
var axis: int
var family: String
var bridge_parts: Array = []

func step() -> int:
	return GameState.flags.get(flag,0)
func guide() -> String:
	return ["first","second","portal"][step()]
func spawn() -> Vector3:
	return Vector3(-40,0.02,0)
func _ready() -> void:
	var active_key: int = wing_key if wing_key>=0 else SaveManager.progress
	plan = WINGS.get(active_key,WINGS[13])
	family = plan[1]
	if family=="fox":
		floor_art = Paint.zone("mossy_shrine")
	flag = "Passage_"+str(active_key)
	axis = -1 if active_key%2 else 1
	rng.seed = 610+active_key
	half = Vector2i(6,3)
	accent = Color("62eaff")
	ground = {"rail":Color("465873"),"steam":Color("634034"),"siege":Color("593533"),"fox":Color("426045"),"dream":Color("402457")}[family]
	lane = ground.lightened(0.23)
	water = Color("a63e16") if family in ["steam","siege"] else Color("172644")
	var terrain := preload("res://scripts/Terrain.gd").new()
	for z: int in range(-3,4):
		var row := ""
		for x: int in range(-6,7):
			var kind := "."
			if family=="fox" and Vector2i(x,z) in [Vector2i(-4,-axis),Vector2i(0,0),Vector2i(4,-axis)]:
				kind = "X"
			elif family=="dream" and Vector2i(x,z) in [Vector2i(-3,-axis),Vector2i(0,axis),Vector2i(1,axis),Vector2i(4,2)]:
				kind = "~"
			elif family=="siege" and Vector2i(x,z) in [Vector2i(-4,axis),Vector2i(-1,-axis),Vector2i(4,axis)]:
				kind = "X"
			elif absi(z)==3 or absi(x)==6:
				kind = "X"
			elif absi(x)==2:
				kind = "B" if z*axis==-signi(x) else "~"
			elif absi(z)==2 and (x==-4 or x==1 or x==3):
				kind = "X"
			elif z==0 or absi(z)==1:
				kind = "="
			row += kind
		rows.append(row)
	for z: int in range(-3,4):
		for x: int in range(-6,7):
			var k := tile(x,z)
			var p := Vector3(x,0,z)*8
			if k=="B":
				var no := 0 if x<0 else 1
				var slab := MeshInstance3D.new()
				var mesh := Masonry.block(Vector3(8,0.34,7.98))
				slab.mesh = mesh
				slab.material_override = scenery(BRASS if family!="dream" else Color("9266dc"))
				slab.position = p+Vector3.DOWN*(0.17 if step()>no else 3.2)
				add_child(slab)
				var gate := wall(p+Vector3.UP,Vector3(7.3,4,7.25))
				gate.collision_layer = 0 if step()>no else 1
				bridge_parts.append([no,slab,gate])
				for side: int in [-1,1]:
					box(p+Vector3(0,0.35,side*3.89),Vector3(8,0.22,0.22),BRASS)
				continue
			if k in ["X","~"]:
				wall(p+Vector3.UP,Vector3(7.2,5,7.2))
				if k=="X":
					backdrop(p)
				continue
			if x>=3:
				Paths.deck(self,p,k)
				continue
			terrain.add_cell(self,x,z,k,false)
			if family=="rail":
				for j: int in 10:
					box(p+Vector3(-3.6+j*0.8,0.02,0),Vector3(0.18,0.05,2.5),INK)
				for side: int in [-1,1]:
					box(p+Vector3(0,0.085,side*0.85),Vector3(8,0.12,0.12),BRASS)
	terrain.finish(self)
	wall(Vector3.DOWN*0.54,Vector3(104,1,56))
	box(Vector3.DOWN*3.75,Vector3(170,0.6,112),water)
	mark("leave","Return",spawn())
	mark("first",plan[2],Vector3(-27,0,axis*8))
	mark("second",plan[3],Vector3(6,0,-axis*8))
	mark("loot","Supply chest",Vector3(-7,0,axis*14))
	mark("lantern","Aether-Lantern • Rest / Save",Vector3(32,2,0))
	mark("portal",plan[4],Vector3(39,2,0))
	Sites.chest(self,"loot",points.loot)
	if GameState.flags.has(flag+"_loot"):
		lids.loot.rotation.x = -1.94
	for key: String in ["first","second","lantern","portal","leave"]:
		var p: Vector3 = points[key]+Vector3.FORWARD*1.85
		if key=="portal" and family=="rail":
			continue
		if key in ["portal","leave"]:
			for side: int in [-1,1]:
				pipe(p+Vector3(side*2,1.9,0),0.31,3.8,BRASS)
			box(p+Vector3.UP*3.86,Vector3(5.6,0.38,0.9),Color("ac3234") if family=="fox" else BRASS)
			box(p+Vector3.UP*4.24,Vector3(6.5,0.4,1.3),INK)
		elif key=="lantern":
			pipe(p+Vector3.UP*0.6,0.45,1.2,BRASS)
			oval(p+Vector3.UP*1.72,Vector3(0.82,1.3,0.82),Color("71fbff"))
			for j: int in 4:
				var a := j*PI/2
				pipe(p+Vector3(cos(a)*0.45,1.75,sin(a)*0.45),0.055,1.4,BRASS)
			pipe(p+Vector3.UP*2.47,0.55,0.16,BRASS)
			var glow := OmniLight3D.new()
			glow.light_color = accent
			glow.light_energy = 6
			glow.omni_range = 7
			glow.position = p+Vector3(0,2,0.85)
			add_child(glow)
		elif family=="fox":
			oval(p+Vector3.UP*0.82,Vector3(1,1.65,0.94),Color("e6dfba"))
			oval(p+Vector3.UP*1.65,Vector3(1.4,0.93,1),Color("e6dfba"))
			for side: int in [-1,1]:
				oval(p+Vector3(side*0.43,2.1,0),Vector3(0.37,0.8,0.29),BRASS,-side*0.35)
				oval(p+Vector3(side*0.25,1.67,0.48),Vector3(0.16,0.16,0.1),INK)
		else:
			box(p+Vector3.UP*0.65,Vector3(1.15,1.3,1),INK)
			gear(p+Vector3(0,1.26,0.58),0.81)
		lamp(p+Vector3.LEFT*2.8)
	if family in ["steam","siege"]:
		for x: int in range(22,46,4):
			box(Vector3(x,3,-5),Vector3(3.95,2,0.55),INK)
			pipe(Vector3(x,4.4,-5),0.45,5.3,BRASS)
			gear(Vector3(x+1,4.6,-4.75),0.91)
			block_prop(Vector3(x,2,-5),Vector3(3.95,4,0.6))
	if family=="rail":
		for side: int in [-1,1]:
			for i: int in 12:
				box(Vector3(34+i*0.8,2.04,side*0.8),Vector3(0.79,0.07,0.14),BRASS)
		for i: int in 32:
			var angle := i*TAU/32
			box(Vector3(39+cos(angle)*3.7,2.1,sin(angle)*3.7),Vector3(0.73,0.18,0.73),BRASS)
	decorate_wing(active_key)
	flush()
	preload("res://scripts/StreetNavigation.gd").build(self)

func decorate_wing(id: int) -> void:
	match id:
		13:
			# Underforge Valve Works: overhead pressure manifold & cooling drums
			for x: int in [-34,-10,20]:
				pipe(Vector3(x,3.2,-18),0.65,4.2,BRASS)
				gear(Vector3(x,1.9,-17.1),0.95)
				Detail.barrel(self,Vector3(x-2.4,0,-15.5))
		45:
			# Whisperwood Fox Paths: vermilion shrine gates framing the route
			for x: int in [-28,12,28]:
				for side: int in [-1,1]:
					pipe(Vector3(x,2.1,side*3.9),0.26,4.2,Color("a52e34"))
				box(Vector3(x,4.25,0),Vector3(0.5,0.45,9.4),Color("a52e34"))
				box(Vector3(x,4.68,0),Vector3(0.65,0.22,10.4),INK)
		63:
			# Kokoro Inari Shrine: cherry canopy & twin sanctuary lanterns
			for x: int in [-30,10,36]:
				tree(Vector3(x,0,-15),5.6,Color("d87d9c"))
			for side: int in [-1,1]:
				pipe(Vector3(34,1.1,side*5.2),0.36,2.2,STONE)
				oval(Vector3(34,2.45,side*5.2),Vector3(0.65,0.85,0.65),Color("79ffcf"))
		79:
			# Ironwall The Breach: rampart battlements & siege banners
			for x: int in [-32,-4,28]:
				box(Vector3(x,1.6,-15),Vector3(4.5,3.2,1.1),STONE)
				box(Vector3(x,3.55,-14.3),Vector3(1.15,2.4,0.08),Color("8f2441"))
				gear(Vector3(x,3.6,-14.15),0.46)
		91:
			# Crystal Smuggling Vault: glowing crystal crates & containment chutes
			for x: int in [-32,-8,14]:
				Detail.crate(self,Vector3(x,0,-14.2))
				oval(Vector3(x+1.4,0.72,-14.2),Vector3(0.52,1.1,0.52),Color("63f0ff"))
				Detail.barrel(self,Vector3(x-1.4,0,-14.2))
		100:
			# Cinderreach Lost Platforms: platform arches & hanging station lamps
			for x: int in [-32,-8,26]:
				for side: int in [-1,1]:
					pipe(Vector3(x,2.3,side*4.6),0.2,4.6,INK)
				box(Vector3(x,4.65,0),Vector3(0.45,0.28,9.8),BRASS)
				oval(Vector3(x,4.0,0),Vector3(0.42,0.64,0.42),LIGHT)
		105:
			# Cinderreach Signal Tower: semaphore gantries & signal lamps
			for x: int in [-30,10,30]:
				pipe(Vector3(x,3.4,-14),0.28,6.8,INK)
				box(Vector3(x+1.1,5.6,-14),Vector3(2.2,0.28,0.18),Color("c93b3b"))
				oval(Vector3(x+2.0,5.6,-13.8),Vector3(0.45,0.45,0.45),Color("68e8ff"))
		114:
			# Mountain Forge Mechan Core: stamping pistons & glowing soul conduits
			for x: int in [-32,-6,26]:
				pipe(Vector3(x,2.8,-14.8),0.72,5.6,INK)
				oval(Vector3(x,2.6,-13.95),Vector3(0.62,1.9,0.62),Color("ff6025"))
				gear(Vector3(x,4.6,-13.8),1.15)
		172:
			# Nightmare Sanctum Last Ascent: floating dream monoliths & twilight arches
			for x: int in [-30,-8,14,32]:
				oval(Vector3(x,3.3,-14),Vector3(1.1,3.9,1.1),Color("9e5ae8"))
				oval(Vector3(x,5.5,-14),Vector3(0.75,0.75,0.75),Color("74faff"))

func backdrop(p: Vector3) -> void:
	if family=="fox":
		for i: int in 8:
			tree(p+Vector3(rng.randf_range(-3,3),0,rng.randf_range(-3,3)),rng.randf_range(3,7),Color("277055"))
		return
	var height := 5.6 if p.z<0 else 1.35
	box(p+Vector3.UP*(height/2-0.5),Vector3(8,height+1,8),ground)
	for i: int in 4:
		var post := p+Vector3(i*2-3,height*0.56,3.96)
		if family=="dream":
			oval(post,Vector3(1.5,height*1.6,1.3),Color("935ac2"),i*0.2)
		else:
			box(post,Vector3(0.3,height*1.3,0.46),BRASS)
			box(post+Vector3(0,height*0.16,0),Vector3(2,height*0.09,0.1),LIGHT)
	if family in ["steam","siege"]:
		gear(p+Vector3(0,height*0.52,4.34),height*0.4)
		box(p+Vector3(0,height,4.1),Vector3(8,0.25,1.2),INK)
		for i: int in 8:
			box(p+Vector3(i-3.5,height+0.6,4.56),Vector3(0.08,1.2,0.08),BRASS)
		box(p+Vector3(0,height+1.2,4.56),Vector3(8,0.09,0.09),BRASS)

func interact_room(game: Variant,key: String) -> void:
	var index := SaveManager.progress
	var source: Array = game.Story.STEPS[index]
	if key=="leave":
		game.enter(source[0],source[1])
	elif key=="portal" and step()==2:
		if index not in [13,45,79,91,105,114]:
			game.enter(source[0],source[1])
		game.begin_event()
	elif key=="lantern":
		game.camp.page("Aether-Lantern")
		game.camp.option("Workshop",game.camp.workshop)
		game.camp.option("Rest   /   10 G",game.camp.rest).disabled = PartyManager.gold<10
		game.camp.option("Save / Load",game.camp.slots)
		game.camp.option("Return",game.close).grab_focus()
	elif key=="loot":
		if GameState.flags.has(flag+"_loot"):
			game.say(["The chest is empty."],game.close)
			return
		GameState.flags[flag+"_loot"] = true
		var contents := preload("res://scripts/Salvage.gd").chest(plan[5])
		lids.loot.rotation.x = -1.94
		game.say([contents],game.close)
	elif key=="second" and step()==1 and game.puzzle.available(index):
		game.puzzle.open()
	elif key==guide():
		release_bridge(game)
	else:
		game.say([labels[guide()].text],game.close)

func release_bridge(game: Variant) -> void:
	for part: Array in bridge_parts:
		if part[0]==step():
			part[2].collision_layer = 0
			create_tween().tween_property(part[1],"position:y",-0.17,0.6)
	GameState.flags[flag] = step()+1
	if step()==1:
		game.Journal.collect(plan[0],plan[7])
	game.say([plan[7] if step()==1 else "The crossing is clear. An Aether-Lantern burns before the way into "+plan[4]+"."],game.close)
