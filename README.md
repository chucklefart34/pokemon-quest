# Quest Ultimate • Alpha 0.2 preview

## Run the campaign

1. From the repository root, run `python tools/import_dex.py` with Python 3.12 and internet access.
2. Open project.godot in Godot 4.4.1 and press F5.
3. Walk to the expedition gate and press E. Move out of the red area before the orange fill reaches the edge. The first boss alternates slams and rushes.

Use WASD to move, Space to strike, Q for a special, Shift to dodge and Tab to switch leaders. Open the collection at camp to change team slots. Each recruit keeps its own progression. Starters are locked against duplicate training by default.

## Save profiles

The campaign uses `user://coast_progress.json`. To use the old boosted test team and equipment shortcuts, launch `QuestUltimate.exe -- --sandbox` with the database installed. This uses the previous `user://progress.json` and upgrades recruit records on save. Back up that file before testing legacy progress. Without a database the game enters an isolated test profile.

## Verification

After generating the data, run these commands from the project root with Godot on PATH.

```
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/coast.gd
```

The Windows prototype workflow exports an embedded executable. Branch builds produce an artifact. Only main publishes a prerelease.
