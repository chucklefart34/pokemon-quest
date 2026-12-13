# Quest Ultimate • Alpha 0.2 preview

## Interface

Use the arrows at camp to choose a dungeon. The gold Expedition button starts it. During combat the three room markers show progress, the team cards show health, and the two thin action bars show attack and special readiness. Click a teammate to change leaders. Hold Attack or Space for a combo.

Tap **Menu** for the camp directory. Recruits (C) and Species show nine portraits per page. Use Species to set a stew target, Kitchen to choose a recipe, or Mix fruit to make your own. My team handles move styles and healing. Evolution shows only valid paths for the selected teammate. The first evolution requires level 12 and the next requires level 24. Escape returns to the directory, then to camp.

Tap **Dungeons** to browse unlocked regions, then select a numbered stage. Gold marks the selected stage. Use Expedition to start. Settings controls music, effects, camera shake, damage numbers, compact HUD and model edges. The Tidepool font, camp badges and two soundtracks are generated in-game. A dedicated chime plays on shiny spawns and shiny cooking results.

Click Build or press B to reveal construction controls. Models or V opens the gallery. Mouse controls and keyboard shortcuts are available in both modes.

## Run the campaign

1. From the repository root, run `python tools/import_dex.py` with Python 3.12 and internet access.
2. Open project.godot in Godot 4.4.1 and press F5.
3. Walk to the expedition gate and press E. Move out of the red area before the orange fill reaches the edge. The first boss opens with a cross. Move diagonally to avoid it. For a ring attack, stay close to the boss or get beyond the outer edge. Each biome has its own attack order. At half health bosses recover faster between attacks, but the warnings last just as long.

Dodge from inside an active warning in its final 0.18 seconds to instantly recharge your special and basic attack. Watch for the green Perfect dodge message.

Use WASD to move, hold Space or the Attack button to strike, Q for a special, Shift to dodge and Tab to switch leaders. Open the collection at camp to change team slots. Each recruit keeps its own progression. Starters are locked against duplicate training by default.

In manual combat, land three swings with no more than 1.1 seconds between hits. The third swing reaches 20% farther and deals 50% more damage. A swing hitting multiple foes counts once. Changing leaders or rooms resets the chain.

## Training and team changes

New recruits and reserves catch up based on first clears. The minimum reaches level 17 at dungeon 25 and 71 at dungeon 225. Replaying grants XP without raising the minimum. Levels and XP already earned are kept.

In the collection, choose a team slot and use − Stone to recover one stone for free. Equip it on another slot to transfer its bonus. Training with a duplicate returns its equipped stones. A teammate at level 100 cannot consume a duplicate. Press Escape to return to camp.

After taking a hit, the leader has 0.38 seconds of protection against overlapping enemy attacks. The dodge indicator shows the remaining protection time.

## Inspect the models

Press V at camp to browse all 1,025 entries. Choose **Kanto** or press N to browse all 151 first-generation models. Choose **Johto** or press J to browse numbers 152–251. Choose **Hoenn** (O) for 252–386, **Sinnoh** (I) for 387–493, **Unova** (U) for 494–649, **Kalos** (K) for 650–721, **Alola** (L) for 722–809, **Galar** (E) for Gen 8 including Hisui, 810–905, or **Paldea** (P) for 906–1025. Back restores your previous view. Press S for shiny colors, G for the grid, H to compare edges, Space to pause and A or D to rotate. Camp → Settings saves your preferred edge finish. The roster includes 1,025 custom models through Pecharunt, including normal and shiny palettes for all 120 Paldea entries.

Press G in the viewer for nine rotating models per page. Left and right flip pages, S compares color variants, and A or D turns the group. Amber labels identify missing variants.

### Local model packs

Place self-contained GLB files in a models folder beside the executable or in the project root's models folder during development. Use four digits with an optional shiny suffix, for example 0001.glb and 0001_shiny.glb. IDs 0001 through 1025 are supported. Restart to rescan. Use Y up and face toward negative Z. The loader centers and grounds each model and keeps up to 24 recently loaded variants cached. Each variant falls back independently to a built-in model or placeholder. External files are not included with the game.

## Reading a battle

The two attack buttons show the move type and damage multiplier against the nearest foe. Switch the basic attack with **R** or the switch button above the fight controls. This resets the combo. The special keeps its own type. Dual-type teammates normally use their second type as the alternate. Single-type teammates get a coverage move. If a foe is immune to both options, the alternate becomes Rock for that room. Auto-controlled teammates switch away from an immune attack.

Both defending types count. Two weaknesses give 4×, two resistances give 0.25× and opposite effects cancel. Immunity blocks the hit, status, interruption and knockback. An area move resolves separately for every enemy it reaches.

Watch the red ground shapes. The type appears above the attacker during the windup. Inside a warning, the combat strip shows the incoming type, multiplier and time left. It prioritizes the earliest damaging threat. A dual-type boss can alternate types. Switching leaders changes the matchup, but the warning stays locked to the original area.

## Dungeon replay and combat

Use [ and ] at camp to select any cleared dungeon or the next unlocked one. The expedition gate and Expedition button use that selection. Clearing a new dungeon advances the selection. Replaying keeps the same dungeon selected for farming. Defeat never reduces the highest unlock. The clock tracks active combat across all three rooms, excluding pickup time. Each dungeon saves its own fastest clear and clear count.

Vanguard, pincer, crescent and column formations rotate without repeating back to back. From dungeon two, watch for small fast flankers that curve toward you and larger enemies that wind up a ground slam. Connect the third hit of a manual combo to cancel a regular enemy's pending attack. Boss attacks still require evasion.

## Generations and Legendary Raids

Each generation has 25 three-room dungeons. First evolutions appear from local dungeon 9 and second evolutions from 18. The finale draws from the entire region's ordinary pool. Old saves retain completed generations, partial progress, unlocked raids and stage records.

Clear dungeon 225 to unlock Legendary Raids. Each raid has a 10% chance of a legendary boss. Recruitment rates are 10% for unevolved species with a future evolution, 5% after one evolution, 2.5% after two, and 4% for standalone species. Bosses double these rates. Defeated shinies always join. Cooking keeps its own rules.

Defeat every enemy in all three rooms to receive one Legendary Fruit, even with an ordinary boss. Losing keeps regular drops but gives no fruit. At camp, select Legendary Fruit Feast in the recipe list and press Summon legendary or interact with the pot. Five fruits guarantee one random legendary recruit and cost no regular food. The feast can give duplicates. Refresh the species data with the import command above for the current legendary classification.

## Dungeon rewards

After the final pickup, the results screen shows the clear time, previous best, room times excluding travel, boss, drops and team progress. Combat shows each teammate's damage (excluding overkill), KOs, hits, peak hit, specials, finishers, dodges and remaining HP before healing. DPS uses total expedition time. Loot shows the food breakdown and individual stone rolls. Select a portrait in Recruits to inspect it or manage it in camp. Rewards save before you choose Camp, Replay or Next dungeon.

Rooms advance automatically after loot is collected. HP carries over between fights. Each defeated enemy rolls recruitment and bonus loot independently. Regular enemies have a 2% chance of dropping a Power Stone and bosses have a 10% chance. The final clear still awards one guaranteed stone. Defeat keeps earned loot and recruits, while the expedition remains uncleared.

Each room has an 8% chance to mark one non-boss enemy with a floating treasure chest. Defeat it to get four extra food and a Power Stone on top of the normal loot and recruitment rolls. The chest opens automatically. Watch the upper-right corner for recruits and stone pickups.

## Camp construction

Press B in camp with the collection closed. Select 1 for the garden, 2 for the training yard or 3 for the windmill. Left and right cycle through six plots. R rotates the preview. Enter builds for 12 food or relocates an existing structure for free. U spends 24 food to upgrade an existing structure to level two at the preview location. Escape cancels.

Each garden level adds three food to the final room. Each training yard level adds 15 XP per team member on a clear. Each windmill level cuts 0.1 seconds from dodge recovery. Camp layout and ranks save with the current profile.

## Save profiles

**Settings → Reset account data** opens a separate confirmation screen. Type `RESET` and tap **Erase this save** to start over in the active profile. This permanently clears that profile’s team, recruits, items, recipes, camp upgrades, records and dungeon progress. Audio, display preferences and the other profile stay intact. Cancel or press Escape to return to Settings without erasing anything.

Enter **SEAFOAM845** under Settings to switch to a separate developer profile. Choose Return to regular play to switch back. The campaign uses `user://coast_progress.json`. To use the old boosted test team and equipment shortcuts, launch `QuestUltimate.exe -- --sandbox` with the database installed. This uses the previous `user://progress.json` and upgrades recruit records on save. Back up that file before testing legacy progress. Without a database the game enters an isolated test profile.

## Verification

After generating the data, run these commands from the project root with Godot on PATH.

```
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/coast.gd
```

The Windows prototype workflow exports an embedded executable. Branch builds produce an artifact. Only main publishes a prerelease.

## iOS (unsigned IPA)

The **iOS unsigned IPA** workflow runs on every push to `alpha-02-coast` (or manually from the Actions tab). It exports the Godot Xcode project with the `iOS` preset, builds it with `xcodebuild` with code signing disabled, and uploads `QuestUltimate-unsigned.ipa` as a workflow artifact. Sign it yourself (e.g. AltStore, Sideloadly or your own certificate) before installing on a device.

## Interface

The camp UI uses warm paper panels, candy-coloured buttons with a pressable lip, pixel sticker icons and the rounded [Fredoka](https://fonts.google.com/specimen/Fredoka) typeface (SIL Open Font License, see `fonts/Fredoka-OFL.txt`). `tools/build_font.py` cuts the static weights and adds the ★ → ← ◆ ✓ symbols the game uses.
