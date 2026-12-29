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
	dice.seed = 1400+r.district
	var ids: Array = [4,5,6,7,9,10,11,8] if r.district in CITIES else [0,1,2,3,8,9,10,11]
	var spots: Array[Vector3] = []
	var reserved := Inquiry.reserved_places(r.district)
	var facades: Array[Vector3] = []
	var plaza: Array[Vector3] = []
	var corners: Array[Vector3] = []
	for z: int in range(-r.half.y,r.half.y+1):
		for x: int in range(-r.half.x,r.half.x+1):
			if r.tile(x,z) not in ["=","."]:
				continue
			var center: Vector3 = Vector3(x,0,z)*r.CELL
			var links := 0
			for edge: Vector2i in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
				var neighbor: String = r.tile(x+edge.x,z+edge.y)
				if neighbor in ["H","F"]:
					var toward := Vector3(edge.x,0,edge.y)
					# Stand beside the entrance, leaving its centerline open.
					facades.append(center+toward*2.35+toward.cross(Vector3.UP)*2.1)
				if neighbor in ["=","B"]:
					links += 1
			if links>=2:
				corners.append(center+Vector3(2.2 if (x+z)%2 else -2.2,0,-2.35))
	for point: Vector3 in r.points.values():
		for side: int in [-1,1]:
			plaza.append(point+Vector3(side*5.6,0,2.1))
	var limit := 8 if r.district in CITIES else 6
	for pool: Array in [facades,plaza,corners]:
		while not pool.is_empty() and spots.size()<limit:
			var spot: Vector3 = pool.pop_at(dice.randi_range(0,pool.size()-1))
			if spot.length()<6.5 or not r.street_open(spot) or absf(r.Paths.height(r.district,spot.x))>.1:
				continue
			if not clears_evidence(spot,reserved):
				continue
			var clear := true
			for point: Vector3 in r.points.values()+spots:
				if point.distance_to(spot)<5.3:
					clear = false
					break
			if clear:
				spots.append(spot)
	for p: Vector3 in spots:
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
