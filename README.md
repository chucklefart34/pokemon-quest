# Quest Ultimate • Alpha 0.2 preview

## Interface

The UI uses the seafoam palette (deep teal panels, mint and gold buttons with a pressable lip, stitched panel borders and full-width HUD bars). Text is set in **Cubeworks**, the game's own voxel block font: two-block strokes with bevelled corners to match the toy models, with small-capital lowercase. Rebuild it from the pixel art in `tools/build_block_font.py`. Fredoka (SIL OFL, `fonts/Fredoka-OFL.txt`) is kept only as a fallback for rare symbols.

In the field every Pokémon stands on a glowing ring in its type colour (split in two for dual types) instead of floating type text. Dungeons are built by `rumble_stage.gd` as Pokémon Rumble-style dioramas: a tiled play mat with a painted arena circle, raised turf ledges, fences and biome props (round trees and flowers, cacti and mesas, snowy pines and ice crystals, basalt spires and lava).
