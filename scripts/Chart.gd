extends Control

signal selected(id: int)
const Geo = preload("res://scripts/Geography.gd")
const P := Geo.P
const MAP := preload("res://assets/ui/aethelgard_world_map.png")
const MARKS := preload("res://assets/ui/overworld_markers_sheet.png")
const GOLD := Color("ffdf98")
const CYAN := Color("74faff")
const INK := Color("111824")
const LABELS: Dictionary = {2:"Arthur's Wagon",8:"University",67:"The Edge",43:"Ice Shelf",45:"Black Shore",46:"Mirror Mesa",53:"Fort Light",56:"Luminary",0:"Emberbrook",3:"Spirehaven",4:"Cinderreach",5:"Ironwall",12:"Passage",13:"Cree",31:"Nyr",16:"Verdant Spire",17:"Kokoro",15:"Whisperwood",21:"Ashen Marches",27:"Pale Expanse",28:"Mountain Forge",36:"Twilight Spire",7:"Cutwater",10:"Last Arch"}
const REGIONS: Dictionary = {68:3,66:3,65:0,44:43,47:46,48:46,49:46,50:46,51:46,52:17,54:53,55:4,57:56,58:56,59:56,60:56,61:56,62:56,1:0,2:0,9:3,10:3,11:3,14:13,18:36,19:16,20:21,22:3,23:3,24:3,25:4,26:4,29:3,30:12,32:5,33:13,34:36,35:36,37:13,38:3,39:3,40:3,41:21,42:17}
var revealed := {}
var leader: Node3D
var course := PackedVector2Array()
var origin: int
var goal: int
var chosen := -1
var hovered := -1
var fraction := 0.0
var time := 0.0

func plot(start: int,finish: int) -> void:
	origin = REGIONS.get(start,start)
	goal = REGIONS.get(finish,finish)
	for stage: int in SaveManager.visited:
		var id: int = REGIONS.get(stage,stage)
		if LABELS.has(id):
			revealed[id] = true
	if not leader:
		revealed[origin] = true
	if SaveManager.visited.has(12):
		revealed[10] = true
	course = PackedVector2Array([P.get(origin,P[3]),P.get(goal,P[3])])
	if start!=finish:
		var trip := create_tween()
		trip.tween_method(move_pin,0.0,1.0,2.25)
	mouse_exited.connect(func() -> void: hovered = -1)

func move_pin(t: float) -> void:
	fraction = t
	if t>=1.0:
		revealed[goal] = true

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func position_on_chart(p: Vector2) -> Vector2:
	return p/Geo.SIZE*size

func _gui_input(event: InputEvent) -> void:
	var click: bool = event is InputEventScreenTouch and event.pressed or event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	if not click and not event is InputEventMouseMotion:
		return
	hovered = -1
	var best := 35.0
	for id: int in revealed:
		if not P.has(id):
			continue
		var offset: Vector2 = event.position-position_on_chart(P[id])+Vector2(0,12)
		if absf(offset.x)<=24 and absf(offset.y)<=24 and offset.length()<best:
			best = offset.length()
			hovered = id
	if click and hovered>=0:
		chosen = hovered
		selected.emit(chosen)
		accept_event()

var warned: Dictionary = {}

func landmark_name(id: int) -> String:
	if not LABELS.has(id) and not warned.has(id):
		warned[id] = true
		push_warning("Uncharted landmark ID %d" % id)
	return LABELS.get(id,"Uncharted Landmark")

func _draw() -> void:
	draw_texture_rect(MAP,Rect2(Vector2.ZERO,size),false)
	for route: Array in Geo.RAIL:
		if not revealed.has(route.front()) or not revealed.has(route.back()):
			continue
		var line := Geo.line(route)
		for i: int in range(1,line.size()):
			var a := position_on_chart(line[i-1])
			var b := position_on_chart(line[i])
			draw_line(a,b,Color("ffe6b37f"),3,true)
			draw_dashed_line(a,b,INK,2,5)
	var font := get_theme_font("font","Button")
	for id: int in revealed:
		if not P.has(id):
			continue
		var pos := position_on_chart(P[id])
		var active := id==chosen or id==hovered
		var index := 2 if id in [5,0,3,4] else 1 if id in [36,16,56,53,28] else 0
		var extent := Vector2(31,46) if active else Vector2(22,33)
		draw_texture_rect_region(MARKS,Rect2(pos-extent*Vector2(.5,1),extent),preload("res://scripts/FieldMarker.gd").marker_region(index))
		var title := landmark_name(id)
		var baseline := pos+Vector2(-76,31 if id in [5,3] else 16)
		draw_string_outline(font,baseline,title,HORIZONTAL_ALIGNMENT_CENTER,152,16,5,INK)
		draw_string(font,baseline,title,HORIZONTAL_ALIGNMENT_CENTER,152,16,CYAN if active else GOLD)
	var cursor := position_on_chart(Geo.pixel(leader.position) if leader else course[0].lerp(course[1],fraction))
	var radius := 11.0+sin(time*3)*1.8
	draw_arc(cursor,radius,0,TAU,48,Color("0d3c49aa"),6,true)
	draw_arc(cursor,radius,0,TAU,48,CYAN,2.5,true)
	draw_circle(cursor,3,CYAN)
