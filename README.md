# Quest Ultimate • Alpha 0.2 preview

## Interface

The UI uses the seafoam palette (deep teal panels, mint and gold buttons with a pressable lip, stitched panel borders and full-width HUD bars). Text is set in **Cubeworks**, the game's own voxel block font: two-block strokes with bevelled corners to match the toy models, with small-capital lowercase. Rebuild it from the pixel art in `tools/build_block_font.py`. Fredoka (SIL OFL, `fonts/Fredoka-OFL.txt`) is kept only as a fallback for rare symbols.

In the field every Pokémon stands on a glowing ring in its type colour (split in two for dual types) instead of floating type text.

Backgrounds follow Pokémon Rumble's soft toy look: `toy_ground.gd` builds one smooth heightfield with hand-painted colour blending (no tiles) plus rounded props (puffy trees and bushes, capsules, cones). `rumble_stage.gd` uses it for the dungeon trails, with painted stage circles in each clearing, rolling banks and biome props. `coast.gd` uses it for the base camp island.

## Camp

The camp is a larger island with a central plaza and dirt paths to the Expedition gate, Cooking pot and Training stone. Your 20 most recently obtained recruits always roam it, and you can pick up to 10 more with **Camp walk** on the Recruits page (`camp_life.gd`). Recruits you haven't seen on the Recruits screen yet wear a bobbing gold **!** and show "NEW!" on their name tag when you walk up; the mark clears once their tile has been shown.

## Power Stones

Pick a teammate at the Training stone. The Power Charm holds up to nine stones. The first slot is open and every ten enemies defeated while that teammate survives unlocks another. Browse the bag nine at a time. Blue hearts boost HP, red arrows boost ATK, and purple stars boost both. Check the stat preview, then equip in the next opening or select an equipped tile to swap or remove it.

## Dungeon support

The two teammates follow the lead and close in on nearby enemies, even with Auto off. Each support hit deals 30% of its normal damage with type matchups and stone bonuses included. Switch leaders to put the new lead at full strength immediately. HP and permanent stats stay unchanged.

## Kitchen and dungeon rewards

Normal cooking and the five-fruit pot roll 90% base forms, 9% middle evolutions and 1% final or single-stage species. If a tier is unavailable within your selected types and generations, the least-evolved available group takes its place. Species stew favors your selection within the rolled tier. Legendary Feast keeps its own pool.

Press **1**, **2** or **3** in camp or during combat to take control of a living teammate. The lead model is 20% larger. The clear screen opens with Power Stones and recruits together. Select a portrait for details.

## Keyboard controls

Open **Settings → Keybinds**, select a key, and press its replacement. Use the arrows to change pages. Each action takes one physical key, including modifiers and Escape. Tap Cancel to leave a binding unchanged. Some keys are reserved by the operating system.

A conflict within the same control group offers a swap. Gameplay, gallery and menu controls can reuse keys independently. Changes save on this device. **Restore all defaults** resets just the keyboard controls. F toggles Auto in battle and Enter opens the expedition map from camp by default.

## Audio and testing

Run `python tools/import_dex.py` before opening the project to refresh species data and generate the soundtrack. To render audio alone, run `python tools/render_audio.py`. Both exports use the generated WAV files.

Developer mode has its own save. On entry it unlocks every region, the raid, all Power Stone slots, and both normal and shiny recruits. It refills cooking supplies and stones. Normal campaign progress remains separate. Former camp upgrades still provide their passive bonuses.
