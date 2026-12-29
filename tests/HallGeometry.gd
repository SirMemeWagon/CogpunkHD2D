extends "res://tests/Spirehaven.gd"

const TABLE_COUNTS := {8: 8, 53: 8, 67: 16, 68: 16, 28: 0}

func _ready() -> void:
	SaveManager.prefix = "user://hall_geometry_"
	SaveManager.progress = 97
	for id: int in TABLE_COUNTS:
		var room := preload("res://scripts/StoryHalls.gd").new()
		room.district = id
		add_child(room)
		# District.box stores centered unit cubes scaled by each instance transform.
		var floor_y := -INF
		var bases: Array[AABB] = []
		var undersides: Array[Vector3] = []
		for group: Array in room.batches.values():
			for pose: Transform3D in group:
				var bounds := pose * AABB(-Vector3.ONE*.5,Vector3.ONE)
				if bounds.size.is_equal_approx(Vector3(56,1,40)):
					floor_y = bounds.end.y
				elif Vector2(bounds.size.x,bounds.size.z).is_equal_approx(Vector2(3,.95)):
					bases.append(bounds)
				elif Vector2(bounds.size.x,bounds.size.z).is_equal_approx(Vector2(3.24,1.14)):
					undersides.append(bounds.get_center()-Vector3.UP*bounds.size.y*.5)
		check(is_zero_approx(floor_y),"district %d floor at walk height" % id)
		check(bases.size()==TABLE_COUNTS[id] and undersides.size()==bases.size(),
			"district %d side table count" % id)
		for base: AABB in bases:
			var upper := base.get_center()+Vector3.UP*base.size.y*.5
			var joined := false
			for underside: Vector3 in undersides:
				if upper.is_equal_approx(underside):
					joined = true
					break
			check(joined and is_equal_approx(base.position.y,floor_y),
				"district %d side table at %s meets floor and top" % [id,base.get_center()])
		room.queue_free()
		await get_tree().process_frame
	get_tree().quit(1 if failed else 0)
