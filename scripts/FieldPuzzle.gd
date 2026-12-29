extends RefCounted

var game: Variant
var sequence: Array = []
const TRIALS: Dictionary = {
	13:["Pressure manifold","Isolate the boiler, vent steam, then lift the bridge.",["Lift","Isolate","Vent"],[1,2,0]],
	45:["Fox paths","Follow the prints from the stream to the roots, then into the canopy.",["Roots","Canopy","Stream"],[2,0,1]],
	63:["Fox ward","Momose’s prayer begins at dusk. Call the fox before you offer the key.",["Fox","Key","Dusk"],[2,0,1]],
	91:["Crystal fuse","Ground the wire, remove the core and flood the casing.",["Flood","Core","Ground"],[2,1,0]],
	105:["Signal box","Stop the engine before reversing the points. Clear the signal last.",["Clear","Stop","Reverse"],[1,2,0]],
	172:["Last ascent","Recall waking, cross the threshold, surrender to sleep.",["Sleep","Wake","Cross"],[1,2,0]],
	127:["Xil's binding","Lift the bone from the sand. Wash it clean before laying it to rest.",["Bury","Lift","Wash"],[1,2,0]],
	136:["Strike the bell","The weights ascend from lightest to heaviest.",["Anvil","Feather","Hammer"],[1,2,0]],
	137:["Knife wheel","Hit the odd numbers in descending order.",["One","Three","Five"],[2,1,0]],
	146:["The forest arch","Trace the tree from the canopy down to the soil.",["Leaves","Roots","Trunk"],[0,2,1]],
	153:["The false voice","A living singer breathes, sings, then falls silent. Repeat the pattern.",["Sing","Silence","Breath"],[2,0,1]],
	165:["Western Blood Lock","Iziz draws blood beneath the blade while Rybak steadies the channel. Feed the seal from edge to heart.",["Heart","Blade","Channel"],[1,2,0]],
	166:["Eastern Blood Lock","Three allies share the second sigil. Their shadows turn toward a different sky when struck in order.",["Willow","Okarthel","Max"],[2,0,1]],
	167:["Soul-Key","Repeat the order in which the seals filled.",["East","West","North"],[1,0,2]],
	48:["Seed Circle","The root drinks before the leaf catches sunlight. The flower opens last.",["Flower","Root","Leaf"],[1,2,0]],
	52:["The grove's passphrase","A childhood carving reads 'From seed to bough, from bough to flame.'",["Flame","Bough","Seed"],[2,1,0]],
	59:["Folded cells","Each lock contains a smaller room. Open them from the inside out.",["Hall","Cell","Tower"],[1,0,2]],
	82:["Library ward","The old latch bears three marks. Shield Char first. Seal the door before raising the field.",["Seal","Shield","Raise"],[1,0,2]],
	95:["Platform controls","Recon calls over the wind. Ground the circuit, isolate the clock, then unlock the cradle.",["Clock","Cradle","Ground"],[2,0,1]]
}

func available(index: int) -> bool:
	return TRIALS.has(index)

const Journal = preload("res://scripts/QuestJournal.gd")

func inscription() -> String:
	var trial: Array = TRIALS[SaveManager.progress]
	var order: Array = trial[3]
	var words: Array = trial[2]
	var text: String = trial[1]+" First mark: "+words[order[0]]+". Last mark: "+words[order[2]]+"."
	Journal.collect(trial[0],text)
	return text

func guidance() -> String:
	var i: int = SaveManager.progress
	var trial: Array = TRIALS[i]
	var voice := "Shinjiro" if i in [45,48,52,63,146] else "Willow" if GameState.flags.get("Willow_Joined",false) and i in [136,153,167,172] else "Recon"
	if voice=="Recon" and i>116:
		voice = "Rybak" if i==127 else "Iziz"
	var tip: String = voice+"  /  "+("Start with " if sequence.is_empty() else "Next, try ")+trial[2][trial[3][sequence.size()]]+"."
	Journal.collect(trial[0]+" • "+voice,tip)
	return tip

func attempt() -> bool:
	var key := "TrialAttempts_"+str(SaveManager.progress)
	GameState.flags[key] = int(GameState.flags.get(key,0))+1
	return GameState.flags[key]>=2

func open() -> void:
	sequence.clear()
	draw_board(guidance() if attempt() else "")

func draw_board(message: String) -> void:
	game.panel("puzzle")
	var trial: Array = TRIALS[SaveManager.progress]
	var frame: PanelContainer = PanelContainer.new()
	frame.custom_minimum_size.x = 740
	game.modal.add_child(frame)
	var stack: VBoxContainer = VBoxContainer.new()
	frame.add_child(stack)
	var prompt: Label = Label.new()
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt.text = trial[0]+"     "+str(sequence.size())+" / 3\n"+trial[1]+"\n"+message
	stack.add_child(prompt)
	var row: HBoxContainer = HBoxContainer.new()
	stack.add_child(row)
	for i: int in 3:
		var key: Button = game.hud.button(row,trial[2][i],choose.bind(i))
		key.disabled = sequence.has(i)
		if not key.disabled:
			key.grab_focus()
	game.hud.button(stack,"Read inscription",func() -> void: draw_board(inscription()))
	game.hud.button(stack,"Ask the party",func() -> void: draw_board(guidance()))
	game.hud.button(stack,"Step away",game.close)

func choose(index: int) -> void:
	if game.mode!="puzzle":
		return
	var trial: Array = TRIALS[SaveManager.progress]
	if trial[3][sequence.size()]!=index:
		sequence.clear()
		draw_board("The pattern resets. "+(guidance() if attempt() else "Try again."))
		return
	sequence.append(index)
	if sequence.size()==3:
		game.close()
		if game.stage==game.WING:
			game.district.release_bridge(game)
		else:
			game.begin_event()
	else:
		draw_board(trial[2][index]+" locks into place.")
