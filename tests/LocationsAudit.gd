extends Node

var g: Variant
var failed := false

func check(ok: bool, msg: String) -> void:
	if ok:
		print("PASS ", msg)
	else:
		failed = true
		push_error("FAIL " + msg)

func wait_nav() -> void:
	for i: int in 8:
		await get_tree().physics_frame

func _ready() -> void:
	SaveManager.prefix = "user://loc_audit_"
	g = preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await wait_nav()

	# 1. Verify all 9 extracted PassageRooms dungeon scenes
	var rooms: Variant = preload("res://scripts/PassageRooms.gd")
	check(rooms.FILES.size() == 9, "9 PassageRooms scene mappings")
	var titles_seen := {}
	for key: int in rooms.FILES:
		var path := "res://scenes/dungeons/" + str(rooms.FILES[key]) + ".tscn"
		check(ResourceLoader.exists(path), "Exists " + path)
		SaveManager.progress = key
		g.enter(g.WING)
		await wait_nav()
		var d: Variant = g.district
		check(d.plan[0] == rooms.WINGS[key][0], "Wing title matches " + str(key))
		check(not titles_seen.has(d.plan[0]), "Unique wing title " + str(d.plan[0]))
		titles_seen[d.plan[0]] = true
		check(d.points.has("lantern"), "Wing has Aether-Lantern " + str(key))
		var nav_map: RID = g.get_world_3d().navigation_map
		for m: String in ["leave", "first", "loot"]:
			var p := NavigationServer3D.map_get_path(nav_map, d.spawn(), d.points[m], true)
			check(not p.is_empty() and p[-1].distance_to(d.points[m]) < 0.6, "Wing %d path to %s" % [key, m])

	# 2. Verify Cloudwalk_BanquetHall (stage 68)
	SaveManager.progress = 19
	GameState.flags.CageBill = true
	GameState.flags.Crownspire_Closed = true
	g.enter(11, "banquet")
	await wait_nav()
	g.place(g.district.points.banquet)
	g.update_target()
	g.interact()
	await wait_nav()
	check(g.stage == g.BANQUET, "Arena banquet lift opens Cloudwalk_BanquetHall")
	check(g.waypoint() == "table", "Banquet waypoint at step 19 is table")
	check(g.Journal.next_stop(g) == "Banquet table", "Banquet next_stop at step 19 is Banquet table")
	check(g.district.points.has("lantern"), "Banquet hall has Aether-Lantern")
	var bnav: RID = g.get_world_3d().navigation_map
	for m: String in g.district.points:
		var p := NavigationServer3D.map_get_path(bnav, g.district.points.lift, g.district.points[m], true)
		check(not p.is_empty() and p[-1].distance_to(g.district.points[m]) < 0.6, "Banquet path to " + m)
	g.place(g.district.points.lantern)
	g.update_target()
	g.interact()
	check(g.mode != "", "Banquet Aether-Lantern opens save menu")
	g.close()
	g.place(g.district.points.table)
	g.update_target()
	g.interact()
	while g.mode == "dialogue":
		g.advance()
	check(SaveManager.progress == 20 and g.stage == 3, "Banquet table completes step 19 -> Spirehaven")
	# 2b. Verify post-step-19 revisit of Cloudwalk_BanquetHall from Grand Arena
	g.enter(11, "banquet")
	await wait_nav()
	g.place(g.district.points.banquet)
	g.update_target()
	g.interact()
	await wait_nav()
	check(g.stage == g.BANQUET, "Arena banquet lift revisits Cloudwalk_BanquetHall after step 19")
	check(g.waypoint() == "lift", "Banquet waypoint after step 19 is lift")
	check(g.Journal.next_stop(g) == "Grand Arena Lift", "Banquet next_stop after step 19 is Grand Arena Lift")
	g.place(g.district.points.table)
	g.update_target()
	g.interact()
	var table_text := ""
	for lbl: Node in g.modal.find_children("", "Label", true, false):
		table_text += (lbl as Label).text + " "
	check(g.mode == "dialogue" and table_text.find("cleared") >= 0, "Cleared banquet table shows post-event dialogue")
	g.close()
	g.place(g.district.points.alek)
	g.update_target()
	g.interact()
	var alek_text := ""
	for lbl: Node in g.modal.find_children("", "Label", true, false):
		alek_text += (lbl as Label).text + " "
	check(g.mode == "dialogue" and alek_text.find("Six helpings") >= 0, "Alek shows post-banquet dialogue")
	g.close()
	g.place(g.district.points.elincia)
	g.update_target()
	g.interact()
	var elincia_text := ""
	for lbl: Node in g.modal.find_children("", "Label", true, false):
		elincia_text += (lbl as Label).text + " "
	check(g.mode == "dialogue" and elincia_text.find("copied cage bill") >= 0, "Elincia shows post-banquet dialogue")
	g.close()
	g.place(g.district.points.lift)
	g.update_target()
	g.interact()
	await wait_nav()
	check(g.stage == 11 and SaveManager.progress == 20, "Banquet lift returns to Grand Arena after revisit")

	# 3. Verify Aether-Lanterns & navmesh reachability on updated towns/courts
	for pair: Array in [[66, "park_exit"], [25, "square"], [26, "street"], [55, "table"], [58, "stairs_out"], [59, "arrival"], [60, "altar"], [62, "crystal"]]:
		var st: int = pair[0]
		var spawn_key: String = pair[1]
		SaveManager.progress = 165 if st == 59 else (162 if st == 58 else (169 if st == 60 else 156))
		g.enter(st, spawn_key)
		await wait_nav()
		check(g.district.points.has("lantern"), "Stage %d has Aether-Lantern" % st)
		var nav: RID = g.get_world_3d().navigation_map
		for m: String in g.district.points:
			var p := NavigationServer3D.map_get_path(nav, g.district.points[spawn_key], g.district.points[m], true)
			check(not p.is_empty() and p[-1].distance_to(g.district.points[m]) < 0.6, "Stage %d path to %s" % [st, m])
		g.place(g.district.points.lantern)
		g.update_target()
		g.interact()
		check(g.mode != "", "Stage %d Aether-Lantern opens save menu" % st)
		g.close()

	# 4. Verify new FieldPuzzle trials (165, 166) and Leads (162, 169) and Chart.REGIONS
	check(g.puzzle.TRIALS.has(165) and g.puzzle.TRIALS.has(166), "Blood Court puzzles 165 & 166 registered")
	check(g.inquiry.CASES.has(162) and g.inquiry.CASES.has(169), "Finale leads 162 & 169 registered")
	var chart: Variant = preload("res://scripts/Chart.gd").new()
	check(chart.REGIONS.has(65) and chart.REGIONS.has(68), "Chart.REGIONS maps 65 and 68")
	chart.free()

	AudioManager.stop_all()
	g.queue_free()
	await get_tree().process_frame
	print("LocationsAudit complete, failed=", failed)
	get_tree().quit(1 if failed else 0)
