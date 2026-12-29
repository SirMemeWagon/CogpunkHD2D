extends RefCounted

const Story = preload("res://scripts/Campaign.gd")
const PATTERNS: Dictionary = {
	"quest":["000111000","000111000","000111000","000111000","000111000","000010000","000000000","000111000","000111000"],
	"exit":["000010000","000111000","001111100","011010110","110010011","000010000","000010000","000010000","000010000"],
	"talk":["011111110","110000011","100000001","101010101","100000001","110000011","011111110","001100000","001000000"],
	"battle":["110000011","011000110","001101100","000111000","000010000","010101010","001000100","010101010","100000001"],
	"loot":["001111100","011000110","110000011","111111111","100111001","111101111","100000001","100000001","111111111"],
	"inn":["000110000","001100000","011000010","111000000","111000000","111100001","011111110","001111100","000010000"],
	"forge":["001111100","001111100","000010000","000010000","000010000","111111111","011111110","000111000","001111100"],
	"shop":["001111100","000111000","001111100","011101110","111010111","110101011","111010111","011111110","001111100"],
	"lock":["000111000","001000100","001000100","011111110","011101110","011000110","011101110","011111110","000000000"],
	"giant":["100010001","110111011","111111111","011111110","010010010","011111110","011000110","001111100","000111000"],
	"chalice":["111111111","011111110","011111110","001111100","000111000","000010000","000010000","000111000","011111110"],
	"lore":["111101111","100111001","101010101","100010001","101010101","100010001","111010111","000111000","000010000"]
}
static var icons: Dictionary = {}

static func attach(label: Label3D) -> Sprite3D:
	var icon := Sprite3D.new()
	label.add_child(icon)
	icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	icon.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	icon.no_depth_test = true
	icon.pixel_size = 0.052
	icon.position.y = 0.65
	return icon

static func marker_region(col: int, lower: bool=false) -> Rect2:
	# The painted columns have unequal gutters. Keep the lantern's lower tip.
	var cuts := [0,339,680,1024]
	return Rect2(cuts[col],512 if lower else 0,cuts[col+1]-cuts[col],512)

static func refresh(icon: Sprite3D,stage: int,key: String) -> void:
	if stage==7:
		var atlas := AtlasTexture.new()
		atlas.atlas = preload("res://assets/ui/overworld_markers_sheet.png")
		var col := 2 if key.begins_with("rail") else 0 if key in ["ambush","expedition"] or key.begins_with("waycache") else 1
		atlas.region = marker_region(col,key in ["ambush","expedition"])
		atlas.filter_clip = true
		icon.texture = atlas
		icon.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		return
	var link: Array = Story.LINKS.get(str(stage)+"_"+key,Story.LINKS.get(key,[]))
	var step: Array = Story.STEPS[SaveManager.progress] if SaveManager.progress<Story.STEPS.size() else []
	var kind: String = "talk"
	if key=="park_chest":
		kind = "loot"
	elif key=="field_evidence":
		kind = icon.get_meta("evidence_icon","lore")
	elif key in ["board","note_west","note_east"]:
		kind = "lore"
	elif key=="supplies":
		kind = "shop"
	elif key=="final" and stage==11:
		kind = "battle"
	elif key in ["entry","medic","lantern"]:
		kind = "inn"
	elif key=="inscription" or key.begins_with("note"):
		kind = "lore"
	elif stage in [64,65]:
		kind = "inn" if key=="lantern" else "loot" if key=="loot" else "exit" if key in ["leave","portal","porch"] else "quest"
	elif key=="supply_post":
		kind = "quest" if stage==50 and SaveManager.progress==145 and not GameState.flags.get("Druid_Supplies_Delivered",false) else "lore"
	elif not step.is_empty() and step[0]==stage and step[1]==key:
		if stage==50 and key=="roots" and SaveManager.progress==145 and not GameState.flags.get("Druid_Supplies_Delivered",false):
			kind = "talk"
		else:
			kind = "battle" if step.size()>4 and step[4]>0 else "quest"
	elif not link.is_empty():
		kind = "lock" if link.size()>2 and SaveManager.progress<link[2] else "exit"
	elif key in ["strongbox","chest","cache","salvage","supply","dock","ruins"]:
		kind = "loot"
	elif key in ["camp_inn","inn","camp","garden","spring","hollow"]:
		kind = "inn"
	elif key in ["smith","camp_forge"]:
		kind = "forge"
	elif key in ["camp_shop","market","host"]:
		kind = "shop"
	elif key in ["archive","memories","register","library","camp_book"]:
		kind = "lore"
	elif key=="camp_oath":
		kind = "talk"
	elif key=="camp_exit":
		kind = "exit"
	elif key=="challenge":
		kind = "battle"
	icon.name = kind
	if not icons.has(kind):
		var img := Image.create_empty(11,11,false,Image.FORMAT_RGBA8)
		var ink: Color = {"exit":Color("6df4ff"),"battle":Color("ff8061"),"talk":Color("ffefcf"),"lock":Color("a5adbd"),"inn":Color("93ffa9")}.get(kind,Color("ffd66b"))
		for pass_id: int in 2:
			for y: int in 9:
				for x: int in 9:
					if PATTERNS[kind][y][x]=="1":
						if pass_id==0:
							img.fill_rect(Rect2i(x,y,3,3),Color("201725"))
						else:
							img.set_pixel(x+1,y+1,ink)
		icons[kind] = ImageTexture.create_from_image(img)
	icon.texture = icons[kind]
