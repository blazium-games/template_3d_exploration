# Exploration

Walk, leap, and pick up one token into a four-slot pack. A fifth item is rejected.

This is a starter, not a full game. The opener stays the main scene. The follow-on scene is scenes/grove.tscn. Advance only when the new rule allows it.

## Files

- scenes/opener.tscn is the main scene. The layout lives here so the editor is not empty.
- scenes/grove.tscn is the follow-on scene.
- scripts/rules.gd holds the loop and the reject. Autowork tests this file. It does not need a window.
- scripts/presenter.gd reads input and calls the rules. It looks up nodes in the scene, moves and leaps the walker, keeps the camera behind it, and only picks up the token within reach. It hands the pack to the grove through a `pack` meta on the SceneTree.
- scripts/follow.gd runs the grove: it refills the pack from that meta and stores the crystal.
- scripts/explorer_look.gd animates the KayKit Ranger (idle, run, leap, pick up, flinch). scripts/scenery.gd scatters the KayKit Forest trees, bushes, and grass and adds the invisible walls on the field edge. scripts/motes.gd makes the grove fireflies.
- scripts/pack_hud.gd draws the title, the four pack slots with item icons, the notice line, and the pause veil. scripts/feel.gd plays the sounds and wind, the bursts, and the camera shake. Neither holds rules.
- assets/ holds the CC0 art, sound, and font; assets/CREDITS.md lists them.
- autoload/boot_guard.gd checks the input map, clamps volume to 0..1, and pauses on halt.
- autoload/launch_events.gd sends session_start, boot_ok, first_input, session_end, and quit only after app_id and build_id are both set.
- mcp/register.gd registers the game MCP tools.
- tests/gdscript holds the Autowork tests.
- tools/check_names.py fails if a gameplay declaration matches the source template.
- docs/crash-reporting.md explains the sidecar.
- tools/capture/capture.tscn and demo_driver.gd play a scripted run of the loop and print PASS or FAIL. They made docs/media/preview.mp4.

## Extend

`drop_oldest()` makes room for a fifth item. A blank item id is still rejected. The grove stores the crystal next to the token, so the pack holds two of four. Add two more items, then use `drop_oldest()` for the fifth. Give each new item id an icon in `ICONS` in scripts/pack_hud.gd.

Change the rule first, then the scene, then the presenter. Add an Autowork test for the new reject. Run the name check before you save a new declaration.

## Editor MCP

http://127.0.0.1:6506/mcp

This is the engine catalog. Use it to inspect the scene, scripts, and Autowork tools. The project sets blazium/justamcp/server_enabled and override_editor_settings so the editor listens on 6506. Autowork tools are enabled. Headless Autowork still needs --enable-mcp or the editor host stays off. Do not dump the whole catalog. Call blazium_list_toolsets, then one toolset.

## Game MCP

http://127.0.0.1:6507/mcp

This host only exposes tools from res://mcp/register.gd:

- read_explore reads the live rules on /root/Opener. If the scene is not running, the tool returns scene_down.
- reset_explore resets those live rules.
- set_halt pauses through BootGuard. Pass halted, or omit it to toggle.
- exercise_explore calls one rule function. Pass action and an args array. Actions: store_item, reset_pack. Names that start with an underscore are rejected. This is not eval.
- starter_brief is a prompt with this same guidance.

.cursor/mcp.json points Cursor at both hosts when this folder is the workspace.

Only one starter can listen at a time. Every starter uses ports 6506 and 6507.

## Tests

```
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Autowork can print a missing-camera line because the test runner is the main loop, and that line must not fail the process.
