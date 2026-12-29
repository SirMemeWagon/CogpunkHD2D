extends "res://scripts/District.gd"

# Eight-metre cells share one source for the atlas, collision and navigation.
const Scenery = preload("res://scripts/FrontierScenery.gd")
const FinalScenery = preload("res://scripts/FinalScenery.gd")
const Paths = preload("res://scripts/SidePaths.gd")
const CELL: float = 8.0
const PLANS: Dictionary = {
	43: ["^^^^^^^^^^^^^","^..^.^======^","^^..^.=..^.=^","^===========^","^=.^=.=.^..^^","^======^.^..^","^^^^^^^^^^^^^"],
	44: ["^^^^^^^^^^^","^.^..=.^..^","^^.^.=^.^.^","^=========^","^=.^.=.=^.^","^=======.^^","^^^^^^^^^^^"],
	45: ["^^^^^^^^^^^","^..^.=..^.^","^^====^..^^","^=========^","^=.^.=====^","^=====.^.^^","~~~~~~~~~~~"],
	46: ["^^^^^^^^^^^^^","^.^.^.======^","^..^.^=.^.^=^","^===========^","^======^..^.^","^^.^..=.^..^^","^^^^^^^^^^^^^"],
	47: ["^^^^^^^^^^^","^^.======^^","^.^=.=.^=.^","^=========^","^=^.^=.^.=^","^=========^","^^^^^^^^^^^"],
	48: ["^^^^^^^^^^^","^.^.^=.^.^^","^..^.=..^.^","^=========^","^=========^","^^.^.=^.^.^","^^^^^^^^^^^"],
	49: ["^^^^^^^","^..=.^^","^^.===^","^=====^","^^.=..^","^.^=^.^","^^^^^^^"],
	50: ["^^^^^^^^^^^","^..^.=====^","^^..^=^..=^","^=========^","^^.^.=^.=.^","^.^.^====^^","^^^^^^^^^^^"],
	51: ["^^^^^^^^^","^^.^====^","^=======^","^====^..^","^^^^^^^^^"],
	52: ["^^^^^^^^^","^..^====^","^^..=.^=^","^=======^","^=.^=.^.^","^====..^^","^^^^^^^^^"],
	53: ["XXX^^^^^^^^^^^XXX","XXX^.^.^=====^XXX","BBX^..^.=..^=^BBB","BBB===========BBB","BBB^=====.^..^XBB","XXX^^.^.=^.^.^XXX","XXX^^^^^^^^^^^XXX"],
	54: ["XXX^^^^^^^^^XXX","XXX^^..=.^.^XXX","BBB^=======^XXB","BBB=========BBB","XXX^.^.=..^^BBB","XXX^..^=^..^XXX","XXX^^^^^^^^^XXX"],
	55: ["^^^^^^^^^","^..===..^","^=======^","^=======^","^..===..^","^..===..^","^^^^^^^^^"],
	56: ["^^^^^^^^^^^^^","^.^.^.======^","^..^.^=.^.^=^","^===========^","^=^..^=^..^.^","^======.^..^^","^^^^^^^^^^^^^"],
	57: ["^^^^^^^^^^^","^^..^=^..^^","^.^..=.^..^","^=========^","^========^^","^..^.=..^.^","^^^^^^^^^^^"],
	58: ["^^^^^^^^^^^","^.^.^=.^.^^","^..^.====.^","^=========^","^=^..=.^..^","^=====^.^.^","^^^^^^^^^^^"],
	59: ["XXX^^^^^^^^^^^^^XXX","XXX^.^..^=^..^.^XXX","XXX^^.^..=.^..^^BBB","BBB^.^.^.=^.^..^BBB","BBB=============BBB","BBB^^..^.=..^.^^BBB","BBB^.^..^=^..^.^XXB","XXX^^.^..=.^..^^XXX","XXX^^^^^^^^^^^^^XXX"],
	60: ["XXX^^^^^^^^^XXX","XXX^.^.====^XXX","BBB^...=..=^XXB","BBB=========BBB","XXX^=^.=^.^^BBB","XXX^====.^.^XXX","XXX^^^^^^^^^XXX"],
	61: ["^^^^^^^^^^^","^..===....^","^=========^","^=====....^","^^^^^^^^^^^"],
	62: ["^^^^^^^^^","^=======^","^=======^","^...=...^","^^^^^^^^^"],

	0: ["XXXTHH.THH~FHHXXX","XXX...=...~...XBB","BBBH.H=HHT~.F.BBB","BBB=======B===BBB","BBBTFH=H.H~TH.BBB","BBX...====B...XXX","XXXTHH.T.H~FHTXXX"],
	2: ["XXXTTT.F.TT^^TXXX","BBB...====...TXXB","BBBT.=.T.=.T..BBB","BBB===.T.=====BBB","BBB..=.T.=.T.TBBB","XXXT.=====...TBBB","XXXTTT.FT.TTTTXXX"],
	3: ["XXXFFH.HH~HHXXX","XXX..====B..XXB","BBBH.K.H.~.HBBB","BBB======B==BBB","BBBF.=.F.~.FBBB","BXX..====B..XXX","XXXHHF.TT~HHXXX"],
	7: [
		"TTT^^TT~TT^^TTT",
		"TT...T.~....TTT",
		"T..T...~.TT..^T",
		"T.=====B=====.T",
		"T.=.TT.~..T.=.T",
		"T==....~.T.===T",
		"T.=.T..~..T.=.T",
		"T.=====B=====.T",
		"TT..T..~..T..TT",
		"T^T...T~.TT..^T",
		"T^^TTTT~TT^^TTT"
	],
	8: ["XXXTHHHTHHHTXXX","BXX..=====..XXX","BBBT.=====.TBBB","BBB..=====..BBB","BBBH.=.T.=.HBBB","XXX..=====..XBB","XXXTHH...HHTXXX"],
	9: ["XXXFF....FFFXXX","XXX..===.F..XXB","BBBF.=.F.=.FBBB","BBB..=FT.=..BBB","BBB~~B~~~B~~BBB","BXX..=====..XXX","XXXFF..F..FFXXX"],
	10: ["XXXHHH.T.HHHXXX","BBX..==.==..XXX","BBBT.=.T.=.TBBB","BBB=========BBB","BBBH.=.T.=.HBBB","XXX..=====..XBB","XXXHTH...HTHXXX"],
	11: ["XXXHHHHHHHXXX","XXX..===..XXX","BBXH.=.=.HBBB","BBB=======BBB","BBBH.=.=.HXBB","XXX..===..XXX","XXXHHH.HHHXXX"],
	4: ["XXX^FHH..FHHF^XXX","BXX..=======..BBB","BBBH.=.H.=.F.HBBB","BBB===========BBB","BBBT.=...=.T.HBBB","BBB..=======..XBB","XXX^HH.F...TH^XXX"],
	5: ["XXXFFF..FFFFXXX","XXX..====...XBB","BBBF.=.F.=.FBBB","BBB===...===BBB","BBBF.=.F.=.FBBB","BBX..=====..XXX","XXXFFF...FFFXXX"],
	12: [
		"HHH.HHH",
		"..===..",
		"=======",
		"..===..",
		"~~~B~~~"
	],
	13: [
		"TTH...HTT",
		"..=====..",
		"H.=.H.=.H",
		"=========",
		"H.=.T.=.H",
		"..=====..",
		"~~~~B~~~~"
	],
	14: [
		"HHH...HHH",
		"..====...",
		"F.=.H.=.H",
		"=========",
		"T.=.T.=.T",
		"..=====..",
		"TTT...TTT"
	],
	15: ["XXXTTT^^T~TTT^TTXXX","XXXT..===B==..TTXXX","BBBT.=.TT~=.T..TBBB","BBBT.=..T~=.==TTBBB","BBB===T..B.T===.BBB","BBBT.=.TT~.=.=TTBBB","BBBT.====B====.TBBB","XXXTT..T.~T...TTXXX","XXXT^^TTT~TT^^TTXXX"],
	16: [
		"TTT...TTT",
		"T..===..T",
		"T.=.H.=.T",
		"=========",
		"T.=.T.=.T",
		"T..===..T",
		"TTT...TTT"
	],
	17: [
		"THH.T.HHT",
		"..=====..",
		"T.=.T.=.T",
		"=========",
		"T.=.H.=.T",
		"..=====..",
		"THH...HHT"
	],
	18: ["^^^...^^^","^..===..^","^.=^^^=.^","..=====..","^.=^^^=.^","^..===..^","^^^...^^^"],
	19: ["TTTTTTT...TTTTT","T..===..T..==.T","T.=TT=TTT.TT=.T","T.====...===..T","TT.TT.TT.=TT.TT","..===========..","T.T.TTT.TT..T.T","T.===..====.=.T","T.TT=TT.TT===.T","T...===..TT...T","TTTTTT...TTTTTT"],
	20: ["^^^^^...^^^^^","^..===...==.^","^.=^^=^^^==.^","^.===..==^=.^","===^^.==.====","^.=.===^^.^.^","^.^^=^^.===.^","^..===...^^.^","^^^^...^^^^^^"],
	21: ["XXX^^^T..F..^^XXX","BBB..==..=.T..XBB","BBBT.=.F.=.=.TBBB","BBB===T.===F==BBB","BBB..=...=.=.TBBB","BXXF.=======.FBBB","XXX^^T.T.F.T^^XXX"],
	22: [
		"FFFF.FF",
		"..===..",
		"=======",
		"..===..",
		"FFF.FFF"
	],
	23: [
		"HHH...HHH",
		"..=====..",
		"H.=.H.=.H",
		"=========",
		"F.=.F.=.F",
		"..=====..",
		"FFF...FFF"
	],
	24: [
		".........",
		"=========",
		"........."
	],
	25: [
		".......",
		"..===..",
		"..===..",
		"..===..",
		"......."
	],
	26: [
		".......",
		"..===..",
		"..===..",
		"..===..",
		"......."
	],
	27: [
		"^^^...^^^",
		"..=====..",
		"T.=.F.=.T",
		"=========",
		"T.=.F.=.T",
		"..=====..",
		"^^^...^^^"
	],
	28: [
		"FFF...FFF",
		"..=====..",
		"F.=.F.=.F",
		"=========",
		"F.=.F.=.F",
		"..=====..",
		"FFF...FFF"
	],
	29: [
		".......",
		"=======",
		"......."
	],
	30: [
		".......",
		"=======",
		"......."
	],
	31: [
		"TTH..HTTT",
		"..======.",
		"=========",
		".==...==.",
		"TTT...TTT"
	],
	32: ["BBX.......XXX","BBB=======BBB","XXX.......BBB"],
	33: ["^^^^^^^...^^^","^..===^.=...^","^.=^^.=.=^^.^","^.==^.===^..^","^.^.===.^.==^","^.^^^.=^^.=.^","^..===.===..^","^^^..^^^.^^^^","^^^^^^^^^^^^^"],
	34: ["^^...^^...^","^..=....=.^","^.^=^^^.=.^","..=======..","^.=.^^^.=.^","^.=.....=.^","^...^^^..^^"],
	35: ["^^^...^^^","^.=====.^","^.=...=.^","..=====..","^.=...=.^","^.=====.^","^^^...^^^"],
	36: ["^^^^...^^^^","^...===...^","^.^.=.^.^.^","..=======..","^.^.^.=.^.^","^...===...^","^^^^...^^^^"],
	37: ["^^^...^^^","^...=...^","^.^^=^^.^","..=====..","^.^^=^^.^","^...=...^","^^^...^^^"],
	38: ["^^^...^^^","^..===..^","^.^=^=^.^","..=====..","^.=^^^=.^","^.=====.^","^^^...^^^"],
	39: [".........","=========","........."],
	40: ["~~~BBB~~~","~BBB.BBB~","~B~~.~~B~","BBB===BBB","~B~~.~~B~","~BBB.BBB~","~~~BBB~~~"],
	41: ["^^^...^^^","^..===..^","^.=^.^=.^","..=====..","^.=^.^=.^","^..===..^","^^^...^^^"],
	42: ["TTTT...TTTT","T..===..T.T","T.=TTT=TT.T","..=======..","T.TTTT=TT.T","T..====...T","TTTT...TTTT"],
}
const STOPS: Dictionary = {
	67:[["quay","Spirehaven Quay",0,2],["edge","Hearth table",0,-1]],
	66: [["park_exit","Upper wards",0,2]],
	43: [["drift","Snowdrift",-5,2],["pass","Giant Steps",0,-2],["lintel","Temple Gate",5,-2],["shelter","Ice Shelter",-2,2]],
	44: [["vestibule","Vestibule",-4,2],["chalice","Wish Chalice",0,-2],["vault","Dragon Vault",4,0],["breach","Breach",2,2]],
	45: [["surf","Black Stones",-4,2],["clara","Clara",-3,-1],["hearth","Hearth",0,-2],["grave","Xil's Grave",4,1]],
	46: [["skirts","Mist Line",-5,1],["yew","Blood Yew",0,2],["rim","Mesa Rim",5,-2]],
	47: [["mouth","Cave Mouth",-4,2],["chief_deep","Chief",-2,-2],["scout","Lookout",3,-2],["pool","Dark Pool",4,2],["rift","Lower Rift",0,2]],
	48: [["turnstile","Admission",-4,1],["mallet","Bell Tower",0,-2],["knives","Knife Wheel",4,1]],
	49: [["curtain","Curtain",0,2],["ringmaster","Diz",-2,0],["chains","Chains",2,-1]],
	50: [["roots","Rootbound",-4,0],["banner","Patrol",4,-2],["arch","Forest Arch",3,2],["supply_post","Supply Post",0,2],["lantern","Aether-Lantern / Save",1,2]],
	51: [["stairs","Stairs",-3,1],["stone","Prisoner",3,-1]],
	52: [["basin","Basin",-3,2],["lanterns","Shrine Steps",3,-2]],
	53: [["gate_light","Outer Gate",-4,1],["knight","Paladin",0,-1],["nave","Sanctuary",4,-2]],
	54: [["choir","Choir Stalls",0,2],["echo","Echo",-3,-1],["register","Register",3,-1]],
	55: [["table","War Table",-1,0],["flight","Agovan",2,-1],["lantern","Aether-Lantern / Save",-2,2]],
	56: [["tear","Breach",-5,2],["spire_top","High Tower",5,-2]],
	57: [["descent","Descent",-4,1],["father","Susano",0,-2],["wraith","The Shadow",3,1]],
	58: [["stairs_out","Stairwell",-4,2],["sister","Vorastrix",0,-1],["false_king","Throne",3,-1],["lantern","Aether-Lantern / Save",-2,2]],
	59: [["arrival","Portico",0,3],["blood_west","West Seal",-5,0],["blood_east","East Seal",5,0],["blood_north","North Seal",0,-3],["lantern","Aether-Lantern / Save",-2,0]],
	60: [["altar","Green Orb",-3,2],["ravens","Five Effigies",0,-1],["veil","Dream Veil",3,-2],["lantern","Aether-Lantern / Save",-4,0]],
	61: [["drift_in","The Fall",-4,1],["possession","Max",-2,-1],["sovereign","Noctharos",1,0]],
	62: [["crystal","Crystal Throne",0,0],["memories","Memories",-3,-1],["challenge","Boss Rush",3,-1],["lantern","Aether-Lantern / Save",-2,1]],

	0: [
		["lark","Copper Lark",0,0],
		["gate","Smog-Gate Road",5,0],
		["mill","Watermill",1,-2],
		["manor","Mayor's Manor",-4,-2],
		["market","Lantern Market",-2,2],
		["dock","Ferry Landing",3,2],
		["smith","Foundry Row",-4,2]
	],
	2: [
		["back","Emberbrook",-5,0],
		["guard","Stranded Traveler",-2,-2],
		["ambush","Arthur's Wagon",1,0],
		["east","Cutwater Pass",5,0],
		["chest","Abandoned Cart",-1,2],
		["porter","Stranded Porter",3,2]
	],
	3: [
		["west","Valenreach",-4,0],
		["max","Max",0,0],
		["academy","Spirehaven University",-1,-2],
		["lift","Underforge",0,2],
		["sky","Cloudwalk",4,0],
		["edge","The Edge",-2,0]
	],
	7: [
		["home","Emberbrook",-6,0],
		["city","Spirehaven",6,0],
		["camp","Cutwater Camp",-2,-2],
		["ruins","Flooded Shrine",3,2],
		["ford","South Crossing",-3,2]
	],
	8: [
		["return","Spirehaven Quay",0,3],
		["study","Orb Observatory",0,-2],
		["library","Archive",2,0],
		["garden","Physic Garden",-2,0],
		["sky","Cloudwalk",4,-2]
	],
	9: [
		["return","Spirehaven Quay",0,-3],
		["syndicate","Syndicate Vault",2,2],
		["pump","Sluice Control",-2,0],
		["cache","Scrap Depot",-3,2],
		["club","Nightclub",1,-2]
	],
	10: [
		["return","Spirehaven Quay",-4,0],
		["study_gate","Spirehaven University",0,3],
		["hall","Spirehaven Grand Arena",0,-2],
		["rail","Northbound Rail",4,0],
		["view","Skysedge Park",-2,2],
		["manor_gala","Gilded Gear Manor",2,2],
		["mast","East Rail Station",2,0]
	],
	11: [
		["foyer","Upper wards",0,2],
		["banquet","Cloudwalk banquet lift",0,1],
		["final","Grand Pit",0,-1]
	],
	4: [
		["mast","East Rail Station",-5,0],
		["willow","Willow",-3,0],
		["works","Recon's Workshop",-1,-2],
		["council","Mayor's Hall",2,-2],
		["market_tree","Elder Tree",2,0],
		["gate_mist","Mist Gate",5,0],
		["clinic","Kaede's Clinic",0,2]
	],
	5: [
		["stair","Mountain Stair",-4,0],
		["archers","High Courtyard",-2,-2],
		["bailey","Inner Bailey",2,0],
		["lookout","Lookout Tree",0,2]
	],
	12: [
		["platform","Station",-3,0],
		["captain","Harbour Office",0,-1],
		["inn","Dockside Inn",2,0],
		["pier","Pier",0,1]
	],
	13: [
		["landing","South Wharf",0,2],
		["old_friend","Rybak's Friend",-3,0],
		["fort","North Road",0,-2],
		["sleep","Net Loft",2,0],
		["bay","Bay Ferry",4,0]
	],
	14: [
		["patrol","Patrol Track",0,3],
		["rear","Rear Door",-3,0],
		["trapdoor","Trapdoor",0,-2]
	],
	15: [
		["goats","Wagon Trail",-6,0],
		["outpost","Hidden Outpost",-4,-2],
		["couriers","Riders' Camp",-2,2],
		["letter","Fallen Riders",2,2],
		["spire","Verdant Spire",5,0],
		["hollow","Fern Hollow",1,-3]
	],
	16: [
		["west","Twilight Road",-4,0],
		["elder","Arch-Elder Sylvaris",0,-2],
		["runes","Seed Circle",2,0],
		["east","Forest Gate",4,0],
		["pine","Great Pine",0,2],
		["spring","Healing Well",-2,0]
	],
	17: [
		["village","Village Gate",4,0],
		["shrine","Shrine Garden",0,-2],
		["kaede","Kaede's Studio",3,-2],
		["grove","Abandoned Grove",-2,0],
		["stall","Food Stall",0,2],
		["tower","Silver Road",-4,0]
	],
	18: [["entry","Moon Gate",0,3],["owl","Hall of Mirrors",-3,-2],["down","Prison Stairs",3,2],["crown","Grand Stair",0,-3]],
	19: [["chief","River Village",0,0],["nest","Roc Nest",-5,-4],["guide","Hunter's Hut",0,4],["pool","Blue Sinkhole",6,0]],
	20: [["pit","Brine Pit",-6,0],["shark","Spawning Pool",-2,-3],["hag","Temple Door",3,2],["shore","Sunlit Cave",6,0]],
	21: [
		["smithy","Thrakelorn",-5,0],
		["poster","Rocky Pass",-3,-2],
		["crex","Southern Camp",1,2],
		["iron","Ironwall Ascent",5,0],
		["supply","Broken Wagon",-1,2]
	],
	22: [
		["bouncer","Door Guard",-3,0],
		["manifest","VIP Gallery",0,-1],
		["store","Warehouse Door",3,0]
	],
	23: [
		["masque","Grand Gear-Gala",0,-2],
		["skiff","Skiff Launch",-3,0],
		["heir","Manor Terrace",0,0]
	],
	24: [
		["board","Gangway",-4,0],
		["helm","Helm",0,0],
		["aft","Aft Deck",3,0]
	],
	25: [
		["square","Cinderreach",0,2],
		["wylde","Mayor Wylde",-2,-1],
		["ledger","Town Ledger",2,-1],
		["lantern","Aether-Lantern / Save",-2,2]
	],
	26: [
		["street","Cinderreach",0,2],
		["suits","Suit Rack",-2,-1],
		["bench","Workbench",2,-1],
		["lantern","Aether-Lantern / Save",-2,2]
	],
	27: [
		["border","Cinderreach",0,3],
		["agovan","Silver Ridge",2,0],
		["ascent","Mountain Forge",-2,-2],
		["salvage","Old Wreck",-3,1]
	],
	28: [
		["brother","Foundry Gate",0,3],
		["grafts","Grafting Floor",-2,0],
		["crown","Soul Engine",0,-2],
		["escape","Forge Ramp",3,0]
	],
	29: [
		["dinner","Dining Car",-2,0],
		["roof","Roof Hatch",2,0]
	],
	30: [
		["song","Port Rail",-2,0],
		["hydra","Starboard Rail",2,0]
	],
	31: [
		["trade","Briarwatch",-4,0],
		["nyr","Nyr",2,0],
		["wagon","Wagon Yard",4,0]
	],
	32: [
		["ward","Library Ward",-2,0],
		["varik","Quartermaster Varik",0,-1],
		["char","Char's Library",2,0],
		["yard","Courtyard",0,1]
	],
	33: [["ladder","Rope Ladder",-5,-3],["xil","Underground Lake",4,0],["cache","Contraband",1,-3]],
	34: [["up","Guard Stair",-4,0],["cells","Folded Cells",3,2],["lift","Star Lift",3,-2]],
	35: [["lower","Star Lift",-3,2],["summit","Throne of Stars",0,-2],["fall","Broken Parapet",3,0],["balcony","Grand Stair",0,3]],
	36: [["oroske","Chained Prisoner",-3,2],["silver","Tower Doors",3,-2]],
	37: [["veil","Torn Nets",-3,0],["sleep","The False Bargain",3,0]],
	38: [["side","Secret Entrance",-3,0],["store","Powder Barrels",3,-2],["wharf","Loading Dock",0,3]],
	39: [["hatch","Roof Hatch",2,0],["roof","Leading Car",4,0]],
	40: [["launch","Skiff",-4,0],["charges","Detonators",0,-3],["oni","Lift Engines",4,0]],
	41: [["kelp","Stone Door",-4,0],["hag","Altar of Tides",2,-2]],
	42: [["path","Broken Ward",4,0],["grove","Heart of the Grove",-3,-2]],
}
var rows: Array
var half: Vector2i
var points: Dictionary = {}
var locals: Dictionary = {}
var labels: Dictionary = {}
var markers: Dictionary = {}
var marker_progress: int = -1
var marker_time: float = 0.0
const Marker = preload("res://scripts/FieldMarker.gd")
const Sites = preload("res://scripts/Sites.gd")
var party: Array = []
var lids: Dictionary = {}
var fighting: bool = false
var water: Color
var ground: Color
var lane: Color
var player: Node3D

func tile(x: int,z: int) -> String:
	if absi(x)>half.x or absi(z)>half.y:
		return "#"
	return rows[z+half.y][x+half.x]

func _ready() -> void:
	rows = PLANS[district]
	half = Vector2i(rows[0].length()/2,rows.size()/2)
	rng.seed = 920+district
	accent = {0:LIGHT,3:Color("4ae6ff"),7:Color("ffe594"),8:Color("9ddfff"),9:Color("ff6826"),10:Color("ffbd96")}.get(district,LIGHT)
	water = Color("a93817") if district==9 else Color("16485a")
	ground = {0:Color("716061"),3:Color("455372"),7:Color("4e7658"),8:Color("767486"),9:Color("433239"),10:Color("947975")}.get(district,STONE)
	lane = Color("b79265") if district==7 else ground.lightened(0.22)
	Scenery.apply(self)
	FinalScenery.apply(self)
	var biome: String = preload("res://scripts/Terrain.gd").BIOMES.get(district,"")
	if not biome.is_empty():
		floor_art = Paint.zone(biome)
		floor_frequency = 0.083 if district==43 else 0.125
	var terrain := preload("res://scripts/Terrain.gd").new()
	for z: int in range(-half.y,half.y+1):
		for x: int in range(-half.x,half.x+1):
			var center: Vector3 = Vector3(x,0,z)*CELL
			var kind: String = tile(x,z)
			if kind not in [".","=","B"]:
				wall(center+Vector3.UP*1.75,Vector3(7.4,5,7.4))
			var raised: bool = Paths.AREAS.has(district) and absi(x)>Paths.AREAS[district][0]
			terrain.add_cell(self,x,z,kind,raised)
			if raised:
				Paths.deck(self,center,kind)
			else:
				pave(center,kind)
	terrain.finish(self)
	var width: float = CELL*(2*half.x+1)
	var depth: float = CELL*(2*half.y+1)
	Scenery.edges(self,width,depth)
	var scenery_builder := FinalScenery.new()
	preload("res://scripts/Depths.gd").dress(self,width,depth)
	wall(Vector3.DOWN*0.5,Vector3(width,1,depth))
	for side: int in [-1,1]:
		wall(Vector3(side*(width/2+0.3),1,0),Vector3(0.6,4,depth))
		wall(Vector3(0,1,side*(depth/2+0.3)),Vector3(width,4,0.6))
	box(Vector3(0,-1.1,0),Vector3(width+90,0.5,depth+90),water)
	for z: int in range(-half.y-2,half.y+3):
		for x: int in range(-half.x-2,half.x+3):
			var p: Vector3 = Vector3(x,0,z)*CELL
			var kind: String = tile(x,z)
			if kind=="#":
				if district>=43 or district in [18,33,34,35,36,37,38,39,40,41,42,12,24,25,26,29,30,32]:
					continue
				if district in [7,15,16,17,18,19,20,21,27,31]:
					forest(p,true)
				elif district==0:
					box(p+Vector3.DOWN*0.25,Vector3(8,0.42,8),ground)
					forest(p,false)
				else:
					box(p+Vector3.DOWN*0.7,Vector3(8,0.7,8),INK)
			elif kind in ["T","^"]:
				if district>=43:
					scenery_builder.obstacle(self,p)
				elif district not in [18,19,20,33,34,35,36,37,38,41]:
					forest(p,kind=="^")
			elif kind in ["H","F"]:
				box(p+Vector3.UP*0.16,Vector3(7.4,0.32,7.4),INK)
				box(p+Vector3.UP*0.34,Vector3(7.3,0.08,7.3),Paint.STONE)
	scenery_builder.finish_cliffs(self)
	flush()
	batches.clear()
	for z: int in range(-half.y,half.y+1):
		for x: int in range(-half.x,half.x+1):
			var kind: String = tile(x,z)
			if kind in ["T","^"] and district in [18,19,20,33,34,35,36,37,38,41]:
				var start: int = get_child_count()
				forest(Vector3.ZERO,kind=="^")
				flush()
				batches.clear()
				var rock: Node3D = Node3D.new()
				add_child(rock)
				for i: int in range(get_child_count()-2,start-1,-1):
					get_child(i).reparent(rock,false)
				rock.position = Vector3(x,0,z)*CELL
			if kind=="H" or kind=="F":
				build(Vector3(x,0,z)*CELL,kind)
	Paths.stops(self)
	for entry: Array in STOPS[district]:
		if district==23 and entry[0]=="skiff" and SaveManager.progress>=98:
			continue
		if district==10 and entry[0]=="mast" and SaveManager.progress<101:
			continue
		if district==10 and entry[0]=="manor_gala" and SaveManager.progress<93:
			continue
		if district==9 and entry[0]=="club" and SaveManager.progress<88:
			continue
		if entry[0]!="banquet" or GameState.flags.get("Crownspire_Closed",false):
			landmark(entry)
	if district in preload("res://scripts/FieldLandmarks.gd").HUBS:
		preload("res://scripts/FieldLandmarks.gd").platform(self)
	preload("res://scripts/StreetNavigation.gd").build(self)
	preload("res://scripts/Residents.gd").populate(self)
	flush()

func street_open(p: Vector3) -> bool:
	if tile(roundi(p.x/CELL),roundi(p.z/CELL)) not in [".","=","B"]:
		return false
	for bounds: Rect2 in footprints:
		if bounds.has_point(Vector2(p.x,p.z)):
			return false
	return true

func clear_position(p: Vector3) -> Vector3:
	if street_open(p):
		return p
	for ring: int in range(1,21):
		for i: int in 16:
			var candidate := p+Vector3.BACK.rotated(Vector3.UP,i*TAU/16)*ring*0.45
			if street_open(candidate):
				candidate.y = Paths.height(district,candidate.x)+0.025
				return candidate
	return p

func pave(p: Vector3,kind: String) -> void:
	if district==61:
		return
	if kind=="~":
		box(p-Vector3.UP*0.48,Vector3(8,0.2,8),water)
		return
	if district in [33,20,41]:
		edge_clusters(p,kind,false)
		return
	box(p+Vector3.DOWN*0.50,Vector3(8,0.84,8),INK)
	if kind=="B":
		for i: int in 24:
			var beam: Vector3 = Vector3(-3.83+i/3.0,-0.09,0)
			if district==9:
				beam = Vector3(0,-0.09,beam.x)
			box(p+beam,Vector3(7.96,0.18,0.31) if district==9 else Vector3(0.31,0.18,7.96),Color("875232"))
		for side: int in [-1,1]:
			box(p+Vector3(side*3.9,0.44,0) if district==9 else p+Vector3(0,0.44,side*3.9),Vector3(0.1,0.12,8) if district==9 else Vector3(8,0.12,0.1),BRASS)
		return
	if district==43 or district in preload("res://scripts/Terrain.gd").RURAL:
		edge_clusters(p,kind,district!=43)

func edge_clusters(p: Vector3,kind: String,grass: bool) -> void:
	if kind not in [".","="]:
		return
	var cell := Vector2i(roundi(p.x/CELL),roundi(p.z/CELL))
	for edge: Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		var neighbor := tile(cell.x+edge.x,cell.y+edge.y)
		# Leave connected roads, bridges and door thresholds clear.
		if neighbor in ["=","B","H","F"] or (neighbor=="." and kind!="="):
			continue
		var outward := Vector3(edge.x,0,edge.y)
		var tangent := outward.cross(Vector3.UP)
		var phase := cell.x*2.3+cell.y*4.7+district+edge.x-edge.y*2
		var root := p+outward*(3.15+.22*cos(phase))+tangent*1.9*sin(phase)
		for i: int in 7:
			var scale_factor := 1.0-i*.11
			var offset := tangent*(i*.17*(1 if i%2 else -1))+outward*.24*sin(i*2.4+phase)
			if grass:
				var blade := Vector3(.085,.38*scale_factor,.09)
				box(root+offset+Vector3.UP*blade.y*.4,blade,[Color("8ead58"),Color("355e4b"),Color("ecb44e")][i%3],.48*sin(i+phase))
			else:
				var tint: Color = [ground.darkened(.15),lane,ground.lightened(.13)][i%3]
				var size := Vector3(.62,.16,.32)*scale_factor
				oval(root+offset+Vector3.UP*.025,size,tint,.15*sin(phase+i))

func forest(p: Vector3,mountain: bool) -> void:
	if preload("res://scripts/Depths.gd").obstacle(self,p):
		return
	for i: int in (4 if mountain else 5):
		var pos: Vector3 = p+Vector3(rng.randf_range(-2.45,2.45),0,rng.randf_range(-2.45,2.45))
		var height: float = rng.randf_range(2.1,4.2)
		if mountain:
			height += 2.8
		else:
			tree(pos,height*1.24,Color("ae557c") if district==17 else Color("195347"))
			continue
		for tier: int in 5:
			var span: float = (5-tier)*(0.82 if mountain else 0.51)
			var color := Color("657382")
			if tier==4 and mountain:
				color = Color("d2d9dd")
			oval(pos+Vector3.UP*(tier+0.7)*height/5,Vector3(span,height*0.48,span),color.lightened(0.045*tier),sin(i+tier)*0.23)

func build(p: Vector3,kind: String) -> void:
	var start: int = get_child_count()
	var h: float = rng.randf_range(4.1,5.7) if district in [0,4,12,13,16,17] else rng.randf_range(7,13)
	var site: String = Sites.facade(district,Vector2i(roundi(p.x/CELL),roundi(p.z/CELL)))
	if site=="Foundry":
		Detail.workshop(self)
	elif site!="":
		Sites.build(self,site)
	elif kind=="H":
		house(0,h)
		if district not in [0,4,12,13,16,17]:
			for i: int in range(6,int(h),2):
				for j: int in range(-2,3):
					box(Vector3(j*0.8,i,-4.4),Vector3(0.32,1.16,0.18),accent)
				box(Vector3(0,i-0.8,-4.38),Vector3(5.1,0.13,0.3),BRASS)
		if district==8:
			for side: int in [-1,1]:
				pipe(Vector3(side*2.6,h/2,-4.25),0.32,h,Color("d3c2a0"))
		if district in [0,10]:
			for j: int in range(-5,6):
				var cloth: Color = Color("973844") if j%2==0 else Color("f0be82")
				box(Vector3(j*0.32,2.56,-3.9),Vector3(0.32,0.14,1.4),cloth)
				box(Vector3(j*0.32,2.41,-3.23),Vector3(0.32,0.24,0.1),cloth)
	else:
		pipe(Vector3(0,h/2,-6),2.3,h,INK)
		for i: int in int(h):
			pipe(Vector3(0,i+0.6,-6),2.36,0.14,BRASS)
		for side: int in [-1,1]:
			pipe(Vector3(side*2.55,h*0.56,-5),0.42,h*1.12,STONE)
			pipe(Vector3(side*2.55,h*1.12,-5),0.46,0.24,accent)
		gear(Vector3(0,2.35,-3.6),1.7)
	flush()
	batches.clear()
	var block: Node3D = Node3D.new()
	add_child(block)
	for i: int in range(get_child_count()-2,start-1,-1):
		get_child(i).reparent(block,false)
	block.position = p+Vector3(0,0.38,6)
	if site!="":
		block.name = site

func open_banquet() -> void:
	if district!=11 or points.has("banquet"):
		return
	batches.clear()
	for entry: Array in STOPS[11]:
		if entry[0]=="banquet":
			landmark(entry)
	flush()

func landmark(entry: Array) -> void:
	var key: String = entry[0]
	var p: Vector3 = Vector3(entry[2],0,entry[3])*CELL
	p.y = Paths.height(district,p.x)
	if district==0 and key in ["lark","manor","smith"]:
		p.z -= 2.35
	points[key] = p
	if district==10 and key=="view":
		for side: int in [-1,1]:
			tree(p+Vector3(side*4,0,-3),5.4,Color("479354"))
			lamp(p+Vector3(side*2.45,0,-1.2))
		entrance(p+Vector3.FORWARD*2.,3.5,3.9,BRASS,true)
		gear(p+Vector3(0,4.3,-1.65),.67)
	if district==2 and key=="ambush":
		var cart := p+Vector3(0,0,-3.6)
		block_prop(cart,Vector3(4,1.6,1.8))
		box(cart+Vector3.UP*0.82,Vector3(4,0.22,1.7),Sites.WOOD,0.09)
		for i: int in 3:
			box(cart+Vector3(0,1.12+0.29*i,-0.76),Vector3(4,0.24,0.13),Sites.WOOD,0.09)
		for side: int in [-1,1]:
			gear(cart+Vector3(side*1.4,0.64,0.86),0.62)
		Detail.crate(self,cart+Vector3(0,0.93,0))
	Scenery.site(self,key,p)
	FinalScenery.site(self,key,p)
	preload("res://scripts/Depths.gd").landing(self,key,p)
	mark(key,entry[1],p)
	if district==8 and key=="study":
		preload("res://scripts/FieldLandmarks.gd").observatory(self,p)
	if key in ["lark","manor","mill","smith","market"]:
		var anchor: Vector3 = p+Vector3(0,3.66,-0.54)
		if key=="mill":
			anchor = p+Vector3(0,3.4,-3.27)
		Detail.signboard(self,key,anchor,false)
	elif key in ["rail","mast","platform","hall","academy","library","study_gate","council","works","clinic","manor_gala","edge","inn","lift"]:
		Detail.signboard(self,key,p+Vector3(0,3.14,-2.81),false)
		Detail.pool(self,p+Vector3(0,2.46,-1.89),3.8,1.05)
		if key in ["hall","academy","manor_gala","council"]:
			Detail.steps(self,p+Vector3(0,-0.1,-3.38))
			Detail.banner(self,p+Vector3(3.11,3.96,-2.76))
		elif key in ["rail","platform","inn","edge","works"]:
			Detail.barrel(self,p+Vector3(3.12,0,-2.64))
			Detail.crate(self,p+Vector3(4.24,0,-2.6))

func mark(key: String,caption: String,p: Vector3) -> void:
	points[key] = p
	var label: Label3D = Label3D.new()
	label.text = caption
	label.modulate.a = 0
	label.outline_modulate.a = 0
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 44
	label.outline_size = 11
	label.pixel_size = 0.011
	label.no_depth_test = true
	add_child(label)
	label.position = p+Vector3(0,2.6,-1.3)
	labels[key] = label
	markers[key] = Marker.attach(label)
	marker_progress = -1
	if key=="lantern" and district not in [8,11,28,53,64,66,67,68]:
		var pedestal := p+Vector3.FORWARD*1.3
		pipe(pedestal+Vector3.UP*.65,.28,1.3,BRASS)
		oval(pedestal+Vector3.UP*1.75,Vector3(.56,.96,.56),Color("38ebdd"))
		pipe(pedestal+Vector3.UP*2.32,.42,.14,BRASS)
		var glow := OmniLight3D.new()
		glow.light_color = Color("57f8ff")
		glow.light_energy = 3.2
		glow.omni_range = 6.5
		glow.position = pedestal+Vector3.UP*1.85
		add_child(glow)
		return
	if key=="field_evidence" or district in [7,8,11,28,29,39,43,53,63,64,65,66,67,68] or key in ["fast_track","study","inscription"]:
		return
	if district==0 and key=="smith":
		lamp(p+Vector3(-3.48,0,0.19))
		lamp(p+Vector3(3.49,0,0.3))
		Detail.barrel(self,p+Vector3(-4.54,0,0.65))
		Detail.crate(self,p+Vector3(4.37,0,0.26))
		Detail.crate(self,p+Vector3(4.48,0.99,0.21))
		return
	if Sites.dress(self,key,p):
		return
	if key=="banquet":
		var table: Vector3 = p+Vector3(0,0,-3)
		box(table+Vector3.UP*0.48,Vector3(6.4,0.96,1.7),Color("692736"))
		box(table+Vector3.UP,Vector3(6.5,0.1,1.8),Color("f7d39b"))
		box(table+Vector3.UP*1.06,Vector3(6.5,0.04,0.55),Color("9c2344"))
		for side: int in [-1,1]:
			lamp(table+Vector3(side*3.7,0,0))
			for seat: int in 5:
				pipe(table+Vector3((seat-2)*1.24,1.08,side*0.54),0.26,0.05,Color("fff2cf"))
		for x: int in [-2,0,2]:
			pipe(table+Vector3(x,1.34,0),0.075,0.52,BRASS)
			pipe(table+Vector3(x,1.68,0),0.065,0.18,LIGHT)
		label.position.y = 3.4
	else:
		lamp(p+Vector3(-1.7,0,-2.1))
	if district==7:
		for j: int in range(-1,2):
			var h: float = (3.4 if key=="city" else 1.6)-absf(j)*0.6
			box(p+Vector3(j,h/2,-2.4),Vector3(0.9,h,1),STONE)
			box(p+Vector3(j,h,-2.4),Vector3(1.1,0.22,1.2),BRASS)
			box(p+Vector3(j,h*0.5,-1.88),Vector3(0.24,h*0.58,0.06),accent)
		label.position.y = 4.6
	elif key=="market":
		for side: int in [-1,1]:
			pipe(p+Vector3(side*2.4,1.55,-2),0.19,3.1,BRASS)
		for j: int in range(-6,7):
			box(p+Vector3(j*0.42,3.1,-2),Vector3(0.42,0.21,2.4),Color("98344b") if j%2 else Color("ffe09b"))
		label.position.y = 3.95

func _process(_delta: float) -> void:
	if not player:
		return
	if party.size()==4 and get_viewport().get_camera_3d():
		var view := get_viewport().get_camera_3d().global_transform.affine_inverse()
		var centers := PackedVector3Array()
		for hero: Node3D in party:
			centers.append(view*(hero.global_position+Vector3.UP*0.96))
		for material: ShaderMaterial in screens.values():
			material.set_shader_parameter("party",centers)
	for key: String in lids:
		var lid: Node3D = lids[key]
		if lid.rotation.x==0 and GameState.flags.has(Sites.flag(district,key)):
			lid.rotation.x = -0.001
			lid.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(lid,"rotation:x",-1.94,0.46)
			markers[key].hide()
	marker_time += _delta
	for local: Dictionary in locals.values():
		var npc: Sprite3D = local.sprite
		npc.scale.y = 1.0+0.013*sin(marker_time*2.2+local.id)
		npc.position.y = npc.pixel_size*160*npc.scale.y
	if marker_progress!=SaveManager.progress:
		marker_progress = SaveManager.progress
		for key: String in labels:
			Marker.refresh(markers[key],district,key)
	for key: String in labels:
		var symbol: Sprite3D = markers[key]
		symbol.no_depth_test = true
		symbol.render_priority = 110
		symbol.position.y = (1.34 if not labels[key].no_depth_test else 0.65)+sin(marker_time*2.7)*0.075
		var near: bool = player.position.distance_to(points[key])<15 and not player.locked
		if labels[key].no_depth_test:
			labels[key].visible = near
		else:
			symbol.visible = near
