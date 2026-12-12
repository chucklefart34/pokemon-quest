# Quest Ultimate • Alpha 0.2 preview

## Run the campaign

1. From the repository root, run `python tools/import_dex.py` with Python 3.12 and internet access.
2. Open project.godot in Godot 4.4.1 and press F5.
3. Walk to the expedition gate and press E. Move out of the red area before the orange fill reaches the edge. The first boss alternates slams and rushes.

Use WASD to move, Space to strike, Q for a special, Shift to dodge and Tab to switch leaders. Open the collection at camp to change team slots. Each recruit keeps its own progression. Starters are locked against duplicate training by default.

## Expedition trails

After gathering the last drops in rooms one and two, choose a trail by clicking its card or pressing 1, 2 or 3. Combat pauses until you decide. The choice applies to the next room, including the boss room.

| Key | Trail | Effect |
| --- | --- | --- |
| 1 | Spring | Restore 30% of each teammate's maximum HP, including fallen teammates. |
| 2 | Scout | One extra enemy appears with a teal RECRUIT marker. Defeat it to recruit the species shown on the card. |
| 3 | Elite | A regular foe becomes a guard with double HP, a slam attack and 50% more damage. Clearing the room earns an extra Power Stone. |

Auto mode always chooses Spring and skips the picker. Switch Auto off before clearing the room to choose manually.

## Camp construction

Press B in camp with the collection closed. Select 1 for the garden, 2 for the training yard or 3 for the windmill. Left and right cycle through six plots. R rotates the preview. Enter builds for 12 food or relocates an existing structure for free. U spends 24 food to upgrade an existing structure to level two at the preview location. Escape cancels.

Each garden level adds three food to the final room. Each training yard level adds 15 XP per team member on a clear. Each windmill level cuts 0.1 seconds from dodge recovery. Camp layout and ranks save with the current profile.

## Save profiles

The campaign uses `user://coast_progress.json`. To use the old boosted test team and equipment shortcuts, launch `QuestUltimate.exe -- --sandbox` with the database installed. This uses the previous `user://progress.json` and upgrades recruit records on save. Back up that file before testing legacy progress. Without a database the game enters an isolated test profile.

## Verification

After generating the data, run these commands from the project root with Godot on PATH.

```
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/coast.gd
```

The Windows prototype workflow exports an embedded executable. Branch builds produce an artifact. Only main publishes a prerelease.
