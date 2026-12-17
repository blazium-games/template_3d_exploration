# Review: Exploration (phase 2, art and polish)

## What was missing or weak

- Art: the field was a flat green box, an orange capsule with a visor box, two grey cubes, and a yellow disc on a flat blue background. The grove was a single cyan cube on a green slab under a peach background. Nothing read as "exploration".
- Readability: nothing showed how close you had to be to the token (1.5 m), or what the pack held. A press from too far did nothing visible.
- Feedback: no sound at all, no HUD, no pause screen (Esc paused the tree but the screen just froze), no reaction to a pickup apart from the token vanishing.
- Grove logic: `follow.gd` started a fresh pack, called `drop_oldest()` on it (a no-op on an empty pack), then stored the crystal. The README said the crystal was a "second item", but the token was gone. Pressing F again in the grove was silently rejected.
- Field edge: the walker could walk off the 16 x 16 deck and fall forever.
- Docs: README media links were relative (they break in the release zip, which excludes docs/media); no credits; no Publish on Blazium Games section.

## What changed

- Art (all CC0, see assets/CREDITS.md): KayKit Ranger as the explorer with Rig_Medium idle, run, jump, pick-up, and flinch clips; KayKit Forest trees, rocks, bushes, and grass. The two rocks keep their box colliders; two trees inside the field have cylinder colliders. `scripts/scenery.gd` scatters the rest from a fixed seed and adds four invisible walls on the field edge.
- Lighting: procedural sky, warm sun with shadows, fog, filmic tonemap, and glow in the field. The grove is a dusk clearing: purple sky and fog, a low warm sun, a glowing violet crystal on a rock with its own light, and fireflies (`scripts/motes.gd`).
- HUD (`scripts/pack_hud.gd`, m5x7 font, Hub colours #231C37 / #AD41DE): title panel with controls, four pack slots with item icons that pop when filled and shake on a reject, a notice line for every pickup and reject, a "Paused / Esc to resume" veil, and a "Made with Blazium" line.
- Feedback: a ring under the token turns violet and "Press F" appears when it is in reach; a press from too far says "Too far: walk within 1.5 m of the token", plays a reject sound, shakes the pack row and camera, and the Ranger flinches. Pickups play a coin or magic sound, a burst of glowing bits, a small shake, and the Ranger's pick-up clip. The grove opens 0.9 s after the pickup so it reads. Sounds for leap, pause, and grove open; a quiet wind loop and an occasional bird.
- Grove: the pack now carries over (the opener puts it in a `pack` meta on the SceneTree), so the crystal is a true second item (2 of 4). F again shows "Pack says: duplicate".
- Demo driver: new timings, a duplicate check in the grove, `DEMO_NO_CAPTIONS=1` hides captions and the HUD, and real mouse/keyboard input is dropped so recordings repeat.
- README: absolute media URLs, header image, updated feature list and edit pointers, Publish on Blazium Games, Credits. docs/engineer.md updated for the new scripts and the grove pack.

## Still left

- The first headless import prints `ERROR: Parameter "t" is null.` once per KayKit model (engine importer bug); a second import is clean.
- The grove camera is fixed and there is no walker there; the Ranger only plays idle and pick-up. A real follow-on would let you walk.
- The pack has no way to drop items in play (only `drop_oldest()` in code), and there are only two items, so the "full" reject is shown by the demo and tests, not by play.
- The MCP tools still read only the opener's pack (`/root/Opener`), not the grove's.
