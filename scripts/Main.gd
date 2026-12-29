extends Node3D

const Art = preload("res://scripts/Art.gd")
const Optics = preload("res://scripts/Optics.gd")
const EnemyRig = preload("res://scenes/characters/Enemy3D.tscn")
const Rig = preload("res://scenes/characters/PartyMember3D.tscn")
const Story = preload("res://scripts/Campaign.gd")
const LandScene = preload("res://scenes/world/Aethelgard_Overworld.tscn")
const Land = preload("res://scripts/Continent.gd")
const Expeditions = preload("res://scripts/Expeditions.gd")
const Loot = preload("res://scripts/Salvage.gd")
const Rooms = preload("res://scripts/PassageRooms.gd")
const PARK := 66
const BANQUET := 68
const Garden = preload("res://scripts/Skysedge.gd")
const MANOR := 65
const WING := 64
const CAMP: int = 63
const MAPS: Array = Story.MAPS+["WaysideCamp","PassageRooms","MayorManor","Spirehaven_SkysedgePark","EdgeInterior","Cloudwalk_BanquetHall"]
const TITLES: Array = Story.ALL_TITLES
var origin: Dictionary = {}
var menu_button: Button
@onready var camera: Camera3D = $Camera
@onready var battle: Variant = $Battle
@onready var trail: Variant = $Trail
@onready var explore: MarginContainer = $UI/Explore
@onready var hud: Variant = $UI/BattleHUD
var team: Array = []
var district: Node3D
var enemy: Variant
var speaker: Variant
var stage: int = 0
var pack: Array = []
var sentry: Variant
var sentry_origin: Vector3
var sentry_time: float = 0.0
var encounter: int = 0
var cleared: bool = false
var clock: float = 0
var title: Label
const Journal = preload("res://scripts/QuestJournal.gd")
var route_cache := ""
var next_hint := ""
var hint: Label
var action: Button
var modal: VBoxContainer
var mode: String = ""
var lines: Array = []
var followup: Callable
var scene_art := -1
var ring: Label3D

var inquiry := preload("res://scripts/Inquiry.gd").new()
var camp: Variant = preload("res://scripts/Camp.gd").new()

var target: String = ""
var travel_risk := preload("res://scripts/OverworldEncounterManager.gd").new()
var threat: float = 0
var previous: Vector3
var fight_type: String = ""
var pending_trip: Callable
var route_goal: String = ""
var pending_click: String = ""
var last_checkpoint: int = 0
var puzzle: Variant = preload("res://scripts/FieldPuzzle.gd").new()
const ITEMS: Dictionary = {26:55,38:56,45:57,63:58,68:60,76:61,90:62,92:51,108:63,114:64,121:65,137:66,144:67}
const SWITCHES: Dictionary = {47:"Warning_Delivered",78:"Siege_Started",83:"Double_Defeated",95:"Platform_Safe",105:"Riders_Rested",106:"Recon_Mayor",107:"Kaede_At_Clinic",114:"Sovereign_Defeated",116:"Forge_Return",127:"Xil_Freed",139:"Carnival_Broken",153:"Choir_Freed",161:"Susano_Freed",163:"Usurper_Fallen",168:"Doubles_Defeated",169:"Ritual_Complete",171:"Max_Freed",172:"Noctharos_Reborn"}


func objective() -> String:
	var task_text := inquiry.objective()
	if task_text!="":
		return task_text
	if stage==BANQUET and SaveManager.progress==19:
		return "Cloudwalk Banquet   /   Join your friends at the feast table"
	if SaveManager.progress==145 and not GameState.flags.get("Druid_Supplies_Delivered",false):
		return TITLES[50]+"   /   Unpack the satchel at the Supply Post"
	if Garden.meeting_pending():
		return "Speak to Alek" if stage==PARK else "Meet Alek in Skysedge Park"
	if stage==11 and SaveManager.progress in [16,18] and not GameState.flags.has("AlekDraw"):
		return "Meet Alek at the bracket board"
	if stage==11 and SaveManager.progress==18:
		return "Grand Pit • Round %d of 3" % (int(GameState.flags.get("PitWins",0))+1)
	if stage==WING and district.has_method("move_lock") and district.step()<6:
		return district.record.clues[district.step()/2]
	if stage in [WING,MANOR]:
		return district.labels[district.guide()].text
	if stage==7 and SaveManager.progress in [4,5,6]:
		return "Find Arthur’s wagon on the road east of Emberbrook"
	if stage==1 and district and district.district==1:
		var task: String = district.labels[district.next_stop()].text
		if not district.cleared:
			task = "Help Willow" if enemy==null else "Defend the taproom"
		elif district.count()==3:
			task = "Escape through the front door"
		elif district.RESCUES.has(target) and not district.rescued(target):
			task = {"cook":"Lift the cook's fallen rack","porter_trapped":"Release the cellar hoist","fiddler":"Free the fiddler on the balcony"}[target]
		return "Civilians Rescued: %d / 3   •   %s" % [district.count(),task]
	if SaveManager.progress>=Story.STEPS.size():
		return "Explore Aethelgard"
	var step: Array = Story.STEPS[SaveManager.progress]
	return TITLES[step[0]]+"   /   "+step[2]

func hub() -> bool:
	return stage in Story.HUBS

func place(pos: Vector3) -> void:
	if stage in [8,28,53,68] and not district.street_open(pos):
		pos = district.points.lantern+Vector3.BACK*2
	if stage==11 and not district.street_open(pos):
		pos = district.points.foyer
	if stage in [29,39]:
		pos.z = clampf(pos.z,-2.8,2.8)
		pos.y = district.altitude+0.02
	if stage==3 and absf(pos.x+16)<4.3 and absf(pos.z+8)<4.3:
		pos = district.points.edge+Vector3.UP*0.02
	# Earlier Emberbrook saves could stand on the new inn footprint.
	if stage==0 and absf(pos.x)<4.1 and absf(pos.z+8.0)<4.1:
		pos = district.points.lark+Vector3.UP*0.02
	if stage==0 and absf(pos.x+32.0)<4.1 and absf(pos.z-8.0)<4.1:
		pos = district.points.smith+Vector3.UP*0.02
	for i: int in team.size():
		team[i].position = pos+ [Vector3.ZERO,Vector3(-1.9,0,-1.55),Vector3(-1.9,0,1.55),Vector3(-3.7,0,0)][i]
		team[i].destination = null
	if stage!=1:
		for i: int in range(1,4):
			if district.tile(roundi(team[i].position.x/8),roundi(team[i].position.z/8)) not in [".","=","B"]:
				team[i].position = pos+Vector3(0,0,i*0.8)
			team[i].position.y = district.Paths.height(stage,team[i].position.x)+0.02
	if district.has_method("clear_position"):
		for member: Variant in team:
			member.position = district.clear_position(member.position)
	previous = team[0].position
	trail.reset(team)
	for i: int in trail.CAPACITY:
		trail.trail[posmod(-i,trail.CAPACITY)] = previous + Vector3.LEFT*i*0.1

func sync() -> void:
	PartyManager.update_max()
	if stage==26 and district.has_node("MayorRecon"):
		district.get_node("MayorRecon").visible = PartyManager.bench.has(6)
	for i: int in team.size():
		team[i].visible = i==0 or not GameState.is_on_overworld
		Art.apply(team[i],PartyManager.stats(PartyManager.active[i]))
	if GameState.is_on_overworld:
		team[0].miniature()

func _ready() -> void:
	camp.game = self
	inquiry.game = self
	puzzle.game = self
	explore.theme = Art.theme()
	hud.theme = explore.theme
	build_ui()
	for i: int in 4:
		var member: Variant = Rig.instantiate()
		add_child(member)
		member.leader = i == 0
		if member.leader:
			member.select_object = click_object
		member.sprite.set_layer_mask_value(2,true)
		team.append(member)
	var fill := DirectionalLight3D.new()
	fill.light_cull_mask = 2
	fill.rotation_degrees = Vector3(-25,12,0)
	fill.light_color = Color("e1eaff")
	fill.light_energy = 0.46
	add_child(fill)
	var dust: GPUParticles3D = GPUParticles3D.new()
	dust.amount = 92
	dust.lifetime = 7.0
	dust.visibility_aabb = AABB(Vector3(-19,-8,-19),Vector3(38,22,38))
	var air: ParticleProcessMaterial = ParticleProcessMaterial.new()
	air.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	air.emission_box_extents = Vector3(12,3,9)
	air.gravity = Vector3(0.038,0.06,-0.017)
	air.scale_min = 0.28
	air.scale_max = 1.0
	dust.process_material = air
	var fleck: BoxMesh = BoxMesh.new()
	fleck.size = Vector3.ONE*0.036
	var glow: StandardMaterial3D = StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color("ffdfa3")
	fleck.material = glow
	dust.draw_pass_1 = fleck
	team[0].add_child(dust)
	dust.position.y = 2.4
	battle.finished.connect(result)
	battle.ravens_requested.connect(summon_ravens)
	battle.dream_fractured.connect(fracture)
	Optics.install(self)
	if SaveManager.launch_slot>0:
		var slot: int = SaveManager.launch_slot
		SaveManager.launch_slot = 0
		if SaveManager.load_slot(slot,self):
			return
		enter(0)
		say(["The selected save could not be loaded. Open Menu to choose another slot."],close)
		return
	enter(0)

func build_ui() -> void:
	for side: String in ["left","right","top","bottom"]:
		explore.add_theme_constant_override("margin_"+side,24)
	var stack: VBoxContainer = VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	explore.add_child(stack)
	var top := HBoxContainer.new()
	stack.add_child(top)
	var balance := Control.new()
	balance.custom_minimum_size.x = 166
	balance.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(balance)
	title = Label.new()
	title.theme_type_variation = "Chapter"
	title.add_theme_font_size_override("font_size",30)
	title.add_theme_stylebox_override("normal",Art.frame("rim"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	title.custom_minimum_size = Vector2(376,58)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(center)
	center.add_child(title)
	menu_button = hud.button(top,"Menu",camp.open)
	menu_button.custom_minimum_size = Vector2(166,56)
	menu_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	menu_button.theme_type_variation = "Command"
	menu_button.draw.connect(draw_gear)
	var gap: Control = Control.new()
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(gap)
	modal = VBoxContainer.new()
	modal.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(modal)
	var footer: HBoxContainer = HBoxContainer.new()
	stack.add_child(footer)
	footer.add_theme_constant_override("separation",12)
	action = hud.button(footer,"",interact)
	action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	action.custom_minimum_size.y = 74
	hint = Label.new()
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hint.offset_left = 27
	hint.offset_right = -27
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",17)
	hint.autowrap_mode = TextServer.AUTOWRAP_OFF
	hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	action.add_child(hint)
	var strip := preload("res://scripts/FieldStrip.gd").new()
	strip.game = self
	footer.add_child(strip)

func draw_gear() -> void:
	var p := Vector2(31,menu_button.size.y*0.5)
	var tint := Color("ce9d59")
	for tooth: int in 10:
		var axis := Vector2.UP.rotated(tooth*TAU/10)
		menu_button.draw_line(p+axis*8,p+axis*13,tint,3,true)
	menu_button.draw_arc(p,8,0,TAU,32,tint,3,true)
	menu_button.draw_circle(p,3,Color("6be8ff"))

func _unhandled_input(event: InputEvent) -> void:
	if battle.running:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_I and mode=="":
		camp.inventory()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_M:
		if mode=="atlas":
			close()
		elif mode=="":
			atlas()
	if event.is_action_pressed("cancel") and mode=="":
		camp.open()
	elif event.is_action_pressed("cancel") and mode in ["quit","options","party","camp","atlas","puzzle","world"]:
		close()
	elif event.is_action_pressed("interact") and mode == "dialogue":
		advance()

func panel(kind: String) -> void:
	pending_click = ""
	mode = kind
	title.get_parent().get_parent().visible = not (stage==MANOR and kind=="dialogue")
	action.get_parent().visible = mode.is_empty()
	menu_button.disabled = not mode.is_empty()
	if not kind.is_empty() and fight_type not in ["wild","patrol"]:
		route_goal = ""
	for child: Node in modal.get_children():
		modal.remove_child(child)
		child.queue_free()
	team[0].locked = not mode.is_empty()
	team[0].destination = null
	action.visible = mode.is_empty()

func close() -> void:
	panel("")
	trail.set_formation_mode("staggered")

func options() -> void:
	if mode in ["dialogue","journey","credits","puzzle"]:
		return
	panel("options")
	hud.button(modal,"ATB mode   /   "+("Wait" if GameState.wait_mode else "Active"),toggle_mode).grab_focus()
	for channel: String in AudioManager.levels:
		hud.button(modal,"%s   /   %d%%" % [channel.capitalize(),AudioManager.levels[channel]],adjust_mix.bind(channel))
	hud.button(modal,"Quit Game",confirm_quit)
	hud.button(modal,"Resume",close).grab_focus()

func confirm_quit() -> void:
	panel("quit")
	var frame := PanelContainer.new()
	frame.custom_minimum_size.x = 530
	modal.add_child(frame)
	var stack := VBoxContainer.new()
	frame.add_child(stack)
	var warning := Label.new()
	warning.text = "Quit Game? Unsaved progress will be lost."
	stack.add_child(warning)
	hud.button(stack,"Save & Quit",camp.slots.bind(true)).disabled = enemy!=null
	hud.button(stack,"Quit Without Saving",exit_game)
	hud.button(stack,"Cancel",close).grab_focus()

func exit_game() -> void:
	AudioManager.stop_all()
	get_tree().quit()

func toggle_camp() -> void:
	if mode in ["dialogue","journey","credits","puzzle"] or enemy!=null or battle.running or stage==1:
		return
	PartyManager.capture(team)
	if stage!=CAMP:
		origin = {"stage":stage,"position":team[0].position,"threat":threat,"cleared":cleared,"patrol":sentry_time}
		enter(CAMP)
	else:
		var saved: Dictionary = origin
		enter(saved.stage)
		place(saved.position)
		camera.position = camera_offset()+saved.position
		threat = saved.threat
		cleared = saved.cleared
		sentry_time = saved.patrol
		update_target()

func adjust_mix(channel: String) -> void:
	AudioManager.adjust(channel)
	options()

func toggle_mode() -> void:
	GameState.toggle_wait()
	options()

func party(slot: int = -1) -> void:
	if mode in ["dialogue","journey","credits"]:
		return
	panel("party")
	if slot < 0:
		for i: int in 4:
			var id: int = PartyManager.active[i]
			hud.button(modal,"%s   /   %s" % [PartyManager.actors[id].name,PartyManager.classes[id].name],party.bind(i))
	else:
		if slot>0:
			hud.button(modal,"Lead the party",promote.bind(slot))
		for i: int in PartyManager.bench.size():
			hud.button(modal,"Swap in   /   "+PartyManager.actors[PartyManager.bench[i]].name,exchange.bind(slot,i))
	hud.button(modal,"Resume",close).grab_focus()

func promote(slot: int) -> void:
	PartyManager.capture(team)
	var first: int = PartyManager.active[0]
	PartyManager.active[0] = PartyManager.active[slot]
	PartyManager.active[slot] = first
	sync()
	close()

func exchange(slot: int,index: int) -> void:
	PartyManager.capture(team)
	PartyManager.swap(slot,index)
	sync()
	close()

func say(dialogue: Array,then: Callable,event_art: int=-1) -> void:
	scene_art = event_art
	lines.clear()
	for speech: String in dialogue:
		var split := speech.find("  /  ")
		var who := speech.left(split+5) if split>=0 else ""
		var body := speech.substr(who.length())
		while body.length()>195 or body.count(". ")+body.count("? ")+body.count("! ")>=3:
			var cut := 0
			var count := 0
			for i: int in mini(190,body.length()-1):
				if body[i] in [".","?","!"] and body[i+1]==" ":
					cut = i+1
					count += 1
					if count>=2:
						break
			if cut==0:
				cut = body.rfind(" ",185)
			if cut<=0:
				break
			lines.append(who+body.left(cut))
			body = body.substr(cut).strip_edges()
		lines.append(who+body)
	followup = then
	trail.set_formation_mode("staggered")
	for member: Variant in team:
		member.velocity = Vector3.ZERO
		member.destination = null
		member.animate("idle")
	if stage!=MANOR and not battle.running:
		var focus: Vector3 = team[0].position
		if district.points.has(target) and focus.distance_to(district.points[target])<4:
			focus = focus.lerp(district.points[target],0.48)
		camera.position = focus+Vector3.UP*0.65+camera.basis.z*32.5
		Optics.focus(camera,focus)
	advance()

func advance() -> void:
	if lines.is_empty():
		close()
		followup.call()
		return
	panel("dialogue")
	var scenes: Dictionary = {14:0,20:0,41:1,28:3,39:4,50:5,51:6,84:7,87:8,98:2}
	var illustration: int = 2 if lines[0].begins_with("Alek  /") else scenes.get(SaveManager.progress,-1)
	if SaveManager.progress==39 and stage==37 and followup==start_step:
		illustration = -1
	if scene_art>=0:
		illustration = scene_art
	if illustration>=0 and (scene_art>=0 or followup==start_step or (stage==13 and SaveManager.progress==39)):
		var art: TextureRect = TextureRect.new()
		art.custom_minimum_size.y = 290
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.texture = load("res://assets/sprites/story/event%d.png"%illustration)
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		modal.add_child(art)
	var box: PanelContainer = PanelContainer.new()
	box.custom_minimum_size = Vector2(1160,206)
	box.add_theme_stylebox_override("panel",Art.frame("voice"))
	modal.add_child(box)
	var content: VBoxContainer = VBoxContainer.new()
	var body := HBoxContainer.new()
	box.add_child(body)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(content)
	var words: String = lines.pop_front()
	if stage==MANOR and SaveManager.progress==2:
		district.cue(words)
	if stage in [9,WING] and SaveManager.progress==14 and "knees buckle" in words:
		for member: Variant in team:
			if member.atb.stats.id==5:
				member.animate("hurt")
	var split: int = words.find("  /  ")
	var row: HBoxContainer = HBoxContainer.new()
	content.add_child(row)
	var speaker_name: Label = Label.new()
	speaker_name.text = words.left(split) if split>0 else TITLES[stage]
	var portrait: String = GameState.story_portraits.get(speaker_name.text,"")
	if split>0 and speaker_name.text=="Max":
		portrait = PartyManager.actors[2].sprites.portrait_path
	if split>0 and not portrait.is_empty() and ResourceLoader.exists(portrait):
		var face := TextureRect.new()
		face.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		face.texture = load(portrait)
		face.custom_minimum_size = Vector2(112,112)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		body.add_child(face)
		body.move_child(face,0)
	speaker_name.theme_type_variation = "Speaker"
	speaker_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(speaker_name)
	hud.button(row,"Continue",advance).size_flags_horizontal = Control.SIZE_SHRINK_END
	var line: Label = Label.new()
	line.add_theme_font_size_override("font_size",21)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.text = words.substr(split+5) if split>0 else words
	content.add_child(line)


func enter(index: int,arrival: String="") -> void:
	close()
	if district:
		remove_child(district)
		district.queue_free()
	stage = index
	GameState.is_on_overworld = stage==7
	if stage!=CAMP:
		SaveManager.visited[stage] = true
		origin = {}
	sentry = null
	enemy = null
	fight_type = ""
	target = ""
	route_goal = ""
	cleared = false
	threat = randf_range(18,35)
	if index==PARK:
		district = preload("res://scenes/towns/Spirehaven_SkysedgePark.tscn").instantiate()
	elif index==BANQUET:
		district = preload("res://scenes/towns/Cloudwalk_BanquetHall.tscn").instantiate()
	elif index==11:
		district = preload("res://scenes/dungeons/Spirehaven_GrandArena.tscn").instantiate()
	elif index==WING and Expeditions.MAPS.has(SaveManager.progress):
		district = load("res://scenes/dungeons/"+Expeditions.MAPS[SaveManager.progress].file+".tscn").instantiate()
	elif index==WING and Rooms.FILES.has(SaveManager.progress):
		district = load("res://scenes/dungeons/"+Rooms.FILES[SaveManager.progress]+".tscn").instantiate()
	else:
		district = LandScene.instantiate() if index==7 else load("res://scenes/maps/"+MAPS[index]+".tscn").instantiate()
	add_child(district)
	route_cache = ""
	Journal.place_note(self)
	inquiry.refresh()
	refresh_sky()
	if hub():
		SaveManager.stations[index] = true
		last_checkpoint = index
	title.text = district.plan[0] if stage==WING else "Emberbrook — Burning Tavern" if stage==1 else TITLES[index]
	sync()
	team[0].speed = 10.0 if stage==7 else (5.6 if stage!=1 else 4.6)
	var pos: Vector3 = Vector3(0,0.02,0.6) if stage==CAMP else Vector3(-3.3,0.02,0)
	if stage==7:
		pos = Land.spot(0)+Vector3.BACK*1.5
	if stage==WING:
		pos = district.spawn()
		threat = 14.0
	if stage==1:
		speaker = Rig.instantiate()
		district.add_child(speaker)
		district.player = team[0]
		district.party = team
		speaker.position = Vector3(-2,0,-0.76)
		speaker.visible = not district.cleared
		threat = 12.0
		Art.apply(speaker,PartyManager.stats(7))
	else:
		district.player = team[0]
		district.party = team
		if district.points.has(arrival):
			pos = district.points[arrival]+Vector3(0,0.02,1.5)
		if stage in Story.NPCS:
			var info: Array = Story.NPCS[stage]
			speaker = Rig.instantiate()
			district.add_child(speaker)
			speaker.position = district.points[info[0]]+Vector3(0,0,-1.3)
			Art.apply(speaker,PartyManager.stats(info[1]))
			speaker.visible = not GameState.flags.get(PartyManager.actors[info[1]].recruitment.flag,false)
		if stage==26 and GameState.flags.get("Forge_Return",false):
			var mayor: Variant = Rig.instantiate()
			mayor.name = "MayorRecon"
			district.add_child(mayor)
			mayor.position = district.points.bench+Vector3(0,0,-1.4)
			Art.apply(mayor,PartyManager.stats(6))
			mayor.visible = PartyManager.bench.has(6)
	if stage in Story.DANGER and stage in preload("res://scripts/SidePaths.gd").AREAS and not (stage==5 and GameState.flags.get("Double_Defeated",false)) and not GameState.flags.has("Patrol_"+str(stage)):
		sentry = EnemyRig.instantiate()
		district.add_child(sentry)
		var guard: Dictionary = GameState.enemies[Story.DANGER[stage][0]].duplicate(true)
		Art.apply(sentry,guard,true)
		sentry.locked = true
		sentry_origin = district.points.strongbox
		sentry_origin.z = 0
		sentry.position = sentry_origin
		sentry.animate("walk")
	place(pos)
	camera.position = field_camera(pos)
	Optics.focus(camera,pos)
	AudioManager.visit(stage,SaveManager.progress)
	AudioManager.play("steam","ambient",-24)
	update_target()

func camera_offset() -> Vector3:
	return camera.basis.z*(55.0 if stage==7 else (30.0 if stage==1 else 34.5))

func field_camera(pos: Vector3) -> Vector3:
	if stage==PARK:
		return pos+Vector3(0,.65,-1.65)+camera.basis.z*49.
	if stage==11:
		return pos+Vector3.UP*.9+camera.basis.z*lerpf(66.,39.,smoothstep(-3.,10.,pos.z))
	if stage in [8,28,53,67,68]:
		return Vector3(pos.x,1.15,pos.z-1.35)+camera.basis.z*48.0
	if stage==MANOR:
		# Frame the tall rear walls without pushing the party into the status strip.
		var rise := 1.0-smoothstep(-15,-7,pos.z)+smoothstep(3,8,pos.z)*(1.0-smoothstep(9,16,pos.z))
		return Vector3(pos.x,0.95+rise*0.9,pos.z-1.6)+camera.basis.z*40.5
	if stage==CAMP:
		return camera.basis.z*40.5+Vector3(pos.x*0.25,0,-0.65)
	if stage==0:
		var frame := Vector3(pos.x,0,pos.z)
		for key: String in ["lark","manor","mill","smith"]:
			var distance: float = frame.distance_to(district.points[key])
			var weight: float = 1.0-smoothstep(4.0,10.0,distance)
			if weight>0:
				var rise: float = 4.1 if key=="manor" else 2.85
				return frame+camera_offset()+weight*(camera.basis.z*4.0+Vector3.UP*rise)
	return camera_offset()+Vector3(pos.x,0,pos.z)

func update_target() -> void:
	target = ""
	var nearest: float = 3.0
	for key: String in district.points.keys()+district.locals.keys():
		var distance: float = team[0].position.distance_to(interaction_point(key))
		if distance<nearest:
			target = key
			nearest = distance
	if pending_click!="" and team[0].position.distance_to(interaction_point(pending_click))<2.5:
		target = pending_click
	action.disabled = target.is_empty() or enemy!=null
	hint.modulate = Color("ffdb90") if target!="" else Color("efe3c8")
	var goal: String = objective().replace(TITLES[stage]+"   /   ","")
	if stage==8 and target=="study" and inquiry.state(inquiry.current()).is_empty():
		goal = {9:"Trace the mirror",21:"Find a guide",86:"Compare the powder"}.get(SaveManager.progress,goal)
	if stage==CAMP:
		goal = "Return to "+TITLES[origin.get("stage",0)]
	var cache: String = str(SaveManager.progress)+goal
	if route_cache!=cache:
		next_hint = Journal.next_stop(self)
		route_cache = cache
	var destination := Journal.short_line(next_hint.replace(" • Observatory",""),24)
	var clue := Journal.short_line(Journal.recent(),20)
	var caption := ""
	if target!="":
		caption = district.locals[target].caption if district.locals.has(target) else district.labels[target].text
	hint.text = ("[Interact]  "+caption+"    •    "+goal if caption!="" and caption!=goal else ("[Interact]  " if caption!="" else "Goal  •  ")+goal)+"\nClue  •  "+clue+"    ›    Next  •  "+destination
	if stage==1:
		hint.text = goal+"\n"+("[Interact]  "+caption if caption!="" else "Next  •  "+destination)

func danger() -> bool:
	if stage==WING:
		var p: Vector3 = team[0].position
		if district.has_method("move_lock"):
			return absf(p.x)<25 and absf(p.x)>6
		return absf(p.x)<25 and absf(absf(p.x)-16)>4.5
	if stage==7:
		return false
	if stage==5 and GameState.flags.get("Double_Defeated",false):
		return false
	if stage==1 and (not district.cleared or absf(team[0].position.x)>11 and absf(team[0].position.x)<21):
		return false
	if not Story.DANGER.has(stage):
		return false
	for key: String in district.points:
		if team[0].position.distance_to(district.points[key])<5:
			return false
	return true

func _physics_process(delta: float) -> void:
	if battle.running or mode!="":
		return
	var hero: Vector3 = team[0].position
	var focus: Vector3 = hero
	var framing: Vector3 = field_camera(hero) if stage in [0,8,11,28,53,67,68,PARK,CAMP,MANOR] else focus+camera_offset()
	camera.position = camera.position.lerp(framing,1.0-exp(-8*delta))
	Optics.focus(camera,hero)
	if stage==MANOR:
		camera.attributes.dof_blur_far_distance += 3.6
		camera.attributes.dof_blur_amount = 0.075
	if stage in [8,11,28,53,67,68,PARK]:
		camera.attributes.dof_blur_amount = .038
		camera.attributes.dof_blur_far_distance += 6.
	if stage==7:
		camera.attributes.dof_blur_far_distance += 2.5
		camera.attributes.dof_blur_near_distance -= 1.8
	if enemy!=null:
		clock += delta
		enemy.position.z = sin(clock*1.4)*1.65
		enemy.animate("walk")
		if hero.distance_to(enemy.position)<3.2:
			engage()
		return
	update_target()
	if stage==1:
		district.scorch(delta)
		if district.burn_delay>0.65:
			hint.text = "Move clear of the fire   •   Civilians Rescued: %d / 3" % district.count()
	if pending_click!="":
		if Input.get_vector("move_left","move_right","move_up","move_down")!=Vector2.ZERO:
			pending_click = ""
		elif target==pending_click:
			team[0].destination = null
			interact()
			return
		elif team[0].destination==null:
			pending_click = ""
	if sentry!=null:
		sentry_time += delta
		sentry.position.x = sentry_origin.x-3.7+sin(sentry_time)*4.6
		sentry.sprite.flip_h = cos(sentry_time)>0
		if hero.distance_to(sentry.position)<3.4:
			start_fight(sentry.atb.stats.id,"patrol")
			return
	if stage==7:
		var distance := minf(hero.distance_to(previous),team[0].speed*delta)
		if travel_risk.advance(district,hero,distance,delta):
			travel_risk.begin(self)
			return
	if danger():
		threat -= (0.68 if stage==WING and district.has_method("move_lock") else 1.65 if hero.y>0.45 else 1.0)*minf(hero.distance_to(previous),team[0].speed*delta)
		if threat<=0:
			start_fight(encounters().pick_random(),"wild")
			return
	previous = hero
	if Input.is_action_just_pressed("interact") and not action.disabled:
		interact()

func refresh_sky() -> void:
	var sea: bool = stage in [20,41]
	var fire: bool = stage==16 and GameState.flags.get("Spire_Burning",false)
	var watch: bool = stage==4 and SaveManager.progress==105
	var air: Environment = $World.environment
	air.fog_light_color = Color("ac4325") if fire else (Color("154f7e") if watch else Color(0.23,0.2,0.37))
	air.fog_density = 0.012 if fire or watch else 0.006
	air.ambient_light_energy = 0.25
	$Moon.light_energy = 0.85 if watch else 2.35
	$Moon.light_color = Color("7bbaff") if watch else (Color("ffac75") if fire else Color("ffdbab"))

	if stage in [8,28,53,67,68]:
		air.fog_light_color = {8:Color("394569"),28:Color("b43519"),53:Color("90aace"),67:Color("502630"),68:Color("5e4b73")}[stage]
		air.ambient_light_energy = .43
		$Moon.light_energy = 1.38 if stage in [28,67] else 1.82
		$Moon.light_color = Color("aecfff") if stage==53 else Color("ffdaab")
	if stage==PARK:
		air.fog_light_color = Color("657bac")
		air.fog_density = .004
		air.ambient_light_energy = .54
	if stage==MANOR:
		$Moon.light_energy = 1.04
		$Moon.light_color = Color("d6d9ff")
		air.ambient_light_energy = 0.38
	if stage==WING:
		match district.family:
			"rail":
				air.fog_light_color = Color("385381")
				air.fog_density = 0.016
				$Moon.light_color = Color("89aaff")
			"dream":
				air.fog_light_color = Color("623287")
				air.fog_density = 0.012
				$Moon.light_color = Color("ffbde6")
			"steam","siege":
				air.fog_light_color = Color("76352b")
				air.fog_density = 0.008
	if stage==WING and district.has_method("move_lock"):
		air.fog_light_color = district.water
		air.fog_density = .008
		$Moon.light_color = Color("c4e7ff") if district.chapter_key in [78,95,121,158] else Color("ffddb3")
		if district.chapter_key==95:
			air.fog_density = .018
	if stage==CAMP:
		air.fog_light_color = Color("183956")
		air.fog_density = 0.009
		$Moon.light_color = Color("80adff")
		$Moon.light_energy = 1.35
	if sea:
		air.fog_light_color = Color("006b93")
		air.fog_density = 0.019
		$Moon.light_color = Color("74f5ff")
	if stage==61:
		air.fog_density = 0.003
		$Moon.light_color = Color("b4ceff")
	if stage==37:
		air.fog_light_color = Color("74326f")
		air.fog_density = 0.016

# Resolve the first open exit using the same travel rules as interaction.
func waypoint() -> String:
	var focus_key := inquiry.guide()
	if focus_key!="":
		return focus_key
	if SaveManager.progress==78 and stage==21:
		return "iron"
	if SaveManager.progress==78 and stage in [53,28] and inquiry.current()!=-1:
		return "gate_light" if stage==53 else "brother"
	if stage==11 and SaveManager.progress in [16,18] and not GameState.flags.has("AlekDraw"):
		return "alek"
	if stage in [WING,MANOR]:
		return district.guide()
	if stage==7:
		if district.points.has("expedition"):
			return "expedition"
		if SaveManager.progress==7:
			return "city"
		var key: String = Land.key_for(GameState.flags.get("MapPort",Land.goal()))
		return key if district.points.has(key) else "home"
	if stage==1:
		return district.next_stop()
	if stage==CAMP:
		return "camp_exit"
	if stage==BANQUET:
		return "table" if SaveManager.progress==19 else "lift"
	if SaveManager.progress>=Story.STEPS.size():
		return ""
	var step: Array = Story.STEPS[SaveManager.progress]
	var destination: int = inquiry.anchor(inquiry.current())[0] if inquiry.current()>=200 else step[0]
	if stage==destination:
		if stage==50 and SaveManager.progress==145 and not GameState.flags.get("Druid_Supplies_Delivered",false):
			return "supply_post"
		return "overlook" if Garden.meeting_pending() else step[1]
	var queue: Array[int] = [stage]
	var first: Dictionary = {stage:""}
	while not queue.is_empty():
		var here: int = queue.pop_front()
		for entry: Array in district.STOPS.get(here,[]):
			var key: String = entry[0]
			var link: Array = Story.LINKS.get(str(here)+"_"+key,Story.LINKS.get(key,[]))
			if link.is_empty() or first.has(link[0]) or (link.size()>2 and SaveManager.progress<link[2]):
				continue
			first[link[0]] = key if here==stage else first[here]
			if link[0]==destination:
				return first[link[0]]
			queue.append(link[0])
	return ""

func atlas() -> void:
	if stage==7:
		world()
		return
	if mode in ["dialogue","puzzle","journey","credits"] or stage==1:
		return
	panel("atlas")
	var frame: PanelContainer = PanelContainer.new()
	modal.add_child(frame)
	var row: HBoxContainer = HBoxContainer.new()
	frame.add_child(row)
	var canvas: Variant = preload("res://scripts/Atlas.gd").new()
	canvas.region = district
	canvas.location = team[0].position
	canvas.custom_minimum_size = Vector2(640,485)
	canvas.objective = waypoint()
	row.add_child(canvas)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size.x = 386
	scroll.follow_focus = true
	row.add_child(scroll)
	var side: VBoxContainer = VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(side)
	var i: int = 0
	for key: String in district.points:
		i += 1
		var button: Button = hud.button(side,"%d   /   %s" % [i,district.labels[key].text],navigate.bind(key))
		if key==canvas.objective:
			button.add_theme_color_override("font_color",Color("ffcb73"))
			button.text = "> "+button.text
	hud.button(side,"Close",close).grab_focus()

func interaction_point(key: String) -> Vector3:
	return district.locals[key].point if district.locals.has(key) else district.points[key]

func click_object(screen: Vector2) -> bool:
	if mode!="" or battle.running or enemy!=null:
		return false
	pending_click = ""
	route_goal = ""
	var radius: float = 28.0*get_viewport().get_visible_rect().size.y/720.0
	var best: float = 1.0
	for key: String in district.points.keys()+district.locals.keys():
		var p: Vector3 = interaction_point(key)
		if camera.is_position_behind(p):
			continue
		var resident: bool = district.locals.has(key)
		var center := p+Vector3.UP if resident else p+Vector3(0,1,-1.6)
		var npc: Node3D = district.get_node_or_null("NPC_"+key)
		if npc and npc.visible:
			center = npc.global_position
		elif district.lids.has(key):
			center = district.lids[key].global_position+Vector3.BACK*0.55
		elif stage==CAMP and key=="camp_exit":
			center = p
		var delta: Vector2 = screen-camera.unproject_position(center)
		var score: float = (delta/Vector2(radius,radius*1.45)).length()
		if not resident and district.markers[key].is_visible_in_tree():
			var icon: Vector2 = camera.unproject_position(district.markers[key].global_position)
			score = minf(score,screen.distance_to(icon)/radius)
		if not resident and district.labels[key].visible:
			var label: Label3D = district.labels[key]
			var d: Vector2 = screen-camera.unproject_position(label.global_position+Vector3.UP*0.22)
			score = minf(score,(d/Vector2(radius*maxf(1.1,label.text.length()*0.19),radius)).length())
		if score<best:
			pending_click = key
			best = score
	if pending_click=="":
		return false
	team[0].travel(interaction_point(pending_click))
	return true

func navigate(key: String) -> void:
	close()
	route_goal = key
	team[0].travel(district.points[key])

func interact() -> void:
	if mode!="" or enemy!=null or target=="":
		return
	pending_click = ""
	if inquiry.handle(target):
		return
	if stage in [8,25,26,28,50,53,55,58,59,60,62,66,67,68] and target=="lantern":
		camp.slots()
		return
	if stage==11 and target=="banquet" and SaveManager.progress>=19 and not Garden.meeting_pending():
		enter(BANQUET,"lift")
		return
	if stage==BANQUET:
		match target:
			"lift":
				enter(11,"banquet")
			"table":
				if SaveManager.progress==19:
					begin_event()
				else:
					say(["The banquet table has been cleared. Airship lights still drift beyond the windows."],close)
			"alek":
				say(["Alek  /  First plum pudding of the night's mine, Max. Leave room for a toast at the table." if SaveManager.progress==19 else "Alek  /  Six helpings of plum pudding. I'll never live that toast down, will I?"],close,2)
			"elincia":
				say(["Lady Elincia  /  I've brought the university's ledger weights. Join us at the center table when you're ready." if SaveManager.progress==19 else "Lady Elincia  /  I'll keep the copied cage bill safe at the university. Mind the airship lane on your way down."],close)
			"musicians":
				say(["The string quartet plays a warm brass-and-fiddle reel over the quiet hum of the lift cables."],close)
		return
	if stage==28 and SaveManager.progress<112 and target in ["grafts","crown","escape"]:
		say(["Rail forewoman  /  The inner works are sealed against the mist. We can only reach the rail controls."],close)
		return
	if stage==28 and target in ["gun_relay","brakes"]:
		say(["Recon  /  We need the rail diagram before we touch these."],close)
		return
	if stage==28 and target=="brother" and SaveManager.progress!=112:
		enter(7,Land.key_for(28))
		return
	if stage==53 and target=="nave" and SaveManager.progress!=152:
		say(["The singers have barred the sanctuary from within."],close)
		return
	if stage==8 and target=="study" and not district.Scenery.elincia_in_spirehaven():
		say(["A note in Elincia's hand  /  We've moved the instruments to our field lab in Cinderreach. Please keep recording the stars here. We can barely see them through the mist."],close)
		return
	if stage==8 and target=="library" and SaveManager.progress<=9:
		say(["Archivist  /  Speak to Lady Elincia in the rotunda for research clearance."],close)
		return
	if stage==11 and target=="banquet" and Garden.meeting_pending():
		say(["Max  /  The ribbon points to Skysedge. Let's hear Alek out before we go upstairs."],close)
		return
	if stage in [11,PARK] and district.handle(self,target):
		return
	if stage==7 and Land.CACHES.has(target):
		if GameState.flags.has(target):
			say(["Empty chest."],close)
		else:
			GameState.flags[target] = true
			say([Loot.chest(Land.CACHES[target][2])],close)
		return
	if stage==7 and target=="expedition" and inquiry.current()<200:
		enter(WING)
		return
	if target=="inscription":
		say(["Inscription  /  "+puzzle.inscription()],close)
		return
	if target=="fast_track":
		station_menu(stage)
		return
	if stage==0 and target=="manor" and SaveManager.progress>=2:
		enter(MANOR,"porch")
		return
	if stage in [WING,MANOR]:
		district.interact_room(self,target)
		return
	if stage==1 and target!="bard":
		if not district.cleared:
			say(["Willow  /  Help me clear the taproom first!"],close)
		elif target=="front":
			if district.count()<3:
				say(["Someone is still calling for help. "+objective()],close)
			else:
				PartyManager.capture(team)
				PartyManager.grant(55,0)
				sync()
				GameState.inventory[1] = GameState.inventory.get(1,0)+3
				GameState.flags.Lark_Evacuated = true
				say(["The fiddler counts heads outside. Everyone is out. Willow's song fades down the lane.","Rescue bonus   /   55 XP and 3 "+GameState.items[1].name+"."],finish_step)
		elif district.RESCUES.has(target):
			var rescued_key := target
			var helper: int = {"cook":3,"porter_trapped":6,"fiddler":1}[rescued_key]
			for ally: Variant in team:
				if ally.atb.stats.id==helper:
					ally.animate("cast")
			district.rescue(rescued_key)
			update_target()
			say([district.RESCUES[rescued_key][2],objective()],close)
		return
	if stage!=1 and district.locals.has(target):
		say([district.locals[target].line],close)
		return
	if stage==50 and target=="supply_post":
		if SaveManager.progress==145 and not GameState.flags.get("Druid_Supplies_Delivered",false):
			var had_bag: bool = GameState.inventory.has(67)
			GameState.inventory.erase(67)
			GameState.flags.Druid_Supplies_Delivered = true
			if district.has_node("DeliveredSatchel"):
				district.get_node("DeliveredSatchel").show()
			district.marker_progress = -1
			route_cache = ""
			Journal.collect("Supply Post","Unpacked the Druid's Satchel onto the southern distribution rack so the rooted druids can reach the supplies.")
			update_target()
			say([
				("You open the Druid's Satchel on the sheltered rack and lay out bandages, twine, and flasks where the creeping roots can carry them." if had_bag else "You sort the loose bandages, twine, and flasks onto the sheltered rack where the creeping roots can carry them."),
				"Iziz  /  Every grove-bound hand can reach them from here. Let's report back to the rooted druids."
			],close)
		elif GameState.flags.get("Druid_Supplies_Delivered",false):
			say(["The druid's supplies are already laid out on the rack."+(" Report back to the rooted druids." if SaveManager.progress==145 else "")],close)
		else:
			say(["An empty distribution rack bound in creeping roots. Whoever stocked it hasn't returned in years."],close)
		return
	if stage==50 and target=="roots" and SaveManager.progress==145 and not GameState.flags.get("Druid_Supplies_Delivered",false):
		say(["Druid  /  Bring the satchel to the supply post south of the crossing first. Once the medicine and twine are laid out there, our roots can carry them to everyone."],close)
		return
	var step: Array = Story.STEPS[SaveManager.progress] if SaveManager.progress<Story.STEPS.size() else []
	if not step.is_empty() and step[0]==stage and step[1]==target:
		if Expeditions.MAPS.has(SaveManager.progress) and not GameState.flags.get("BossCleared_"+str(SaveManager.progress),false):
			var expedition: Dictionary = Expeditions.MAPS[SaveManager.progress]
			Journal.collect(expedition.title,expedition.lead)
			say([expedition.lead],enter.bind(WING))
		elif Rooms.WINGS.has(SaveManager.progress):
			enter(WING)
		elif puzzle.available(SaveManager.progress):
			puzzle.open()
		else:
			begin_event()
		return
	if stage not in [8,67] and stage in Land.PORTS and target==Land.PORTS[stage][2] and SaveManager.progress>=4 and stage not in [2,27]:
		if Land.goal() in Land.PORTS:
			GameState.flags.MapPort = Land.goal()
			GameState.flags.MapDestination = Land.goal()
			GameState.flags.MapDoor = Land.PORTS[Land.goal()][2]
		enter(7,Land.key_for(stage))
		return
	var link: Array = Story.LINKS.get(str(stage)+"_"+target,Story.LINKS.get(target,[]))
	if stage==23 and target=="skiff" and SaveManager.progress>=97:
		say(["The skiffs have landed. Ilyra is waiting on the terrace."],close)
		return
	if stage==13 and target=="sleep" and SaveManager.progress>=40:
		PartyManager.rest()
		sync()
		say(["The net loft is quiet tonight."],close)
		return
	if stage==27 and target=="ascent" and SaveManager.progress>=116:
		say(["The forge has collapsed. The mountain pass ends here."],close)
		return
	if stage==13 and target=="sleep" and SaveManager.progress==39:
		say(["Rybak falls asleep to the creak of the nets. A familiar voice comes through the floorboards."],enter.bind(37,"veil"))
		return
	if stage==7:
		var id: int = district.destinations[target]
		if target.begins_with("rail"):
			station_menu(id)
			return
		if id==28 and SaveManager.progress>=116:
			say(["The engine has collapsed. The last relief train is already clear."],close)
			return
		var dest: int = GameState.flags.get("MapDestination",id) if GameState.flags.get("MapPort",-1)==id else id
		var door: String = GameState.flags.get("MapDoor","") if dest!=id or id==GameState.flags.get("MapPort",-1) else Land.PORTS[id][2]
		enter(dest,"guard" if dest==2 and SaveManager.progress==4 else door)
		return
	if not link.is_empty():
		if link.size()<3 or SaveManager.progress>=link[2]:
			cross(link[0],link[1])
		else:
			say(["Passage closed. "+objective()],close)
		return
	side_event(target)

func begin_event() -> void:
	var pending := inquiry.current()
	if pending>=0 and (pending>=200 or inquiry.state(pending).get("phase",0)!=3):
		say([objective()],close)
		return
	var step: Array = Story.STEPS[SaveManager.progress]
	say(Array(step[3].split("|")),start_step)

func start_step() -> void:
	var step: Array = Story.STEPS[SaveManager.progress]
	if step.size()>4 and step[4]>0:
		start_fight(step[4],"story")
	else:
		finish_step()

func finish_step() -> void:
	var step: Array = Story.STEPS[SaveManager.progress]
	var index: int = SaveManager.progress
	Journal.record(index,step)
	SaveManager.progress += 1
	if stage!=WING:
		Journal.place_note(self)
		inquiry.refresh()
	if ITEMS.has(index):
		GameState.inventory[ITEMS[index]] = 1
	if SWITCHES.has(index):
		GameState.flags[SWITCHES[index]] = true
	match index:
		9:
			if district.has_node("UndercoverMax"):
				district.get_node("UndercoverMax").hide()
		117:
			GameState.chapter = 5
		139:
			GameState.inventory.erase(66)
		145:
			GameState.inventory.erase(67)
		169:
			GameState.inventory.erase(59)
			for copy: Node3D in district.get_node("Simulacra").get_children():
				if copy.name!="Belladonna":
					var collapse: Tween = copy.create_tween()
					collapse.tween_property(copy,"scale",Vector3(0.01,0.01,0.01),0.75)
					collapse.tween_callback(copy.queue_free)
		172:
			GameState.flags.completed = true
			GameState.flags.new_game_plus = true
			GameState.flags.boss_rush = true
		24:
			GameState.chapter = 3
		116:
			if PartyManager.active.has(6) and not PartyManager.bench.is_empty():
				var replacement: int = PartyManager.bench.find(7)
				PartyManager.swap(PartyManager.active.find(6),maxi(0,replacement))
		47:
			GameState.inventory.erase(57)
		51,75:
			GameState.inventory[1] += 3
			GameState.inventory[2] += 2
		63:
			GameState.inventory[59] = 1
		64:
			GameState.flags.Spire_Burning = true
		66:
			GameState.flags.Spire_Burning = false
		93:
			GameState.inventory.erase(51)
		100:
			PartyManager.heroes[7].rank = maxi(PartyManager.heroes[7].rank,maxi(4,PartyManager.heroes[5].rank-1))
		105:
			refresh_sky()
			if district.has_node("NPC_watch"):
				district.get_node("NPC_watch").queue_free()
		107:
			preload("res://scripts/FrontierScenery.gd").actor(district,"clinic",district.points.clinic,"cast8")
		109:
			GameState.chapter = 4
	SaveManager.journal.push_front("Complete   /   "+step[2])
	if step.size()>8:
		if PartyManager.recruit(TITLES[stage]):
			speaker.hide()
	if step[1]=="manor":
		GameState.inventory[50] = 1
	if step[1]=="final":
		GameState.flags.Crownspire_Closed = true
		district.open_banquet()
	if index==23:
		GameState.inventory[54] = 1
	if step[1]=="city":
		GameState.chapter = 2
	if step[1]!="banquet":
		PartyManager.grant(PartyManager.story_xp(index),[0,290,115,175,215][PartyManager.tier()])
	sync()
	if index in [165,166,167]:
		for id: int in [[5,3],[2,7,4],[1]][index-165]:
			var stats: Dictionary = PartyManager.stats(id)
			if stats.hp>0:
				PartyManager.heroes[id].vitals = [maxi(1,stats.hp-ceili(stats.max_hp*0.1)),stats.mp,stats.tp]
		sync()
	if index==61:
		var revival := Array(step[7].split("|"))
		say(revival.slice(0,3),revive_max.bind(revival.slice(3),step))
	elif step.size()>7 and step[7]!="":
		say(Array(step[7].split("|")),depart.bind(step))
	else:
		depart(step)

func revive_max(reveal: Array,step: Array) -> void:
	GameState.flags.Max_Revived = true
	sync()
	say(reveal,depart.bind(step))

func station_menu(here: int) -> void:
	if not SaveManager.visited.has(here) or (not GameState.inventory.has(52) and not SaveManager.visited.has(4)):
		say(["Conductor  /  Register in town first. You’ll need a rail pass or a stamp from Cinderreach."],close)
		return
	camp.page("Aethelgard Rail   /   "+TITLES[here])
	for stop: int in Land.RAIL:
		if stop!=here and SaveManager.visited.has(stop):
			camp.option(TITLES[stop],ride.bind(stop))
	camp.option("Stay here",close).grab_focus()

func ride(stop: int) -> void:
	panel("journey")
	var train := Node3D.new()
	district.add_child(train)
	train.position = team[0].position+Vector3(-9,0,2.6)
	for i: int in 6:
		var part := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(2.8,1.45,1.4) if i<4 else Vector3(0.58,1,0.58)
		part.mesh = mesh
		part.material_override = district.surface(district.INK if i<4 else district.BRASS)
		part.position = Vector3(-3*i,0.92,0) if i<4 else Vector3(5-i,1.95,0)
		train.add_child(part)
	if stage==7:
		district.smoke(Vector3.ZERO)
		var steam: Node3D = district.get_child(-1)
		steam.reparent(train,false)
		steam.position = Vector3(1,2.5,0)
	var tween := train.create_tween()
	tween.tween_property(train,"position:x",train.position.x+30,1.6)
	tween.tween_callback(enter.bind(stop,"fast_track"))

func world(destination: int = -1,arrival: String = "") -> void:
	if stage in [WING,MANOR]:
		atlas()
		return
	if stage==1 or mode in ["dialogue","puzzle","journey","credits"] or battle.running:
		return
	var journey: bool = destination>=0
	panel("journey" if journey else "world")
	var frame: PanelContainer = PanelContainer.new()
	modal.add_child(frame)
	var row: HBoxContainer = HBoxContainer.new()
	frame.add_child(row)
	var chart: Variant = preload("res://scenes/ui/WorldMapOverlay.tscn").instantiate()
	if stage==7:
		chart.leader = team[0]
		if SaveManager.progress in [158,160,168]:
			chart.revealed[56] = true
		for id: int in district.destinations.values():
			chart.revealed[id] = true
	row.add_child(chart)
	var here: int = origin.get("stage",stage)
	chart.plot(here,destination if journey else here)
	var side: VBoxContainer = VBoxContainer.new()
	side.custom_minimum_size.x = 196
	row.add_child(side)
	var header: Label = Label.new()
	header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.text = TITLES[here]+"\n"+(("To "+TITLES[destination] if SaveManager.visited.has(destination) else "Exploring a new route") if journey else "Visit a rail station")
	if journey and not SaveManager.visited.has(destination):
		var reveal := header.create_tween()
		reveal.tween_interval(2.25)
		reveal.tween_callback(func() -> void: header.text = TITLES[here]+"\nTo "+TITLES[destination])
	side.add_child(header)
	if journey:
		pending_trip = enter.bind(destination,arrival)
		hud.button(side,"Continue journey",land).grab_focus()
		return
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(scroll)
	var links: VBoxContainer = VBoxContainer.new()
	links.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(links)
	for id: int in Land.RAIL:
		if stage!=7 and SaveManager.visited.has(id):
			var service := Label.new()
			service.text = TITLES[id]
			links.add_child(service)
	var go: Button = hud.button(side,"Walk here",func() -> void:
		var key := Land.key_for(chart.chosen)
		if district.points.has(key):
			navigate(key)
		else:
			var point := Land.Geo.world(Land.Geo.P[chart.chosen])
			close()
			route_goal = ""
			team[0].travel(district.clear_position(point)))
	go.hide()
	chart.selected.connect(func(id: int) -> void:
		header.text = chart.landmark_name(id)
		go.visible = stage==7 and (district.points.has(Land.key_for(id)) or id in [7,10,28,36,56]))
	if stage==7:
		header.text = "Aethelgard"
		for key: String in district.points:
			if key=="expedition" or key.begins_with("rail") or Land.CACHES.has(key):
				hud.button(links,"Dungeon" if key=="expedition" else chart.LABELS[district.destinations[key]] if key.begins_with("rail") else {"waycache_meadow":"Valley cache","waycache_rails":"Rail cache","waycache_highway":"Road cache","waycache_wood":"Forest cache"}[key],navigate.bind(key))
	elif here not in Story.HUBS:
		header.text = TITLES[here]+"\nBoard at a rail station"
	hud.button(side,"Close",close).grab_focus()

func land() -> void:
	if mode=="journey" and pending_trip.is_valid():
		pending_trip.call()

func cross(dest: int,door: String) -> void:
	var start: int = Land.SUBURBS.get(stage,stage)
	var end: int = Land.SUBURBS.get(dest,dest)
	if dest==7:
		end = Land.goal()
		dest = end
		door = Land.PORTS[end][2] if end in Land.PORTS else ""
	if stage!=7 and start in Land.PORTS and end in Land.PORTS and start!=end and stage!=1:
		GameState.flags.MapPort = end
		GameState.flags.MapDestination = dest
		GameState.flags.MapDoor = door
		enter(7,Land.key_for(start))
		place(Land.spot(start)+Vector3.BACK*1.65)
		camera.position = field_camera(previous)
	else:
		enter(dest,door)

func depart(step: Array) -> void:
	if stage==MANOR:
		enter(0,"manor")
		return
	if step.size()>5 and step[5]>=0:
		cross(step[5],step[6])
		if step[5]==62:
			epilogue()
	else:
		update_target()

func side_event(key: String) -> void:
	if key in ["archive","strongbox"]:
		var area: Array = district.Paths.AREAS[stage]
		var flag: String = district.Sites.flag(stage,"strongbox")
		if key=="archive":
			Journal.collect(TITLES[stage]+" archive",area[5])
			say([area[5]],close)
		elif GameState.flags.has(flag):
			say(["An empty strongbox."],close)
		else:
			var loot: int = area[4]
			GameState.flags[flag] = true
			say([Loot.chest(loot)],close)
		return
	if stage==26 and key=="bench" and PartyManager.bench.has(6) and GameState.flags.get("Forge_Return",false):
		say(["Recon  /  Leave the suits by the door. I'll mend the seals after I finish the town ledger."],close)
		return
	match key:
		"camp_oath":
			preload("res://scripts/CampTalk.gd").open(self)
		"camp_exit":
			toggle_camp()
		"camp_shop":
			camp.shop(false)
		"camp_forge":
			camp.shop(true)
		"camp_inn":
			camp.inn()
		"memories":
			epilogue()
		"challenge":
			rush()
		"rail":
			say(["Conductor  /  Your seats are reserved." if GameState.inventory.has(54) else "Conductor  /  Northbound service resumes in the morning."],close)
		"smith","market","host","library","view","edge":
			camp.services()
		"camp","garden","spring","hollow","inn":
			PartyManager.rest()
			sync()
			say(["The kettle sings. Everyone recovers their HP and MP."],close)
		"mill","porter":
			var item: String = "dock" if key=="mill" else "chest"
			var request: String = "Fetch the miller's belt from Ferry Landing." if key=="mill" else "Recover the porter's satchel at the abandoned cart."
			if GameState.flags.has(key) or GameState.flags.has("Matched_"+item):
				if not GameState.flags.has(key):
					PartyManager.grant(100,250)
					GameState.flags[key] = true
					SaveManager.journal.erase(request)
					SaveManager.journal.push_front("Complete   /   "+request)
					sync()
				say(["You found it! I'll tell everyone on the line what you did."],close)
			else:
				if not SaveManager.journal.has(request):
					say([request,"Several parcels went missing. How will you tell mine apart?"],inquiry.parcel_choice.bind(request,item))
				elif GameState.flags.has(item):
					say(["Check the parcel mark in the journal first."],camp.quests)
				else:
					say([request],close)
		"dock","chest","cache","ruins","salvage","supply":
			key = district.Sites.flag(stage,key)
			if GameState.flags.has(key):
				say(["Empty chest."],close)
			else:
				GameState.flags[key] = true
				say([Loot.chest(),"A parcel marked for the local workers lies beneath the gear."],close)
		_:
			say([Story.TIPS.get(key,"Next stop   /   "+objective())],close)

func encounters() -> Array:
	if travel_risk.away:
		return travel_risk.TABLES[travel_risk.area]
	return district.plan[6] if stage==WING else Story.DANGER[stage]

func start_fight(id: int,kind: String) -> void:
	pending_click = ""
	encounter = id
	fight_type = kind
	enemy = EnemyRig.instantiate()
	district.add_child(enemy)
	var data: Dictionary = GameState.enemies[id].duplicate(true)
	if id==12 and kind=="story":
		data.name = "Belladonna   /   Raven Doubles"
	data.max_hp = data.hp
	Art.apply(enemy,data,true,stage==WING and SaveManager.progress in [57,78,121,158,160,168])
	if id==2 and kind=="story":
		speaker.position = district.points.ambush+Vector3(-1,0,-2.1)
		speaker.animate("cast")
	pack = [enemy]
	var escorts: Array = {121:[122,122],126:[126],14:[3],104:[103],108:[107],111:[118],112:[117],115:[3,114],116:[114],117:[117,117],105:[105],101:[101]}.get(id,[])
	if kind=="story" and id==9 and stage in [56,57]:
		escorts = [9,9]
	if sentry!=null:
		sentry.hide()
	if kind=="arena":
		escorts = district.ROUNDS[GameState.flags.get("PitWins",0)].slice(1)
	elif kind=="expedition":
		escorts = district.record.adds.duplicate()
		if GameState.flags.get(district.flag+"_alarm",false):
			escorts.append(221)
	if kind=="patrol":
		escorts = [Story.DANGER[stage].back()]
	if kind=="wild":
		escorts = []
		var count: int = [0,0,1].pick_random() if stage==1 else [0,1,1,2].pick_random()
		for j: int in count:
			escorts.append(encounters().pick_random())
	for partner: int in escorts:
		var ally: Variant = EnemyRig.instantiate()
		district.add_child(ally)
		var info: Dictionary = GameState.enemies[partner].duplicate(true)
		info.max_hp = info.hp
		Art.apply(ally,info,true,true)
		ally.position = battle.snap(team[0].position+Vector3(4,0,2.65 if pack.size()==1 else -2.65))
		pack.append(ally)
	if kind=="arena":
		district.march(self)
		return
	if stage==1 and kind=="story":
		speaker.locked = true
		speaker.animate("ready")
		enemy.position = Vector3(5,0,0)
		action.disabled = true
		hint.text = "Objective: Protect Willow from the raider"
	else:
		enemy.position = battle.snap(team[0].position+Vector3(3,0,0))
		engage()

func engage() -> void:
	AudioManager.encounter(enemy.atb.stats,stage,SaveManager.progress,travel_risk.area if travel_risk.away else "")
	district.fighting = true
	if district.has_node("Simulacra"):
		district.get_node("Simulacra").hide()
	explore.hide()
	if stage==1 and fight_type=="story":
		battle.tutorial = preload("res://scripts/Prologue_TutorialBattle.gd").new()
		battle.resolver.guest = speaker
		speaker.position = battle.snap(team[0].position+Vector3(-1,0,-2.9))
		battle.begin(team+[speaker],enemy,camera,hud,pack)
	else:
		battle.begin(team,enemy,camera,hud,pack)

func result(won: bool) -> void:
	district.fighting = false
	if stage==60:
		district.get_node("Simulacra").show()
	explore.show()
	AudioManager.visit(stage,SaveManager.progress)
	for member: Variant in team:
		member.locked = false
		member.animate("idle")
	var data: Dictionary = enemy.atb.stats.duplicate(true)
	if won:
		for hero: Variant in team:
			var stats: Dictionary = hero.atb.stats
			if stats.hp>0:
				stats.hp = mini(stats.max_hp,stats.hp+roundi(stats.max_hp*stats.get("post_battle_hp_regen",0)))
		PartyManager.capture(team)
		if fight_type=="rush":
			Loot.banner(self,"Victory    •    Boss Rush    /    Exhibition")
		else:
			var awards := Loot.award(pack)
			if fight_type!="arena":
				Loot.banner(self,awards)
			else:
				district.earnings = awards.get_slice("\n",0)
	for unit: Variant in pack:
		unit.queue_free()
	if sentry!=null:
		if won and fight_type=="patrol":
			GameState.flags["Patrol_"+str(stage)] = true
			sentry.queue_free()
			sentry = null
		else:
			sentry.show()
	pack.clear()
	enemy = null
	if travel_risk.away:
		if won:
			PartyManager.capture(team)
		travel_risk.back(self)
	threat = randf_range(24,40)
	previous = team[0].position
	if fight_type=="rush":
		PartyManager.capture(team)
		refresh_sky()
		if not won or gauntlet.is_empty():
			if won:
				GameState.flags.Boss_Rush_Cleared = true
			PartyManager.rest()
			sync()
			say(["Boss Rush cleared!" if won else "The dream fades. Your party recovers."],enter.bind(62,"challenge"))
		else:
			say(["Next opponent   /   "+GameState.enemies[gauntlet.front()].name],rush_next)
		return
	if not won:
		# A wipe rolls back to the pre-fight party, without a free inn.
		sync()
		if fight_type=="arena":
			say(["Medic  /  You keep your earlier wins. Come see me before the rematch."],enter.bind(11,"foyer"))
			return
		if SaveManager.progress>=24:
			say(["The party regroups. Try again when you are ready."],retry.bind(stage,previous))
			return
		if stage==1:
			say(["The cook drags you clear of the smoke. Catch your breath and try again."],enter.bind(1))
		else:
			say(["The rail guard carries you back to safety."],enter.bind(last_checkpoint))
		return
	PartyManager.capture(team)
	sync()
	if fight_type=="trial":
		inquiry.trial_won()
	elif fight_type=="arena":
		district.won_round(self)
	elif stage==1 and fight_type=="story":
		speaker.animate("idle")
		GameState.flags.Lark_Raiders = true
		district.collapse(true)
		threat = 10
		update_target()
		say(["Victory   •   4 of 4  /  HP and MP carry over after battle, even on level-up. Use healing items or skills, or rest at an inn, campfire or Aether-Lantern.","Willow  /  Arthur’s family is safe. I’ll take them down the lane and keep singing so the others can find the door.","A beam crashes across the taproom. Three voices answer Willow’s song.","Recon  /  One in the storeroom, one below us and one on the balcony. Clear the debris, then meet at the south door."],send_willow_out)
	elif fight_type=="expedition":
		var source: Array = Story.STEPS[SaveManager.progress]
		Journal.collect(district.record.title+" • Cleared",data.name+" defeated. "+source[2]+".")
		enter(source[0],source[1])
		if puzzle.available(SaveManager.progress):
			GameState.flags["BossCleared_"+str(SaveManager.progress)] = true
			puzzle.open()
		else:
			begin_event()
	elif fight_type=="story":
		if stage==WING:
			var source: Array = Story.STEPS[SaveManager.progress]
			enter(source[0],source[1])
		finish_step()
	else:
		say([data.name+" defeated."],resume_route)

func send_willow_out() -> void:
	close()
	speaker.animate("walk")
	var exit: Tween = speaker.create_tween()
	exit.tween_property(speaker,"position",district.points.front,1.8)
	exit.tween_callback(speaker.hide)

func resume_route() -> void:
	if route_goal!="":
		navigate(route_goal)

func retry(map: int,point: Vector3) -> void:
	enter(map)
	place(point)
	camera.position = camera_offset()+point

var gauntlet: Array[int] = []
var roll: Tween

func summon_ravens() -> void:
	for side: int in [-1,1]:
		var raven: Variant = EnemyRig.instantiate()
		var data: Dictionary = GameState.enemies[6].duplicate(true)
		data.name = "Raven Swarm   /   "+("North" if side<0 else "South")
		data.max_hp = data.hp
		district.add_child(raven)
		Art.apply(raven,data,true,true)
		raven.position = battle.snap(enemy.position+Vector3(2.28,0,side*1.46))
		raven.locked = true
		raven.animate("ready")
		pack.append(raven)
		battle.foes.append(raven)
		battle.resolver.burst(raven,Color.MEDIUM_PURPLE)

func fracture() -> void:
	# The three reserves defend the dream while the active four keep their own ATB.
	var active_heroes: Array = battle.roster.values()
	for i: int in PartyManager.bench.size():
		var id: int = PartyManager.bench[i]
		var echo: Variant = Rig.instantiate()
		district.add_child(echo)
		Art.apply(echo,PartyManager.stats(id))
		echo.locked = true
		echo.position = battle.snap(enemy.position+Vector3(-2.5+i*2.5,0,-3.5))
		echo.animate("cast")
		battle.resolver.burst(echo,Color.AQUAMARINE)
		var guard: Variant = active_heroes[i%active_heroes.size()]
		guard.atb.effects.ward_shield = 2
		guard.atb.effects.erase("silence")
		guard.atb.effects.erase("blind")
		var fade: Tween = echo.create_tween()
		fade.tween_interval(1.3)
		fade.tween_property(echo.sprite,"modulate:a",0.0,.45)
		fade.tween_callback(echo.queue_free)
	$World.environment.fog_light_color = Color("bf1963")
	$World.environment.fog_density = 0.007
	if district.has_node("Somnium"):
		var sky: ShaderMaterial = district.get_node("Somnium").mesh.material
		district.create_tween().tween_method(func(amount: float) -> void: sky.set_shader_parameter("fracture",amount),0.0,1.0,1.0)
	$Moon.light_color = Color("ffbbde")
	var orbit: Node3D = district.get_node_or_null("DreamRing")
	if orbit:
		orbit.show()
		orbit.position = enemy.position
		var shift: Tween = orbit.create_tween().set_parallel()
		shift.tween_property(orbit,"rotation:x",0.14,1.2)
		shift.tween_property(orbit,"position:y",0.58,1.2)
		shift.tween_property(orbit,"scale",Vector3(0.34,0.38,0.46),1.2)

func epilogue() -> void:
	say([
		"Vespera  /  In the Crystal Palace an attendant steps over a sleeping dream spirit. Nobody else seems surprised.",
		"Somnium has been born anew. The scars left by the nightmare have vanished. Little spirits share the streets with everyone else.",
		"Max  /  Shinjiro, if you cry before the vows, I'm going to start too.",
		"At their wedding, Willow spots a familiar face in the crowd. She sets down her instrument and runs into the arms of her lost love.",
		"On the great inland lakes, Rybak drops his line over the side. For once the water holds nothing stranger than a fish.",
		"Drawn by the crown, the Mechan gather in Cinderreach. Recon leads them, keeping their workshop door open.",
		"Iziz unites the goblins in their first kingdom since the fall of the Red Banner Empire.",
		"Okarthel takes the long road home. Many adventures later, he returns to Perth to claim his throne.",
		"At Verdant Spire, friends gather each spring to repair what they damaged. This year the first saplings in the Whisperwood stand taller than Iziz."
	],credits)

func credits() -> void:
	panel("credits")
	var frame: PanelContainer = PanelContainer.new()
	frame.custom_minimum_size = Vector2(840,428)
	modal.add_child(frame)
	var window: Control = Control.new()
	window.clip_contents = true
	frame.add_child(window)
	var label: Label = Label.new()
	window.add_child(label)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.add_theme_font_size_override("font_size",25)
	label.add_theme_color_override("font_color",Color("ffe29b"))
	label.text = "Shadows Over Spirehaven\n\nAethelgard\n\nIziz   •   Rybak   •   Shinjiro\nRecon   •   Okarthel   •   Max   •   Willow\n\nStory and world\nThe original campaign and its players\n\nDevelopment and artwork\nShadows Over Spirehaven with OpenAI\n\nPowered by Godot Engine\ngodotengine.org/license\n\nThank you for playing"
	label.position.y = 400
	roll = create_tween()
	roll.tween_property(label,"position:y",-label.get_minimum_size().y,22.0)
	roll.tween_callback(finish_credits)
	hud.button(modal,"Return to Vespera   /   New Game+ and Boss Rush in Camp",finish_credits).grab_focus()

func finish_credits() -> void:
	if roll and roll.is_valid():
		roll.kill()
	close()
	update_target()

func new_plus() -> void:
	if not GameState.flags.get("new_game_plus",false):
		return
	panel("camp")
	hud.button(modal,"Restart unsaved run with current gear, levels and gold",restart_plus)
	hud.button(modal,"Cancel",camp.open).grab_focus()

func restart_plus() -> void:
	var heroes: Dictionary = PartyManager.heroes.duplicate(true)
	var gold: int = PartyManager.gold
	PartyManager.reset()
	PartyManager.heroes = heroes
	PartyManager.gold = gold
	PartyManager.rest()
	for id: int in GameState.inventory.keys():
		if GameState.items[id].category=="key_item":
			GameState.inventory.erase(id)
	GameState.chapter = 1
	GameState.flags = {"Plus_Run":true}
	travel_risk = preload("res://scripts/OverworldEncounterManager.gd").new()
	SaveManager.progress = 0
	SaveManager.journal.clear()
	SaveManager.stations.clear()
	SaveManager.visited.clear()
	enter(0)

func rush() -> void:
	if not GameState.flags.get("boss_rush",false):
		return
	gauntlet.assign([10,11,125,128,12,13])
	PartyManager.rest()
	enter(62,"challenge")
	say(["Six fights. No rest between rounds. Items you use are spent."],rush_next)

func rush_next() -> void:
	start_fight(gauntlet.pop_front(),"rush")
