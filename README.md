# Exploration

![Exploration](https://raw.githubusercontent.com/blazium-games/template_3d_exploration/master/docs/media/header.png)

![Exploration screenshot](https://raw.githubusercontent.com/blazium-games/template_3d_exploration/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_3d_exploration/blob/master/docs/media/preview.mp4)

Walk, leap, and pick up one token into a four-slot pack. A fifth item is rejected.

Follow-on scene: `scenes/grove.tscn`.

## What you get

- A small 3D forest field with an animated explorer (the KayKit Ranger), a glowing gold token, rocks and trees, and a camera that follows the explorer. Trees ring the field and you cannot walk off its edge.
- A HUD in the Hub colours: the four pack slots with item icons, a notice line for every pickup and reject, a pause veil, and a "Made with Blazium" line.
- Feedback: a ring under the token lights up and "Press F" shows when it is in reach; a press from too far shows a notice, plays a reject sound, and shakes the pack row. Pickups play a sound and a burst. Wind and the odd bird play quietly in the background.
- A pack rule in `scripts/rules.gd`: four slots, and it rejects a fifth item, the same item twice, or a blank id.
- A reach rule in `scripts/presenter.gd`: primary only picks up the token when the walker stands within 1.5 m of it.
- Picking up the token opens the grove (`scenes/grove.tscn`), a dusk clearing with fireflies. The pack carries over, and primary takes a second item, the crystal. Pressing it again is rejected as a duplicate.
- Autowork tests, a name check, and a scripted demo in `tools/capture/` that plays the loop and prints PASS or FAIL for each step.

## How to play

1. Walk to the gold token with WASD, the left stick, or the d-pad. Space leaps.
2. Press F, left click, or the west gamepad button next to the token. From farther away, nothing happens.
3. The grove opens. Press F again to take the crystal.
4. Escape pauses and resumes at any time.

## Where to start editing

- `scripts/rules.gd`: pack size, rejects, and when the grove opens.
- `scripts/presenter.gd`: movement speed, leap, reach, and the follow camera offset.
- `scenes/opener.tscn`: the field layout, sky, lights, the token, and the rocks.
- `scenes/grove.tscn` and `scripts/follow.gd`: the follow-on scene.
- `scripts/scenery.gd`: tree, bush, and grass scatter (fixed seed) and the field walls.
- `scripts/pack_hud.gd`, `scripts/feel.gd`, `scripts/explorer_look.gd`: HUD, sound and juice, and character animation.
- `tools/capture/demo_driver.gd`: the scripted demo. Run it with `blazium --path . res://tools/capture/capture.tscn`. Set `DEMO_NO_CAPTIONS=1` to hide the captions and HUD.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

WASD, the left stick, or the d-pad moves. Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_explore, reset_explore, set_halt, exercise_explore`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur` (the `@blazium-games/cli` package). The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## Credits

Art, sound, and the font are CC0 packs from itch.io (KayKit Forest and Adventurers by Kay Lousberg, Ninja Adventure by pixel-boy, Interface SFX by obsydianx, m5x7 by Daniel Linssen). The full list is in [assets/CREDITS.md](assets/CREDITS.md).

## License

Licensed under the MIT License. See [LICENSE](LICENSE). The assets in `assets/` are CC0; see [assets/CREDITS.md](assets/CREDITS.md).
