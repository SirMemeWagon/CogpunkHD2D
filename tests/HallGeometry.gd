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
		var holders: Dictionary[Vector2,float] = {}
		var candles: Dictionary[Vector2,float] = {}
		var feast_sticks: Dictionary[Vector2,float] = {}
		var feast_top := AABB()
		for child: Node in room.get_children():
			if child is MeshInstance3D and child.mesh is CylinderMesh:
				var cylinder := child.mesh as CylinderMesh
				var slot := Vector2(child.position.x,child.position.z).snappedf(.001)
				var bottom: float = child.position.y-cylinder.height*.5
				if is_equal_approx(cylinder.bottom_radius,.24):
					holders[slot] = bottom
				elif is_equal_approx(cylinder.bottom_radius,.07):
					candles[slot] = bottom
				elif is_equal_approx(cylinder.bottom_radius,.08):
					feast_sticks[slot] = bottom
		for group: Array in room.batches.values():
			for pose: Transform3D in group:
				var bounds := pose * AABB(-Vector3.ONE*.5,Vector3.ONE)
				if bounds.size.is_equal_approx(Vector3(56,1,40)):
					floor_y = bounds.end.y
				elif Vector2(bounds.size.x,bounds.size.z).is_equal_approx(Vector2(10.1,2.25)):
					feast_top = bounds
				elif Vector2(bounds.size.x,bounds.size.z).is_equal_approx(Vector2(3,.95)):
					bases.append(bounds)
				elif Vector2(bounds.size.x,bounds.size.z).is_equal_approx(Vector2(3.24,1.14)):
					undersides.append(bounds.get_center()-Vector3.UP*bounds.size.y*.5)
					for offset: int in [-1,1]:
						var slot := Vector2(bounds.get_center().x+offset,bounds.get_center().z).snappedf(.001)
						# The candle sits .04 inside the .16-high brass holder.
						check(holders.has(slot) and is_equal_approx(holders[slot],bounds.end.y)
							and candles.has(slot) and is_equal_approx(candles[slot],bounds.end.y+.12),
							"district %d holder flush and candle inset at %s" % [id,slot])
		if id==68:
			# The outer row sits beyond the runner, directly on the ivory top.
			var center := feast_top.get_center()
			for x: int in [-4,-2,0,2,4]:
				var slot := Vector2(center.x+x,center.z+.72).snappedf(.001)
				check(feast_sticks.has(slot) and is_equal_approx(feast_sticks[slot],feast_top.end.y),
					"feast candlestick flush at %s" % slot)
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
