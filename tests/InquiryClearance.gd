extends Node

const Inquiry = preload("res://scripts/Inquiry.gd")
const Residents = preload("res://scripts/Residents.gd")

func _ready() -> void:
	SaveManager.prefix = "user://inquiry_clearance_qa_"
	var game: Variant = preload("res://scenes/Main.tscn").instantiate()
	add_child(game)
	var failed := false
	var checked := 0
	for id: int in Inquiry.PLACES:
		var stage: int = game.inquiry.anchor(id)[0]
		if stage not in Residents.CITIES and stage not in Residents.TOWNS:
			continue
		game.enter(stage)
		var region: Variant = game.district
		var reserved := Inquiry.reserved_places(stage)
		for point: Vector3 in Inquiry.PLACES[id]:
			checked += 1
			if point not in reserved:
				push_error("Missing reservation for case %d at %s" % [id,point])
				failed = true
			if Residents.clears_evidence(point,reserved):
				push_error("Reserved point accepted for case %d" % id)
				failed = true
		await get_tree().process_frame
	for stage: int in Residents.CITIES+Residents.TOWNS:
		var first: Dictionary = {}
		for visit: int in 2:
			game.enter(stage)
			var region: Variant = game.district
			# StoryHalls bypasses Region._ready. Exercise the placement rules
			# against those reserved points without adding extras in production.
			if region.get_script()==preload("res://scripts/StoryHalls.gd"):
				Residents.populate(region)
			var layout: Dictionary = {}
			var reserved := Inquiry.reserved_places(stage)
			for resident: Dictionary in region.locals.values():
				var p: Vector3 = resident.point
				if not region.street_open(p) or not Residents.clears_evidence(p,reserved):
					push_error("Unsafe resident in %d at %s" % [stage,p])
					failed = true
				for other: Vector3 in region.points.values()+layout.values():
					if p.distance_to(other)<5.3:
						push_error("Crowded resident in %d at %s" % [stage,p])
						failed = true
				layout[resident.id] = p
			if visit==0:
				first = layout
			elif layout.is_empty() or layout!=first:
				push_error("Missing or unstable residents in %d" % stage)
				failed = true
			else:
				print("PASS district ",stage," reload, residents ",layout.size())
			await get_tree().process_frame
	print("Checked ",checked," fixed city/town evidence positions")
	get_tree().quit(1 if failed or checked<4 else 0)
