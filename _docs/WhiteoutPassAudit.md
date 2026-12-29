# Whiteout Pass field audit (district 43)

Reviewed against Finale steps 119–120 and 124, and both branches of Leads case 120. This supplements the earlier placement inventory with gameplay views on Windows at 1280×720.

| Approach | Finding and change | Field check |
| --- | --- | --- |
| Snowdrift | The current build already uses glacier ice and a wind-scoured snow shader. Retained both. | Check the loaded floor texture, snow flag and lane material on each visit. |
| Giant Steps | Max described oversized steps at a bare marker. Added four snow-banked stone risers. | From the south the repeated cut edges and diamond inlays are visible behind the encounter marker. The interaction stays at the foot of the stairs. |
| Temple Gate | Brass pipes did not match the ice seal or paired claw marks. Added a raised threshold, twin doors, ice and two diagonal gouges. | The title covers the top of the gate up close. Both gouges remain visible below it on approach. |
| North and central trails | Both existing reliefs already sit in snowy rock outcrops. Retained the distinct face and cup silhouettes. | Re-entered with each clue pending, checked the same coordinates, matching icon and prompt, then collected it. Neither prop nor interaction returned after collection. |
| Ice Shelter | The return from the vault lacked the ruined fort mentioned during escape. Added broken snow-capped masonry flanking an open gap. | The return spawn and passage between the walls remain open. The HUD shows Try the crossing again at step 124. |

Run tests/ChaliceView.tscn headless for navigation and state checks. Run again with --audio-driver Dummy --windowed --resolution 1280x720 for .godot/Whiteout{Steps,Gate,GiantField,ChaliceField,Shelter}.png and the two close-ups. The test samples gameplay camera positions and queries navigation paths. It does not simulate a continuous campaign playthrough.
