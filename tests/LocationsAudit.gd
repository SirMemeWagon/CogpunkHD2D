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

	# 5. Verify StoneCell -> OtherSpire step 145 supply handoff (no single-click roots return)
	check(g.Story.STEPS.size() == 173, "Campaign step count preserved at 173")
	GameState.flags.erase("Druid_Supplies_Delivered")
	GameState.flags.erase("Inquiry144")
	GameState.inventory.erase(67)
	SaveManager.progress = 144
	g.enter(51, "stone")
	await wait_nav()
	g.inquiry.accept(144, 0)
	await wait_nav()
	g.place(g.district.points.field_evidence)
	g.update_target()
	g.interact()
	while g.mode == "dialogue":
		g.advance()
	g.inquiry.infer(144, 0)
	g.place(g.district.points.stone)
	g.update_target()
	g.interact()
	while g.mode == "dialogue":
		g.advance()
	await wait_nav()
	check(g.stage == 50 and SaveManager.progress == 145, "StoneCell return lands in OtherSpire at step 145")
	check(GameState.inventory.get(67, 0) == 1, "StoneCell grants Druid's Satchel (item 67)")
	check(g.district.points.has("supply_post"), "OtherSpire has distinct supply_post marker")
	check(g.district.points.supply_post.distance_to(g.district.points.roots) > 10.0, "supply_post is distinct from roots")
	check(g.waypoint() == "supply_post", "Step 145 waypoint points to supply_post before delivery")
	check(g.Journal.next_stop(g) == "Supply Post", "Step 145 next_stop shows Supply Post before delivery")
	var snav: RID = g.get_world_3d().navigation_map
	for m: String in ["supply_post", "roots", "arch", "lantern"]:
		if not g.district.points.has(m):
			check(false, "Missing OtherSpire marker " + m)
			continue
		var sp := NavigationServer3D.map_get_path(snav, g.district.points.banner, g.district.points[m], true)
		check(not sp.is_empty() and sp[-1].distance_to(g.district.points[m]) < 0.6, "OtherSpire path from banner to " + m)
	var rpath := NavigationServer3D.map_get_path(snav, g.district.points.supply_post, g.district.points.roots, true)
	check(not rpath.is_empty() and rpath[-1].distance_to(g.district.points.roots) < 0.6, "OtherSpire path from supply_post to roots")
	# Trying roots before delivering must NOT advance step 145 or consume the satchel
	g.place(g.district.points.roots)
	g.update_target()
	g.interact()
	var block_text := ""
	for lbl: Node in g.modal.find_children("", "Label", true, false):
		block_text += (lbl as Label).text + " "
	check(g.mode == "dialogue" and block_text.find("supply post") >= 0, "Roots directs player to supply post before delivery")
	while g.mode == "dialogue":
		g.advance()
	check(SaveManager.progress == 145 and GameState.inventory.get(67, 0) == 1, "Roots alone cannot advance step 145 or consume satchel")
	check(not GameState.flags.get("Druid_Supplies_Delivered", false), "Delivery flag remains false before visiting supply_post")
	if g.district.points.has("lantern"):
		var lantern: Vector3 = g.district.points.lantern
		check(lantern.distance_to(g.district.points.supply_post) >= 8.0, "Lantern is separate from the Supply Post")
		g.place(lantern + Vector3.BACK * 1.2)
		g.update_target()
		check(g.target == "lantern", "Approach targets the OtherSpire lantern")
		if DisplayServer.get_name() != "headless":
			g.camera.position = g.field_camera(g.team[0].position)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://.godot/OtherSpireLantern.png")
		g.interact()
		var saves := 0
		var loads := 0
		for button: Button in g.modal.find_children("", "Button", true, false):
			if button.is_visible_in_tree():
				if button.text == "Save" and not button.disabled:
					saves += 1
				elif button.text == "Load":
					loads += 1
		check(g.mode == "camp" and saves == 3 and loads == 3, "OtherSpire lantern opens three Save / Load slots")
		g.close()
		check(SaveManager.progress == 145 and GameState.inventory.get(67, 0) == 1 and not GameState.flags.get("Druid_Supplies_Delivered", false), "Lantern preserves step 145 and the undelivered satchel")
	# Existing step 145 save round-trip before delivery
	check(SaveManager.save_slot(2, g) and SaveManager.load_slot(2, g), "Save/reload step 145 before delivery")
	await wait_nav()
	check(g.waypoint() == "supply_post" and not g.district.get_node("DeliveredSatchel").visible, "Reloaded step 145 save still awaits delivery at supply_post")
	# Deliver satchel at supply_post
	g.place(g.district.points.supply_post)
	g.update_target()
	g.interact()
	while g.mode == "dialogue":
		g.advance()
	check(not GameState.inventory.has(67), "Supply Post consumes Druid's Satchel (item 67)")
	check(GameState.flags.get("Druid_Supplies_Delivered", false), "Supply Post sets Druid_Supplies_Delivered flag")
	check(SaveManager.progress == 145, "Supply Post delivery requires reporting back to roots before 146")
	check(g.district.get_node("DeliveredSatchel").visible, "DeliveredSatchel visual appears after delivery")
	check(g.waypoint() == "roots", "Step 145 waypoint switches to roots after delivery")
	check(g.Journal.next_stop(g) == "Rootbound", "Step 145 next_stop shows Rootbound after delivery")
	# Re-interacting with supply_post does not double-consume or advance
	g.interact()
	var repeat_text := ""
	for lbl: Node in g.modal.find_children("", "Label", true, false):
		repeat_text += (lbl as Label).text + " "
	check(g.mode == "dialogue" and repeat_text.find("already laid out") >= 0, "Repeat supply_post interaction reports already delivered")
	while g.mode == "dialogue":
		g.advance()
	check(not GameState.inventory.has(67) and SaveManager.progress == 145, "Repeat supply_post interaction is idempotent")
	# Report back to roots to unlock step 146
	g.place(g.district.points.roots)
	g.update_target()
	g.interact()
	while g.mode == "dialogue":
		g.advance()
	check(SaveManager.progress == 146 and not GameState.inventory.has(67), "Reporting to roots after delivery unlocks step 146")
	check(g.waypoint() == "arch", "Step 146 waypoint points to arch")

	AudioManager.stop_all()
	g.queue_free()
	# Allow the Dummy audio driver to release stopped streams after a capture.
	await get_tree().create_timer(0.25).timeout
	print("LocationsAudit complete, failed=", failed)
	get_tree().quit(1 if failed else 0)
