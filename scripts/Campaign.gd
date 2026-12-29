extends RefCounted
const MAPS: Array = ["Emberbrook","Emberbrook_BurningTavern","SmogGateRoad","Spirehaven","Cinderreach","Ironwall","Somnium","WorldMap","SpirehavenUniversity","Underforge","Cloudwalk","Crownspire","Passage","Cree","SmugglerFort","Whisperwood","VerdantSpire","Kokoro","Feyspire","Verdancy","Brine","AshenMarches","NightClub","GearGala","Kingfisher","TownHall","Workshop","PaleExpanse","SoulForge","NorthBound_Express","Strait","Briarwatch","Bailey","SmugglersDepths","FoldedCells","StarChamber","BrokenKeep","NetDream","PowderStore","TrainRoof","CloudwalkRigging","DrownedTemple","LostGrove","IceShelf","WishTemple","BlackShore","MirrorMesa","DeepVillage","Midway","BigTop","OtherSpire","StoneCell","FoxAscent","FortLight","Choir","WarTable","Luminary","SusanoCell","RedCourt","BloodCourt","RavenHall","Fracture","CrystalPalace"]
const TITLES: Array = ["Emberbrook","The Copper Lark","Smog-Gate Road","Spirehaven","Cinderreach","Ironwall Bastion","Somnium","Aethelgard","Spirehaven University","The Underforge","Upper Clockwork Wards","Spirehaven Grand Arena","Passage","Cree","Smugglers' Fort","The Whisperwood","Verdant Spire","Kokoro no Jundi","Twilight Spire","Verdancy","Brine Tunnels","The Ashen Marches","Underforge Casino","Gilded Gear Manor","The Kingfisher","Mayor's Hall","Recon's Workshop","The Pale Expanse","Mountain Forge","Northbound Express","Fogbound Strait","Briarwatch Road","Ironwall Bailey","Xil's Cavern","Twilight Spire · Cells","Twilight Spire · Crown","The Ruined Keep","Cree · Nightmare","Syndicate Warehouse","Express Rooftop","Cloudwalk · Underside","Drowned Temple","Abandoned Grove","Whiteout Pass","Temple of Wishes","Blackstone Beach","Mirror Mesa","The Hidden Village","Carnival of Torment","The Big Top","The Other Spire","Living Stone","Shrine Ascent","Solarius • Fort Light","The Aether Choir","Cinderreach • Council","Luminary • The Breach","Luminary • The Cells","Court of the Usurper","Nightmare Sanctum • Blood Court","Nightmare Sanctum • Five Effigies","Somnium • The Last Dream","Vespera • Crystal Palace"]
const ALL_TITLES: Array = TITLES+["Wayside Camp","Inner passage","Mayor’s Manor","Skysedge Park","The Edge","Cloudwalk Banquet"]
const HUBS: Array = [0,3,8,10,11,12,13,31,16,17,4,25,26,45,53,55,62]
const DANGER: Dictionary = {1:[131,1],2:[1,132],7:[1,132],9:[3,4],14:[103],15:[5,6],18:[107,6],20:[117,118],19:[5,6],33:[103,6],34:[107],35:[107,6],36:[105,107],38:[3,114],41:[117,118],42:[5,6],21:[7,105],5:[7,105],27:[8,9],43:[119,120],44:[122,120],46:[123,9],50:[126,123],51:[126],56:[9,8],57:[9],59:[9,6],60:[6,9]}
const NPCS: Dictionary = {2:["guard",4],3:["max",2],4:["willow",7]}
const TIPS: Dictionary = {"ford":"The north bridge leads to a camp. Rest by the kettle.","manor":"The mayor has sent word to Lady Elincia.","lark":"Arthur and his family are safe.","max":"Max has joined the party."}
const LINKS: Dictionary = {
 "3_edge":[67,"quay",8],
 "67_quay":[3,"edge"],
 "10_view":[66,"park_exit"],
 "66_park_exit":[10,"view"],
 "14_trapdoor":[33,"ladder",37],
 "33_ladder":[14,"trapdoor"],
 "17_tower":[36,"oroske",57],
 "36_oroske":[17,"tower",58],
 "36_silver":[18,"entry",58],
 "18_entry":[36,"silver"],
 "18_down":[34,"up",59],
 "34_up":[18,"down"],
 "34_lift":[35,"lower",60],
 "35_lower":[34,"lift"],
 "18_crown":[35,"balcony",60],
 "35_balcony":[18,"crown"],
 "13_sleep":[37,"veil",39],
 "22_store":[38,"side",91],
 "38_side":[22,"store"],
 "29_roof":[39,"hatch",26],
 "39_hatch":[29,"roof",26],
 "23_skiff":[40,"launch",95],
 "40_launch":[23,"skiff",97],
 "20_hag":[41,"kelp",73],
 "41_kelp":[20,"hag"],
 "17_grove":[42,"path",54],
 "42_path":[17,"grove"],
 "gate": [
  2,
  "back",
  4
 ],
 "back": [
  0,
  "gate",
  4
 ],
 "2_east": [7,"home",7],
 "16_east": [
  15,
  "spire"
 ],
 "home": [
  0,
  "gate",
  7
 ],
 "city": [
  3,
  "west",
  8
 ],
 "west": [
  7,
  "city",
  8
 ],
 "academy": [
  8,
  "return",
  9
 ],
 "sky": [
  10,
  "return",
  11
 ],
 "lift": [
  9,
  "return",
  12
 ],
 "study_gate": [
  8,
  "sky",
  11
 ],
 "hall": [
  11,
  "foyer",
  15
 ],
 "foyer": [
  10,
  "hall"
 ],
 "8_return": [
  3,
  "academy"
 ],
 "8_sky": [
  10,
  "study_gate",
  11
 ],
 "9_return": [
  3,
  "lift"
 ],
 "10_return": [
  3,
  "sky"
 ],
 "rail": [
  12,
  "platform",
  27
 ],
 "platform": [
  10,
  "rail"
 ],
 "pier": [
  13,
  "landing",
  32
 ],
 "landing": [
  12,
  "pier"
 ],
 "fort": [
  14,
  "patrol",
  34
 ],
 "bay": [
  31,
  "trade",
  41
 ],
 "trade": [
  13,
  "bay"
 ],
 "wagon": [
  15,
  "goats",
  43
 ],
 "goats": [
  31,
  "wagon"
 ],
 "spire": [
  16,
  "east",
  47
 ],
 "village": [
  16,
  "west"
 ],
 "tower": [
  36,
  "oroske",
  57
 ],
 "iron": [
  5,
  "stair",
  79
 ],
 "stair": [
  21,
  "iron",
  80
 ],
 "bailey": [
  32,
  "ward",
  82
 ],
 "yard": [
  5,
  "bailey"
 ],
 "lookout": [
  66,
  "gardeners",
  86
 ],
 "works": [
  26,
  "street",
  102
 ],
 "street": [
  4,
  "works"
 ],
 "council": [
  25,
  "square",
  104
 ],
 "square": [
  4,
  "council"
 ],
 "gate_mist": [
  27,
  "border",
  110
 ],
 "border": [
  4,
  "gate_mist"
 ],
 "ascent": [
  28,
  "brother",
  112
 ],
 "16_west": [
  17,
  "village",
  50
 ],
 "14_patrol": [
  13,
  "fort",
  38
 ],
 "18_oroske": [
  17,
  "tower",
  63
 ],
 "22_bouncer": [
  9,
  "club",
  90
 ],
 "club": [
  22,
  "bouncer",
  89
 ],
 "manor_gala": [
  23,
  "masque",
  94
 ],
 "23_masque": [
  10,
  "manor_gala",
  98
 ],
 "10_mast": [4,"mast",101],
 "4_mast": [
  10,
  "mast",
  101
 ],
 "28_brother": [
  27,
  "ascent",
  113
 ]
}
const STEPS: Array = [
	[0,"lark","Answer the cries at the Copper Lark","Arthur  /  The Copper Lark’s on fire! Follow the bard’s singing to the people trapped behind the bar.",0,1,"bard"],
	[1,"bard","Evacuate the Copper Lark with Willow","Willow  /  I’m Willow. I’ll keep the beat while you drive that raider away from the stairs!",1,0,"lark","Outside, Willow waves the last patrons down the lane. At the threshold, Rybak finds a half-drawn rain glyph beneath the ash.|Rybak  /  The arcanist didn't finish. Recon, close the copper ring!|Rain hammers the roof. Through the steam Iziz sees a silver paladin carrying a mirror up the manor steps."],
	[0,"manor","Follow the paladin to the mayor's vault","The silver paladin stands alone before a mirror. Beyond the glass, snow falls on a distant terrace. A woman in black waits there with her hand out.|Iziz  /  Wait! Who signed for that?|The paladin pushes the blue orb through the shimmering surface. On the far side, the woman takes it. Snow blows through the portal onto his empty glove.|Rybak  /  Who are you?|Belladonna Luna  /  Belladonna Luna. Thank you, Sir Knight.|The terrace vanishes. The mirror bursts into splinters. Iziz finds a sliver caught in his sleeve.|Paladin  /  My orders said to surrender the heart for safekeeping. They bore the seal of Solarius. I'll take the writ back to Fort Light myself.|Mayor  /  Belladonna Luna? I've never heard that name. See those five crests above the vault? Before the railways, five ancient kingdoms ruled this part of Aethelgard.|Mayor  /  They fought over the river until the wells ran dry. When they made peace, each kingdom entrusted an artifact to a keeper.|Mayor  /  My family kept that blue orb here for six generations. Until tonight, I thought the mirror was just a mirror.|Iziz  /  What did she want it for? And who cut these marks into the glass?|Mayor  /  Take my letter of credit to Lady Elincia at Spirehaven University. Commission a search for the woman and the orb. I'll see to the wounded."],
	[0,"gate","Leave through Smog-Gate","Arthur  /  I've got my family clear of the fire. We'll take the wagon ahead. See you at the crossing!|Shinjiro  /  Look under the wheel ruts. Three small sets of claws and one much bigger. Green scales on the thorns. There's a brood hunting along this road.|Iziz  /  Arthur won't see those prints from the box. Hurry!",0,2,"back"],
	[2,"guard","Follow the brood tracks past the watchtower","A silver-scaled traveler kneels beside a smoking rut. A compass swings uselessly in his hand.|Okarthel  /  Tell me, what realm is this?|Recon  /  Aethelgard. Where did you start walking?|Okarthel  /  Perth, a world beyond yours. I’m a transdimensional traveler. I track tears between planes.|Okarthel  /  An aether surge pulled me through one last night. I've been following the scorch marks ever since.|Shinjiro  /  Those are acid burns. See where the little tracks turn off? The brood scattered when the tear opened.|Okarthel  /  The big one followed a wagon. I heard children. Come!"],
	[2,"ambush","Save Arthur's wagon from the Young Green Dragon","Arthur  /  Under here! The wheel's wedged against the bank!|The young green dragon flares its wings. Acid rolls off the axle in bright beads.|Okarthel  /  That young green dragon is tearing the wagon apart! I’ll shield the family. Watch its venomous breath and strike between the scales!|Rybak  /  My trident can do that. Shinjiro, give it fire!",2,-1,"","Arthur  /  All here. Even the dog. Whoever you are, you gave us time to crawl out.|Okarthel  /  In Perth I swore to stand between danger and anyone who couldn't run. I carry that oath wherever I land.|Iziz  /  Our mirror broke the night you crossed. We're taking a piece to Spirehaven. Care to compare it with your compass?|Okarthel  /  Gladly. And on the way, someone can teach me to read your roads.|Okarthel joins the reserves. Use Party Formation to bring him into the active four.",4],
	[2,"east","Leave the clearing for Cutwater Pass","Recon  /  The Cutwater splits the valley. Both bridges lead to Spirehaven. The camp on the north bank is safe.|Arthur  /  We'll wait here for a new axle. Take the dry path east. You can see the university dome from the far bridge.",0,7,"home"],
	[7,"city","Reach Spirehaven across the Cutwater","The quay bells answer one another all the way up the towers.|Recon  /  Keep the mayor's letter dry. The university porter needs the seal before he'll let us up to the archives.",0,3,"west"],
	[3,"academy","Commission a search at Spirehaven University","Iziz  /  We're here on Emberbrook's account. A paladin handed the mayor's blue orb through a portal to a woman called Belladonna Luna. We need a name in a register, a picture, anything.|Porter  /  Nothing under Luna in our index. Lady Elincia studies the Ancient Kingdom. Take the glass up to her observatory.|Porter  /  The catering entrance is open. The archivists are checking contracts for the Grand Gear-Gala.",0,8,"return"],
	[8,"study","Give Elincia the mirror shard and the thief's name","Lady Elincia  /  There’s a word here in the old script. Heart. I’ve seen it in the royal inventories.|Shinjiro  /  Can you find out what she wants with it?|Lady Elincia  /  Weeks. Leave me a rubbing and the name Belladonna Luna. The mayor's letter will cover the research.|Lady Elincia  /  Meanwhile, this cut on the back is a glazier's mark. The Iron Syndicate controls that workshop in the Underforge. |Lady Elincia  /  Max has been spying on their deliveries for me. She'll be back on the quay by now. Ask her on the quay why a banquet needs a dozen crates of window glass."],
	[3,"max","Hire Max on the quay","Max  /  You saw me at the university. I took a job guarding the Gala kitchens to find out who’s bleeding our ward dry.|Recon  /  Your order says twelve crates of glass. The lift log says twelve crates of pump parts.|Max  /  Same stamp as your shard. They’re stripping our waterworks to supply the glassworks. I can get you inside.|Iziz  /  What's your price?|Max  /  Help me open the sluice. They've cut the water to half the ward.|Max, a martial artist and undercover spy, joins the reserves.",0,-1,"","",2],
	[3,"lift","Take the foundry lift","Max  /  Get the sluice open before we cross. Those furnaces can boil a whole canal.|Max  /  The old glassworks is on the far bank. Mind where you step. Last winter the floor gave way and they found a whole street underneath.|Shinjiro  /  Iziz, your glove’s soaked through.|Iziz  /  A blood mark to trace the glass. It should have faded by now.",0,9,"return"],
	[9,"pump","Open the western sluice","Recon  /  Somebody wired the pressure dial backwards. Hold the valve while I free the lever.|Iziz  /  That's a Red Banner inscription under the maker's mark. My people built this street. Why would the Syndicate pay to seal it up?|Rybak  /  Your hand’s ice cold. Let me bind it before you touch another mark.",3],
	[9,"syndicate","Break the Iron Syndicate blockade","Iron Syndicate Foreman  /  We were paid to bury the ruins. Your names weren't on the invoice, but I can make room.",14,-1,"","The book opens. A thread of blood lifts from Iziz’s bandage and runs along the carved names.|Recon  /  It’s drawing from his pulse! Shut the book!|Iziz  /  I can see them. Three leaders walking away from our people… Why won’t they turn around?|Shinjiro  /  Iziz, look at me. Let go of the mark!|The carved city goes dark. Iziz’s knees buckle and Rybak catches him.|Rybak  /  He’s breathing. Max, help me get him up.|Max  /  I’ve got him. Recon, call the lift!|The Deepborn give chase as the party scrambles back to the lift.|Max  /  There's a quiet tavern under the clock tower in Sootwalk. Get him to The Edge."],
	[67,"edge","Regroup at The Edge","Iziz  /  Three leaders walked away from my people. The book nearly bled me dry just to show me their backs.|Rybak  /  Eat something before you go looking for the next page.|Max  /  The glassworks ledger is gone. But I watched their last cart go into the arena under a load of straw. The clerk waved it through on a royal writ.|Okarthel  /  Tomorrow marks the peace. The Grand Tournament of Spirehaven offers just such a writ to the winning team.|Recon  /  Upper ward freight lifts and the northbound platforms. We could check every shipment against the rail books.|Iziz  /  And the purse?|Max  /  Twelve hundred gold. I'll put us down for teams. The singles draw is mine."],
	[10,"hall","Enter the Grand Tournament of Spirehaven","Registrar  /  Team hunt, three rounds in the pit, and Max for singles. Keep your entry slip. The winners exchange it for the Champion's Crest and a Royal Writ.|Registrar  /  Your first clue is on the back. A thousand leaves, but no tree. At the university, come find me.|Max  /  Let's see who's on the board in the competitors' foyer before we head out.",0,11,"foyer"],
	[8,"library","Follow the first clue to the Archive","Rybak  /  Found it! Under the pressed leaves in this field guide.|The second clue reads, 'Where Cloudwalk gardeners tend the sky, look beneath the highest bench.'"],
	[66,"ribbon","Find the ribbon beneath Skysedge's highest bench","Recon  /  Blue silk under the seat! I can still hear the other teams on the stairs.|The marshal rings the bell. The party wins the scavenger hunt.|Marshal  /  Take your ribbon to the Grand Arena. They've opened the team draw. Max, your singles bouts start after the pit clears."],
	[11,"final","Win the team gauntlet at the Grand Arena","The marshal pins the Spirehaven Champion's Crest to the team's banner. A clerk counts out the purse and seals the Royal Writ.|Max  /  The handler dropped this. Why does a man who feeds wyverns need a freight key?|Over the next two days Max fights her way through the singles draw. Only Alek Alaine of Cobalt Cloud stands between her and a knighthood.|Max  /  Watch his left foot. He gives away every lunge.|Max slips inside his guard. This time the step is a feint. Alek's riposte lands a breath before her fist.|Max  /  You saved that one for me, didn't you?|Alek  /  Had to. It wouldn't have worked twice.|The crowd rises as Alek kneels to receive his knighthood. The marshal closes the Grand Tournament of Spirehaven.|Alek returns Max's wraps. A blue ribbon is wound inside, knotted around a banquet invitation.|Max  /  Three knots and a little drawing of a willow. The fountain at Skysedge has three spouts. He wants us at the overlook.|Iziz  /  The handler's friends are watching the doors. Leave in pairs. We'll hear Alek out before supper."],
	[11,"banquet","Join your friends for the Cloudwalk banquet","At supper, Max hands Lady Elincia the copied cage bill. The party takes a table by the tall windows. For once, Max has both hands free of sparring wraps.|Alek  /  A toast to the only people who made the archivist laugh this week.|Max  /  And to the first knight I've ever seen eat six helpings of plum pudding.|Rybak slides the last helping across the table. Alek accepts it with a solemn bow.|The musicians play until the last airship lights drift past the windows. The party walks back to The Edge together.",0,3,"edge"],
	[67,"edge","Catch up with Shinjiro at The Edge","Shinjiro  /  A druid from the Whisperwood found me today. The paths around the spire are changing. The road beside my village now leads somewhere else.|Rybak  /  Let's ask Lady Elincia what she knows before we set out."],
	[8,"study","Consult Lady Elincia about the Whisperwood","Lady Elincia  /  The old paths follow the roots. If the spire is distorting them, even a familiar trail can carry you out of this realm. Try the druids at Skysedge Park."],
	[66,"gardeners","Meet the druids at Skysedge Park","Guards hurry toward the city gates. A gardener folds the last empty chair.|Gardener  /  The druids left for Verdant Spire before dawn. With the warbands at the gates, I doubt they'll turn back.|Shinjiro  /  Then we'll take the northbound train and follow the river on foot.|Rybak  /  The rails end at Passage. We'll need a boat across the strait to Cree, then a wagon from Nyr. I know a few sailors who owe me a favor."],
	[10,"rail","Present the Royal Writ for northbound passage","Conductor  /  That's the champions' seal. The writ gets your party past the freight cordon. Here's your boarding pass for the far platform.|Shinjiro  /  Hold on a little longer. We're coming home."],
	[10,"rail","Board at Last Arch","The line is still clear. From the last carriage, the towers of Spirehaven slip behind the trees.",0,29,"dinner"],
	[29,"dinner","Meet in the dining car","Max  /  I counted twelve people in this car when we sat down. When did they all leave?|A blade flashes between the seats. Max swings up through the roof hatch as boots thunder overhead.",101],
	[39,"roof","Help Max clear the roof","Shinjiro  /  Look at the edge of this dagger. Someone ground the blade into the shape of a feather. I'll keep it.",101,12,"platform","The train pulls into Passage under a sky the color of pewter."],
	[12,"captain","Find a captain willing to sail","Captain  /  Port's closed. Something in the strait took two boats last week. Get my spare rudder out of the canal lock. The inn cellar opens into the smugglers' den."],
	[12,"inn","Spend the night in Passage","By dawn the captain has a rudder, a pilot and six different stories about what took those boats."],
	[12,"pier","Set out across the strait","Rybak  /  Once we clear the fog, I'll show you where I grew up.",0,30,"song"],
	[30,"song","Investigate the singing","Three women sing on the rocks. One by one the sailors drift toward the port rail.|Rybak  /  Hands over your ears! Something's coming up behind us."],
	[30,"hydra","Drive off the hydra","The first head comes over the starboard rail. Rybak strikes the ship's bell to break the spell.",102,13,"landing","The hydra sinks and the last singer slips under the waves. A few hours later the fishing boats of Cree come into view."],
	[13,"old_friend","Ask who holds Cree","Rybak  /  I know the knot on that flag. I sailed with those men.|Old friend  /  They came back after they tried to kill you. They collect rent on our own boats now. Their officers sleep in the fort.|Old friend  /  They chained the ferry to the wharf. You want to reach the Whisperwood, help us take back the keys.|Rybak  /  Where's my brother?|Old friend  /  We buried Xil. Yesterday I heard him giving orders."],
	[13,"fort","Follow the patrol north","Okarthel  /  Leave the lantern. The patrol will see it through the trees.",0,14,"patrol"],
	[14,"patrol","Stop the forward patrol","An old crewmate recognizes Rybak and reaches for his weapon.",103,-1,"","Okarthel cleans the fallen leader's weapon and fastens it beside his own."],
	[14,"rear","Open the fort from inside","Shinjiro and Rybak slip through the fence as a raccoon and an opossum. The back door swings open for Recon and Iziz.|Iziz  /  That's our cue.|Lightning strikes the yard. Max and Okarthel rush the front gate.",103],
	[14,"trapdoor","Search the officers' room","Max lifts a rug. A ladder drops into a smuggling cave. Below, a voice Rybak knows is giving orders.",0,33,"ladder"],
	[33,"xil","Face the revenant in the cave","Rybak  /  Xil? Brother, who did this to you?|Bone shows through the Turtlekin's ruined shell. Xil strikes Rybak down before anyone can reach him.",104,13,"fort","Xil falls a second time. Nobody speaks on the walk home.|Rybak  /  He was wearing a raven feather under his collar. The same cut as the dagger on the train. Somebody sent him here."],
	[13,"old_friend","Bring word of Cree's freedom","Old friend  /  Your circle kept this book for you. Take it. The boats are ours again.|Old friend  /  There's a rite in there for a soul bound to its bones. You can read it upstairs. I've made up beds in the net loft."],
	[37,"sleep","Survive the net loft nightmare","Belladonna  /  Help me, Rybak, and I'll release your brother's soul.|His trident pierces her chest. The illusion shatters, leaving the party trapped inside its own fears.",9,13,"sleep","Rybak wakes to the smell of tarred rope. Everyone is back in Cree. Xil is still bound.|Rybak  /  I need his grave to work the rite. I can't reach it from here. For now, let's take the morning ferry and get Shinjiro home."],
	[13,"bay","Take the ferry to Briarwatch","A fishing boat carries the party across the bay to the last trade town before the wood.",0,31,"trade"],
	[31,"nyr","Secure supplies at Nyr","The drover has a wagon, three goats and very firm opinions about which goat should lead.|Drover  /  Take the one with the white ear. She knows the road to Verdant Spire better than any rider in Nyr."],
	[31,"wagon","Follow the riders into the wood","Two riders pass the wagon at a gallop. Their horses vanish under the canopy before the sound of hooves dies away.",0,15,"goats"],
	[15,"outpost","Seek shelter in the dark canopy","Outpost keeper  /  The Dreambound were elves once. They joined with benevolent Dread-Wraiths. Even awake, part of them walks in Somnium.|Shinjiro  /  Could that explain how the witch found us in our sleep?|The keeper opens an archivist's field book. Five seals encircle a sleeping city. A reader has scratched out the last keeper's address.|Shinjiro  /  I know that little fox in the margin. My mother used to draw it on our door."],
	[15,"couriers","Share camp with the riders","Courier  /  We carry a warning from Nyr to Arch-Elder Sylvaris. Forgive us if we leave before breakfast."],
	[15,"letter","Find the riders on the trail","The horses lie beside their riders. A band of hobgoblins waits in the bracken.",105,-1,"","Iziz retrieves a letter from the saddle lining. The seal is intact. He puts it away unopened.|Shinjiro  /  We shared our fire with them. We can finish their ride. Keep the seal for Sylvaris."],
	[15,"spire","Reach Verdant Spire","The Briar Cantors recognize Rybak and Shinjiro and arrange an audience.",0,16,"east"],
	[16,"elder","Deliver the sealed warning","Sylvaris breaks the seal. The Great Pine creaks above him.|Sylvaris  /  The paladins of Solarius mean to finish the purge I stopped a century ago. I cannot spare my people while the Aether Choir marches here.|Sylvaris  /  The feyspire is warping the land around your home, Shinjiro. Open the old western way. First the root drinks, then the leaf catches sunlight. Only then can the flower open.|Sylvaris  /  Our archivist saved the missing page. The last heart rests under the gaze of Inari in Kokoro no Jundi. Lady Momose guards the shrine.|Shinjiro  /  If she gets the shrine’s heart, what opens?|Sylvaris  /  A road into the Plane of Nightmares. It runs both ways."],
	[16,"runes","Wake the Seed Circle","The roots part, revealing the western trail. Sylvaris sends saddle goats with enchanted bags for the journey."],
	[16,"west","Reach Kokoro no Jundi before the fifth heart is taken","Shinjiro  /  Momose will know a safe place for the heart. Let me speak to her first.|Eleven days later, Shinjiro reaches the living walls of his village. Nobody at the gate knows his name.",0,17,"village"],
	[17,"shrine","Ask Lady Momose about the Shrine of Inari","Beneath the cherry tree Lady Momose pours tea. Two sapphire eyes watch from the Statue of Inari.|Shinjiro  /  Do you still keep the fifth heart here?|Lady Momose  /  Dear boy, there was never anything here but stone. Have another sweet.|Shinjiro  /  She always saved the first cake for Inari. Today she ate it herself. Let's see what Kaede remembers."],
	[17,"kaede","Visit Kaede's tree studio","Kaede sets his brush aside. Under his black sleeves, turquoise and gold thread catch the light.|Kaede  /  I paint the same hillside every morning. Look at yesterday's picture. The spire has moved again. Take these supplies before you go."],
	[17,"grove","Lower the childhood grove's wards","Iziz  /  You remembered the words.|Shinjiro  /  My father made me say them every night.|Two eyes of flame open beneath the rubble. The pair retreat to warn the others."],
	[17,"stall","Test the illusion at the food stall","Rybak touches the stall with his trident. A village of borrowed faces dissolves. Starfolk stand where the fox folk were.|Lord Eversun  /  We found your village empty. A coup drove us from my tower. Please help us face the usurper.|Shinjiro  /  Then the woman at the shrine was wearing Momose's face. Help us find the villagers and we'll help you take back the tower.|Lord Eversun  /  First clear the thing nesting in the grove. It's feeding the shadow that hides the road to my tower."],
	[42,"grove","Confront the jabberwock","Beyond the fallen lintel, the beast uncoils from the ruins of Shinjiro's home.",106,-1,"","Its head falls. A shadow rises from its neck and every tree bends toward the party."],
	[42,"grove","Free the grove from the shadow","Roots tear loose from the soil. The shadow lunges.",5,-1,"","A shock runs through the trees. For the first time in years, sunlight falls on the old threshold."],
	[17,"tower","Follow the trail to the silver tower","Tracks through oversized flowers lead first to a ruined goblin keep.",0,36,"oroske"],
	[36,"oroske","Free the prisoner in the keep","A Starfolk arcanist sets the rear hall ablaze. Behind him someone calls Shinjiro by name.",107,-1,"","Oroske  /  A stranger talked his way into the village. Next thing I knew I was chained here.|Shinjiro  /  Go home. Keep watch for Lady Momose.|Oroske  /  Take the silver gate. The prisoners are below the tower, but the guards only look up when their lord is near."],
	[18,"owl","Scout the tower with Max","Max scouts the tower with Rybak tucked in her sleeve as a mouse. A many-colored owl lands beside them and becomes Lord Eversun.|Eversun  /  I'll take the vanguard upstairs. Find the prisoners while the guards are looking up."],
	[34,"cells","Unfold the prison cells","Each door contains an entire prison. Free the envoys first. They take the keys and lead the other Kitsune to Oroske and the wagon.|Recon  /  That's Max's signal! Take the star lift to the crown."],
	[35,"summit","Reinforce Eversun against Sol'Adrun","Max buckles under another barrage. The rescue team reaches the summit just in time.",108,-1,"","Shinjiro's palm turns Sol'Adrun to dust. A Dread-Wraith bursts from the ashes and flees over the parapet."],
	[35,"fall","Pursue the escaping Dread-Wraith","Rybak leaps after it in the shape of a horse. Max grabs the wall, but the mental assault breaks her grip.",9,-1,"","Okarthel cuts the nightmare down. Max has already fallen. Shinjiro takes wing and lands beside her still body.|Shinjiro  /  O'Inari, hear me. Please.|A diamond crumbles in his hand. One by one the others call to Max. She draws breath.|Max  /  I can hear you. Why do my teeth feel... different?|Max touches two small tusks. She has returned as a Half-Orc."],
	[18,"owl","Speak with the restored lord","Eversun  /  Sol'Adrun was my brother. I wish I could have brought him home too. I'll contain the magic leaking from the tower.|Eversun  /  The freed families are already on the road to Kokoro no Jundi. Lady Momose asked me to send you straight to the shrine.",0,17,"tower"],
	[17,"shrine","Secure the fifth heart at the Statue of Inari","The rescued families hand out painted masks. The real Lady Momose breaks a cake in two and leaves the first half at the statue's feet.|Lady Momose  /  I kept my promise. Even in the cells, I never told them which eye to take. Ask her yourself, Shinjiro.|One sapphire turns green. O'Inari steps down from the plinth and lays the gem in Shinjiro's palm. It unfolds into a sphere the size of the blue orb.|O'Inari  /  This is the fifth heart. Keep it from Belladonna. If she breaks the seal alone, every sleeper in Aethelgard will lie within reach of the nightmare.|Shinjiro  /  Then she won't have it. You have my word."],
	[17,"village","Return with Oroske for the goats","A marching column surrounds the party. A mechanical spider towers over the orcish warband.",109,16,"west","Max finds her own emblem on the fallen soldiers. Their orders name Verdant Spire. Smoke is already rising above the trees."],
	[16,"pine","Defend the burning Great Pine","Posing as mercenaries, the party slips inside. Max rushes the pyromancers. An Aether Choir paladin guards Xil as he begins a summoning.",104,-1,"","Xil fells his brother again. Rybak vanishes and reappears beside Recon. Belladonna steps through the portal, fire gathering in her hands.|Sylvaris  /  Submit to the pull.|The voice sounds inside every skull. The ground falls away."],
	[16,"pine","Yield to Sylvaris's pull","For a heartbeat there is only the smell of pine smoke. Then a river flows past beneath grass as tall as houses.|Shinjiro  /  Sylvaris pulled us through the roots to keep the fifth heart out of reach. This is Verdancy. Even the grass is different here.",0,19,"chief"],
	[19,"chief","Bargain for a guide through Verdancy","The lycanthrope chieftain offers a guide home if the party deals with the creature hunting his village."],
	[19,"nest","Bait the nest above the river","Iziz and Rybak drag a stag beneath the nest. A roc dives. The entire crag stands up and crushes the bird beneath a stone paw.",110,-1,"","The flock scatters. Max retrieves a bow from the rubble as proof."],
	[19,"guide","Follow the sheriff to the Owl's hut","After a night of celebration, the sheriff leads the party to an old elf and his protector. The Owl asks the Wraith to show them the way home.|The Owl  /  The tide reaches both worlds. Beneath the sinkhole, follow the cold current into the Brine Tunnels."],
	[19,"pool","Dive through the ocean crossing","Beyond the fog lies an island in an endless sea. Max plunges into a blue sinkhole under a strange compulsion.|The druids become sharks and break the spell. Merfolk cut off the surface. As the party reaches a gap in the rock, the familiar pull returns.",0,20,"pit"],
	[20,"pit","Fight through the brine pits","A horn cuts the murk. Max closes on the merfolk shaman while the others turn to face the brinewhal.",111],
	[20,"shark","Escape the spawning pool","In dolphin form Rybak rounds a pillar nose to nose with a shark. Blood draws the rest of the school. Everyone squeezes through a stone door before the matron reaches them.|Rybak  /  Smell that? The same kelp Nanny Florence tied around our wrists. The temple door was hers. Watch your feet.",117],
	[41,"hag","Settle the druids' debt with Nanny Florence","Nanny Florence  /  We have guests. I hope they brought gifts.|Shinjiro and Rybak recognize the voice at once. Kelp coils around their ankles.",112,-1,"","This time the hag cannot flee. Light filters through a crack above the flooded temple."],
	[20,"shore","Surface in the Ashen Marches","After months away, the party breaks the surface into Aethelgard sunlight.|Max  /  Ash on the wind. There's a forge up that slope. Let's ask where we've landed.",0,21,"smithy"],
	[21,"smithy","Find your bearings in Thrakelorn","The minotaur smith dates his invoice 20 Rainfall, 999 AE. Only six moons have passed since Emberbrook. To the party it feels like years.|Shinjiro and Okarthel weave a lasting cure for his daughter's illness. He sends them east with gifts."],
	[21,"poster","Wait for the Blackstone patrol to pass","Max  /  Blackstone Guild. Stay down.|In a muddy rut lies a reward notice for information about the death of Nanny Florence. The party skirts the gnoll camps and takes the southern plains."],
	[21,"crex","Identify the visitor at the southern camp","An old goblin drops a stack of portraits beside the fire. Iziz stares up at his own face.|Crex  /  Quartermaster Varik sent me to find you. Lucky for you, your ears are easier to recognize than the artist thinks. Blackstone's cutting off the mountain road. Our wounded can't walk out.|Crex  /  Go to Fort Light for the brake cipher. Then steal us a relief train from the outer yard at Mountain Forge. I'll hold the switchbacks."],
	[21,"iron","Climb toward Iziz's home","The relief engine backs onto the siding. Families crowd into the coaches as the gun crew unloads.|Crex  /  They'll keep the lower gate open for us. Varik is above the switchbacks. Listen!",0,5,"stair"],
	[5,"stair","Break the occupation at the gate","Iziz  /  Those men are holding the gate against our own reinforcements. Crex, get our people up here!",7],
	[5,"archers","Clear the high courtyard","Max runs up the wall toward the archers. The others charge through the line below.",105],
	[5,"bailey","Reach Varik in the bailey","Belladonna stands over the wounded quartermaster. Inside a cylinder of light he refuses to tell her where Iziz is.",0,32,"ward"],
	[32,"ward","Shield the record keeper","Iziz darts through a side door and pulls the lever he learned to reach as a child. A barrier rises between the library and the chamber."],
	[32,"varik","Refuse the witch's bargain","Belladonna  /  Give me the orb, Shinjiro. I'll let them live.|Hands crawl across the floor. Specters drain the strength from every limb they touch. The party closes ranks.",113,-1,"","Iziz fires. The witch falls and crumbles into wet clay. Somewhere far from Ironwall, the real Belladonna is still alive."],
	[32,"char","Read the clockwork prophecy with Char","After a small feast and a soak in the hot springs, Char brings down a battered scroll case.|Char  /  As her gaze settles upon the hearts of the five, the threads of fate shall converge to a nexus.|Char  /  The communion of hearts shall give rise to Nightmare, which shall descend upon the land like a haunting melody.|Char  /  Salvation lives within the hearts of the five. Their champions may bring a new dawn or eternal twilight.|Iziz  /  And the Red Banner ruins?|Char  /  Sit with me a while. On that subject, child, I think you know more than I do.|Char  /  Here's the strange part. The old drawing shows a blade passing harmlessly through the sleeper. In the next panel the seal is open, and the blade draws blood.|Recon  /  Let's take a copy to Elincia. She's had months with that rubbing."],
	[5,"lookout","Open the lookout tree","Shinjiro traces a ring of blue fire in the bark. The party steps through into the familiar noise of Skysedge Park.|A constable is sweeping bright blue grit off the paving. Recon waves the party toward the gardeners.",0,66,"gardeners"],
	[8,"study","Compare the crystal powder and Char's drawing at Spirehaven University","Lady Elincia  /  Blackstone is splitting apart. The Whisperwood is at war. And now you bring me this.|Lady Elincia  /  Put that sample on the slate, gently. The Iron Syndicate has been buying blasting powder by the barrel. Now it wants the council seats above those very warehouses.|Iziz  /  Any luck with the name we left you?|Lady Elincia  /  A jailer's ledger mentions Belladonna Luna. I found it beside the prayers of the Cult of Noctharos. They serve Noctharos, Sovereign of Nightmares. They want him to reach us in our sleep.|Rybak  /  And she was their jailer?|Lady Elincia  /  I can't tell. But the night she took the third heart, their vigil failed. In the margin someone wrote, ‘Keep the witch away from our lord.’|Shinjiro  /  That's a curious thing to write about a friend.|Lady Elincia  /  One frightened hand is thin evidence. Keep the green heart safe. Follow the powder first. Mama B at The Edge can get you an audience with Councilor Ilyra before the Grand Gear-Gala."],
	[67,"edge","Arrange a meeting through Mama B","Mama B finds the party a tailor and an audience with Councilor Ilyra Velori.|Ilyra  /  The shipments come by water. There's a warehouse beneath the city, beside a casino in the Underforge.|Ilyra  /  Find the shipping ledger. A missing barrel matters more to me than a warehouse full of them."],
	[9,"club","Enter the hidden nightclub","At dusk the party follows the glint of lanterns down to the hidden casino.",0,22,"bouncer"],
	[22,"bouncer","Get past the door guard","Guard  /  Leave the weapons here. All of them.|The party divides up inside. From an elevated box Cavallah watches the tables beside a medusa and a harpy."],
	[22,"manifest","Trace the powder shipment","The upstairs manifest lists barrels of powdered Aether-Core Crystals. A discrepancy in the inventory leads to a concealed doorway next door.|Inside the binding, Iziz finds a page from a cultist's journal.|Iziz  /  ‘Luna wants the seal broken. So do we. Why, then, does she ask where our lord will bleed?’|Max  /  Take that page. And count those barrels again."],
	[38,"store","Clear the Syndicate warehouse","Iron Syndicate fighters fall back behind a rank of arcane armor.",114],
	[38,"wharf","Signal Ilyra's extraction team","Ilyra's agents roll the recovered barrels aboard a barge. One bill of lading is still missing.|Ilyra  /  Every councilor will be at the Grand Gear-Gala. Use these invitations. Find out who signed for the rest before the dancing starts.",0,10,"return"],
	[10,"manor_gala","Attend the Grand Gear-Gala","Masks catch the light in the Cloudwalk ballroom. Horns sound outside. The guard rallies at the windows.|Recon  /  The seal on that service lift matches the missing bill. Whoever signed for the powder sent it under the ballroom.",0,23,"masque"],
	[23,"skiff","Launch the skiffs","Ilyra  /  They had a second shipment. If the platform falls, it takes every tower below us with it!|The party straps on powered lift packs and boards the skiffs.",3],
	[40,"charges","Reach the underside of the platform","Recon  /  I can reach the firing circuit from here. Keep them off me!",114,-1,"","The last wire comes loose. The platform steadies. Above it, Cavallah and his generals drop through the clouds."],
	[40,"oni","Intercept Cavallah over the towers","Max  /  Keep him away from the lift engines!",115,-1,"","The skiffs turn back toward the damaged ballroom. Among those who died protecting the guests are the leaders of the Velori clan."],
	[23,"heir","Stand with Ilyra after the attack","Ilyra inherits the clan. She and Lady Elincia pledge their influence to the party.|Alek  /  My commission's a little different these days. I captain the Kingfisher. Where can I take you?|Recon  /  Cinderreach. Home. If the dead are walking through the mist, my workshop is the last place to make a suit before we cross.",0,24,"board"],
	[24,"helm","Protect Captain Alek","Gnomes in lift packs land with their constructs. The first machine explodes as it falls.|Alek  /  Stop blowing holes in my ship!|Shinjiro shields Alek while the others shove the machines over the rail.",114],
	[24,"aft","Repel the gnome leader","A gunner circles the aft deck, firing at the helm.",116,4,"mast","The damaged lift pack carries the gunner into the mountains. After repairs the Kingfisher makes the last eight hours to Cinderreach, on the edge of the Pale Expanse."],
	[4,"willow","Reunite at Cinderreach station","Willow  /  At the Copper Lark, a fiddler promised he'd play the last verse with me. He's still sending me terrible suggestions.|Recon  /  You'll have to sing it here. Half the town's too sick to come to the station.|Willow  /  Then take me where I'm needed. This time I'm staying.|Willow joins the reserves. Open Party Formation to bring her into the active four.",0,-1,"","",7],
	[4,"works","Return to Recon's workshop","Even the smallest cut festers here. Recon goes straight to the bench, unrolling the suit designs drawn on the voyage.",0,26,"street"],
	[26,"suits","Assemble a prototype mist suit","Recon  /  The seals hold. But you can't wear a suit your whole life. Let's find out why this town is sick."],
	[4,"council","Investigate the curse","Rybak traces the sickness miles beyond town. Okarthel's healing fails. Shinjiro finds a tree untouched by the mist near the abandoned market.",0,25,"square"],
	[25,"wylde","Plan the night watch with Mayor Wylde","Wylde  /  My brother died in the calamity. Now he rides through our market every night at the head of the dead. Leave my chair by the elder tree. He'll come for me."],
	[4,"market_tree","Ambush the Dullahan at nightfall","Cold wind sweeps through the market. Wylde waits beneath the tree. Rybak and Okarthel brace themselves. The spectral horses gallop straight into the air.",10,-1,"","The headless rider and his company finally come to rest. The mayor is gravely wounded.|Wylde  /  Recon, this town can't wait for me. Take my place. Look after them."],
	[25,"ledger","Accept the mayor's duties","Recon opens the town ledger. Whole streets have been crossed out. On the first empty line, a careful brass hand writes the name of every survivor.|A carbon copy slips from the binding. Someone in the Cult of Noctharos has marked each house where the sleepers never woke.|Willow  /  Listen to the echo in this paper. ‘While he dreams behind the seal, no blade can reach him.’ That's what Char's drawing meant.|Recon  /  We need someone here who knows healing magic before I can cross that fog.|Shinjiro  /  Kaede knows. Give me a living branch and I'll ask him."],
	[4,"clinic","Bring Kaede through the tree portal","Shinjiro opens a path through Spirehaven to the fox village. Kaede returns with them and takes charge of the wounded while the party prepares to cross the mist."],
	[26,"bench","Finish the protective suits","Recon tightens the last seams. The seals hiss shut. Kaede promises to watch the clinic until they return.|Recon  /  The echo came from Silver Ridge, beyond the Mist Gate. Stay inside the seals until we know why."],
	[4,"gate_mist","Enter the Pale Expanse","The cloud has eaten the color from the land. Old spells still flash across the soil. The party turns north.",0,27,"border"],
	[27,"agovan","Meet Agovan on Silver Ridge","The silver dragon describes the pact of giants and dragons. Their great seal severed the road from the realm of dreams, leaving only the paths of sleeping minds.|Agovan  /  The Mechan north of here worship a hero of the Furnace War. His love for them has turned cruel. Look for the old Gearwright forge in the mountains.|Agovan  /  The forge engine was built around a tuning fork. Its note can open a path through the blood locks of the Nightmare Sanctum. Bring it back."],
	[27,"ascent","Climb to the mountain forge","The city bristles with blades. Some of the Mechan can barely lift their grafted limbs.",0,28,"brother"],
	[28,"brother","Request an audience","Recon  /  Brother, we came to speak with your sovereign. My friends will walk beside me.|The sentries hesitate, then open the gates."],
	[28,"grafts","Inspect the grafting floor","Behind a rank of empty bodies a great engine pulses. With each stroke a soul is pulled toward a new shell."],
	[28,"crown","Confront the Iron Sovereign","The Iron Sovereign  /  They made us weapons. Strength is the only freedom they'll respect.|Recon  /  Then why are you still making weapons out of us? Let us choose where we belong.",11,-1,"","The engine pulls at every living soul in the chamber. A shot rings out. The jagged crown flies from the Sovereign's brow and he falls rigid on the smoldering floor.|Recon takes the crown. Time to go.|Recon  /  Here's the fork. The Sovereign Soul-Key. It's still vibrating. Pull me clear before the whole floor goes!"],
	[28,"escape","Escape the collapsing engine","A flash of silver dives through the smoke. Agovan carries the party clear as the engine collapses. She sets them down outside Cinderreach.",0,4,"gate_mist"],
	[4,"works","Return to the workshop","Recon  /  I have a workshop full of repairs and a town full of people waiting on me. I'll stay here for now.|For one exhausted evening, the tools lie still.",0,26,"bench"],
] + preload("res://scripts/Finale.gd").STEPS
