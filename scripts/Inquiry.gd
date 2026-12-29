extends RefCounted
const CASES = preload("res://scripts/Leads.gd").CASES
const ALTERNATIVES = preload("res://scripts/Leads.gd").ALTERNATIVES
const SOURCE := "field_evidence"
const EVIDENCE_CLEARANCE := 3.6
const SPECIAL := {200:[11,"alek"],201:[66,"overlook"],202:[53,"knight"],203:[28,"switchyard"],204:[66,"gardeners"],205:[50,"arch"]}
const PLACES := {
	9:[Vector3(20,0,-6),Vector3(-20,0,-6)],16:[Vector3(23,0,5),Vector3(14,0,6)],
	21:[Vector3(-19,0,5),Vector3(18,0,5)],86:[Vector3(19,0,-6),Vector3(-20,0,5)],
	200:[Vector3(-3,0,16),Vector3(4,0,17)],201:[Vector3(-9,0,-6),Vector3(9,0,-6)],
	202:[Vector3(-20,0,-6),Vector3(20,0,5)],203:[Vector3(20,0,-2),Vector3(-20,0,5)],
	151:[Vector3(-18,0,5),Vector3(18,0,-6)],112:[Vector3(19,0,5),Vector3(-19,0,-2)],
	113:[Vector3(20,0,5),Vector3(16,0,-2)],
	14:[Vector3(-20,0,5),Vector3(20,0,-6)],
	20:[Vector3(-20,0,-6),Vector3(20,0,5)],
	87:[Vector3(-20,0,-1),Vector3(11,0,3)],
	120:[Vector3(24,0,-18.2),Vector3(24,0,-2.2)],
	155:[Vector3(-16,0,0),Vector3(16,0,0)],
	162:[Vector3(-16,0,0),Vector3(16,0,0)],
	169:[Vector3(-16,0,0),Vector3(16,0,0)]
}
const EXPERT := {9:1,10:6,14:2,50:1,75:3,86:2,104:7,110:7,151:4,162:4,169:1,200:2,201:2,202:4,203:6,205:5}
var game: Variant

static func expert(id: int) -> int:
	var hero: int = EXPERT.get(id,6)
	if hero==6 and SaveManager.progress>116:
		return 3 if id in [118,125,126,144] else 5
	return hero

static func current() -> int:
	var i := SaveManager.progress
	if i in [16,17,18] and not GameState.flags.has("AlekDraw"):
		return 200
	if i==19 and not GameState.flags.has("CageBill"):
		return 201
	if i==78:
		if not GameState.flags.has("ChoirTransit"):
			return 202
		if not GameState.flags.has("ReliefTrain"):
			return 203
	if i==86 and not GameState.flags.has("DustSample"):
		return 204
	if i==146 and not GameState.flags.has("Evacuation"):
		return 205
	return i if CASES.has(i) else -1

static func anchor(id: int) -> Array:
	if SPECIAL.has(id):
		return SPECIAL[id]
	return preload("res://scripts/Campaign.gd").STEPS[id]

# Residents spawn before a route is chosen, and can persist through both choices.
static func reserved_places(stage: int) -> Array[Vector3]:
	var places: Array[Vector3] = []
	for id: int in PLACES:
		if anchor(id)[0]==stage:
			places.append_array(PLACES[id])
	return places

func state(id: int) -> Dictionary:
	return GameState.flags.get("Inquiry"+str(id),{})

# Follow-up field actions use the same saved record as the deduction.
func follow_key(id: int) -> String:
	if id==9:
		return "garden" if state(id).route==0 else "library"
	if id==203:
		return "gun_relay" if state(id).get("phase")==4 else "brakes"
	return ""

func guide() -> String:
	var id := current()
	if id<0 or anchor(id)[0]!=game.stage:
		return ""
	if state(id).get("phase",0)>=4:
		return follow_key(id)
	return SOURCE if game.district.points.has(SOURCE) else anchor(id)[1]

func objective() -> String:
	var id := current()
	if id<0 or game.stage in [game.CAMP,game.MANOR,game.WING]:
		return ""
	var a := anchor(id)
	if game.stage!=a[0]:
		if id>=200:
			return game.TITLES[a[0]]+" / "+CASES[id][0]
		return ""
	var file := state(id)
	match int(file.get("phase",0)):
		1: return "Inspect the "+CASES[id][2+int(file.route)]
		2: return "Journal / Connect the evidence"
		3: return "Report to "+CASES[id][0]
		4,5: return "Use / "+game.district.labels[follow_key(id)].text
	return "Question "+CASES[id][0] if id>=200 else ""

func clear_source() -> void:
	var r: Variant = game.district
	if r.labels.has(SOURCE):
		r.labels[SOURCE].queue_free()
		for dict: Dictionary in [r.labels,r.markers,r.points]:
			dict.erase(SOURCE)
	game.route_cache = ""

func _evidence_site(start: Vector3, choice: int, occupied: Array) -> Vector3:
	var r: Variant = game.district
	var pos := start
	var best := -INF
	for j: int in 32:
		var d := Vector3.RIGHT.rotated(Vector3.UP,(j+choice*16)*TAU/32.)
		for distance: int in range(1,15):
			var p := start+d*distance
			if not r.street_open(p):
				break
			if distance<5:
				continue
			var score := distance-0.28*j
			for other: Vector3 in occupied:
				if p.distance_to(other)<EVIDENCE_CLEARANCE:
					score -= 50
			if score>best:
				best = score
				pos = p
	return pos

func refresh() -> void:
	clear_source()
	var id := current()
	if id<0 or game.stage!=anchor(id)[0] or state(id).get("phase",0)!=1:
		return
	var r: Variant = game.district
	var start: Vector3 = r.points[anchor(id)[1]]
	var choice: int = state(id).route
	var pos: Vector3 = start
	if PLACES.has(id):
		pos = PLACES[id][choice]
	else:
		# Both markers and residents compete for the nearest interaction.
		var occupied: Array = r.points.values()
		for resident: Dictionary in r.locals.values():
			occupied.append(resident.point)
		# Reconstruct the first site even when route 1 is chosen directly or reloaded.
		pos = _evidence_site(start,0,occupied)
		if choice==1:
			occupied.append(pos)
			pos = _evidence_site(start,1,occupied)
	pos.y = r.Paths.height(game.stage,pos.x)
	r.mark(SOURCE,"Inspect / "+CASES[id][2+choice],pos)
	var label: Label3D = r.labels[SOURCE]
	label.position = pos+Vector3.UP*1.65
	# Keep the source removable on completion, including its physical prop.
	var prop := Node3D.new()
	r.add_child(prop)
	prop.position = pos+Vector3.FORWARD*.56
	label.tree_exiting.connect(prop.queue_free)
	if id==120:
		label.position = prop.position+Vector3.UP*2.75
		r.markers[SOURCE].set_meta("evidence_icon","giant" if choice==0 else "chalice")
		r.Marker.refresh(r.markers[SOURCE],game.stage,SOURCE)
		_whiteout_relief(prop,r,choice)
		return
	for i: int in 5:
		var part := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = [Vector3(1,.14,.72),Vector3(.38,.8,.38),Vector3(1.25,.13,.78),Vector3(.9,.06,.54),Vector3(.12,.08,.55)][i]
		part.mesh = mesh
		part.position.y = [.07,.48,.92,1.014,1.06][i]
		part.material_override = r.surface([r.BRASS,r.INK,r.BRASS,Color("fff4cb"),Color("ad3731")][i])
		prop.add_child(part)

func _whiteout_relief(prop: Node3D,r: Variant,choice: int) -> void:
	prop.name = "GiantCarving" if choice==0 else "ChaliceRelief"
	var slate := _tundra_mat(r,Color("4a5c71"),0.38)
	var cliff := _tundra_mat(r,Color("5a6f85"),0.32)
	var deep_rock := _tundra_mat(r,Color("3b4b5d"),0.34)
	var snow := _tundra_mat(r,Color("dce7f0"),0.42)
	# Keep the carved silhouette readable across the pass's moving shadows.
	var gold := r.surface(Color("e8b558")).duplicate() as StandardMaterial3D
	gold.emission_enabled = true
	gold.emission = Color("b87732")
	gold.emission_energy_multiplier = .65
	var stone: Material = r.surface(Color("92a4b6"))
	var ridge := Node3D.new()
	ridge.name = "Outcropping"
	prop.add_child(ridge)
	# Build a layered rocky alcove behind (-Z) the carved face so the relief stays fully visible.
	_rock(ridge,Vector3(0,1.08,-0.78),Vector3(2.85,2.28,1.35),Vector3(-0.04,0.02,-0.02),cliff)
	_rock(ridge,Vector3(-1.38,0.92,-0.62),Vector3(1.22,1.94,1.38),Vector3(0.06,0.22,0.16),deep_rock)
	_rock(ridge,Vector3(1.39,0.98,-0.68),Vector3(1.32,2.08,1.42),Vector3(-0.05,-0.24,-0.14),slate)
	_rock(ridge,Vector3(-0.82,2.02,-1.05),Vector3(1.75,1.05,1.45),Vector3(0.08,-0.12,0.14),cliff)
	_rock(ridge,Vector3(0.78,2.06,-1.12),Vector3(1.92,1.12,1.52),Vector3(-0.06,0.14,-0.12),deep_rock)
	# Extend back into the northern cliff cell so the outcrop never floats.
	_rock(ridge,Vector3(0,1.22,-2.15),Vector3(4.3,2.65,1.65),Vector3(0.02,0.01,0.0),deep_rock)
	# Low snowdrifts banking the flanking boulders and crowning the rocky ridge.
	_rock(ridge,Vector3(-1.72,0.10,-0.02),Vector3(1.35,0.22,0.95),Vector3(0,0.24,-0.04),snow)
	_rock(ridge,Vector3(1.70,0.12,-0.02),Vector3(1.42,0.24,0.92),Vector3(0,-0.26,-0.04),snow)
	_rock(ridge,Vector3(0.0,0.07,0.08),Vector3(1.88,0.14,0.52),Vector3(0,0.02,0),snow)
	_rock(ridge,Vector3(-0.86,2.59,-1.02),Vector3(1.62,0.26,1.26),Vector3(0.06,-0.08,0.10),snow)
	_rock(ridge,Vector3(0.84,2.66,-1.08),Vector3(1.72,0.28,1.32),Vector3(-0.05,0.08,-0.10),snow)
	_rock(ridge,Vector3(0.0,2.57,-0.88),Vector3(2.05,0.28,1.12),Vector3(0.08,0.02,0.0),snow)
	# Tilt the recessed carved face slightly upward toward the field camera, proud of the back rock.
	var face := Node3D.new()
	face.name = "CarvedFace"
	prop.add_child(face)
	face.position = Vector3(0,0.16,0.0)
	face.rotation.x = deg_to_rad(-14)
	_slab(face,Vector3(0,.88,-.12),Vector3(1.54,1.74,.28),slate)
	_slab(face,Vector3(0,.88,.04),Vector3(1.26,1.46,.08),r.surface(r.INK))
	if choice==0:
		_giant_carving(face,stone,gold,slate)
		return
	# Shallow, joined courses form the foot, stem, faceted bowl and lip.
	_course(face,.22,.31,.39,.39,gold)
	_course(face,.31,.44,.34,.09,gold)
	_course(face,.44,.80,.08,.08,gold)
	_course(face,.58,.68,.14,.14,stone)
	_course(face,.80,.94,.12,.34,gold)
	_course(face,.94,1.10,.34,.45,gold)
	_course(face,1.10,1.36,.45,.51,gold)
	_course(face,1.36,1.46,.56,.56,gold)
	_slab(face,Vector3(0,1.15,.35),Vector3(.15,.15,.045),r.surface(Color("6be8ff"))).rotation.z = PI/4

func _tundra_mat(r: Variant,color: Color,scale_uv: float) -> StandardMaterial3D:
	var mat := r.surface(color).duplicate() as StandardMaterial3D
	mat.heightmap_enabled = false
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE*scale_uv
	return mat

# Uneven, tapered facets break up the silhouette of both stone and wind-packed snow.
func _crag(size: Vector3) -> ArrayMesh:
	const Masonry = preload("res://scripts/Masonry.gd")
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base: Array[Vector3] = []
	var top: Array[Vector3] = []
	for p: Vector2 in [Vector2(-.5,-.31),Vector2(-.24,-.5),Vector2(.36,-.46),Vector2(.5,-.17),
			Vector2(.47,.28),Vector2(.21,.49),Vector2(-.29,.5),Vector2(-.48,.21)]:
		base.append(Vector3(p.x,-.5,p.y)*size)
		top.append(Vector3(p.x*.84+.03,.5,p.y*.84-.02)*size)
	for i: int in base.size():
		var normal := (top[i-1]-base[i-1]).cross(base[i]-base[i-1]).normalized()
		Masonry.face(tool,[base[i-1],top[i-1],top[i],base[i]],normal,true)
	Masonry.face(tool,top,Vector3.UP,true)
	Masonry.face(tool,base,Vector3.DOWN,true)
	tool.index()
	return tool.commit()

func _rock(parent: Node3D,pos: Vector3,size: Vector3,rot: Vector3,material: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = _crag(size)
	part.position = pos
	part.rotation = rot
	part.material_override = material
	parent.add_child(part)
	return part

func _giant_carving(face: Node3D,stone: Material,gold: Material,slate: Material) -> void:
	var ice := StandardMaterial3D.new()
	ice.albedo_color = Color("6be8ff")
	ice.emission_enabled = true
	ice.emission = ice.albedo_color
	ice.emission_energy_multiplier = 2.0
	# Recess the eyes beneath the brow and taper the beard into a point.
	_slab(face,Vector3(0,.91,.26),Vector3(.92,.62,.11),slate)
	_course(face,.21,.60,.06,.43,stone)
	_course(face,.60,.79,.43,.46,stone)
	for side: int in [-1,1]:
		_slab(face,Vector3(side*.24,.96,.32),Vector3(.21,.075,.04),ice)
		_slab(face,Vector3(side*.23,1.08,.36),Vector3(.48,.13,.12),stone).rotation.z = side*.15
		_slab(face,Vector3(side*.24,.73,.35),Vector3(.45,.14,.12),stone).rotation.z = -side*.32
		_slab(face,Vector3(side*.40,1.32,.30),Vector3(.20,.30,.10),gold).rotation.z = -side*.34
	_slab(face,Vector3(0,.90,.39),Vector3(.16,.32,.17),stone)
	_slab(face,Vector3(0,.62,.34),Vector3(.24,.06,.04),slate)
	_slab(face,Vector3(0,1.23,.34),Vector3(1.04,.14,.12),gold)
	_slab(face,Vector3(0,1.33,.36),Vector3(.31,.31,.12),gold).rotation.z = PI/4
	_slab(face,Vector3(0,1.33,.43),Vector3(.13,.13,.04),ice).rotation.z = PI/4

func _slab(parent: Node3D,pos: Vector3,size: Vector3,material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = pos
	part.material_override = material
	parent.add_child(part)
	return part

func _course(face: Node3D,low: float,high: float,base: float,rim: float,material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 12
	mesh.bottom_radius = base
	mesh.top_radius = rim
	mesh.height = high-low
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.scale.z = .28
	part.position = Vector3(0,(low+high)*.5,.215)
	part.material_override = material
	face.add_child(part)

func handle(key: String) -> bool:
	var id := current()
	if id<0:
		return false
	var a := anchor(id)
	if id>=200 and SaveManager.progress<game.Story.STEPS.size():
		var step: Array = game.Story.STEPS[SaveManager.progress]
		if game.stage==step[0] and key==step[1] and (game.stage!=a[0] or key!=a[1]):
			if id in [202,203]:
				game.cross(a[0],"gate_light" if id==202 else "brother")
			else:
				game.say([objective()],game.close)
			return true
	if game.stage!=a[0]:
		return false
	var file := state(id)
	var row: Array = CASES[id]
	var phase: int = file.get("phase",0)
	if phase>=4 and key in [a[1],follow_key(id),"gun_relay","brakes"]:
		if key!=follow_key(id):
			game.say([objective()],game.close)
		elif id==9:
			file.phase = 3
			game.Journal.collect("Gala contract","The glass order and the royal catalogue have the same stamp. Take both to Elincia.")
			game.say(["Max  /  Keep your voice down. I took the kitchen job for a look at their delivery book. Hold that rubbing against my order.","Shinjiro  /  Three cuts. Elincia should see this."],game.close)
		elif key=="gun_relay":
			file.phase = 5
			game.district.signal_cut()
			game.say(["Recon  /  The loaders are dead. Now use the examiner's code at the west brake stand."],game.close)
		else:
			file.phase = 3
			game.say(["The points swing over. A hospital car rolls clear of the gun train.","Recon  /  Tell the forewoman she has her engine."],game.close)
		game.route_cache = ""
		return true
	if key==SOURCE and phase==1:
		file.phase = 2
		clear_source()
		game.Journal.collect(row[2+int(file.route)],row[4])
		var hero: int = expert(id)
		var line: String = row[4]
		if file.route==1:
			line = PartyManager.actors[hero].name+"  /  "+line
		game.say([line],game.camp.quests)
		return true
	if key!=a[1]:
		return false
	match phase:
		0: game.say([row[0]+"  /  "+row[1]],choose.bind(id))
		1: game.say([objective()+" before we decide."],game.close)
		2: game.camp.quests()
		3:
			match id:
				200,201: return false
				202: game.say(["Okarthel  /  My oath comes from Perth, across the planes. I don't need your vestments to stand between a child and a blade.","Choir examiner  /  Then prove it. The zealots have set a ward against every refugee on that train. Break their sentinel in the court."],game.start_fight.bind(8,"trial"))
				203: game.say(["Rail forewoman  /  The gun loaders have stopped. We can pull the wounded out and bring siege crews up. Get back to Crex at the mountain road."],dispatch)
				204: game.say(["Recon  /  One grain left a pit in my coin. A barrel could bring down a whole ward. Let's compare this with Char's drawing at the university."],complete.bind("DustSample"))
				205: game.say(["Tribal envoy  /  Open the arch. My people will hold the rear while you take the wounded through."],complete.bind("Evacuation"))
				_: return false
	return true

func choose(id: int) -> void:
	var row: Array = CASES[id]
	var ui: Variant = game.camp
	ui.page("Lines of inquiry")
	ui.note(row[0]+"   /   "+row[1])
	ui.option("Inspect the "+row[2],accept.bind(id,0))
	var hero: int = expert(id)
	if hero in PartyManager.active or hero in PartyManager.bench:
		ui.option(PartyManager.actors[hero].name+"  /  Examine the "+row[3],accept.bind(id,1))

func accept(id: int,choice: int) -> void:
	if current()!=id or not state(id).is_empty():
		return
	GameState.flags["Inquiry"+str(id)] = {"route":choice,"phase":1}
	game.Journal.collect("Lead / "+CASES[id][2+choice],CASES[id][1])
	game.close()
	refresh()
	game.update_target()

func journal(ui: Variant) -> void:
	var id := current()
	if id<0 or state(id).get("phase",0)!=2:
		return
	var row: Array = CASES[id]
	ui.note(row[1])
	ui.note(row[4])
	var count := 3 if ALTERNATIVES.has(id) else 2
	for i: int in count:
		var answer: int = (i+id+int(state(id).route))%count
		ui.option(ALTERNATIVES[id][0] if answer==2 else row[5+answer],infer.bind(id,answer))

func infer(id: int,answer: int) -> void:
	if current()!=id or state(id).get("phase",0)!=2:
		return
	if answer!=0 and not (answer==2 and ALTERNATIVES.has(id)):
		game.say(["That doesn't fit the evidence. "+CASES[id][4]],game.camp.quests)
		return
	state(id).phase = 4 if id in [9,203] else 3
	var clue: String = CASES[id][0]+" / "+CASES[id][2+int(state(id).route)]
	state(id).deduction = answer
	game.Journal.collect(clue,ALTERNATIVES[id][1] if answer==2 else CASES[id][5])
	game.close()
	game.update_target()
	if answer==2:
		var item: int = ALTERNATIVES[id][2]
		GameState.inventory[item] = GameState.inventory.get(item,0)+1
		game.say([CASES[id][0]+"  /  "+ALTERNATIVES[id][1],"Recovered with the evidence: "+GameState.items[item].name+" ×1"],game.close)

func complete(flag: String) -> void:
	GameState.flags[flag] = true
	game.close()
	refresh()
	game.update_target()

func dispatch() -> void:
	complete("ReliefTrain")
	game.Journal.collect("Relief train","The siege crew can reach Ironwall. Meet Crex at the climb in the Ashen Marches.")
	game.cross(21,"iron")

func trial_won() -> void:
	complete("ChoirTransit")
	game.Journal.collect("Brake cipher","Fort Light released the brake codes. Divert the Sovereign's gun train in the Mountain Forge yard.")
	game.say(["Choir examiner  /  Those families are through. Take the brake cipher to the outer yard at Mountain Forge. Only its locomotives can pull siege guns up to Ironwall."],game.cross.bind(28,"brother"))

const MARKS := {"dock":["a toothed wheel","flour in the seams"],"chest":["a brass boot","blue wax on the flap"]}

func parcel_choice(request: String,item: String) -> void:
	game.camp.page("Lost freight")
	game.camp.option("Ask for the owner's stamp",take_job.bind(request,item,0))
	game.camp.option("Iziz / Ask about traces of use",take_job.bind(request,item,1))

func take_job(request: String,item: String,route: int) -> void:
	if SaveManager.journal.has(request):
		return
	SaveManager.journal.append(request)
	GameState.flags["Mark_"+item] = route
	game.Journal.collect(request,"Look for "+MARKS[item][route]+".")
	game.say(["You'll know it by "+MARKS[item][route]+"."],game.camp.quests if GameState.flags.has(item) else game.close)

func parcel_check(ui: Variant,item: String) -> void:
	if not GameState.flags.has(item) or GameState.flags.has("Matched_"+item):
		return
	var route: int = GameState.flags.get("Mark_"+item,0)
	ui.note("Inspect the wrapping. Your parcel should have "+MARKS[item][route]+".")
	for id: String in MARKS:
		ui.option("Match / "+MARKS[id][route],identify.bind(item,id))

func identify(item: String,value: String) -> void:
	if item!=value:
		game.say(["The mark belongs to a different worker."],game.camp.quests)
		return
	GameState.flags["Matched_"+item] = true
	game.say(["The mark matches. Return the parcel to the "+("miller." if item=="dock" else "porter.")],game.close)
