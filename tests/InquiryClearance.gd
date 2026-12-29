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
			# The closest point on each continuous jitter interval covers its worst roll.
			for z: int in range(-region.half.y,region.half.y+1):
				for x: int in range(-region.half.x,region.half.x+1):
					if region.tile(x,z) not in ["=","."] or absf(region.Paths.height(stage,x*8))>0.1:
						continue
					var spot := Vector3(clampf(point.x,x*8-1.6,x*8+1.6),0,z*8-2.35)
					if spot.distance_to(point)<3.6:
						print("Case ",id," stage ",stage," nearby slot ",spot," for ",point)
						if Residents.clears_evidence(spot,reserved):
							push_error("Unsafe resident slot accepted")
							failed = true
			for resident: Dictionary in region.locals.values():
				if point.distance_to(resident.point)<3.6:
					push_error("Resident overlaps case %d at %s" % [id,point])
					failed = true
		await get_tree().process_frame
	print("Checked ",checked," fixed city/town evidence positions")
	get_tree().quit(1 if failed or checked<4 else 0)
