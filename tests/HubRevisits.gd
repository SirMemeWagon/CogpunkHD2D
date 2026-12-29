extends "res://tests/Spirehaven.gd"

func guest(key: String, present: bool) -> void:
	var district: Variant = g.district
	var ok: bool = district.has_node("NPC_"+key)==present and district.points.has(key)==present and district.labels.has(key)==present
	check(ok,"%s at %s, step %d" % [key,g.title.text,SaveManager.progress])

func _ready() -> void:
	get_window().size = Vector2i(1280,720)
	SaveManager.prefix = "user://hub_revisits_qa_"
	g = preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	check(g.Story.STEPS[97][1]=="heir" and g.Story.STEPS[150][1]=="clinic","departure scenes")
	for step: int in [97,98,150,151]:
		SaveManager.progress = step
		g.enter(11,"foyer")
		guest("alek",step<=97)
		g.enter(g.BANQUET,"lift")
		guest("alek",step<=97)
		guest("elincia",step<=150)
		check(g.district.points.has("table") and g.district.has_node("NPC_musicians"),"banquet still open")
		g.enter(8,"study")
		check(g.district.has_node("NPC_study")==(step<=150) and ("Elincia" in g.district.labels.study.text)==(step<=150),"observatory resident at %d" % step)
		await get_tree().process_frame
	approach("study")
	g.interact()
	var found := false
	for label: Label in g.find_children("*","Label",true,false):
		if label.is_visible_in_tree() and "field lab in Cinderreach" in label.text:
			found = true
	check(found and g.mode=="dialogue","read the field note")
	await get_tree().create_timer(.5).timeout
	await shot("ElinciaFieldNote")
	finish()
	check(SaveManager.progress==151 and g.mode=="","note leaves campaign unchanged")
	AudioManager.stop_all()
	g.queue_free()
	# Let the audio driver release stopped streams before shutdown.
	await get_tree().create_timer(.25).timeout
	get_tree().quit(1 if failed else 0)
