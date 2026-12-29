extends RefCounted

const Inquiry = preload("res://scripts/Inquiry.gd")

const LINES := [
	["Farmer","Hear that little rattle? There’s a grain of wheat in my boot. Walked half the valley with me."],
	["Florist","Keep the purple ones away from steam. They’ll bloom all at once and scare the cat."],
	["Miner","When the lift stops between floors, we sing. The echoes tell the crew where to find us."],
	["Baker","First loaf out of the oven goes to the night shift. They’re the ones who keep the burners lit."],
	["Dressmaker","I stitch a pocket inside every cuff. Where else would you keep your last coin?"],
	["Engineer","See that pipe shiver? A quarter turn of the valve and I’ll have it singing again."],
	["Gentleman","My first train ticket cost two buttons. Mind you, my sister was the conductor."],
	["Newsboy","Morning edition! Mind the ink. I’ve already got the weather printed on my thumb."],
	["Tailor","A tail slit needs a double seam. Believe me, I learned that one on the dance floor."],
	["Traveler","I write the name of each town on a ribbon inside my hat. Almost time for a new hat."],
	["Porter","Put the heavy crate down first. Then everyone offers to help with the light ones."],
	["Student","I’m collecting the songs people hum while they work. Do you know any?"]
]
const CITIES := [66,3,8,10,4,26,53,62]
const TOWNS := [0,12,13,16,17,31,45,5]
static var frames: Array[AtlasTexture] = []

static func populate(r: Variant) -> void:
	if r.district not in CITIES and r.district not in TOWNS:
		return
	if frames.is_empty():
		var atlas := preload("res://assets/sprites/story/citizens.png")
		for i: int in 12:
			var frame := AtlasTexture.new()
			frame.atlas = atlas
			frame.filter_clip = true
			frame.region = Rect2((i%4)*384,floori(i/4.0)*341,384,341)
			frames.append(frame)
	var dice := RandomNumberGenerator.new()
	dice.randomize()
	var ids: Array = [4,5,6,7,9,10,11,8] if r.district in CITIES else [0,1,2,3,8,9,10,11]
	var spots: Array[Vector3] = []
	var reserved := Inquiry.reserved_places(r.district)
	for z: int in range(-r.half.y,r.half.y+1):
		for x: int in range(-r.half.x,r.half.x+1):
			if r.tile(x,z) not in ["=","."] or absf(r.Paths.height(r.district,x*8))>0.1:
				continue
			var spot := Vector3(x*8+dice.randf_range(-1.6,1.6),0,z*8-2.35)
			if spot.length()<6.5 or not r.street_open(spot):
				continue
			var clear: bool = true
			for point: Vector3 in r.points.values():
				if point.distance_to(spot)<5.3:
					clear = false
					break
			if clear and clears_evidence(spot,reserved):
				spots.append(spot)
	for i: int in mini(spots.size(),8 if r.district in CITIES else 6):
		var p: Vector3 = spots.pop_at(dice.randi_range(0,spots.size()-1))
		var id: int = ids.pop_at(dice.randi_range(0,ids.size()-1))
		var npc := Sprite3D.new()
		npc.texture = frames[id]
		npc.name = "Local"+str(id)
		npc.pixel_size = dice.randf_range(0.0055,0.0064)
		npc.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		npc.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		npc.shaded = true
		npc.flip_h = dice.randf()<0.5
		npc.position = p+Vector3.UP*npc.pixel_size*160
		r.add_child(npc)
		preload("res://scripts/Figures.gd").npc(npc)
		r.locals[npc.name] = {"point":p,"id":id,"sprite":npc,"caption":LINES[id][0],"line":LINES[id][0]+"  /  "+LINES[id][1]}

static func clears_evidence(spot: Vector3,reserved: Array[Vector3]) -> bool:
	for point: Vector3 in reserved:
		if point.distance_to(spot)<Inquiry.EVIDENCE_CLEARANCE:
			return false
	return true
